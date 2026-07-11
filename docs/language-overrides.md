# language overrides

The shared block keeps text files on two-space indentation and LF line endings. Language sections only override what differs.

| pattern | indent | whitespace |
| --- | --- | --- |
| `*.{js,jsx,ts,tsx,json,yml,yaml}` | 2 spaces | trim trailing spaces |
| `*.{py,rb,sh,bash}` | 4 spaces | trim trailing spaces |
| `*.go` | tab | trim trailing spaces |
| `Makefile` | tab | trim trailing spaces |
| `*.md` | inherited | keep trailing spaces |
| `*.{diff,patch}` | inherited | keep trailing spaces |

## why markdown keeps trailing spaces

Two trailing spaces are a hard line break in Markdown. The checker allows that exception while still requiring a final newline.

## editing the map

Change `config/editor-defaults.json`, then run:

```sh
./scripts/apply-editor-defaults.sh --dry-run
./scripts/apply-editor-defaults.sh
./scripts/check-editorconfig.sh
```

The renderer sorts keys so generated output stays stable between runs.

## adding a language

Add a pattern under `languages` with only the keys that differ from `defaults`. Keep patterns as editorconfig globs, not regular expressions.
