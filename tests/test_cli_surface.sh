# =============================================================================
# tests/test_cli_surface.sh — Type 0 CLI surface (one subject)
# =============================================================================
# TP-CLI-01, 02, 03, 06, 07, 08, 09. Storage asserts live in test_cli_storage.sh.
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_cli_surface() {
    t_header "CLI surface"

    require_cmd sh
    require_cmd sha256sum
    require_cmd grep

    # --- syntax (TP-CLI-01) ---
    sh -n "${SCRIPT}"
    _syn=$?
    assert_eq "sh -n gitlab-nginx (syntax)" 0 "$_syn"

    # --- companion digest matches ship unit ---
    if [ -f "${REPO_ROOT}/gitlab-nginx.sha256" ]; then
        _expected=$(tr -d ' \n\r\t' < "${REPO_ROOT}/gitlab-nginx.sha256")
        _actual=$(sha256sum "${SCRIPT}" | awk '{print $1}')
        assert_eq "gitlab-nginx.sha256 matches ./gitlab-nginx" "$_expected" "$_actual"
    else
        t_fail "gitlab-nginx.sha256 missing at repo root"
    fi

    # --- version (human) TP-CLI-02 ---
    _out=$(sh "${SCRIPT}" version 2>/dev/null)
    _ec=$?
    assert_eq "version exit 0" 0 "$_ec"
    assert_contains "version human mentions version" "$_out" "${PRODUCT_VERSION}"
    assert_contains "version human mentions app" "$_out" "gitlab-nginx"

    # --- version (json) ---
    _out=$(sh "${SCRIPT}" --json version 2>/dev/null)
    _ec=$?
    assert_eq "version --json exit 0" 0 "$_ec"
    assert_contains "version --json type" "$_out" '"type":"version"'
    assert_contains "version --json app" "$_out" '"app":"gitlab-nginx"'
    assert_contains "version --json version field" "$_out" "\"version\":\"${PRODUCT_VERSION}\""
    assert_contains "version human via app_version" "$(sh "${SCRIPT}" version 2>/dev/null)" "${PRODUCT_VERSION}"

    # --- help (human) TP-CLI-03 ---
    _out=$(sh "${SCRIPT}" help 2>/dev/null)
    _ec=$?
    assert_eq "help exit 0" 0 "$_ec"
    assert_contains "help lists install" "$_out" "install"
    assert_contains "help lists version-check" "$_out" "version-check"
    assert_contains "help lists self-update" "$_out" "self-update"
    assert_contains "help lists self-uninstall" "$_out" "self-uninstall"
    assert_contains "help lists self-install" "$_out" "self-install"
    assert_contains "help lists about" "$_out" "about"
    assert_contains "help lists menu" "$_out" "menu"
    assert_contains "help lists main" "$_out" "main"
    assert_contains "help lists --json" "$_out" "--json"
    assert_contains "help lists --force" "$_out" "--force"
    assert_contains "help lists REPO_USER" "$_out" "REPO_USER"
    assert_contains "help lists REPO_NAME" "$_out" "REPO_NAME"
    assert_contains "help lists SCRIPT_URL" "$_out" "SCRIPT_URL"
    assert_contains "help lists Test-purpose" "$_out" "Test-purpose"
    assert_contains "help lists --uname-s" "$_out" "--uname-s"
    assert_contains "help lists --uname-a" "$_out" "--uname-a"
    assert_not_contains "help must not list CHECKSUM" "$_out" "CHECKSUM"
    assert_not_contains "help must not list --uname-m" "$_out" "--uname-m"

    # --- help (json) ---
    _out=$(sh "${SCRIPT}" --json help 2>/dev/null)
    _ec=$?
    assert_eq "help --json exit 0" 0 "$_ec"
    assert_contains "help --json type success" "$_out" '"type":"success"'
    assert_contains "help --json command help" "$_out" '"command":"help"'
    assert_contains "help --json notes --uname-s" "$_out" "--uname-s"

    # --- unknown command TP-CLI-06 ---
    _err=$(sh "${SCRIPT}" no-such-command 2>&1 >/dev/null)
    _ec=$?
    assert_eq "unknown command exit 1" 1 "$_ec"
    assert_contains "unknown command error text" "$_err" "Unknown command"
    assert_contains "unknown command Next" "$_err" "Next:"

    _err=$(sh "${SCRIPT}" --json no-such-command 2>&1 >/dev/null)
    _ec=$?
    assert_eq "unknown command --json exit 1" 1 "$_ec"
    assert_contains "unknown command --json type error" "$_err" '"type":"out_error"'

    # Category words are menu-only, not dispatcher tokens (TP-CLI-23).
    _err=$(sh "${SCRIPT}" self-management 2>&1 >/dev/null)
    _ec=$?
    assert_eq "self-management is not an argv token" 1 "$_ec"
    assert_contains "self-management unknown" "$_err" "Unknown command"
    _err=$(sh "${SCRIPT}" language 2>&1 >/dev/null)
    _ec=$?
    assert_eq "language is not an argv token" 1 "$_ec"
    assert_contains "language unknown" "$_err" "Unknown command"

    # --- quiet TP-CLI-07 ---
    _out=$(sh "${SCRIPT}" --quiet version 2>/dev/null)
    _ec=$?
    assert_eq "version --quiet exit 0" 0 "$_ec"
    if [ -z "$_out" ]; then
        t_pass "version --quiet suppresses human info"
    else
        _trim=$(printf '%s' "$_out" | tr -d ' \t\n\r')
        if [ -z "$_trim" ]; then
            t_pass "version --quiet suppresses human info"
        else
            t_fail "version --quiet expected empty stdout, got '$(_trunc "$_out")'"
        fi
    fi

    # --- HOME unset under set -u ---
    _out=$(env -u HOME sh "${SCRIPT}" version 2>/dev/null)
    _ec=$?
    assert_eq "env -u HOME version exit 0" 0 "$_ec"
    assert_contains "env -u HOME version still reports version" "$_out" "${PRODUCT_VERSION}"

    # --- zero-arg auto-install propagates failure (TP-CLI-08) ---
    ci_isolated_env
    _errf="${CI_HOME}/zero-arg-err.txt"
    _out=$(
        HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        SCRIPT_URL="http://127.0.0.1:1/gitlab-nginx-unreachable" \
        sh "${SCRIPT}" </dev/null 2>"${_errf}"
    )
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    if [ "$_ec" -ne 0 ]; then
        t_pass "zero-arg failed install exits non-zero"
    else
        t_fail "zero-arg failed install expected non-zero exit, got 0 (stdout='$(_trunc "$_out")' err='$(_trunc "$_err")')"
    fi
    assert_not_contains "zero-arg off-TTY is not the menu" "${_out}${_err}" "9. Exit"
    assert_file_missing "zero-arg failed install left no binary" "${CI_USER_BIN}/gitlab-nginx"
    ci_cleanup_env

    # --- self-uninstall --json without force (TP-CLI-09) ---
    ci_isolated_env
    mkdir -p "${CI_USER_BIN}"
    cp "${SCRIPT}" "${CI_USER_BIN}/gitlab-nginx"
    chmod +x "${CI_USER_BIN}/gitlab-nginx"
    _errf="${CI_HOME}/un-err.txt"
    _out=$(
        HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        sh "${SCRIPT}" --json self-uninstall 2>"${_errf}"
    )
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    assert_eq "self-uninstall --json without --force exit 1" 1 "$_ec"
    assert_contains "self-uninstall --json confirm_required code" "$_err" '"code":"confirm_required"'
    assert_contains "self-uninstall --json out_error type" "$_err" '"type":"out_error"'
    assert_not_contains "self-uninstall --json must not fake success cancel" "$_out$_err" "cancelled by user"
    assert_file_exists "binary remains without --force" "${CI_USER_BIN}/gitlab-nginx"
    ci_cleanup_env
}
