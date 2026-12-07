#!/usr/bin/env python3

import hashlib
import sys
import tarfile
from pathlib import Path, PurePosixPath

package = Path(sys.argv[1])
root = Path(__file__).resolve().parents[2] / "crates/nocuda"

allowed = {
    ".cargo_vcs_info.json",
    "Cargo.toml",
    "Cargo.toml.orig",
    "Cargo.lock",
    "LICENSE",
    "NOTICE",
    "README.md",
    "THIRD_PARTY_NOTICES.md",
    "src/main.rs",
    "src/release.rs",
}

required = allowed - {".cargo_vcs_info.json"}
actual = set()

with tarfile.open(package, "r:gz") as archive:
    for member in archive.getmembers():
        path = PurePosixPath(member.name)

        assert not path.is_absolute()
        assert ".." not in path.parts
        assert path.parts[0] == "nocuda-0.1.2"

        if member.isdir():
            continue

        assert member.isfile()

        relative = "/".join(path.parts[1:])

        assert relative not in actual
        assert relative in allowed

        actual.add(relative)

        original = (
            "Cargo.toml"
            if relative == "Cargo.toml.orig"
            else relative
        )

        if relative not in {
            ".cargo_vcs_info.json",
            "Cargo.toml",
        }:
            stream = archive.extractfile(member)
            assert stream is not None

            assert stream.read() == (
                root / original
            ).read_bytes(), relative

        print("VERIFIED PACKAGE FILE:", relative)

assert required <= actual
assert actual <= allowed

print("PACKAGE FILE ALLOWLIST: PASS")
print("PUBLIC SOURCE COMPARISON: PASS")
print("PACKAGE SHA256:",
      hashlib.sha256(package.read_bytes()).hexdigest())
