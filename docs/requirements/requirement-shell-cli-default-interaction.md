**file**: docs/requirements/requirement-shell-cli-default-interaction.md  
**Requirement-ID**: `RQ-SHELL-CLI-DEFAULT-INTERACTION`  
**Status**: Active (Version 1.0.0)  
**Philosophy**: CIAO / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement is the **project Single Source of Truth** for the **numbered TTY menu** of `./gitlab-nginx`: which rows exist, which numbers are reserved, how a choice is read, how languages are stored, and when the menu must refuse to draw.

**Claim:** yes. The product claims a default interaction.

**Case:** a zero-argument requirement already exists (`requirement-shell-cli-zero-arguments`). Empty argv stays that requirement’s contract. This file owns the board that contract selects when stdin and stdout are a terminal and `--json` / `--quiet` are off. The verbs `menu` and `main` open the same board. They are not numbered rows.

**Scope:** Front board, client board, server board, self-management board, language board, identity line, invalid-choice retry, Back / Exit, menu language file.  
**Out of scope (own requirements):** Type O install-ensure algorithm (`requirement-shell-cli-zero-arguments`); command catalog and help body (`requirement-shell-cli-interface`); `self-install` copy rules (`requirement-shell-self-management`); persistence folder resolve (`requirement-shell-cli-storage`); `out_*` channel rules (`requirement-shell-output-requirements`); host-read wrapper (`requirement-shell-script-coding`).

### 1.1 Human-facing

**In one sentence:** On a terminal, `gitlab-nginx` with no command shows a numbered menu; a pipe still installs this program.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | Read domains and email, place this CLI, pick a menu language | `gitlab-nginx` on a terminal, then `1` |
| The other role | Root sees GitLab host rows on the server board | `sudo gitlab-nginx` then `2` |
| Not this file | The install download, the 13-step GitLab body, checksum rules | peer requirements |

| Includes | Excludes |
|----------|----------|
| Numbered boards 1, 2, 6, 7, 9 and their children | A sudoers row |
| Thirteen menu languages | Test-purpose switches on any numbered list |
| Fail closed when there is no terminal | Treating `language` as an argv command |

| Surface | What you open | What for |
|---------|---------------|----------|
| `gitlab-nginx` on a terminal | numbered menu | pick a row |
| `gitlab-nginx menu` | same menu | explicit open |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Open the menu | Front rows are client, server, self-management, language, and Exit. | `gitlab-nginx` |
| Leave | Empty line, `9`, or `exit` on the front returns success. | `9` |

---

## 2. Core Rules / Requirements (Mandatory)

### 2.1 When the menu draws

| Invocation | Draw the menu | Otherwise |
|------------|---------------|-----------|
| No command token, `TTY=1`, `JSON=0`, `QUIET=0` | Yes (`app_cmd_menu`) | — |
| No command token, and `JSON=1` or `QUIET=1` | No | Type O install-ensure (`requirement-shell-cli-zero-arguments`). **MUST NOT** print JSON help |
| No command token, `TTY=0` | No | Type O install-ensure |
| `menu` or `main`, `TTY=1`, `JSON=0`, `QUIET=0` | Yes | — |
| `menu` or `main` when `JSON=1` or `QUIET=1` or `TTY=0` | No | `out_die`: `This menu needs a terminal. Next: run a named command, for example: ${APP_NAME} version` |

`--uname-s WORD` and `--uname-a WORD` are not command tokens. With no command they follow the empty-argv row above.

`TTY` **MUST** be measured outside the menu functions (`[ -t 0 ]` and `[ -t 1 ]`). The menu **MUST NOT** retest those descriptors inside the loop.

### 2.2 Choice read

The choice **MUST** be read in the **current shell** (`read -r` inside `app_cmd_menu` and each board function).

**MUST NOT** capture that read with `$()` or backticks. **MUST NOT** wrap the menu `read` in a helper and then capture the helper. A captured `read` runs in a subshell and the prompt never returns to this process.

### 2.3 Hierarchy (normative numbers)

Numbers are unique. A submenu keeps its parent’s leading digit. Unused numbers stay unprinted. **MUST NOT** compact the list to hide a gap.

