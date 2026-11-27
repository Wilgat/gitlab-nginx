**file**: docs/requirements/requirement-shell-cli-interface.md  
**Status**: Active (Version 1.1.0)  
**Philosophy**: CIAO / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered)

## 1. Purpose

This requirement is the **project Single Source of Truth** for the **POSIX shell CLI interface** of the gitlab-nginx tool: command surface, privilege typing, global flags, dispatcher behavior, output modes, and interactive vs non-interactive rules.

It names **every routed verb twice** (this file + a topic-owner). Self-management verbs are **normal user privilege** (you, as yourself). Domain host-mutating verbs are **admin privilege** (already root) and are owned in detail by `requirement-domain-gitlab-nginx`.

**Scope:** User-facing command names, flags, dispatch, privilege labels, and mode contracts.  
**Out of scope (own requirements when specialized):** Online-install checksum mechanics detail, self-management safety beyond the command surface, shell coding style, full output-function catalog (cited, not re-owned). Domain **semantics** (13-step setup, LPU homes) stay on `requirement-domain-gitlab-nginx` — this file still **names** those verbs.

### 1.1 Human-facing

**In one sentence:** You type `gitlab-nginx <command>`. On a terminal, no command opens the numbered menu. Off a terminal, no command installs this program. Help lists every live command; unknown names fail with a pointer to `help`.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | Install, help, about, update this program as yourself | `gitlab-nginx about` |
| The other role | Root session for GitLab host setup | `sudo gitlab-nginx run` |
| Not this file | Checksum algorithm; GitLab 13-step body | peer requirements |

| Includes | Excludes |
|----------|----------|
| Command table, flags, dispatcher, unknown-command | Menu row numbers (owned by `requirement-shell-cli-default-interaction`) |
| Naming `menu`, `main`, and `self-install` | Empty argv = help |

| Surface | What you open | What for |
|---------|---------------|----------|
| `gitlab-nginx help` | command | listed verbs |
| `./gitlab-nginx` | program file | `app_main` dispatch |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| See commands | Human help lists domain rows and self-management rows. JSON help is a short object. | `gitlab-nginx help` |

---

## 2. Core Rules / Requirements (Mandatory)

### 2.1 Command surface (portable shape)

Every CIAO-Lite shell CLI **MUST** expose a documented command set. Commands **MUST** map to exactly one privilege type. Unclassified commands are incomplete design.

| Category | Privilege | Meaning | Portable examples |
|----------|-----------|---------|-------------------|
| **Type 0 – Self-management / CLI lifecycle** | Invoking user (no elevation required for user-owned install) | Manage the CLI binary and diagnostics | `version`, `about`, `help`, `version-check`, `self-update`, `self-uninstall`, `self-install` |
| **Type 0 – Install CLI binary** | Invoking user (root → global path; non-root → user path) | First-time or explicit placement of the CLI | `install`; empty argv **Type O install-ensure** (not installed / local / global) — `requirement-shell-cli-zero-arguments.md` |
| **Admin privilege (workshop Type 1)** | Already root (or documented escalation) | Host packages, GitLab/Nginx setup, dedicated-account teardown | `run`, `nginx-conf`, `ssh-hostname`, `remove-lpu` — **topic-owner:** `requirement-domain-gitlab-nginx` |
| **Dedicated system user privilege (workshop Type 2)** | Run *as* `nginx-adm` / `gitlab-adm` | Not a CLI verb today; setup *creates* those accounts | No routed Type 2 command; `sudo -u nginx-adm nginx -t` is in-tool (sudo REQ) |

**Execution rules (core):**

1. Type 0 commands **MUST** run as the invoker without requiring a dedicated system user.
2. Type 1 (when added later) **MUST** use controlled internal escalation; normal users **MUST NOT** be forced to manually prefix every privileged sub-step as a permanent UX rule.
3. Type 2 (when added later) **MUST** run as the dedicated system user (context switch if needed). Mixing Type 1 host bootstrap with Type 2 app toolchain in one command is forbidden (see incident policy under system-user / three-layer privilege terms).
4. Privilege type for each command **MUST** be documented in help and in this requirement’s Implementation Notes.

### 2.2 Global flags (portable)

