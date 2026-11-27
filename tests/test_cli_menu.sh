# =============================================================================
# tests/test_cli_menu.sh — numbered TTY menu (one subject)
# =============================================================================
# TP-CLI-13..22. Does not pick install (61) or GitLab setup (21).
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

_menu_os_name() {
    _os=""
    if [ -r /etc/os-release ]; then
        _os=$(awk -F= '$1=="NAME"{gsub(/"/,"",$2); print $2; exit}' /etc/os-release 2>/dev/null || true)
    fi
    if [ -z "${_os}" ]; then
        _os=$(uname -s 2>/dev/null || true)
    fi
    if [ -z "${_os}" ]; then
        _os="Linux"
    fi
    printf '%s' "${_os}"
}

run_test_cli_menu() {
    t_header "CLI menu (TP-CLI menu)"

    require_cmd sh

    _err=$(sh "${SCRIPT}" menu </dev/null 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-CLI-20 menu off-TTY exit 1" 1 "${_ec}"
    assert_contains "TP-CLI-20 menu off-TTY names a terminal" "${_err}" "needs a terminal"
    assert_contains "TP-CLI-20 menu off-TTY Next" "${_err}" "Next:"

    _err=$(sh "${SCRIPT}" --quiet main </dev/null 2>&1 >/dev/null)
    _ec=$?
    assert_eq "TP-CLI-20 main --quiet exit 1" 1 "${_ec}"
    assert_contains "TP-CLI-20 main --quiet needs a terminal" "${_err}" "needs a terminal"

    if ! command -v python3 >/dev/null 2>&1; then
        t_skip "TP-CLI-13..22 TTY menu (no python3 for PTY)"
        return 0
    fi

    ci_isolated_env
    unset GITLAB_NGINX_LANG || true
    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        PTY_IN="9" ci_pty_run)
    _plain=$(ci_strip_ansi "${_out}")
    assert_contains "TP-CLI-13 front shows client-side" "${_plain}" "1. client-side:"
    assert_contains "TP-CLI-13 front shows server-side" "${_plain}" "2. server-side:"
    assert_contains "TP-CLI-13 front shows self-management" "${_plain}" "6. self-management:"
    assert_contains "TP-CLI-13 front shows language" "${_plain}" "7. language:"
    assert_contains "TP-CLI-13 front shows Exit" "${_plain}" "9. Exit"
    assert_not_contains "TP-CLI-13 front omits sudoers" "${_plain}" "5. sudoers"
    _row3=$(printf '\n3. ')
    _row4=$(printf '\n4. ')
    _row8=$(printf '\n8. ')
    assert_not_contains "TP-CLI-13 front omits row 3" "${_plain}" "${_row3}"
    assert_not_contains "TP-CLI-13 front omits row 4" "${_plain}" "${_row4}"
    assert_not_contains "TP-CLI-13 front omits row 8" "${_plain}" "${_row8}"
    assert_contains "TP-CLI-13 identity names the app" "${_plain}" "gitlab-nginx"
    assert_contains "TP-CLI-13 identity names the version" "${_plain}" "${PRODUCT_VERSION}"
    assert_not_contains "TP-CLI-13 empty TTY argv does not install GitLab" "${_plain}" "Installing GitLab"
    assert_file_missing "TP-CLI-13 empty TTY argv left no binary" "${CI_USER_BIN}/gitlab-nginx"

    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        PTY_IN="$(printf '1\n0\n9\n')" ci_pty_run menu)
    _plain=$(ci_strip_ansi "${_out}")
    assert_contains "TP-CLI-14 client domains" "${_plain}" "11. domains:"
    assert_contains "TP-CLI-14 client email" "${_plain}" "12. email:"
    assert_contains "TP-CLI-18 client Back" "${_plain}" "0. Back"

    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        PTY_IN="$(printf '2\n0\n9\n')" ci_pty_run menu)
    _plain=$(ci_strip_ansi "${_out}")
    _os=$(_menu_os_name)
    if [ "$(id -u)" -eq 0 ]; then
        assert_contains "TP-CLI-15 root server shows run" "${_plain}" "21. run:"
        assert_contains "TP-CLI-15 root server shows nginx-conf" "${_plain}" "22. nginx-conf:"
        assert_contains "TP-CLI-15 root server shows ssh-hostname" "${_plain}" "23. ssh-hostname:"
        assert_contains "TP-CLI-15 root server shows remove-lpu" "${_plain}" "24. remove-lpu:"
    else
        assert_not_contains "TP-CLI-15 non-root hides run" "${_plain}" "21. run:"
        assert_not_contains "TP-CLI-15 non-root hides nginx-conf" "${_plain}" "22. nginx-conf:"
        assert_not_contains "TP-CLI-15 non-root hides ssh-hostname" "${_plain}" "23. ssh-hostname:"
        assert_not_contains "TP-CLI-15 non-root hides remove-lpu" "${_plain}" "24. remove-lpu:"
        assert_contains "TP-CLI-15 non-root explains the hide" "${_plain}" "not available for non-root"
        assert_contains "TP-CLI-15 non-root names the OS" "${_plain}" "${_os}"
    fi
    assert_contains "TP-CLI-15 server Back" "${_plain}" "0. Back"

    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        PTY_IN="$(printf '6\n0\n9\n')" ci_pty_run menu)
    _plain=$(ci_strip_ansi "${_out}")
    assert_contains "TP-CLI-16 self install row" "${_plain}" "61. install:"
    assert_contains "TP-CLI-16 self version row" "${_plain}" "62. version:"
    assert_contains "TP-CLI-16 self about row" "${_plain}" "63. about:"
    assert_contains "TP-CLI-16 self version-check row" "${_plain}" "64. version-check:"
    assert_contains "TP-CLI-16 self self-update row" "${_plain}" "65. self-update:"
    assert_contains "TP-CLI-16 self self-uninstall row" "${_plain}" "66. self-uninstall:"
    assert_contains "TP-CLI-16 self self-install row" "${_plain}" "67. self-install:"
    assert_not_contains "TP-CLI-16 back does not start install" "${_plain}" "Starting installation"
    assert_not_contains "TP-CLI-16 back does not start self-install" "${_plain}" "Starting self-install"

    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        PTY_IN="$(printf '7\n0\n9\n')" ci_pty_run menu)
    _plain=$(ci_strip_ansi "${_out}")
    assert_contains "TP-CLI-17 language English" "${_plain}" "71. English:"
    assert_contains "TP-CLI-17 language Simplified Chinese" "${_plain}" "72. 简体中文:"
    assert_contains "TP-CLI-17 language Greek" "${_plain}" "83. Ελληνικά:"
    assert_not_contains "TP-CLI-17 language omits 70" "${_plain}" "70. "
    assert_not_contains "TP-CLI-17 language omits 84" "${_plain}" "84. "

    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        PTY_IN="$(printf '4\n9\n')" ci_pty_run menu)
    _plain=$(ci_strip_ansi "${_out}")
    assert_contains "TP-CLI-19 unknown choice" "${_plain}" "Unknown choice:"
    assert_contains "TP-CLI-19 unknown Next" "${_plain}" "Next:"
    assert_contains "TP-CLI-19 unknown reprints Exit" "${_plain}" "9. Exit"

    _out=$(HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        PTY_IN="$(printf '7\n72\n9\n')" ci_pty_run menu)
    _plain=$(ci_strip_ansi "${_out}")
    assert_contains "TP-CLI-21 front reprints Simplified Chinese" "${_plain}" "客户端"
    _langf="${CI_HOME}/.local/gitlab-nginx/language"
    if [ -f "${_langf}" ]; then
        _saved=$(head -n 1 "${_langf}" 2>/dev/null || true)
        assert_eq "TP-CLI-21 language file is zh-Hans" "zh-Hans" "${_saved}"
        _mode=$(stat -c %a "${_langf}" 2>/dev/null || stat -f %OLp "${_langf}" 2>/dev/null || echo "")
        assert_eq "TP-CLI-21 language file mode 600" "600" "${_mode}"
    else
        t_fail "TP-CLI-21 language file missing: ${_langf}"
    fi

    ci_cleanup_env
}