| Board | Rows | Opens |
|-------|------|--------|
| Front | **1** client-side, **2** server-side, **6** self-management, **7** language, **9** Exit | categories, or leave |
| Client | **11** `domains`, **12** `email`, **0** Back | `show_domains`, `show_email` |
| Server (root) | **21** `run` (alias `setup`), **22** `nginx-conf`, **23** `ssh-hostname`, **24** `remove-lpu`, **0** Back | the existing handlers |
| Server (not root) | hidden-message, **0** Back | no host rows |
| Self-management | **61** `install`, **62** `version`, **63** `about`, **64** `version-check`, **65** `self-update`, **66** `self-uninstall`, **67** `self-install`, **0** Back | the existing lifecycle handlers |
| Language | **71–83**, **0** Back | `app_lang_save` then return to the front |

Reserved and **unprinted:** front **3**, **4**, **5**, **8**; language **70** and **84–89**. Row **5** is not a sudoers row on this product. This product does not claim sudoers.

`menu`, `main`, and `help` are not numbered rows. Category words (`client-side`, `server-side`, `self-management`, `language`, and their translations) select a board **inside the menu**. As argv tokens, `self-management` and `language` are unknown commands (`requirement-shell-cli-interface`).

Test-purpose switches stay off every numbered list. They appear in `help` under a **Test-purpose** heading.

### 2.4 Look

Header (every board): `out_info` of `util_app_ident`, an em dash, and the board title from `app_menu_text`.

`util_app_ident` returns `gitlab-nginx(VERSION)` on stdout. On a TTY it wraps the name in bold and the version in italic. Off a TTY it is plain text.

Each command row is `out_menu_choice`: `n. short: explain`. On a TTY the explain is italic and light gray (SGR 3;37). The number and the short stay plain. Exit and Back have an empty explain and print `n. label` via `out_plain` (`9. Exit`, `0. Back` in English).

Quiet and JSON never reach a drawn board (§2.1).

Markdown transcription of the identity is `**gitlab-nginx**(*2.6.0*)` while `VERSION` is `2.6.0`. A row transcription is the number, **bold** short, and *italic* explain. **MUST NOT** invent a line the ship unit does not print.

### 2.5 Navigation

| Input | Front | Submenu |
|-------|-------|---------|
| Empty line | Leave (return 0) | Back |
| EOF / failed `read` | Leave | Back |
| `9` or `exit` | Leave | Invalid on a submenu (reprint) |
| `0` | Invalid (reprint) | Back |
| `q` | Invalid (reprint) | Back |
| `99`, `999`, `quit` | Invalid (reprint) | Invalid (reprint) |
| Listed number or listed verb | Run that row | Run that row |
| Anything else | Reprint this board | Reprint this board |

An invalid choice **MUST** `out_warn` the unknown-choice sentence (it includes `Next:`) and reprint **this** board. **MUST NOT** `out_die`. **MUST NOT** exit the process. **MUST NOT** treat the pick as an unknown argv command.

A finished leaf **returns** to the front board. The submenu does not stay up. Back (`0` / empty / EOF / `q`) returns to the parent (the front, for these boards). A language pick saves and returns to the front.

### 2.6 Server board when not root

When `id -u` is not 0, the server board **MUST NOT** print rows 21–24. It **MUST** print one info line before `0. Back`:

`GitLab host setup is not available for non-root in {OS}.`

`{OS}` is `util_os_name`: the `NAME` field of `/etc/os-release` (quotes stripped), else `util_uname -s`, else `Linux`. **MUST NOT** hardcode a distribution name.

A hidden number typed on that board is an invalid choice (reprint). Typed argv `run` / `nginx-conf` / `ssh-hostname` / `remove-lpu` still dispatch and fail closed through the existing root check. The menu hide does not delete those verbs.

When root, rows 21–24 dispatch `run_interactive_setup` (or the non-interactive setup when `TTY` is 0 inside an already-open menu, which this gate does not open), the nginx-conf body, the ssh-hostname body, and `remove_least_privilege_operators`.

### 2.7 Self-management rows

| Row | Verb | Handler |
|-----|------|---------|
| 61 | `install` | `inst_perform_install` (unchanged) |
| 62 | `version` | `app_version` |
| 63 | `about` | `app_about` |
| 64 | `version-check` | `ver_check` |
| 65 | `self-update` | `inst_self_update` |
| 66 | `self-uninstall` | `inst_self_uninstall` |
| 67 | `self-install` | `inst_self_install` |

`run` is server row **21**, not row 61. Row 62 is the version line. Row 63 is diagnostics.

### 2.8 Language catalog

Accepted codes, menu numbers, and native labels:

