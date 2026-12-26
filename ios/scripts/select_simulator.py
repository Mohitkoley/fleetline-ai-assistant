#!/usr/bin/env python3
"""Select an installed iPhone simulator compatible with the selected Xcode."""
import json
import re
import subprocess
import sys

devices = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "--json"]))["devices"]
preferred = ["iPhone 16", "iPhone 16 Pro", "iPhone 16e"]
candidates = []
for runtime, entries in devices.items():
    match = re.search(r"iOS-(\d+)-(\d+)(?:-(\d+))?$", runtime)
    if not match:
        continue
    version = tuple(int(part or 0) for part in match.groups())
    # Xcode 16.4 uses the iOS 18 SDK; avoid newer runtimes.
    if version[0] != 18:
        continue
    for entry in entries:
        if entry.get("isAvailable") and entry.get("name", "").startswith("iPhone"):
            name = entry["name"]
            priority = preferred.index(name) if name in preferred else len(preferred)
            candidates.append((version, -priority, entry["udid"], name))
if not candidates:
    sys.exit("No available iOS 18 iPhone simulator; inspect xcrun simctl list.")
version, _, udid, name = max(candidates)
print(f"Selected {name}, iOS {'.'.join(map(str,version))}", file=sys.stderr)
print(udid)
