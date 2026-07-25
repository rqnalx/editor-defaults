# editor-defaults

Editor defaults for indentation and whitespace, with per-language overrides. `.editorconfig` is the checked-in result; `config/editor-defaults.json` is the source map used by the renderer and checker.

## quick start

```sh
git clone https://github.com/rqnalx/editor-defaults.git
cd editor-defaults
./scripts/check-editorconfig.sh
./scripts/apply-editor-defaults.sh --dry-run
```

## commands

| command | purpose |
| --- | --- |
| `./scripts/check-editorconfig.sh` | validate the JSON map and required `.editorconfig` keys |
| `./scripts/apply-editor-defaults.sh` | render `.editorconfig` from the JSON map |
| `./scripts/apply-editor-defaults.sh --dry-run` | print the rendered file to stdout |
| `./scripts/apply-editor-defaults.sh --output path` | write to another path |
| `./scripts/apply-editor-defaults.sh --help` | show usage |

## options

| option | default | notes |
| --- | --- | --- |
| `--dry-run` | off | does not touch `.editorconfig` |
| `--output PATH` | `.editorconfig` | parent directory must exist |
| `EDITOR_DEFAULTS_CONFIG` | `config/editor-defaults.json` | alternate source map |

## exit codes

| code | meaning |
| --- | --- |
| `0` | checks passed or file written |
| `1` | missing file, invalid JSON, or failed check |
| `2` | bad command line usage |

## sample run

```sh
$ ./scripts/check-editorconfig.sh
json ok
all checks passed
```

Rendered output starts with the shared block and then language sections:

```ini
root = true

[*]
charset = utf-8
end_of_line = lf
indent_size = 2
indent_style = space
insert_final_newline = true
trim_trailing_whitespace = true

[*.go]
indent_size = tab
indent_style = tab
```

## tests

```sh
bash -n scripts/*.sh
./scripts/check-editorconfig.sh
```

The checker uses `python3` only for JSON parsing. The scripts do not download anything and are safe to run from a clean checkout.