| Flag | Env / state | Behavior |
|------|-------------|----------|
| `--quiet`, `-q` | `QUIET=1` | Suppress non-error human output; errors and fatal paths still visible |
| `--json` | `JSON=1` (implies quiet) | Machine-readable structured output; no human banner text |
| `--debug` | `DEBUG=1` | Extra diagnostics when designed (must not break JSON purity on stdout) |
| `--force` | Force/reinstall policy vars | Skip safe confirms or force reinstall only where documented; never silent security bypass |
| `--uname-s WORD` | `GN_UNAME_S` | Test-purpose host kernel line for this run. Operand is data. Listed under **Test-purpose** in help, not with operational verbs |
| `--uname-a WORD` | `GN_UNAME_A` | Test-purpose host `uname` line for this run. Same rules as `--uname-s` |

There is no `--uname-m`, `--uname-o`, or `--uname-r`. Missing, empty, or dash-leading operands die with `Next:` (`requirement-shell-script-coding`). Additional flags **MAY** be added only when documented here (or a superseding requirement) and wired in the dispatcher.

### 2.3 Dispatcher and entry rules (portable)

1. **Single entry:** A single main dispatcher (e.g. `app_main`) **MUST** parse global flags and route commands.
2. **Unknown command:** **MUST** fail loudly with a clear error and pointer to `help` (via output SSOT).
3. **Zero-arg:** No command token follows `requirement-shell-cli-zero-arguments`. On a terminal, with quiet and JSON off, that contract opens the numbered menu. Off a terminal, and under `--quiet` or `--json`, it is install-ensure (not help). `--uname-s` / `--uname-a` with no command token are still empty argv.
4. **Idempotent install skip:** Install **MUST** no-op when already installed unless force/reinstall policy is set.
5. **No raw user I/O:** User-facing messages **MUST** go through the centralized `out_*` system (see output template/term).

### 2.4 Output and mode contracts (portable)

| Mode | Contract |
|------|----------|
| Human (default TTY) | Prefixed messages via `out_*`; colors only when TTY and not quiet/json |
| Quiet | Suppress info/success/plain noise; still show errors / fatal |
| JSON | Force quiet; emit structured JSON via `out_json` / `out_json_error`; no mixed human lines on success path |
| Non-interactive | Never hang on prompts; use safe defaults or `--force`/env policy |

Destructive Type 0 actions (e.g. uninstall) **MUST** confirm when interactive unless force policy is set; non-interactive **MUST NOT** block on stdin.

### 2.5 Help surface (portable)

`help` **MUST** list:

- Usage line  
- Every supported command with one-line purpose, including `menu`, `main`, and `self-install`  
- Privilege category (at least Type 0 vs elevated vs system-user when those exist)  
- Global flags  
- A **Test-purpose** heading for `--uname-s WORD` and `--uname-a WORD`, apart from operational verbs. The operand word in help is `WORD`, not a sample host line  

In JSON mode, help **MUST NOT** dump long human text; return a short structured success/note object instead.

### 2.6 Implementation Notes (this project)

| Item | Value for gitlab-nginx |
|------|------------------------|
| **Product / binary name** | `gitlab-nginx` (`APP_NAME`, default `gitlab-nginx`) |
| **Primary executable** | Repo root `./gitlab-nginx` (POSIX `/bin/sh`, single-file for `curl \| sh`) |
| **Dispatcher** | `app_main` (always invoked at end of script: `app_main "$@"` — no `${0##*/}` / APP_NAME basename gate; required for `curl \| sh`) |
| **Output SSOT** | `out_text` + wrappers (`out_info`, `out_success`, `out_warn`, `out_error`, `out_die`, `out_plain`, `out_json`, …) |
| **Version SSOT** | `VERSION` hard-assign in script config block (`VERSION="2.6.0"`) |
| **Install paths** | Global: `GLOBAL_BIN` default `/usr/local/bin`; User: `USER_BIN` default `${HOME}/.local/bin` |
| **Remote channel env (help surface)** | `REPO_USER` / `REPO_NAME` (defaults `Wilgat` / `gitlab-nginx`); `SCRIPT_URL` composed default `https://raw.githubusercontent.com/${REPO_USER}/${REPO_NAME}/main/${APP_NAME}` (literal product default: `https://raw.githubusercontent.com/Wilgat/gitlab-nginx/main/gitlab-nginx`; override via env). **`help` / `about` MUST list these operator channel vars as designed — MUST NOT list `CHECKSUM`** (install-path runtime pin only; see `requirement-shell-automatic-checksum.md`) |
| **Admin-privilege commands** | Named here; **owned** by `requirement-domain-gitlab-nginx`: `run`, `nginx-conf`, `ssh-hostname`, `remove-lpu` |
| **Read domain commands** | Named here; owned by domain REQ: `domains`, `email` |
| **Dedicated system user** | **Not required** for CLI self-management; domain setup **creates** `nginx-adm` / `gitlab-adm` |

