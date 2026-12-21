"""Record the prototype sensor's stream to a CSV for training data.

Same connection as reader.py, plus a timestamp per reading and labels
(exercise, lifter, weight) in the file name and a sidecar header.
Stop with Ctrl+C; the file is flushed as it goes, so nothing is lost.
"""
import argparse
import asyncio
import csv
import struct
import time
from datetime import datetime
from pathlib import Path

from bleak import BleakClient, BleakScanner

DEVICE_NAME = "BNO08X-Tracker"
CHAR_UUID = "beb5483e-36e1-4688-b7f5-ea07361b26a8"
FIELDS = ["qi", "qj", "qk", "qr", "ax", "ay", "az", "gx", "gy", "gz"]
REPO_ROOT = Path(__file__).resolve().parents[2]


def decode(data: bytes):
    """40-byte packet -> 10 floats, or None if the packet is the wrong size."""
    if len(data) != 40:
        return None
    return struct.unpack("<10f", data)


def output_path(exercise: str, lifter: str) -> Path:
    stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    folder = REPO_ROOT / "ml" / "data" / "raw"
    folder.mkdir(parents=True, exist_ok=True)
    return folder / f"{stamp}_{exercise}_{lifter}.csv"


async def record(args):
    print(f"Scanning for {DEVICE_NAME}...")
    device = await BleakScanner.find_device_by_name(DEVICE_NAME)
    if not device:
        print("Device not found. Make sure it is powered on and advertising.")
        return

    path = output_path(args.exercise, args.lifter)
    with path.open("w", newline="") as f:
        f.write(f"# exercise={args.exercise} lifter={args.lifter} weight={args.weight}\n")
        writer = csv.writer(f)
        writer.writerow(["t"] + FIELDS)
        start = time.monotonic()
        count = 0

        def on_packet(_sender, data):
            nonlocal count
            values = decode(data)
            if values is None:
                return
            writer.writerow([f"{time.monotonic() - start:.4f}"] + [f"{v:.5f}" for v in values])
            f.flush()
            count += 1
            if count % 50 == 0:
                print(f"\r{count} readings", end="", flush=True)

        async with BleakClient(device) as client:
            print(f"Recording to {path.relative_to(REPO_ROOT)} (Ctrl+C to stop)...")
            await client.start_notify(CHAR_UUID, on_packet)
            try:
                await asyncio.Future()
            finally:
                print(f"\nSaved {count} readings.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--exercise", required=True, help="e.g. bench_press, back_squat, deadlift")
    parser.add_argument("--lifter", required=True, help="e.g. hardik, saba")
    parser.add_argument("--weight", default="", help="bar weight in lb (optional)")
    try:
        asyncio.run(record(parser.parse_args()))
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
