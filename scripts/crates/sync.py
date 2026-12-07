#!/usr/bin/env python3
"""Verify public noCUDA release assets without publishing."""

import argparse
import hashlib
import json
import re
import subprocess
import tarfile
import tempfile
from pathlib import Path, PurePosixPath

REPO = "rotsl/homebrew-tap"
MAX_BYTES = 64 * 1024 * 1024

PLATFORMS = {
    "darwin-arm64": "MACOS_ARM64",
    "linux-x86_64": "LINUX_X86_64",
}

REQUIRED = {
    "bin/nocuda",
    "LICENSE",
    "NOTICE",
    "THIRD_PARTY_NOTICES.md",
    "MANIFEST.sha256",
    "INSTALL.md",
    "DEPENDENCIES.md",
    "DEPENDENCY-INVENTORY.json",
    "BUILD-INFO.json",
}


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def valid_hash(value):
    return bool(re.fullmatch(r"[0-9a-f]{64}", value))


def parse_manifest(data):
    entries = {}

    for line in data.decode("utf-8").splitlines():
        match = re.fullmatch(
            r"([0-9a-f]{64}) [ *](.+)", line
        )
        require(match is not None, "Invalid manifest line")

        digest, name = match.groups()

        if name.startswith("./"):
            name = name[2:]

        path = PurePosixPath(name)

        require(
            not path.is_absolute()
            and ".." not in path.parts
            and name not in entries,
            "Unsafe or duplicate manifest path",
        )

        entries[name] = digest

    return entries


def inspect_archive(path, root, expected_binary):
    files = {}
    seen = set()
    total = 0

    require(path.stat().st_size <= MAX_BYTES, "Archive too large")

    with tarfile.open(path, "r:gz") as archive:
        for member in archive:
            name = PurePosixPath(member.name)

            require(
                not name.is_absolute()
                and ".." not in name.parts
                and name.parts
                and name.parts[0] == root,
                "Unsafe archive path or unexpected root",
            )

            relative = "/".join(name.parts[1:])

            require(relative not in seen, "Duplicate archive path")
            seen.add(relative)

            if member.isdir():
                continue

            require(member.isfile(), "Non-regular archive member")
            require(bool(relative), "Invalid archive member")

            total += member.size

            require(total <= MAX_BYTES, "Expanded archive too large")

            stream = archive.extractfile(member)

            require(stream is not None, "Unreadable archive member")

            files[relative] = stream.read()

    require(REQUIRED <= files.keys(), "Required release files missing")

    require(
        any(name.startswith("third-party/") for name in files),
        "Third-party licence files missing",
    )

    manifest = parse_manifest(files["MANIFEST.sha256"])

    require(
        set(manifest) == set(files) - {"MANIFEST.sha256"},
        "Internal manifest coverage mismatch",
    )

    for name, digest in manifest.items():
        require(
            sha256(files[name]) == digest,
            f"Internal checksum mismatch: {name}",
        )

    binary_hash = sha256(files["bin/nocuda"])

    require(
        binary_hash == expected_binary,
        "Executable SHA256 mismatch",
    )

    return {
        "binary_sha256": binary_hash,
        "manifest_files": len(manifest),
        "third_party_files": sum(
            name.startswith("third-party/") for name in files
        ),
        "notice_sha256": sha256(files["THIRD_PARTY_NOTICES.md"]),
        "licence_sha256": sha256(files["LICENSE"]),
    }


def main():
    parser = argparse.ArgumentParser()

    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--version", required=True)
    parser.add_argument("--macos-archive", required=True)
    parser.add_argument("--linux-archive", required=True)
    parser.add_argument("--macos-binary", required=True)
    parser.add_argument("--linux-binary", required=True)

    args = parser.parse_args()

    require(
        re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", args.version),
        "Unsupported release version",
    )

    expected = {
        "darwin-arm64": (args.macos_archive, args.macos_binary),
        "linux-x86_64": (args.linux_archive, args.linux_binary),
    }

    for pair in expected.values():
        require(all(valid_hash(h) for h in pair), "Invalid SHA256")

    tag = f"v{args.version}"

    release = json.loads(subprocess.check_output(
        [
            "gh", "release", "view", tag,
            "--repo", REPO,
            "--json", "tagName,isDraft,isPrerelease,assets",
        ],
        text=True,
    ))

    require(release["tagName"] == tag, "Release tag mismatch")
    require(not release["isDraft"], "Draft release rejected")

    assets = {asset["name"]: asset for asset in release["assets"]}

    archive_names = {
        platform: f"nocuda-{args.version}-{platform}.tar.gz"
        for platform in PLATFORMS
    }

    required_assets = set(archive_names.values()) | {"SHA256SUMS.txt"}

    require(required_assets <= assets.keys(), "Missing release assets")

    for name in required_assets:
        require(
            assets[name]["state"] == "uploaded",
            "Release asset not uploaded",
        )
        require(
            0 < assets[name]["size"] <= MAX_BYTES,
            "Unexpected release asset size",
        )

    verified = {}
    notices = {}

    with tempfile.TemporaryDirectory(prefix="nocuda-sync-") as tmp:
        directory = Path(tmp)

        for name in sorted(required_assets):
            subprocess.run(
                [
                    "gh", "release", "download", tag,
                    "--repo", REPO,
                    "--pattern", name,
                    "--dir", str(directory),
                ],
                check=True,
            )

            path = directory / name

            require(
                path.stat().st_size == assets[name]["size"],
                "Downloaded asset size mismatch",
            )

            require(
                assets[name]["digest"]
                == "sha256:" + sha256(path.read_bytes()),
                "GitHub asset digest mismatch",
            )

        sums = parse_manifest(
            (directory / "SHA256SUMS.txt").read_bytes()
        )

        require(
            set(sums) == set(archive_names.values()),
            "Unexpected release checksum inventory",
        )

        for platform, filename in archive_names.items():
            archive_hash, binary_hash = expected[platform]
            path = directory / filename

            require(
                sha256(path.read_bytes()) == archive_hash,
                "Pinned archive SHA256 mismatch",
            )

            require(
                sums[filename] == archive_hash,
                "Published SHA256SUMS mismatch",
            )

            result = inspect_archive(
                path,
                f"nocuda-{args.version}-{platform}",
                binary_hash,
            )

            verified[platform] = {
                "archive_sha256": archive_hash,
                **result,
            }

            with tarfile.open(path, "r:gz") as archive:
                notice_path = (
                    f"nocuda-{args.version}-{platform}/"
                    "THIRD_PARTY_NOTICES.md"
                )
                stream = archive.extractfile(notice_path)
                require(stream is not None, "Missing notice")
                data = stream.read()

                require(
                    sha256(data) == result["notice_sha256"],
                    "Notice checksum mismatch",
                )

                notices[platform] = data.decode("utf-8")

            print(json.dumps({
                "platform": platform,
                "archive_sha256": archive_hash,
                **result,
            }, sort_keys=True))

    if args.apply:
        from update import update_distribution

        update_distribution(args.version, verified, notices)

    print("PUBLIC RELEASE ASSETS: VERIFIED")
    print("INTERNAL MANIFESTS: VERIFIED")
    print("REDISTRIBUTION FILES: PRESENT")
    print("LICENCE APPROVAL: NOT IMPLIED")
    print("CRATES.IO PUBLICATION: NONE")


if __name__ == "__main__":
    main()
