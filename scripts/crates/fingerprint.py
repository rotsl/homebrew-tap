#!/usr/bin/env python3
"""Fingerprint the exact public distribution metadata."""

import hashlib
import stat
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

FILES = (
    "crates/nocuda/Cargo.toml",
    "crates/nocuda/Cargo.lock",
    "crates/nocuda/README.md",
    "crates/nocuda/THIRD_PARTY_NOTICES.md",
    "crates/nocuda/src/release.rs",
)

digest = hashlib.sha256()

for name in sorted(FILES):
    path = ROOT / name

    if not stat.S_ISREG(path.lstat().st_mode):
        raise SystemExit(f"Non-regular metadata file: {name}")

    if path.resolve() != path:
        raise SystemExit(f"Unexpected symbolic link: {name}")

    data = path.read_bytes()
    encoded = name.encode("utf-8")

    digest.update(len(encoded).to_bytes(8, "big"))
    digest.update(encoded)
    digest.update(len(data).to_bytes(8, "big"))
    digest.update(data)

actual = digest.hexdigest()

if len(sys.argv) == 2:
    if actual != sys.argv[1]:
        raise SystemExit("Metadata fingerprint mismatch")

    print("METADATA FINGERPRINT MATCH: PASS")
elif len(sys.argv) == 1:
    print(actual)
else:
    raise SystemExit("Invalid fingerprint arguments")
