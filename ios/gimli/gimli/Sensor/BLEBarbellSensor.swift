import CoreBluetooth
import Foundation
import Observation

/// The prototype board over Bluetooth LE. Same name, characteristic and packet
/// as firmware/prototype-bno08x/reader.py. No pairing in Settings: the app finds it.
@Observable
final class BLEBarbellSensor: NSObject, BarbellSensor {
    nonisolated static let deviceName = "BNO08X-Tracker"
    nonisolated static let characteristicID = CBUUID(string: "beb5483e-36e1-4688-b7f5-ea07361b26a8")

    enum Status: Equatable {
        case idle, unavailable(String), searching, connecting, connected
    }

    let displayName = "Prototype board"
    private(set) var status: Status = .idle
    /// Last packet and what the filter made of it, for the test screen.
    private(set) var latest: IMUReading?
    private(set) var latestHeight = 0.5
    private(set) var packetsPerSecond = 0

    var statusText: String {
        switch status {
        case .idle: "Not started"
        case .unavailable(let why): why
        case .searching: "Searching for \(Self.deviceName)…"
        case .connecting: "Connecting…"
        case .connected: "Connected"
        }
    }
    var isConnected: Bool { status == .connected }

    @ObservationIgnored private var central: CBCentralManager?
    @ObservationIgnored private var board: CBPeripheral?
    @ObservationIgnored private var onSample: ((MotionSample) -> Void)?
    @ObservationIgnored private var processor = MotionProcessor()
    @ObservationIgnored private var packetCount = 0
    @ObservationIgnored private var rateWindowStart = Date.now
    @ObservationIgnored private var lastForwarded = Date.distantPast

    func start(onSample: @escaping (MotionSample) -> Void) {
        self.onSample = onSample
        if let central {
            if central.state == .poweredOn { scan() }
        } else {
            central = CBCentralManager(delegate: self, queue: .main)   // callbacks on main
        }
    }

    func stop() {
        onSample = nil
        central?.stopScan()
        if let board { central?.cancelPeripheralConnection(board) }
        board = nil
        status = .idle
    }

    private func scan() {
        guard onSample != nil else { return }
        status = .searching
        central?.scanForPeripherals(withServices: nil)
    }

    private func handle(packet: Data) {
        guard let reading = IMUReading(packet: packet) else { return }
        // The filter sees every packet (~156/s from the prototype); the app gets ~30/s,
        // which is plenty for counting reps and keeps the live line ~6 s long.
        latestHeight = processor.height(for: reading)
        guard reading.time.timeIntervalSince(lastForwarded) >= 1.0 / 30 else { countPacket(at: reading.time); return }
        lastForwarded = reading.time
        latest = reading
        onSample?(MotionSample(time: reading.time, height: latestHeight))
        countPacket(at: reading.time)
    }

    private func countPacket(at time: Date) {
        packetCount += 1
        let elapsed = time.timeIntervalSince(rateWindowStart)
        if elapsed >= 1 {
            packetsPerSecond = Int((Double(packetCount) / elapsed).rounded())
            packetCount = 0
            rateWindowStart = time
        }
    }
}

// CoreBluetooth calls these on the main queue (see `start`), so hopping to the main actor is safe.
extension BLEBarbellSensor: CBCentralManagerDelegate, CBPeripheralDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let state = central.state
        MainActor.assumeIsolated {
            switch state {
            case .poweredOn: scan()
            case .poweredOff: status = .unavailable("Bluetooth is off")
            case .unauthorized: status = .unavailable("Allow Bluetooth for Gimli in Settings")
            case .unsupported: status = .unavailable("Bluetooth isn't available on this device")
            default: status = .unavailable("Bluetooth not ready")
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                                    advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ?? peripheral.name
        guard name == BLEBarbellSensor.deviceName else { return }
        MainActor.assumeIsolated {
            central.stopScan()
            board = peripheral
            peripheral.delegate = self
            status = .connecting
            central.connect(peripheral)
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices(nil)
    }

    nonisolated func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        MainActor.assumeIsolated { scan() }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        MainActor.assumeIsolated {
            board = nil
            scan()   // board switched off or out of range: look for it again
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        for service in peripheral.services ?? [] {
            peripheral.discoverCharacteristics([BLEBarbellSensor.characteristicID], for: service)
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let characteristic = service.characteristics?.first(where: { $0.uuid == BLEBarbellSensor.characteristicID }) else { return }
        peripheral.setNotifyValue(true, for: characteristic)
        MainActor.assumeIsolated { status = .connected }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value else { return }
        MainActor.assumeIsolated { handle(packet: data) }
    }
}