#### Supported commands (normative for this project)

| Command | Type | Handler (current) | Required behavior |
|---------|------|-------------------|-------------------|
| *(no args — empty argv)* | Type 0 | `app_dispatch_empty` | Terminal and not quiet/json → numbered menu. Otherwise **Type O install-ensure** (not Type N help). See `requirement-shell-cli-zero-arguments.md` and `requirement-shell-cli-default-interaction.md` |
| `install` | Type 0 | `inst_perform_install` | Install binary for current privilege (root→global, user→local); idempotent unless force reinstall |
| `self-install` | Type 0 | `inst_self_install` | Place this CLI only: copy `$0` when it is a readable file, else the download path. **Topic-owner:** `requirement-shell-self-management` |
| `menu` (alias `main`) | Type 0 | `app_cmd_menu` | Numbered menu on a terminal. Off a terminal, or with `--json` / `--quiet`, die with `Next:`. **Topic-owner:** `requirement-shell-cli-default-interaction`. Not a numbered row |
| `version` | Type 0 | `app_main` / `app_version` | Print local version; JSON object when `--json` |
| `about` | Type 0 | `app_about` | Diagnostics: install presence, paths, user, shell, TTY; **Cache folder used**, **preferred**, **1st fallback**, **2nd fallback** when this host has one, and **Persistence storage** (`requirement-shell-cli-storage`); JSON adds `host_kernel` (`util_uname -s`) and `host_uname` (`util_uname -a`); **no `CHECKSUM` field** |
| `version-check` | Type 0 | `ver_check` | Compare local vs remote `VERSION` from `SCRIPT_URL`; fail clearly if URL unset/unreachable |
| `self-update` | Type 0 | `inst_self_update` | Fetch remote version; reinstall when policy allows; reuse install primitives |
| `self-uninstall` | Type 0 | `inst_self_uninstall` | Remove managed binary; PATH cleanup only if `~/.local/bin` empty (user installs) |
| `help` | Type 0 | `app_help` (live SSOT; `show_gitlab_nginx_help` is alias only — **MUST NOT** keep a second catalog) | Full usage in human mode; lists `setup` as alias of `run`; lists `menu` / `main` / `self-install`; **Test-purpose** heading for `--uname-s` / `--uname-a`; domain **read** (`domains`/`email`) separate from domain **setup** (root); JSON note names `self-install` and those overlays; Environment lists channel vars only — **not** `CHECKSUM` |
| `run` (alias `setup`) | Admin (root) | `run_interactive_setup` / `run_non_interactive_setup` | Full GitLab+Nginx setup. **Topic-owner:** `requirement-domain-gitlab-nginx`. Sample: `sudo gitlab-nginx run` |
| `domains` | Invoker (read) | `show_domains` | Show saved domains. **Topic-owner:** domain REQ. Sample: `gitlab-nginx domains` |
| `email` | Invoker (read) | `show_email` | Show saved Let's Encrypt email. **Topic-owner:** domain REQ. Sample: `gitlab-nginx email` |
| `ssh-hostname` | Admin (root) | `get_or_set_gitlab_ssh_hostname` | Show/set GitLab SSH hostname. **Topic-owner:** domain REQ. Sample: `sudo gitlab-nginx ssh-hostname` |
| `nginx-conf` | Admin (root) | `deploy_domain_nginx_configs` | Regenerate external Nginx config. **Topic-owner:** domain REQ. Sample: `sudo gitlab-nginx nginx-conf` |
| `remove-lpu` | Admin (root) | `remove_least_privilege_operators` | Remove dedicated nginx-adm / gitlab-adm. **Topic-owner:** domain REQ. Sample: `sudo gitlab-nginx remove-lpu all --force` |

#### Global flags (normative wiring for this project)

