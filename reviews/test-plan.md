# Test plan — gitlab-nginx

Maps **portable TP families** (proof molds) and product domain cases to product-root `tests/`.

| Field | Value |
|-------|--------|
| **Product** | gitlab-nginx |
| **Ship unit** | `./gitlab-nginx` · `VERSION=2.6.0` |
| **Companion** | `./gitlab-nginx.sha256` |
| **Suite entry** | `./tests/run.sh` |
| **Live law** | **14** Active REQs — `docs/requirements/index.md` |
| **Bootstrap origin** | selfmanaged 1.2.1 (A→B specialize) |
| **Last update** | 2026-11-27 (2.6.0 on 2.5.4 cache: numbered menu, `util_uname`, `self-install`, one subject per `run_test_*`) |

Status: **have** = automated · **todo** = needed · **n/a** = not applicable · **optional** = gated (root/host)

---

## Proof molds (cite by PM-ID)

| Family | Proof mold-ID | Suite file(s) | Primary product law |
|--------|---------------|---------------|---------------------|
| **TP-CLI** | `PM-SHELL-CLI-TEST-PLAN` | `tests/test_cli_surface.sh` · `tests/test_cli_storage.sh` · `tests/test_cli_menu.sh` | RQ-SHELL-CLI-INTERFACE · RQ-SHELL-CLI-STORAGE · RQ-SHELL-OUTPUT-REQUIREMENTS · RQ-SHELL-CLI-DEFAULT-INTERACTION |
| **TP-LC** | `PM-INSTALL-LIFECYCLE-TEST-PLAN` | `tests/test_install_lifecycle.sh` | RQ-SHELL-SELF-MANAGEMENT · RQ-SHELL-IDEMPOTENCY · RQ-SHELL-AUTOMATIC-CHECKSUM |
| **TP-CSUM** | `PM-CHECKSUM-TEST-PLAN` | CLI + lifecycle | RQ-SHELL-AUTOMATIC-CHECKSUM |
| **TP-GLN** | `PM-DOMAIN-TEST-PLAN` (domain subject) | `tests/test_domain_read.sh` · `tests/test_domain_root.sh` | **RQ-DOMAIN-GITLAB-NGINX** (`remove-lpu` catalog; host teardown optional/root) |
| **TP-UNAME** | host-read overlay | `tests/test_uname.sh` | RQ-SHELL-SCRIPT-CODING |
| **TP-SI** | CLI-only copy install | `tests/test_self_install.sh` | RQ-SHELL-SELF-MANAGEMENT |
| Umbrella | `PM-SHELL-CLI-SUITE-TEST-PLAN` | `tests/run.sh` | full Type 0 + domain surface |

**Storage split:** shell **cache folder** + **persistence storage** / about fields → **RQ-SHELL-CLI-STORAGE** (TP-CLI-04 / TP-CLI-05). Domain host paths (`/etc/letsencrypt/*`) → **RQ-DOMAIN-GITLAB-NGINX** (TP-GLN about fields; host-mutating ops optional). Persistence storage is `${HOME}/.local/gitlab-nginx` — **not** `${HOME}/.local/bin` and **not** Let's Encrypt files. Linux cache preferred is `/dev/shm/cache/cache-${APP_NAME}-${login}-$$`. Git Bash and Mac prefer `/tmp/cache/...`. A skipped tier is silent.

---

## Baseline result

| Date | Result | Notes |
|------|--------|-------|
| 2026-08-11 | PASS=108 FAIL=25 | Initial suite; host `/usr/local/bin/gitlab-nginx` shadowed installs; `run` non-root false success |
| 2026-08-11 | **PASS=133 FAIL=0 SKIP=0** | 2.3.1 + GLOBAL_BIN isolation + `check_root` on non-interactive run |
| 2026-08-30 | **PASS=145 FAIL=0 SKIP=0** | Cache folder + persistence folder about fields (`RQ-SHELL-CLI-STORAGE` 1.1.0) |
| 2026-09-06 | **PASS=154 FAIL=0 SKIP=0** | 2.5.2 human-facing law + TP-GLN-11…13 |
| 2026-09-06 | **PASS=162 FAIL=0 SKIP=0** | 2.5.3 live `app_help`; setup alias; no foreign catalog |
| 2026-09-27 | **PASS=185 FAIL=0 SKIP=0** | 2.5.4 per-login per-process cache; silent tier miss; Git Bash and Mac chains |
| 2026-11-27 | **PASS=300 FAIL=0 SKIP=0** | 2.6.0 menu, uname overlays, self-install, subject split, on the 2.5.4 cache |

**How to re-baseline:** `cd` product root → `./tests/run.sh` → paste summary into this table when law/suite changes.

---

## TP-CLI — CLI surface

