#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="${EDITOR_DEFAULTS_CONFIG:-${ROOT_DIR}/config/editor-defaults.json}"
EDITORCONFIG="${ROOT_DIR}/.editorconfig"
failures=0

fail() {
  printf 'fail: %s\n' "$*" >&2
  failures=$((failures + 1))
}

check_json() {
  if [[ ! -f "$CONFIG_FILE" ]]; then
    fail "missing config: $CONFIG_FILE"
    return
  fi
  if ! python3 - "$CONFIG_FILE" <<'PY'
import json
import sys

with open(sys.argv[1], encoding='utf-8') as handle:
    data = json.load(handle)

required = {'profile', 'defaults', 'languages'}
missing = sorted(required.difference(data))
if missing:
    raise SystemExit('missing keys: ' + ', '.join(missing))
print('json ok')
PY
  then
    fail "invalid json"
  fi
}

check_editorconfig() {
  if [[ ! -f "$EDITORCONFIG" ]]; then
    fail "missing .editorconfig"
    return
  fi
  local key
  for key in root indent_style indent_size end_of_line insert_final_newline trim_trailing_whitespace charset; do
    if ! grep -Eq "^[[:space:]]*${key}[[:space:]]*=" "$EDITORCONFIG"; then
      fail "missing .editorconfig key: ${key}"
    fi
  done
  local language
  for language in '*.go' 'Makefile' '*.md'; do
    if ! grep -Fq "[$language]" "$EDITORCONFIG"; then
      fail "missing section: [$language]"
    fi
  done
}

main() {
  check_json
  check_editorconfig
  if ((failures > 0)); then
    printf '%d check(s) failed\n' "$failures" >&2
    exit 1
  fi
  printf 'all checks passed\n'
}

main "$@"
