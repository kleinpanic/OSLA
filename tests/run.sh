#!/bin/sh
# Smoke tests for the osla binary.
# Usage: sh tests/run.sh <path-to-osla> <repo-root>
set -u

BIN=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
ROOT=$(cd "$2" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# Isolate from the real user: fresh HOME (no ~/.config yet) and local data dir.
export HOME="$TMP/home"
export OSLA_DATADIR="$ROOT"
mkdir -p "$HOME" "$TMP/work"

fails=0
pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); }

# 1. First run auto-creates ~/.config/OSLA/osla.conf even without ~/.config.
if "$BIN" --list >/dev/null 2>&1 && [ -f "$HOME/.config/OSLA/osla.conf" ]; then
    pass "default config is created on first run"
else
    fail "default config is created on first run"
fi

# Use a known author and year from here on.
printf 'author=Test Author\nyear=2031\ndefault_license=bsd-3-clause\n' \
    > "$HOME/.config/OSLA/osla.conf"

# 2. `osla mit` writes ./LICENSE with year and author substituted.
cd "$TMP/work" || exit 1
if "$BIN" mit >/dev/null 2>&1 && [ -f LICENSE ] \
    && grep -q 'Copyright (c) 2031 Test Author' LICENSE \
    && ! grep -q '\[year\]\|\[fullname\]' LICENSE; then
    pass "mit -> LICENSE file with substitutions"
else
    fail "mit -> LICENSE file with substitutions"
fi

# 3. Alias + --stdout: apache -> apache-2.0, [yyyy]/[name of copyright owner].
out=$("$BIN" apache --stdout 2>&1)
if printf '%s' "$out" | grep -q 'Copyright 2031 Test Author' \
    && printf '%s' "$out" | grep -q 'Apache License'; then
    pass "apache alias to stdout with substitutions"
else
    fail "apache alias to stdout with substitutions"
fi

# 4. --default uses default_license from the config (bsd-3-clause).
out=$("$BIN" --default --stdout 2>&1)
if printf '%s' "$out" | grep -q 'BSD 3-Clause License' \
    && printf '%s' "$out" | grep -q 'Copyright 2031 Test Author'; then
    pass "--default uses config default_license"
else
    fail "--default uses config default_license"
fi

# 5. Unknown license fails with a non-zero exit status.
if "$BIN" no-such-license --stdout >/dev/null 2>&1; then
    fail "unknown license exits non-zero"
else
    pass "unknown license exits non-zero"
fi

# 6. Every bundled license has a matching description.
missing=0
for f in "$ROOT"/licenses/*.txt; do
    name=$(basename "$f" .txt)
    [ -f "$ROOT/descriptions/$name.desc" ] || { echo "  no description for $name"; missing=1; }
done
[ "$missing" -eq 0 ] && pass "every license has a description" \
    || fail "every license has a description"

if [ "$fails" -ne 0 ]; then
    echo "$fails test(s) failed"
    exit 1
fi
echo "all tests passed"
