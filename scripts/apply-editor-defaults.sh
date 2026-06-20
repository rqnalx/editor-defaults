#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="${EDITOR_DEFAULTS_CONFIG:-${ROOT_DIR}/config/editor-defaults.json}"
OUTPUT="${ROOT_DIR}/.editorconfig"
DRY_RUN=0

usage() {
  cat <<'USAGE'
usage: apply-editor-defaults.sh [options]

options:
  --dry-run        print the rendered editorconfig
  --output PATH    write to PATH instead of .editorconfig
  --help           show this help
USAGE
}

render() {
  python3 - "$CONFIG_FILE" <<'PY'
import json
import sys

with open(sys.argv[1], encoding='utf-8') as handle:
    data = json.load(handle)

lines = ['root = true', '']
defaults = data['defaults']
lines.append('[*]')
for key in sorted(defaults):
    lines.append(f'{key} = {defaults[key]}')
lines.append('')

for pattern, values in sorted(data['languages'].items()):
    lines.append(f'[{pattern}]')
    for key in sorted(values):
        lines.append(f'{key} = {values[key]}')
    lines.append('')

print('\n'.join(lines).rstrip())
PY
}

main() {
  while (($# > 0)); do
    case "$1" in
      --dry-run)
        DRY_RUN=1
        shift
        ;;
      --output)
        if (($# < 2)); then
          printf 'missing value for --output\n' >&2
          exit 2
        fi
        OUTPUT="$2"
        shift 2
        ;;
      --help|-h)
        usage
        exit 0
        ;;
      *)
        printf 'unknown argument: %s\n' "$1" >&2
        usage >&2
        exit 2
        ;;
    esac
  done

  if [[ ! -f "$CONFIG_FILE" ]]; then
    printf 'config not found: %s\n' "$CONFIG_FILE" >&2
    exit 1
  fi

  local rendered
  rendered="$(render)"

  if ((DRY_RUN)); then
    printf '%s\n' "$rendered"
    exit 0
  fi

  local output_dir
  output_dir="$(dirname "$OUTPUT")"
  if [[ ! -d "$output_dir" ]]; then
    printf 'output directory missing: %s\n' "$output_dir" >&2
    exit 1
  fi

  local tmp
  tmp="$(mktemp "${OUTPUT}.XXXXXX")"
  trap 'rm -f "${tmp:-}"' EXIT
  printf '%s\n' "$rendered" > "$tmp"
  mv "$tmp" "$OUTPUT"
  trap - EXIT
  printf 'wrote %s\n' "$OUTPUT"
}

main "$@"
