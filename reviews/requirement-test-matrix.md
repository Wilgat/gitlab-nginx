# Requirement ↔ test matrix — gitlab-nginx

Maps live `RQ-*` to **TP** families. Status SSOT for individual TP-IDs: `reviews/test-plan.md`.

| Requirement-ID | Key | TP families | Suite | Notes |
|----------------|-----|-------------|-------|-------|
| `RQ-CLASS-SOFTWARE-DEV` | requirement-class-software-dev | TP-CLI-01 | `tests/test_cli_surface.sh` | Class residual; syntax/companion |
| `RQ-SHELL-CLI-INTERFACE` | requirement-shell-cli-interface | TP-CLI · TP-GLN-01 · TP-UNAME | `tests/test_cli_surface.sh` · `tests/test_domain_read.sh` · `tests/test_uname.sh` | Dual mention of domain verbs; `menu` / `self-install` |
| `RQ-SHELL-CLI-DEFAULT-INTERACTION` | requirement-shell-cli-default-interaction | TP-CLI-13…21 · TP-CLI-23 | `tests/test_cli_menu.sh` · `tests/test_cli_surface.sh` | Numbered menu and languages |
| `RQ-SHELL-CLI-STORAGE` | requirement-shell-cli-storage | TP-CLI-04, 05, 21 | `tests/test_cli_storage.sh` · `tests/test_cli_menu.sh` | Per-login per-process cache + persistence; language file mode |
| `RQ-SHELL-CLI-ZERO-ARGUMENTS` | requirement-shell-cli-zero-arguments | TP-CLI-08 · TP-CLI-13 · TP-LC-03 · TP-GLN-04 · TP-UNAME-01, 04 | surface + menu + lifecycle + domain-read + uname | Terminal menu; pipe stays Type O |
| `RQ-SHELL-OUTPUT-REQUIREMENTS` | requirement-shell-output-requirements | TP-CLI-02, 04, 07, 13 | surface + storage + menu | quiet / json / menu rows |
| `RQ-SHELL-SELF-MANAGEMENT` | requirement-shell-self-management | TP-LC-04…09 · TP-CLI-09 · TP-SI-01…03 · TP-CLI-16 | lifecycle + surface + self-install + menu | `self-install` copy path |
| `RQ-SHELL-AUTOMATIC-CHECKSUM` | requirement-shell-automatic-checksum | TP-LC-06, 08 · TP-CLI-03 | lifecycle + surface | help/about omit CHECKSUM |
| `RQ-SHELL-IDEMPOTENCY` | requirement-shell-idempotency | TP-LC-01, 02 | `tests/test_install_lifecycle.sh` | |
| `RQ-SHELL-INTERACTIVE-VS-NONINTERACTIVE` | requirement-shell-interactive-vs-noninteractive | TP-CLI-07, 09, 20 · TP-GLN-08 | surface + menu + domain-root | Off-terminal menu dies |
| `RQ-SHELL-MODULAR-FUNCTION-DESIGN` | requirement-shell-modular-function-design | TP-CLI-01 | `tests/test_cli_surface.sh` | `sh -n` |
| `RQ-SHELL-SCRIPT-CODING` | requirement-shell-script-coding | TP-CLI-01 · TP-UNAME-01…05 | surface + `tests/test_uname.sh` | `util_uname` only |
| `RQ-SHELL-SUDO-COMMAND` | requirement-shell-sudo-command | TP-GLN-07, 08, 12, 13 | `tests/test_domain_root.sh` | Non-root fail-closed |
| `RQ-DOMAIN-GITLAB-NGINX` | requirement-domain-gitlab-nginx | TP-GLN-01…13 | `tests/test_domain_read.sh` · `tests/test_domain_root.sh` | 09–10 optional (host) |

**Last update:** 2026-11-27 (2.6.0) · baseline **PASS=300 FAIL=0 SKIP=0**
