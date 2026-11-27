# tests — gitlab-nginx

`tests/run.sh` runs one subject, or `all`. Unknown subject names exit 2 and print `Next:`.

| Subject | File | Function | What it proves |
|---------|------|----------|----------------|
| `cli-surface` | `test_cli_surface.sh` | `run_test_cli_surface` | Syntax, companion digest, version, help, unknown command, quiet, failed install, self-uninstall JSON |
| `cli-storage` | `test_cli_storage.sh` | `run_test_cli_storage` | Per-login per-process cache and persistence storage |
| `cli-menu` | `test_cli_menu.sh` | `run_test_cli_menu` | Numbered menu, languages, off-terminal stop |
| `uname` | `test_uname.sh` | `run_test_uname` | `--uname-s` / `--uname-a` overlays |
| `lifecycle` | `test_install_lifecycle.sh` | `run_test_install_lifecycle` | Install, update, checksum, uninstall |
| `domain-read` | `test_domain_read.sh` | `run_test_domain_read` | Help catalog, domains, email |
| `domain-root` | `test_domain_root.sh` | `run_test_domain_root` | Root-only verbs fail closed when not root |
| `self-install` | `test_self_install.sh` | `run_test_self_install` | Copy this script onto PATH |

```bash
sh tests/run.sh
sh tests/run.sh cli-menu
```

**Baseline:** `reviews/test-plan.md` (**PASS=300 FAIL=0 SKIP=0**, 2026-11-27, `VERSION` 2.6.0).
