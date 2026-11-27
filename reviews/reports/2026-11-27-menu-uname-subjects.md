# Review — 2.6.0 menu, uname overlay, subject split

**Date:** 2026-11-27  
**Ship unit:** `./gitlab-nginx` `VERSION` 2.6.0  
**Suite:** `sh tests/run.sh` on the 2.5.4 cache tree → PASS=300 FAIL=0 SKIP=0

## What was checked

- Empty argv on a terminal opens the front board (1, 2, 6, 7, 9). A pipe, `--quiet`, and `--json` with no command stay install-ensure.
- `menu` / `main` off a terminal exit 1 with `needs a terminal` and `Next:`.
- Invalid menu input reprints the current board via `out_warn`. It does not exit.
- Language 72 writes `zh-Hans` under the persistence folder, mode 600, and the front board reprints in that language.
- Non-root server board hides rows 21–24 and names the OS from os-release (else `util_uname -s`, else Linux).
- `self-install` copies a readable `$0` and does not download. `inst_perform_install` is unchanged. Menu 61 is `install`. Menu 67 is `self-install`.
- `util_uname` is the only product read of a `uname` result. `--uname-s` / `--uname-a` are test-purpose. The operand is stored as data. `--uname-m` is not a switch.
- Tests are one subject per `run_test_*`. `tests/run.sh` accepts a subject name.
- README menu transcription matches the captured boards. Screenshots: `screenshots/menu-front.png`, `menu-client.png`, `menu-server.png`, `menu-self.png`, `menu-language.png`. The server image is the non-root board.

## Law touched

`requirement-shell-cli-interface` 1.1.0, `requirement-shell-cli-zero-arguments` 1.2.0, `requirement-shell-script-coding` 1.1.0, `requirement-shell-self-management` 1.1.0, new `requirement-shell-cli-default-interaction` 1.0.0. Registry count is 14.

## Left alone

Host-mutating GitLab setup (TP-GLN-09, TP-GLN-10) stays optional. No sudoers row. `src/` is not the ship unit.