| Flag | Required wiring |
|------|-----------------|
| `--quiet`, `-q` | Set `QUIET=1` in `app_main` |
| `--json` | Set `JSON=1` and `QUIET=1` in `app_main` |
| `--debug` | Set `DEBUG=1` in `app_main` |
| `--force` | Parsed by `app_main` → `FORCE=1` and `FORCE_REINSTALL=1`; used by install reinstall, self-update (incl. deliberate downgrade), self-install replace, and uninstall confirm skip. **`--reset` and `--reinstall` are the same as `--force`** and **MUST** be listed in help |
| `--uname-s WORD` / `--uname-a WORD` | Parsed before storage resolve and again in the verb loop. Set `GN_UNAME_S` / `GN_UNAME_A`. Not commands. Help lists them under **Test-purpose** |

#### Dispatcher acceptance criteria (this project)

1. Unknown token after flag parse → `out_die` with `Unknown command` and `Next:` pointing at `gitlab-nginx help`. Category words `self-management` and `language` are unknown argv tokens.  
2. No command token → `app_dispatch_empty` (menu on a terminal; install-ensure otherwise). Failures of the install path are non-zero.  
3. Command routing table in `app_main` **must** include every row in the command table above.  
4. Help text **must** stay aligned with that table (no orphan commands, no listed-but-unrouted commands, no Java/Maven/timer catalog).  
5. User-facing strings **must not** use raw `echo`/`printf` outside the `out_*` system (protected low-level helpers excepted only if already CIAO-marked and not for general messages).

#### Explicitly out of scope

- Extra host-bootstrap verbs (`prerequisites`, Docker engine install as a separate command)  
- A routed Type 2 command that *is* `nginx-adm` (setup creates the account; no `gitlab-nginx as-nginx-adm` verb)  
- A sudoers menu row  
- Shell-rc test switches (`rc-test` and the same family). This product does not claim shell-rc drills  

### 2.7 Why This Requirement Exists (Direct CIAO Alignment)

