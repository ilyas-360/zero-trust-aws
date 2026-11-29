#!/usr/bin/env python3
"""Validate JSON policy files under policies/."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
files = sorted((root / "policies").rglob("*.json"))
if not files:
    print("No policy JSON files found.")
    raise SystemExit(1)
errors = []
for path in files:
    try:
        json.loads(path.read_text(encoding="utf-8"))
        print(f"OK  {path.relative_to(root)}")
    except json.JSONDecodeError as exc:
        errors.append(f"{path.relative_to(root)}: {exc}")
if errors:
    print("\n".join(errors))
    raise SystemExit(1)
print(f"Validated {len(files)} JSON file(s).")