| Number | Code | Label on the language board |
|--------|------|-----------------------------|
| 71 | `en` | English |
| 72 | `zh-Hans` | 简体中文 |
| 73 | `zh-Hant` | 繁體中文 |
| 74 | `es` | Español |
| 75 | `ar` | العربية |
| 76 | `fr` | Français |
| 77 | `pt` | Português |
| 78 | `ru` | Русский |
| 79 | `de` | Deutsch |
| 80 | `ja` | 日本語 |
| 81 | `ko` | 한국어 |
| 82 | `nl` | Nederlands |
| 83 | `el` | Ελληνικά |

One shared explain for every language row (`lang_row_long`). English: `use this language for the menu`.

Persist `${PERSISTENT_STORAGE_DIR}/language` (the persistence folder from `requirement-shell-cli-storage`), mode **0600**, via `app_lang_save` / `app_lang_load`. One code per file, first line only. Unknown file contents fall back to `en`.

`GITLAB_NGINX_LANG`, when it is one of the thirteen codes, overrides the file for that run. Menu strings go through `app_menu_text`. Help text and `about` stay English. Verb shorts on client, server, and self boards stay the English command tokens. Category words on the front board are translated. Language-row labels stay the native names above.

A successful save prints the saved sentence and returns to the front in the new language.

### 2.9 English boards (normative)

Front:

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE with external Nginx and Let's Encrypt
1. **client-side**: *read saved domains and the Let's Encrypt email*
2. **server-side**: *GitLab host setup behind Nginx you control*
6. **self-management**: *this CLI install, version, update, uninstall*
7. **language**: *choose the language for this menu*
9. Exit
```

Client:

```text
[INFO] **gitlab-nginx**(*2.6.0*) — client-side
11. **domains**: *show saved domain names*
12. **email**: *show the saved Let's Encrypt email*
0. Back
```

Server, root:

```text
[INFO] **gitlab-nginx**(*2.6.0*) — server-side
21. **run**: *full GitLab host setup (root)*
22. **nginx-conf**: *regenerate external Nginx configuration (root)*
23. **ssh-hostname**: *show or set the GitLab SSH hostname (root)*
24. **remove-lpu**: *remove dedicated nginx-adm and gitlab-adm accounts (root)*
0. Back
```

Server, not root (the `{OS}` token is live `util_os_name`; one captured host printed `Ubuntu`):

```text
[INFO] **gitlab-nginx**(*2.6.0*) — server-side
[INFO] GitLab host setup is not available for non-root in {OS}.
0. Back
```

Self-management:

```text
[INFO] **gitlab-nginx**(*2.6.0*) — self-management
61. **install**: *place this CLI on PATH*
62. **version**: *show the installed version*
63. **about**: *show diagnostics*
64. **version-check**: *compare local and remote versions*
65. **self-update**: *download a newer copy of this CLI*
66. **self-uninstall**: *remove this CLI from PATH*
67. **self-install**: *copy this running script onto PATH*
0. Back
```

Language (explain is the same on every row):

```text
[INFO] **gitlab-nginx**(*2.6.0*) — language
71. **English**: *use this language for the menu*
72. **简体中文**: *use this language for the menu*
73. **繁體中文**: *use this language for the menu*
74. **Español**: *use this language for the menu*
75. **العربية**: *use this language for the menu*
76. **Français**: *use this language for the menu*
77. **Português**: *use this language for the menu*
78. **Русский**: *use this language for the menu*
79. **Deutsch**: *use this language for the menu*
80. **日本語**: *use this language for the menu*
81. **한국어**: *use this language for the menu*
82. **Nederlands**: *use this language for the menu*
83. **Ελληνικά**: *use this language for the menu*
0. Back
```

Prompt in English, including the trailing space: `Choice: `.

Unknown choice in English: `Unknown choice: {a}. Next: pick a number on this list.`

### 2.10 Front board in each menu language

The version token stays the live `VERSION`. Shorts are the translated category words. Exit has no explain.

**zh-Hans**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — 带外部 Nginx 与 Let's Encrypt 的 GitLab CE
1. **客户端**: *查看已保存的域名和 Let's Encrypt 邮箱*
2. **服务器端**: *在你管理的 Nginx 后面安装 GitLab 主机*
6. **自我管理**: *这个命令行程序的安装、版本、更新与卸载*
7. **语言**: *选择此菜单的语言*
9. 离开
```

