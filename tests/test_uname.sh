# =============================================================================
# tests/test_uname.sh — util_uname and --uname-s / --uname-a
# =============================================================================
# TP-UNAME-01..05. The operand is data. This file does not plant a PATH file
# named uname. Cache roots on this product do not branch on uname; the
# observable is about JSON host_kernel / host_uname.
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

_uu_json_field() {
    printf '%s' "$1" | sed -n "s/.*\"$2\":\"\\([^\"]*\\)\".*/\\1/p" | head -n1
}

_uu_no_plant() {
    _lab="$1"
    _root="$2"
    _hit=$(find "${_root}" -name uname -type f 2>/dev/null || true)
    if [ -n "${_hit}" ]; then
        t_fail "${_lab} (planted ${_hit})"
    else
        t_pass "${_lab}"
    fi
}

run_test_uname() {
    t_header "uname wrapper (TP-UNAME)"

    require_cmd sh
    require_cmd awk
    require_cmd find

    _uu_bad=$(awk '
        {
            line = $0
            sub(/#.*/, "", line)
            if (line ~ /\$\(uname/) print NR ":" $0
            if (line ~ /`uname/) print NR ":" $0
        }
    ' "${SCRIPT}" || true)
    if [ -z "${_uu_bad}" ]; then
        t_pass "TP-UNAME-01 no command substitution of uname"
    else
        t_fail "TP-UNAME-01 raw uname substitution: ${_uu_bad}"
    fi
    if grep -q '^util_uname()' "${SCRIPT}"; then
        t_pass "TP-UNAME-01 util_uname is present"
    else
        t_fail "TP-UNAME-01 missing util_uname"
    fi
    if grep -q -- '--uname-m' "${SCRIPT}" || grep -q -- '--uname-o' "${SCRIPT}" || grep -q -- '--uname-r' "${SCRIPT}"; then
        t_fail "TP-UNAME-01 ship unit names --uname-m, --uname-o, or --uname-r"
    else
        t_pass "TP-UNAME-01 no --uname-m --uname-o or --uname-r"
    fi

    _uu_s=$(uname -s 2>/dev/null || true)
    _uu_a=$(uname -a 2>/dev/null || true)
    _json=$(sh "${SCRIPT}" --json about 2>/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-01 no-switch about exit 0" 0 "${_ec}"
    _kern=$(_uu_json_field "${_json}" host_kernel)
    assert_eq "TP-UNAME-01 host_kernel matches uname -s" "${_uu_s}" "${_kern}"
    _help=$(sh "${SCRIPT}" help 2>/dev/null)
    assert_contains "TP-UNAME-01 help lists --uname-s" "${_help}" "--uname-s"
    assert_contains "TP-UNAME-01 help lists --uname-a" "${_help}" "--uname-a"
    assert_contains "TP-UNAME-01 help Test-purpose heading" "${_help}" "Test-purpose"

    ci_isolated_env
    _errf="${CI_HOME}/uu01-err.txt"
    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        SCRIPT_URL="http://127.0.0.1:1/${APP_NAME}-missing" \
        sh "${SCRIPT}" --uname-s Linux </dev/null 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    if [ "${_ec}" -ne 0 ]; then
        t_pass "TP-UNAME-01 overlay without a verb is empty argv"
    else
        t_fail "TP-UNAME-01 overlay without a verb expected non-zero, got 0"
    fi
    assert_not_contains "TP-UNAME-01 overlay is not a command" "${_out}${_err}" "Unknown command"
    assert_not_contains "TP-UNAME-01 overlay is not the numbered list" "${_out}" "9. Exit"
    _uu_no_plant "TP-UNAME-01 did not plant a regular file named uname" "${CI_HOME}"
    ci_cleanup_env

    _json=$(sh "${SCRIPT}" --uname-s Darwin --json about 2>/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-02 Darwin before the verb exit 0" 0 "${_ec}"
    _kern=$(_uu_json_field "${_json}" host_kernel)
    assert_eq "TP-UNAME-02 Darwin host_kernel" "Darwin" "${_kern}"
    _json=$(sh "${SCRIPT}" --json about --uname-s Darwin 2>/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-02 Darwin after the verb exit 0" 0 "${_ec}"
    _kern=$(_uu_json_field "${_json}" host_kernel)
    assert_eq "TP-UNAME-02 Darwin after the verb host_kernel" "Darwin" "${_kern}"
    _got_a=$(_uu_json_field "${_json}" host_uname)
    assert_eq "TP-UNAME-02 -s overlay leaves host_uname real" "${_uu_a}" "${_got_a}"

    _json=$(sh "${SCRIPT}" --json about --uname-a "Synthetic host line" 2>/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-03 -a overlay exit 0" 0 "${_ec}"
    _got_a=$(_uu_json_field "${_json}" host_uname)
    assert_eq "TP-UNAME-03 host_uname is the overlay" "Synthetic host line" "${_got_a}"
    _kern=$(_uu_json_field "${_json}" host_kernel)
    assert_eq "TP-UNAME-03 -a overlay leaves host_kernel real" "${_uu_s}" "${_kern}"

    ci_isolated_env
    _err=$(HOME="${CI_HOME}" sh "${SCRIPT}" --uname-s 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-04 missing --uname-s exit 1" 1 "${_ec}"
    assert_contains "TP-UNAME-04 missing --uname-s names the switch" "${_err}" "--uname-s"
    assert_contains "TP-UNAME-04 missing --uname-s Next" "${_err}" "Next:"
    _err=$(HOME="${CI_HOME}" sh "${SCRIPT}" --uname-a "" 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-04 empty --uname-a exit 1" 1 "${_ec}"
    assert_contains "TP-UNAME-04 empty --uname-a names the switch" "${_err}" "--uname-a"
    assert_contains "TP-UNAME-04 empty --uname-a Next" "${_err}" "Next:"
    _err=$(HOME="${CI_HOME}" sh "${SCRIPT}" about --uname-s -nope 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-04 dash-leading --uname-s exit 1" 1 "${_ec}"
    assert_contains "TP-UNAME-04 dash-leading names the switch" "${_err}" "--uname-s"
    assert_contains "TP-UNAME-04 dash-leading Next" "${_err}" "Next:"
    _err=$(HOME="${CI_HOME}" sh "${SCRIPT}" --json --uname-a 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-04 missing --uname-a under --json exit 1" 1 "${_ec}"
    assert_contains "TP-UNAME-04 json die names the switch" "${_err}" "--uname-a"
    assert_contains "TP-UNAME-04 json die Next" "${_err}" "Next:"
    assert_contains "TP-UNAME-04 json die is out_error" "${_err}" '"type":"out_error"'
    _errf="${CI_HOME}/uu04-err.txt"
    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        SCRIPT_URL="http://127.0.0.1:1/${APP_NAME}-missing" \
        sh "${SCRIPT}" --uname-a "Linux host 1.0 test" </dev/null 2>"${_errf}")
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    if [ "${_ec}" -ne 0 ]; then
        t_pass "TP-UNAME-04 overlay-only still follows empty argv"
    else
        t_fail "TP-UNAME-04 overlay-only expected non-zero, got 0"
    fi
    assert_not_contains "TP-UNAME-04 overlay-only is not a command" "${_out}${_err}" "Unknown command"
    _uu_no_plant "TP-UNAME-04 did not plant a regular file named uname" "${CI_HOME}"
    ci_cleanup_env

    _json=$(sh "${SCRIPT}" --json about --uname-s '$(echo pwned)' 2>/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-05 literal operand exit 0" 0 "${_ec}"
    _kern=$(_uu_json_field "${_json}" host_kernel)
    assert_eq "TP-UNAME-05 operand is stored as data" '$(echo pwned)' "${_kern}"
    _err=$(sh "${SCRIPT}" --uname-m Linux 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-UNAME-05 --uname-m is not a switch" 1 "${_ec}"
    assert_contains "TP-UNAME-05 --uname-m unknown" "${_err}" "Unknown command"
    _uu_no_plant "TP-UNAME-05 did not plant a regular file named uname" "${REPO_ROOT}"
}
