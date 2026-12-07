#!/usr/bin/env python3
"""Update only public Cargo distribution metadata."""

import re
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CRATE = ROOT / "crates" / "nocuda"

PLATFORMS = {
    "darwin-arm64": "MACOS_ARM64",
    "linux-x86_64": "LINUX_X86_64",
}


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def replace_once(text, pattern, replacement):
    result, count = re.subn(
        pattern,
        lambda _: replacement,
        text,
        flags=re.MULTILINE,
    )
    require(count == 1, f"Unexpected replacement count: {pattern}")
    return result


def version_tuple(version):
    require(
        re.fullmatch(r"(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)", version),
        "Invalid version",
    )
    return tuple(map(int, version.split(".")))


def update_distribution(version, verified, notices):
    manifest = CRATE / "Cargo.toml"
    lockfile = CRATE / "Cargo.lock"
    readme = CRATE / "README.md"
    constants = CRATE / "src" / "release.rs"
    noticefile = CRATE / "THIRD_PARTY_NOTICES.md"

    original = {
        path: path.read_text()
        for path in (
            manifest,
            lockfile,
            readme,
            constants,
            noticefile,
        )
    }

    package = tomllib.loads(original[manifest])["package"]

    require(package["name"] == "nocuda", "Unexpected crate name")

    current = package["version"]

    require(
        version_tuple(version) >= version_tuple(current),
        "Version downgrade rejected",
    )

    require(
        set(verified) == set(PLATFORMS),
        "Incomplete verified platform inventory",
    )

    require(
        set(notices) == set(PLATFORMS),
        "Incomplete verified notice inventory",
    )

    formula = (ROOT / "Formula" / "nocuda.rb").read_text()

    require(
        re.findall(r'^\s*version "([^"]+)"$', formula, re.M)
        == [version],
        "Homebrew formula version mismatch",
    )

    for platform, result in verified.items():
        archive = result["archive_sha256"]
        binary = result["binary_sha256"]

        for digest in (archive, binary):
            require(
                re.fullmatch(r"[0-9a-f]{64}", digest),
                "Invalid verified SHA256",
            )

        url = (
            "https://github.com/rotsl/homebrew-tap/"
            f"releases/download/v{version}/"
            f"nocuda-{version}-{platform}.tar.gz"
        )

        pattern = (
            r'url "' + re.escape(url)
            + r'"\s+sha256 "' + archive + r'"'
        )

        require(
            re.search(pattern, formula),
            f"Homebrew checksum mismatch: {platform}",
        )

    updated = {}

    updated[manifest] = replace_once(
        original[manifest],
        r'^version = "' + re.escape(current) + r'"$',
        f'version = "{version}"',
    )

    updated[lockfile] = replace_once(
        original[lockfile],
        r'^name = "nocuda"\nversion = "'
        + re.escape(current) + r'"$',
        f'name = "nocuda"\nversion = "{version}"',
    )

    before = tomllib.loads(original[lockfile])
    after = tomllib.loads(updated[lockfile])

    for entry in before["package"]:
        if entry["name"] == "nocuda":
            entry["version"] = version

    require(
        before == after,
        "Unexpected dependency lockfile change",
    )

    updated[readme] = replace_once(
        original[readme],
        r'^This distribution corresponds to noCUDA v'
        + re.escape(current) + r'\.$',
        f"This distribution corresponds to noCUDA v{version}.",
    )

    source = original[constants]

    for platform, prefix in PLATFORMS.items():
        for suffix, key in (
            ("ARCHIVE", "archive_sha256"),
            ("BINARY", "binary_sha256"),
        ):
            name = f"{prefix}_{suffix}"
            digest = verified[platform][key]

            source = replace_once(
                source,
                r'pub const ' + name
                + r': &str\s*=\s*"[0-9a-f]{64}";',
                f'pub const {name}: &str =\n    "{digest}";',
            )

    updated[constants] = source

    updated[noticefile] = (
        "# noCUDA binary distribution notices\n\n"
        "The complete platform-specific licence bundle "
        "is preserved in the installed distribution.\n\n"
        + "\n\n".join(
            f"## {platform}\n\n{notices[platform].strip()}"
            for platform in PLATFORMS
        )
        + "\n"
    )

    require(
        tomllib.loads(updated[manifest])["package"]["version"]
        == version,
        "Updated Cargo manifest mismatch",
    )

    if current == version:
        require(
            updated[constants] == original[constants],
            "Existing version checksum replacement rejected",
        )

    for path, content in updated.items():
        if content != original[path]:
            path.write_text(content)
            print(f"UPDATED: {path.relative_to(ROOT)}")
        else:
            print(f"UNCHANGED: {path.relative_to(ROOT)}")

    print(f"PREVIOUS VERSION: {current}")
    print(f"VERIFIED VERSION: {version}")
    print("DEPENDENCY LOCKFILE: PRESERVED")
    print("HOMEBREW FORMULA: VERIFIED")
    print("PUBLIC VERSION SYNCHRONISATION: PASS")


# Z13_BLOCK_NOTICE_DISPOSITION
_original_update_distribution = update_distribution

def update_distribution(version, verified, notices):
    from pathlib import Path

    path = (
        Path(__file__).resolve().parents[2]
        / "crates/nocuda/THIRD_PARTY_NOTICES.md"
    )

    marker = "## block 0.1.6 — Notice disposition"
    original = path.read_text()

    suffix = None

    if version == "0.1.2" and marker in original:
        suffix = marker + original.split(marker, 1)[1]

    _original_update_distribution(version, verified, notices)

    if suffix is not None:
        current = path.read_text()

        if marker not in current:
            path.write_text(
                current.rstrip() + "\n\n" + suffix
            )
