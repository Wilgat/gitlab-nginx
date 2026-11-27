# =============================================================================
# tests/test_domain_root.sh — root-only domain verbs fail closed (one subject)
# =============================================================================
# TP-GLN-07, 08, 12, 13. Host-mutating success paths stay optional.
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_domain_root() {
    t_header "Domain root gate (TP-GLN root)"

    require_cmd sh

    if [ "$(id -u)" -eq 0 ]; then
        t_skip "TP-GLN-07 nginx-conf non-root (this login is root)"
        t_skip "TP-GLN-08 run non-root (this login is root)"
        t_skip "TP-GLN-12 ssh-hostname non-root (this login is root)"
        t_skip "TP-GLN-13 remove-lpu non-root (this login is root)"
        return 0
    fi

    _errf=$(mktemp)
    _out=$(sh "${SCRIPT}" nginx-conf 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    rm -f "${_errf}"
    _all="${_out}${_err}"
    assert_eq "TP-GLN-07 nginx-conf non-root exit 1" 1 "$_ec"
    assert_not_contains "TP-GLN-07 nginx-conf not unknown" "$_all" "Unknown command"
    assert_contains "TP-GLN-07 nginx-conf root required" "$_all" "root"

    _errf=$(mktemp)
    _out=$(sh "${SCRIPT}" run </dev/null 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    rm -f "${_errf}"
    _all="${_out}${_err}"
    assert_not_contains "TP-GLN-08 run not unknown command" "$_all" "Unknown command"
    if [ "$_ec" -ne 0 ]; then
        t_pass "TP-GLN-08 run non-root exits non-zero"
    else
        t_fail "TP-GLN-08 run non-root expected non-zero exit"
    fi

    _errf=$(mktemp)
    _out=$(sh "${SCRIPT}" ssh-hostname 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    rm -f "${_errf}"
    _all="${_out}${_err}"
    assert_eq "TP-GLN-12 ssh-hostname non-root exit 1" 1 "$_ec"
    assert_not_contains "TP-GLN-12 ssh-hostname not unknown" "$_all" "Unknown command"
    assert_contains "TP-GLN-12 ssh-hostname root required" "$_all" "root"

    _errf=$(mktemp)
    _out=$(sh "${SCRIPT}" remove-lpu 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    rm -f "${_errf}"
    _all="${_out}${_err}"
    assert_eq "TP-GLN-13 remove-lpu non-root exit 1" 1 "$_ec"
    assert_not_contains "TP-GLN-13 remove-lpu not unknown" "$_all" "Unknown command"
    assert_contains "TP-GLN-13 remove-lpu root required" "$_all" "root"
}