**zh-Hant**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — 帶外部 Nginx 與 Let's Encrypt 的 GitLab CE
1. **用戶端**: *查看已保存的網域和 Let's Encrypt 郵箱*
2. **伺服器端**: *在你管理的 Nginx 後面安裝 GitLab 主機*
6. **自我管理**: *這個命令列程式的安裝、版本、更新與解除安裝*
7. **語言**: *選擇此選單的語言*
9. 離開
```

**es**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE con Nginx externo y Let's Encrypt
1. **cliente**: *ver los dominios guardados y el correo de Let's Encrypt*
2. **servidor**: *preparar el host GitLab detrás del Nginx que controlas*
6. **autogestión**: *instalación, versión, actualización y desinstalación de este CLI*
7. **idioma**: *elija el idioma de este menú*
9. Salir
```

**ar**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE مع Nginx خارجي و Let's Encrypt
1. **عميل**: *عرض النطاقات المحفوظة وبريد Let's Encrypt*
2. **خادم**: *إعداد مضيف GitLab خلف Nginx الذي تديره*
6. **إدارة-ذاتية**: *تثبيت هذا البرنامج وإصداره وتحديثه وإزالته*
7. **لغة**: *اختر لغة هذه القائمة*
9. خروج
```

**fr**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE avec Nginx externe et Let's Encrypt
1. **client**: *lire les domaines enregistrés et le courriel Let's Encrypt*
2. **serveur**: *préparer l'hôte GitLab derrière le Nginx que vous contrôlez*
6. **autogestion**: *installation, version, mise à jour et retrait de ce CLI*
7. **langue**: *choisir la langue de ce menu*
9. Quitter
```

**pt**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE com Nginx externo e Let's Encrypt
1. **cliente**: *ver os domínios salvos e o e-mail do Let's Encrypt*
2. **servidor**: *preparar o host GitLab atrás do Nginx que você controla*
6. **autogestão**: *instalação, versão, atualização e remoção deste CLI*
7. **idioma**: *escolha o idioma deste menu*
9. Sair
```

**ru**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE с внешним Nginx и Let's Encrypt
1. **клиент**: *показать сохранённые домены и почту Let's Encrypt*
2. **сервер**: *настройка узла GitLab за вашим Nginx*
6. **самоуправление**: *установка, версия, обновление и удаление этой программы*
7. **язык**: *выберите язык этого меню*
9. Выход
```

**de**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE mit externem Nginx und Let's Encrypt
1. **Client**: *gespeicherte Domains und die Let's-Encrypt-E-Mail lesen*
2. **Server**: *GitLab-Host hinter dem Nginx einrichten, den Sie steuern*
6. **Selbstverwaltung**: *Installation, Version, Update und Entfernung dieses CLI*
7. **Sprache**: *Sprache für dieses Menü wählen*
9. Beenden
```

**ja**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — 外部 Nginx と Let's Encrypt の GitLab CE
1. **クライアント**: *保存済みドメインと Let's Encrypt のメールを見る*
2. **サーバー**: *自分で管理する Nginx の背後に GitLab ホストを用意する*
6. **自己管理**: *この CLI の配置、版、更新、削除*
7. **言語**: *このメニューの言語を選ぶ*
9. 終了
```

**ko**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — 외부 Nginx와 Let's Encrypt가 있는 GitLab CE
1. **클라이언트**: *저장된 도메인과 Let's Encrypt 메일을 봅니다*
2. **서버**: *직접 관리하는 Nginx 뒤에 GitLab 호스트를 준비합니다*
6. **자기관리**: *이 CLI의 설치, 버전, 업데이트, 제거*
7. **언어**: *이 메뉴의 언어를 고릅니다*
9. 종료
```

**nl**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE met externe Nginx en Let's Encrypt
1. **client**: *opgeslagen domeinen en het Let's Encrypt-adres lezen*
2. **server**: *GitLab-host achter de Nginx die u beheert*
6. **zelfbeheer**: *installatie, versie, update en verwijdering van deze CLI*
7. **taal**: *kies de taal van dit menu*
9. Afsluiten
```

**el**

```text
[INFO] **gitlab-nginx**(*2.6.0*) — GitLab CE με εξωτερικό Nginx και Let's Encrypt
1. **πελάτης**: *ανάγνωση αποθηκευμένων τομέων και email Let's Encrypt*
2. **διακομιστής**: *ρύθμιση κεντρικού GitLab πίσω από το Nginx που ελέγχετε*
6. **αυτοδιαχείριση**: *εγκατάσταση, έκδοση, ενημέρωση και αφαίρεση αυτού του CLI*
7. **γλώσσα**: *επιλέξτε τη γλώσσα αυτού του μενού*
9. Έξοδος
```