- **CIAO Principle 1 – Caution** (https://github.com/cloudgen/ciao): Unknown commands fail loud; force and prompts gate destructive ops; quiet/json never hide fatal errors incorrectly.  
- **CIAO Principle 2 – Intentional** (https://github.com/cloudgen/ciao): Every command has one privilege type, one handler, and documented flags.  
- **CIAO Principle 3 – Anti-fragile** (https://github.com/cloudgen/ciao): Works under TTY, `curl | sh`, quiet, and JSON; root vs user install paths.  
- **CIAO Principle 5 – Single Source of Output** and **Principle 14 – Security & Traceability** (https://github.com/cloudgen/ciao): Central `out_*`; JSON/human separation.  
- **CIAO Principle 6 – Single Point of Entry** (https://github.com/cloudgen/ciao): `app_main` is the dispatcher SSOT.  
- **CIAO Principle 10 – Least-Privilege User** (https://github.com/cloudgen/ciao): Type 0 default for CLI self-care; no invented system-user requirement for binary lifecycle.  
- **CIAO Principle 16 – Interactive vs Non-Interactive** (https://github.com/cloudgen/ciao): No hang in non-interactive; prompts only when appropriate.  
- **CIAO Principle 4 (O) / Principle 20 – Over-protect / Protect Against AI & Human Modification** (https://github.com/cloudgen/ciao): Protection Rule below blocks privilege and UX regressions.

---

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution:** Fail loud on bad input; never silent wrong privilege context.  
- **Intentional:** Command table + help + dispatcher stay synchronized.  
- **Anti-fragile:** Per-user and global install; network/remote optional until `SCRIPT_URL` set.  
- **Over-protect:** Do not collapse Type 0/1/2, remove JSON quiet contract, or reintroduce raw output for user messages.  
- **SSOT:** `APP_NAME` / `VERSION` / flags at config defaults; output via `out_*`; dispatch via `app_main`.  
- **Idempotency:** Already-installed install path is a no-op unless force reinstall.  
- **Respect old working logic:** Surgical changes only; preserve Protection Zones and battle-tested install/self-management helpers unless explicitly redesigning.

---

## 4. Protection Rule (Sacred)

**Future AI assistants, Grok, or maintainers MUST NOT**:

1. Remove or rename the normative Type 0 commands without updating this requirement and help together.  
2. Add Type 1 or Type 2 commands that mix host bootstrap with app toolchain in a single privileged install (three-layer privilege: Type 0 tool self-management must stay separate from Type 1 host bootstrap and Type 2 system-user app ops).  
3. Force manual `sudo` as the only UX for every elevated sub-step when internal escalation is the designed pattern (when Type 1 is introduced).  
4. Bypass `out_*` with raw user-facing `echo`/`printf` for normal messages.  
5. Break the contract that `--json` implies quiet and machine-oriented output.  
6. Drop zero-arg install-ensure for the classic `curl | sh` path (including already-installed success no-op) without an explicit requirement change (`requirement-shell-cli-zero-arguments.md`). A terminal with no command opens the menu; that does not replace the pipe path.
7. Document flags in help that the dispatcher does not parse (or leave `--force` documented-only).  
7b. Keep a second help catalog (`show_gitlab_nginx_help` or `cat <<EOF` usage text) that lists foreign verbs (`status`, Java/Maven, timer) or omits live domain rows.  
8. Invent a dedicated system user as mandatory for Type 0 CLI self-management without a specialized architecture requirement.

**Violating this rule is a critical CLI interface regression.**

---

## 5. Definition of done (CLI interface)

This requirement is satisfied for the gitlab-nginx shell CLI when all of the following hold:

1. Every command in §2.6 is routed and documented.  
2. Global flags in §2.6 are parsed and honored.  
3. Output modes match §2.4 (including JSON purity).  
4. Install privilege paths remain invoker-based (root/global vs user/local).  
5. Domain verbs in §2.6 are named here **and** on `requirement-domain-gitlab-nginx` (dual mention); help lists them.  
6. Protection Rule items are not violated in code or docs.  
7. Traceability: implementation changes cite this file path / key `requirement-shell-cli-interface`.

---

## 6. Related artifacts

| Artifact | Role |
|----------|------|
| `docs/requirements/requirement-shell-self-management.md` | Lifecycle command semantics |
| `docs/requirements/requirement-shell-output-requirements.md` | Output SSOT and channels |
| `docs/requirements/requirement-shell-interactive-vs-noninteractive.md` | TTY / automation mode behavior |
| `docs/requirements/requirement-shell-cli-zero-arguments.md` | Empty argv split (terminal menu / otherwise install-ensure) |
| `docs/requirements/requirement-shell-cli-default-interaction.md` | Numbered menu |
| `docs/requirements/requirement-shell-idempotency.md` | Re-run safety for ensure ops |
| `docs/requirements/requirement-shell-modular-function-design.md` | Prefix ownership (`app_`, `inst_`, `out_*`) |
| `docs/requirements/requirement-domain-gitlab-nginx.md` | Domain verb **topic-owner** (dual mention) |
| `docs/requirements/index.md` | Registry SSOT |
| `./gitlab-nginx` | Implementation under test |

## Under command line for normal user only

When this program runs on Termux, Git Bash, Windows Command Prompt, or the same class: **admin privilege** and **dedicated system user privilege** are unused. Do not wrap `sudo`, do not wrap Linux `apt`/`dnf`, do not create dedicated system users, and do not recommend `sudo curl | sh`. Git Bash and Windows cmd must not invoke Termux `pkg`.

**This requirement:** `run`, `nginx-conf`, `ssh-hostname`, and `remove-lpu` are unused on that class; `help` still lists them as Linux-host commands. Self-management (`install` locally, `self-install`, `version`, `about`, `help`, `menu` on a terminal) remains available as yourself.

## Design-time verification

| TP family / ID | Suite | Status |
|----------------|-------|--------|
| **TP-CLI-01…03, 06…09, 23** | `tests/test_cli_surface.sh` | have |
| **TP-CLI-13…21** | `tests/test_cli_menu.sh` | have |
| **TP-UNAME-01…05** | `tests/test_uname.sh` | have |
| **TP-GLN-01** | `tests/test_domain_read.sh` | have |

**Map:** `reviews/test-plan.md`.

**Last Updated**: 2026-11-27  
**Owner**: gitlab-nginx project maintainers  
**Alignment**: Registry `docs/requirements/index.md`; CIAO Principles 1, 2, 3, 5, 6, 10, 16, 4, 20 (v2.10.2) (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