| TP-ID | Intent | Status | Evidence |
|-------|--------|--------|----------|
| TP-CLI-01 | Syntax + companion digest | **have** | `sh -n`; `gitlab-nginx.sha256` |
| TP-CLI-02 | Version human + JSON | **have** | app/version fields |
| TP-CLI-03 | Help Type 0; no CHECKSUM; Test-purpose heading | **have** | test_cli_surface |
| TP-CLI-04 | About JSON + human cache/persistence labels | **have** | test_cli_storage: cache_used / cache_preferred / cache_fallback / cache_fallback_2 / persistence_storage / effective_storage; human used, preferred, 1st, 2nd, Persistence storage |
| TP-CLI-05 | Per-login per-process cache chains under HOME | **have** | test_cli_storage: Linux shm → tmp → `~/.cache`; Git Bash and Mac chains; silent skip; mode 0700; persistence `${HOME}/.local/gitlab-nginx`; not a ram-drive project leaf |
| TP-CLI-06 | Unknown command fail-closed | **have** | exit 1 + out_error |
| TP-CLI-07 | quiet / env -u HOME | **have** | test_cli_surface |
| TP-CLI-08 | Zero-arg failed install non-zero | **have** | bad SCRIPT_URL + isolate |
| TP-CLI-09 | self-uninstall --json confirm_required | **have** | test_cli_surface |
| TP-CLI-13 | Front board 1, 2, 6, 7, 9; identity; no GitLab install | **have** | test_cli_menu |
| TP-CLI-14 | Client 11 domains, 12 email | **have** | test_cli_menu |
| TP-CLI-15 | Server hides 21–24 when not root and names the OS; root shows the four rows | **have** | test_cli_menu |
| TP-CLI-16 | Self 61–67; Back does not start install | **have** | test_cli_menu |
| TP-CLI-17 | Language 71–83; omits 70 and 84 | **have** | test_cli_menu |
| TP-CLI-18 | Client Back | **have** | test_cli_menu |
| TP-CLI-19 | Unknown `4` reprints the front board (`Next:`) | **have** | test_cli_menu |
| TP-CLI-20 | Off-terminal `menu` and quiet `main` die (`needs a terminal`, `Next:`) | **have** | test_cli_menu |
| TP-CLI-21 | Language 72 saves `zh-Hans` mode 600; front reprints 客户端 | **have** | test_cli_menu |
| TP-CLI-23 | Argv `self-management` and `language` are unknown commands | **have** | test_cli_surface |

---

## TP-LC — Install lifecycle (local HTTP channel)

| TP-ID | Intent | Status | Evidence |
|-------|--------|--------|----------|
| TP-LC-01 | install --json to USER_BIN | **have** | local channel |
| TP-LC-02 | Idempotent re-install | **have** | already installed |
| TP-LC-03 | Zero-arg Type O when installed | **have** | local + global path cases |
| TP-LC-04 | version-check schema | **have** | ver_check keys |
| TP-LC-05 | self-update already-latest | **have** | lifecycle |
| TP-LC-06 | Human companion transparency | **have** | PASS digest lines |
| TP-LC-07 | Uninstall refuse / force | **have** | lifecycle |
| TP-LC-08 | CHECKSUM pin match/mismatch | **have** | lifecycle |
| TP-LC-09 | Downgrade blocked / --force | **have** | lifecycle |

---

## TP-GLN — Domain surface (`RQ-DOMAIN-GITLAB-NGINX`)

| TP-ID | Intent | Status | Evidence |
|-------|--------|--------|----------|
| TP-GLN-01 | Help lists domain verbs + self-management; `setup` alias; no Java/timer catalog | **have** | run/setup/domains/email/nginx-conf/ssh-hostname/remove-lpu/--no-cloudflare |
| TP-GLN-02 | Help --json notes domain | **have** | test_domain_read |
| TP-GLN-03 | About domain fields | **have** | domains_file / email_file / domain_count |
| TP-GLN-04 | Off-terminal empty argv ≠ domain setup | **have** | Type O only; no certbot/GitLab text; not `9. Exit` |
| TP-GLN-05 | `domains` routed | **have** | not unknown |
| TP-GLN-06 | `domains --json` type | **have** | JSON or honest permission |
| TP-GLN-07 | `nginx-conf` non-root fail-closed | **have** | exit 1 + root message |
| TP-GLN-08 | `run` non-root fail-closed | **have** | `check_root` (2.3.1) |
| TP-GLN-09 | Full interactive host setup | **optional** | requires root + TTY + host packages |
| TP-GLN-10 | `nginx-conf` regenerate on live host | **optional** | root + saved domains |
| TP-GLN-11 | `email` routed | **have** | test_domain_read (not unknown) |
| TP-GLN-12 | `ssh-hostname` non-root fail-closed | **have** | exit 1 + root message |
| TP-GLN-13 | `remove-lpu` non-root fail-closed | **have** | exit 1 + root message |

---

## TP-UNAME — host line overlay

| TP-ID | Intent | Status | Evidence |
|-------|--------|--------|----------|
| TP-UNAME-01 | `util_uname` only; help Test-purpose; overlay-only is empty argv; no planted `uname` | **have** | test_uname |
| TP-UNAME-02 | `--uname-s Darwin` before and after the verb sets `host_kernel` | **have** | test_uname |
| TP-UNAME-03 | `--uname-a` sets `host_uname` and leaves `host_kernel` real | **have** | test_uname |
| TP-UNAME-04 | Missing, empty, and dash-leading operands die with `Next:`; `--json` before a missing operand is JSON | **have** | test_uname |
| TP-UNAME-05 | Operand `$(echo pwned)` is stored as data; `--uname-m` is unknown | **have** | test_uname |

---

## TP-SI — self-install

| TP-ID | Intent | Status | Evidence |
|-------|--------|--------|----------|
| TP-SI-01 | Copy path, no download, dest mode 0700 non-root / 0755 root | **have** | test_self_install |
| TP-SI-02 | Already installed, no `--force`, success no-op | **have** | test_self_install |
| TP-SI-03 | `--force` restores the running script bytes | **have** | test_self_install |

---

## Rules

1. Closing a bug updates the matching TP to **have** only with a suite assertion (or documented static fix).  
2. Host-mutating domain paths stay **optional** unless a safe CI harness is added.  
3. Do not reverse-copy bootstrap selfmanaged suite without retargeting `APP_NAME` / channel / GLOBAL_BIN isolation.  