### 2.11 Strings that are not on the English front board

Verb shorts stay English on every language: `domains`, `email`, `run`, `nginx-conf`, `ssh-hostname`, `remove-lpu`, `install`, `version`, `about`, `version-check`, `self-update`, `self-uninstall`, `self-install`.

| Key | en | zh-Hans | zh-Hant | es | ar | fr | pt | ru | de | ja | ko | nl | el |
|-----|----|---------|---------|----|----|----|----|----|----|----|----|----|-----|
| Prompt | `Choice: ` | `选择：` | `選擇：` | `Elección: ` | `الاختيار: ` | `Choix : ` | `Escolha: ` | `Выбор: ` | `Auswahl: ` | `選択: ` | `선택: ` | `Keuze: ` | `Επιλογή: ` |
| Back | Back | 返回 | 返回 | Atrás | رجوع | Retour | Voltar | Назад | Zurück | 戻る | 뒤로 | Terug | Πίσω |
| Language-row explain | use this language for the menu | 用这种语言显示菜单 | 用這種語言顯示選單 | usar este idioma para el menú | استخدم هذه اللغة للقائمة | utiliser cette langue pour le menu | usar este idioma no menu | использовать этот язык для меню | diese Sprache für das Menü verwenden | メニューをこの言語にする | 메뉴에 이 언어를 사용합니다 | deze taal voor het menu gebruiken | χρήση αυτής της γλώσσας στο μενού |
| Saved | Language saved. | 语言已保存。 | 語言已保存。 | Idioma guardado. | تم حفظ اللغة. | Langue enregistrée. | Idioma salvo. | Язык сохранён. | Sprache gespeichert. | 言語を保存しました。 | 언어를 저장했습니다. | Taal opgeslagen. | Η γλώσσα αποθηκεύτηκε. |

Unknown choice (`{a}` is the typed text). Each sentence contains `Next:` or that language’s next-step word:

| Lang | Sentence |
|------|----------|
| en | `Unknown choice: {a}. Next: pick a number on this list.` |
| zh-Hans | `未知选择：{a}。下一步：请选择本列表中的编号。` |
| zh-Hant | `未知選擇：{a}。下一步：請選擇本清單中的編號。` |
| es | `Elección desconocida: {a}. Siguiente: elija un número de esta lista.` |
| ar | `اختيار غير معروف: {a}. التالي: اختر رقما من هذه القائمة.` |
| fr | `Choix inconnu : {a}. Suite : choisissez un numéro de cette liste.` |
| pt | `Escolha desconhecida: {a}. A seguir: escolha um número desta lista.` |
| ru | `Неизвестный выбор: {a}. Дальше: выберите номер из этого списка.` |
| de | `Unbekannte Auswahl: {a}. Weiter: wählen Sie eine Nummer aus dieser Liste.` |
| ja | `不明な選択: {a}。次: この一覧の番号を選んでください。` |
| ko | `알 수 없는 선택: {a}. 다음: 이 목록의 번호를 고르세요.` |
| nl | `Onbekende keuze: {a}. Volgende: kies een nummer uit deze lijst.` |
| el | `Άγνωστη επιλογή: {a}. Επόμενο: διαλέξτε έναν αριθμό από αυτή τη λίστα.` |

Hidden server sentence (`{OS}` is `util_os_name`):

| Lang | Sentence |
|------|----------|
| en | `GitLab host setup is not available for non-root in {OS}.` |
| zh-Hans | `非 root 在 {OS} 上不能进行 GitLab 主机安装。` |
| zh-Hant | `非 root 在 {OS} 上不能進行 GitLab 主機安裝。` |
| es | `La preparación del host GitLab no está disponible sin root en {OS}.` |
| ar | `إعداد مضيف GitLab غير متاح لغير root في {OS}.` |
| fr | `La préparation de l'hôte GitLab n'est pas disponible hors root sur {OS}.` |
| pt | `A preparação do host GitLab não está disponível sem root em {OS}.` |
| ru | `Настройка узла GitLab недоступна без root в {OS}.` |
| de | `GitLab-Host-Einrichtung ist ohne root auf {OS} nicht verfügbar.` |
| ja | `root 以外は {OS} で GitLab ホストの準備ができません。` |
| ko | `root가 아니면 {OS} 에서 GitLab 호스트를 준비할 수 없습니다.` |
| nl | `GitLab-hostinrichting is zonder root op {OS} niet beschikbaar.` |
| el | `Η ρύθμιση κεντρικού GitLab δεν είναι διαθέσιμη χωρίς root στο {OS}.` |

