# Tests

```bash
bash tests/run.sh
```

This runs every layer at the same time and exits nonzero if one fails. CI runs the
same scripts in an Arch Linux container (`.github/workflows/ci.yml`).

| Script | What it checks |
| --- | --- |
| `lint.sh` | QML and JS syntax, imports and types (`qmllint`), `theme.conf` (`config.sh`), shell scripts (`shellcheck`, `shfmt`), workflows (`actionlint`) |
| `smoke.sh` | Every component can be constructed with mocked SDDM globals |
| `unit.sh` | Clock geometry, palette derivation and contrast, `RomanClock` colors |
| `install.sh` | `scripts/install.sh` against a scratch root: install, update, overrides, uninstall |
| `render.sh` | The real greeter on a virtual X server: no QML errors, colors derived from the background |

`render.sh` leaves the greeter log and a screenshot in `tests/out/`. CI uploads them
as the `greeter` artifact.

## Requirements

Qt 6 with `qt6-declarative`, `qt6-5compat`, `qt6-svg`, `qt6-virtualkeyboard` and
`qt6-multimedia`, `sddm`, and `xvfb-run`. `lint.sh` skips `shellcheck`, `shfmt` and
`actionlint` when they are missing, except in CI.

## Notes

- `config.sh` fails when a setting is used in QML but missing from `theme.conf`, or
  the other way round.
- `mocks/mockconfig.js` is generated from `theme.conf`. To run a single test file by
  hand, run `unit.sh` once first.
- `qmllint` does not check unqualified names, because SDDM injects `config`, `sddm`
  and others at runtime. `render.sh` catches wrong names in code that runs at startup.
- Logging in and the power buttons are not covered.
