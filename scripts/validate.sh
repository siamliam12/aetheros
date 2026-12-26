#!/usr/bin/env bash
set -euo pipefail

# Validate syntax, line endings, package list cleanliness, and script references across the repo.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
FAIL=0

echo "[validate] Checking shell script syntax..."
while IFS= read -r -d '' f; do
    if ! bash -n "${f}"; then
        echo "  FAIL bash -n: ${f}"
        FAIL=1
    fi
done < <(find "${REPO_ROOT}/scripts" "${REPO_ROOT}/archiso/airootfs/usr/local/bin" "${REPO_ROOT}/archiso/airootfs/root" -type f ! -name '*.md' -print0)

if command -v shellcheck >/dev/null 2>&1; then
    echo "[validate] Running shellcheck (warning level)..."
    while IFS= read -r -d '' f; do
        shellcheck -S warning -x "${f}" || true
    done < <(find "${REPO_ROOT}/scripts" "${REPO_ROOT}/archiso/airootfs/usr/local/bin" -type f -print0)
fi

echo "[validate] Checking packages.x86_64 and variant overlays for duplicates..."
PKG_FILE="${REPO_ROOT}/archiso/packages.x86_64"
DUPES="$(grep -vE '^\s*(#|$)' "${PKG_FILE}" | sort | uniq -d || true)"
if [[ -n "${DUPES}" ]]; then
    echo "  FAIL duplicate packages found in packages.x86_64:"
    echo "${DUPES}"
    FAIL=1
fi
for vf in "${REPO_ROOT}/archiso/variants/"*.pkgs; do
    [[ -f "${vf}" ]] || continue
    OVERLAP="$(comm -12 <(grep -vE '^\s*(#|$)' "${PKG_FILE}" | sort -u) <(grep -vE '^\s*(#|$)' "${vf}" | sort -u) || true)"
    if [[ -n "${OVERLAP}" ]]; then
        echo "  FAIL variant $(basename "${vf}") duplicates base packages:"
        echo "${OVERLAP}"
        FAIL=1
    fi
done

echo "[validate] Checking JSON / JSONC / TOML / INI configs and LF line endings..."
python3 - "${REPO_ROOT}" <<'PY' || FAIL=1
import json, pathlib, re, sys, configparser
try:
    import tomllib
except ImportError:
    tomllib = None

root = pathlib.Path(sys.argv[1])
errors = []

def strip_jsonc(text: str) -> str:
    text = re.sub(r'//.*', '', text)
    text = re.sub(r'/\*.*?\*/', '', text, flags=re.S)
    text = re.sub(r',(\s*[}\]])', r'\1', text)
    return text

for p in root.rglob('*'):
    if not p.is_file() or '.git' in p.parts or 'out' in p.parts or 'work' in p.parts:
        continue
    if p.suffix in {'.sh', '.kdl', '.conf', '.json', '.jsonc', '.toml', '.ini', '.css', '.lua', '.env', '.x86_64', '.svg'} or p.parent.name == 'bin':
        data = p.read_bytes()
        if b'\r\n' in data:
            errors.append(f"CRLF detected: {p}")
    try:
        if p.suffix == '.json':
            json.loads(p.read_text(encoding='utf-8'))
        elif p.suffix == '.jsonc':
            json.loads(strip_jsonc(p.read_text(encoding='utf-8')))
        elif p.suffix == '.toml' and tomllib is not None:
            tomllib.loads(p.read_text(encoding='utf-8'))
        elif p.suffix == '.ini' and p.name != 'fuzzel.ini':
            cp = configparser.ConfigParser(interpolation=None)
            cp.read_string(p.read_text(encoding='utf-8'))
    except Exception as exc:
        errors.append(f"Parse error in {p}: {exc}")

if errors:
    for e in errors:
        print("  FAIL", e)
    sys.exit(1)
print("  All JSON/JSONC/TOML/INI and LF checks passed.")
PY

if [[ "${FAIL}" -ne 0 ]]; then
    echo "[validate] FAILED."
    exit 1
fi
echo "[validate] ALL CHECKS PASSED."
