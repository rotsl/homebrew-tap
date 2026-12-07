#!/usr/bin/env bash
set -euo pipefail
set +x

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

BASE="${1:?Expected base commit required}"
MODE="${2:---check}"

case "$MODE" in
    --check|--commit) ;;
    *) echo "Invalid persistence mode" >&2; exit 1 ;;
esac

test "$(git rev-parse HEAD)" = "$BASE"

git diff --check
git diff --cached --check

python3 - <<'PY'
import subprocess

allowed = {
    "crates/nocuda/Cargo.toml",
    "crates/nocuda/Cargo.lock",
    "crates/nocuda/src/release.rs",
    "crates/nocuda/README.md",
    "crates/nocuda/THIRD_PARTY_NOTICES.md",
}

changed = set(subprocess.check_output(
    ["git", "diff", "HEAD", "--name-only", "-z"],
).decode().strip("\0").split("\0")) - {""}

untracked = subprocess.check_output(
    ["git", "ls-files", "--others",
     "--exclude-standard", "-z"]
)

if untracked:
    raise SystemExit("Unexpected untracked files")

if not changed <= allowed:
    raise SystemExit(
        f"Unexpected changed files: {changed - allowed}"
    )

for path in sorted(changed):
    print("APPROVED METADATA CHANGE:", path)

print("PERSISTENCE CHANGE ALLOWLIST: PASS")
PY

if test "$MODE" = "--check"; then
    echo "PERSISTENCE CHECK: PASS"
    exit 0
fi

git fetch --no-tags origin \
    refs/heads/main:refs/remotes/origin/main

test "$(git rev-parse origin/main)" = "$BASE"

if git diff --quiet HEAD --; then
    echo "PERSISTENCE: NO CHANGES REQUIRED"
    exit 0
fi

git add -- \
    crates/nocuda/Cargo.toml \
    crates/nocuda/Cargo.lock \
    crates/nocuda/src/release.rs \
    crates/nocuda/README.md \
    crates/nocuda/THIRD_PARTY_NOTICES.md

git diff --cached --check

git config user.name "github-actions[bot]"
git config user.email \
    "41898282+github-actions[bot]@users.noreply.github.com"

git commit -m \
    "Synchronise verified noCUDA Cargo distribution"

test "$(git rev-parse HEAD^)" = "$BASE"

git push origin HEAD:refs/heads/main

echo "PERSISTENT PUBLIC COMMIT: $(git rev-parse HEAD)"
echo "PERSISTENCE: PASS"