Save failure (English): `Could not save the language. Next: check that the persistence folder is writable.`

Submenu explains in languages other than English are the matching arms of `app_menu_text` (`client_11_long` through `self_67_long`). The English arms are the boards in §2.9. **MUST NOT** invent a submenu line that those arms do not print.

### 2.12 Implementation Notes (this project)

| Item | Value |
|------|--------|
| Handlers | `app_cmd_menu`, `app_cmd_menu_client`, `app_cmd_menu_server`, `app_cmd_menu_self`, `app_cmd_menu_language` |
| Strings | `app_menu_text` |
| Identity | `util_app_ident` |
| Row printer | `out_menu_choice` |
| Language file | `${HOME}/.local/gitlab-nginx/language` after persistence resolve |
| Env override | `GITLAB_NGINX_LANG` |
| Version shown | Config `VERSION` (`2.6.0`) |

---

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution:** No terminal means no menu and no hang.  
- **Intentional:** One number per row; gaps stay reserved.  
- **Anti-fragile:** Pipe install still works; a bad pick reprints the current board.  
- **Over-protect:** Do not capture `read`. Do not rewrite `inst_perform_install` to “simplify” row 61.

---

## 4. Protection Rule (Sacred)

**MUST NOT:**

1. Draw this menu for `curl | sh`, for `--json` with no command, or for `--quiet` with no command.  
2. Turn `--json` with no command into JSON help.  
3. Print help and exit 0 for off-terminal `menu` / `main`.  
4. `out_die` on an invalid menu choice.  
5. Capture the menu `read` with `$()` or backticks.  
6. Put `help`, `menu`, `main`, or a test-purpose switch on a numbered list.  
7. Put `install`, `version`, `about`, or `self-install` on the **front** board.  
8. Number self-management as 8 or 81, or language as 80–92, on this product.  
9. Print a sudoers row, or renumber later rows to close the gap.  
10. Hardcode a distribution name into the non-root server sentence.  
11. Treat category words as `app_main` command tokens.

---

## 5. Definition of done

1. Front rows are 1, 2, 6, 7, 9 only.  
2. Off-terminal `menu` exits 1 with `needs a terminal` and `Next:`.  
3. Empty argv on a terminal opens the front board and does not install GitLab.  
4. Empty argv off a terminal stays Type O.  
5. Invalid `4` reprints `9. Exit` and does not exit.  
6. Language `72` writes `zh-Hans` mode `600` and the front reprints `客户端`.  
7. Non-root server board hides 21–24 and names the OS.  
8. `self-management` and `language` as argv are unknown commands.  
9. Changes cite `requirement-shell-cli-default-interaction`.

---

## 6. Related artifacts

| Artifact | Role |
|----------|------|
| `docs/requirements/requirement-shell-cli-zero-arguments.md` | Empty argv split |
| `docs/requirements/requirement-shell-cli-interface.md` | `menu` / `main` on the command table |
| `docs/requirements/requirement-shell-self-management.md` | `self-install` and row 61 vs 67 |
| `docs/requirements/requirement-shell-cli-storage.md` | Persistence folder for the language file |
| `docs/requirements/requirement-shell-output-requirements.md` | `out_menu_choice` / `out_warn` |
| `docs/requirements/requirement-shell-script-coding.md` | No `$()` of `read`; `util_uname` for the OS fallback |
| `docs/requirements/index.md` | Registry |
| `./gitlab-nginx` | Implementation |
| `reviews/test-plan.md` | TP map |

## Under command line for normal user only

When this program runs on Termux, Git Bash, Windows Command Prompt, or the same class: admin privilege and dedicated system users are unused. The numbered menu stays a this-login surface. The server board hides host rows the same way it hides them for non-root. Do not recommend `sudo curl | sh`.

## Design-time verification

| TP family / ID | Suite | Status |
|----------------|-------|--------|
| **TP-CLI-13…21** | `tests/test_cli_menu.sh` | have |
| **TP-CLI-23** | `tests/test_cli_surface.sh` | have |
| **TP-CLI-20** | `tests/test_cli_menu.sh` | have (off-terminal `menu`, quiet `main`) |

**Map:** `reviews/test-plan.md`.

**Last Updated**: 2026-11-27  
**Owner**: gitlab-nginx project maintainers  
**Alignment**: Registry `docs/requirements/index.md`; CIAO (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
