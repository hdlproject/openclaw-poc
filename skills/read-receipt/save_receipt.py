#!/usr/bin/env python3
import argparse
import csv
import os
from datetime import datetime

parser = argparse.ArgumentParser()
parser.add_argument("--date", required=True)
parser.add_argument("--items", required=True)
args = parser.parse_args()

output_path = os.path.expanduser("~/receipts.csv")
file_exists = os.path.isfile(output_path)

rows = []
for item in args.items.split(","):
    parts = item.strip().rsplit(":", 1)
    name = parts[0].strip()
    price = parts[1].strip() if len(parts) == 2 else "0"
    rows.append({"date": args.date, "product": name, "price": price})

with open(output_path, "a", newline="") as f:
    writer = csv.DictWriter(f, fieldnames=["date", "product", "price"])
    if not file_exists:
        writer.writeheader()
    writer.writerows(rows)

print(f"Saved {len(rows)} item(s) to {output_path}")
