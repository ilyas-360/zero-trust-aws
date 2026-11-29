#!/usr/bin/env python3
"""Small repository hygiene checks; this does not replace Terraform validation."""
from pathlib import Path

root = Path(__file__).resolve().parents[1]
checks = [
    ("README exists", (root / "README.md").exists()),
    ("Terraform root exists", (root / "terraform" / "main.tf").exists()),
    ("tfvars example exists", (root / "terraform" / "terraform.tfvars.example").exists()),
    ("No committed tfvars", not list(root.rglob("terraform.tfvars"))),
    ("Evidence guide exists", (root / "verification" / "README.md").exists()),
]
for label, ok in checks:
    print(("PASS" if ok else "FAIL") + f"  {label}")
if not all(ok for _, ok in checks):
    raise SystemExit(1)
