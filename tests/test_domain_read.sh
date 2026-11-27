# =============================================================================
# tests/test_domain_read.sh — domain help, about, read verbs (one subject)
# =============================================================================
# TP-GLN-01..06 and TP-GLN-11. Root-only fail-closed cases are domain-root.
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_domain_read() {
    t_header "Domain read (TP-GLN read)"

    require_cmd sh

    _out=$(sh "${SCRIPT}" help 2>/dev/null)
    _ec=$?
    assert_eq "TP-GLN-01 help exit 0" 0 "$_ec"
    assert_contains "TP-GLN-01 help lists run" "$_out" "run"
    assert_contains "TP-GLN-01 help lists setup as Alias: run" "$_out" "Alias: run"
    assert_contains "TP-GLN-01 help lists domains" "$_out" "domains"
    assert_contains "TP-GLN-01 help lists email" "$_out" "email"
    assert_contains "TP-GLN-01 help lists nginx-conf" "$_out" "nginx-conf"
    assert_contains "TP-GLN-01 help lists ssh-hostname" "$_out" "ssh-hostname"
    assert_contains "TP-GLN-01 help lists remove-lpu" "$_out" "remove-lpu"
    assert_contains "TP-GLN-01 help lists --no-cloudflare" "$_out" "--no-cloudflare"
    assert_contains "TP-GLN-01 help still lists install" "$_out" "install"
    assert_contains "TP-GLN-01 help still lists self-update" "$_out" "self-update"
    assert_not_contains "TP-GLN-01 help must not list Java" "$_out" "Java"
    assert_not_contains "TP-GLN-01 help must not list Maven" "$_out" "Maven"
    assert_not_contains "TP-GLN-01 help must not list timer uninstall" "$_out" "Remove timer"
    assert_not_contains "TP-GLN-01 help must not list pom.xml" "$_out" "pom.xml"
    assert_contains "TP-GLN-01 help lists --reset as --force" "$_out" "--reset"

    _out=$(sh "${SCRIPT}" --json help 2>/dev/null)
    _ec=$?
    assert_eq "TP-GLN-02 help --json exit 0" 0 "$_ec"
    assert_contains "TP-GLN-02 help --json success" "$_out" '"type":"success"'
    assert_contains "TP-GLN-02 help --json notes domains" "$_out" "domains"
    assert_contains "TP-GLN-02 help --json notes ssh-hostname" "$_out" "ssh-hostname"
    assert_contains "TP-GLN-02 help --json notes setup" "$_out" "setup"

    _out=$(sh "${SCRIPT}" --json about 2>/dev/null)
    _ec=$?
    assert_eq "TP-GLN-03 about --json exit 0" 0 "$_ec"
    assert_contains "TP-GLN-03 about type" "$_out" '"type":"about"'
    assert_contains "TP-GLN-03 about domains_file" "$_out" '"domains_file"'
    assert_contains "TP-GLN-03 about email_file" "$_out" '"email_file"'
    assert_contains "TP-GLN-03 about domain_count" "$_out" '"domain_count"'
    assert_contains "TP-GLN-03 about domain product" "$_out" '"domain":"gitlab-nginx"'

    ci_isolated_env
    _errf="${CI_HOME}/empty-arg-err.txt"
    _out=$(
        HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        SCRIPT_URL="http://127.0.0.1:1/gitlab-nginx-unreachable" \
        sh "${SCRIPT}" </dev/null 2>"${_errf}"
    )
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    _all="${_out}${_err}"
    if [ "$_ec" -ne 0 ]; then
        t_pass "TP-GLN-04 empty argv failed install exits non-zero (Type O)"
    else
        t_fail "TP-GLN-04 empty argv expected non-zero without channel, got 0"
    fi
    assert_not_contains "TP-GLN-04 empty argv must not start GitLab install text" "$_all" "Installing GitLab"
    assert_not_contains "TP-GLN-04 empty argv must not run certbot standalone" "$_all" "certbot certonly"
    assert_not_contains "TP-GLN-04 empty argv off-TTY is not the menu" "$_all" "9. Exit"
    assert_file_missing "TP-GLN-04 empty argv left no binary" "${CI_USER_BIN}/gitlab-nginx"
    ci_cleanup_env

    _errf=$(mktemp)
    _out=$(sh "${SCRIPT}" domains 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    rm -f "${_errf}"
    assert_not_contains "TP-GLN-05 domains not unknown command" "${_out}${_err}" "Unknown command"
    if [ "$_ec" -eq 0 ] || [ "$_ec" -eq 1 ]; then
        t_pass "TP-GLN-05 domains exits 0 or 1 (routed)"
    else
        t_fail "TP-GLN-05 domains unexpected exit ${_ec}"
    fi

    _errf=$(mktemp)
    _out=$(sh "${SCRIPT}" --json domains 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    rm -f "${_errf}"
    _all="${_out}${_err}"
    assert_not_contains "TP-GLN-06 domains --json not unknown" "$_all" "Unknown command"
    case "$_all" in
        *'"type":'*) t_pass "TP-GLN-06 domains --json emits type field" ;;
        *)
            case "$_all" in
                *[Pp]ermission*|*denied*) t_pass "TP-GLN-06 domains --json permission-gated (honest)" ;;
                *) t_fail "TP-GLN-06 domains --json no type/permission: $(_trunc "$_all")" ;;
            esac
            ;;
    esac

    _errf=$(mktemp)
    _out=$(sh "${SCRIPT}" email 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    rm -f "${_errf}"
    assert_not_contains "TP-GLN-11 email not unknown command" "${_out}${_err}" "Unknown command"
    if [ "$_ec" -eq 0 ] || [ "$_ec" -eq 1 ]; then
        t_pass "TP-GLN-11 email exits 0 or 1 (routed)"
    else
        t_fail "TP-GLN-11 email unexpected exit ${_ec}"
    fi
}
