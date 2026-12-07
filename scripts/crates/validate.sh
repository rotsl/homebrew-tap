#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CRATE="$ROOT/crates/nocuda"
WORK="$(mktemp -d)"

trap 'rm -rf "$WORK"' EXIT

cd "$CRATE"

VERSION="$(python3 -c '
import tomllib
with open("Cargo.toml", "rb") as f:
    print(tomllib.load(f)["package"]["version"])
')"

case "$(uname -s):$(uname -m)" in
    Darwin:arm64)
        PLATFORM="darwin-arm64"
        CONSTANT="MACOS_ARM64_BINARY"
        ;;
    Linux:x86_64)
        PLATFORM="linux-x86_64"
        CONSTANT="LINUX_X86_64_BINARY"
        ;;
    *)
        echo "Unsupported validation platform"
        exit 1
        ;;
esac

EXPECTED="$(python3 - "$CONSTANT" <<'PY'
import re
import sys
from pathlib import Path

text = Path("src/release.rs").read_text()

match = re.search(
    r'pub const ' + re.escape(sys.argv[1]) +
    r': &str\s*=\s*"([0-9a-f]{64})"',
    text
)

assert match
print(match.group(1))
PY
)"

echo "VALIDATION PLATFORM: $PLATFORM"
echo "VALIDATION VERSION: $VERSION"

cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo package --locked --allow-dirty

cargo install \
    --path "$CRATE" \
    --locked \
    --root "$WORK/install"

BIN="$WORK/install/bin/nocuda"

mkdir -p "$WORK/home"

test "$(
    HOME="$WORK/home" "$BIN" --version
)" = "nocuda $VERSION"

HOME="$WORK/home" \
    "$BIN" self-test --backend cpu

HOME="$WORK/home" "$BIN" --help

DIST="$(
    HOME="$WORK/home" \
        "$BIN" --distribution-licenses
)"

ACTUAL="$(python3 - "$DIST/bin/nocuda" <<'PY'
import hashlib
import sys
from pathlib import Path
print(hashlib.sha256(
    Path(sys.argv[1]).read_bytes()
).hexdigest())
PY
)"

test "$ACTUAL" = "$EXPECTED"

echo "EXECUTABLE SHA256: $ACTUAL"

(
    cd "$DIST"
    shasum -a 256 -c MANIFEST.sha256
)

test -f "$DIST/LICENSE"
test -f "$DIST/NOTICE"
test -f "$DIST/THIRD_PARTY_NOTICES.md"
test -d "$DIST/third-party"

mkdir -p "$WORK/empty-path"

test "$(
    HOME="$WORK/home" \
    PATH="$WORK/empty-path" \
    "$BIN" --version
)" = "nocuda $VERSION"

echo "CACHED EXECUTION: PASS"

cp -p "$DIST/bin/nocuda" "$WORK/original"

printf 'CORRUPTION-TEST' >> "$DIST/bin/nocuda"

if HOME="$WORK/home" "$BIN" --version \
    > "$WORK/corrupt.log" 2>&1
then
    echo "Corrupted executable accepted"
    exit 1
fi

grep -q "Invalid cached installation" \
    "$WORK/corrupt.log"

cp -p "$WORK/original" "$DIST/bin/nocuda"

echo "CORRUPTED CACHE REJECTION: PASS"

mkdir -p "$WORK/fake-tools" "$WORK/bad-home"

cat > "$WORK/fake-tools/curl" <<'FAKE'
#!/bin/sh
set -eu
while [ "$#" -gt 0 ]; do
    case "$1" in
        --output)
            shift
            printf 'INVALID-ARCHIVE' > "$1"
            exit 0
            ;;
    esac
    shift
done
exit 1
FAKE

chmod 700 "$WORK/fake-tools/curl"

if HOME="$WORK/bad-home" \
    PATH="$WORK/fake-tools:$PATH" \
    "$BIN" --version > "$WORK/download.log" 2>&1
then
    echo "Corrupted download accepted"
    exit 1
fi

grep -q "Release archive SHA-256 mismatch" \
    "$WORK/download.log"

echo "CORRUPTED DOWNLOAD REJECTION: PASS"

test "$(
    HOME="$WORK/home" "$BIN" --version
)" = "nocuda $VERSION"

echo "========================================"
echo "PLATFORM: $PLATFORM"
echo "VERSION: $VERSION"
echo "UNIT TESTS: PASS"
echo "CARGO PACKAGE: PASS"
echo "CARGO INSTALL: PASS"
echo "EXECUTABLE SHA256: PASS"
echo "INTERNAL MANIFEST: PASS"
echo "CPU SELF-TEST: PASS"
echo "CORRUPTION REJECTION: PASS"
echo "CROSS-PLATFORM VALIDATION: PASS"
echo "========================================"
