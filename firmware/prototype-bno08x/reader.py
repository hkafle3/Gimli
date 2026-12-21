import os
import asyncio
import struct
from bleak import BleakClient, BleakScanner

os.system('clear')

deviceName = "BNO08X-Tracker"
charUuid = "beb5483e-36e1-4688-b7f5-ea07361b26a8"

def handleNotification(sender, data):
    if len(data) == 40:
        qi, qj, qk, qr, ax, ay, az, gx, gy, gz = struct.unpack('<10f', data)
        print(f"Quat: ({qi:+.2f}, {qj:+.2f}, {qk:+.2f}, {qr:+.2f}) | "
              f"LinAcc: ({ax:+.2f}, {ay:+.2f}, {az:+.2f}) | "
              f"Gyro: ({gx:+.2f}, {gy:+.2f}, {gz:+.2f})")

async def main():
    print(f"Scanning for {deviceName}...")
    device = await BleakScanner.find_device_by_name(deviceName)
    if not device:
        print("Device not found. Make sure it is powered on and advertising.")
        return

    async with BleakClient(device) as client:
        print(f"Connected to {deviceName}. Streaming data (Ctrl+C to stop)...")
        await client.start_notify(charUuid, handleNotification)
        await asyncio.Future()  # Run indefinitely

if __name__ == "__main__":
    asyncio.run(main())