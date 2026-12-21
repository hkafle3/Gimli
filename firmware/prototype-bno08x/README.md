# Prototype sensor: BNO08x over Bluetooth LE

Test board for early data collection. **Not the final hardware.**

The board has a BNO08x 9-axis IMU and streams its fused readings over Bluetooth LE.
The scripts here run on a Mac/PC to read that stream.

## Hardware (from a photo; confirm with the builder)

Hand-soldered on a perfboard:

| Part | Role |
|------|------|
| GY-BNO08X breakout (purple) | The motion sensor. Wired over I2C: VCC, GND, SCL, SDA |
| ESP32-C3 SuperMini (black, USB-C, BOOT/RST buttons) | Microcontroller with Bluetooth LE; runs the firmware and streams the readings |
| Li-ion charger/protection module (blue, USB-C, B+/B−, OUT+/OUT−) | Charges the battery and powers the board from it |
| 2-pin screw terminal (red/black wires) | Battery connection |
| Slide switch (top left) | Power on/off when running from the battery |

Power it either from the ESP32's USB-C port (any USB charger or computer) or from a battery on the screw terminal with the switch on.
The firmware running on the ESP32 isn't in this repo yet; add it here when available.

| File | What it does |
|------|--------------|
| `reader.py` | Teammate's original script. Connects and prints every reading. |
| `record.py` | Same connection; saves readings to a CSV for training data (`ml/data/raw/`). |

## Bluetooth protocol

| | |
|---|---|
| Advertised name | `BNO08X-Tracker` |
| Characteristic (notify) | `beb5483e-36e1-4688-b7f5-ea07361b26a8` |
| Packet | 40 bytes = 10 × little-endian `float32` |

Packet layout, in order:

| # | Field | Meaning |
|---|-------|---------|
| 0–3 | `qi, qj, qk, qr` | Orientation quaternion (i, j, k, real) |
| 4–6 | `ax, ay, az` | Linear acceleration (gravity removed), m/s² |
| 7–9 | `gx, gy, gz` | Gyroscope, rad/s |

The units are the BNO08x defaults; confirm them against the board's firmware when it is added to this folder.

The iOS app's real sensor should use the same name, UUID and packet so it can replace
`MockBarbellSensor` (see `ios/gimli/gimli/Sensor/BarbellSensor.swift`).

## Tested (21 Dec 2026)

Read from a Mac over Bluetooth: connects as `BNO08X-Tracker`, about **156 readings per second**,
quaternion length stays at 1.0 (valid orientation). Moving the board by hand gave linear
acceleration up to about ±4 m/s² and rotation up to about ±2.4 rad/s.

## Run it

```bash
cd firmware/prototype-bno08x
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

Watch the live stream:

```bash
python reader.py
```

Record a set for training (writes `ml/data/raw/<timestamp>_<exercise>_<lifter>.csv`):

```bash
python record.py --exercise bench_press --lifter hardik --weight 135
```

Press Ctrl+C to stop recording. Run these from the Mac's **Terminal app**: macOS will ask to allow Bluetooth for Terminal the first time. (They can't use Bluetooth when started by Claude Code's own shell; macOS refuses it there.)
