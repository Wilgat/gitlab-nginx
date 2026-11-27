# =============================================================================
# tests/test_self_install.sh — CLI-only place from the running script
# =============================================================================
# TP-SI-01..03. Copy path (no download). Does not invoke the GitLab payload.
# =============================================================================

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"

run_test_self_install() {
    t_header "self-install (TP-SI)"

    require_cmd sh
    require_cmd sha256sum

    ci_isolated_env
    if [ "$(id -u)" -eq 0 ]; then
        _dest="${CI_GLOBAL_BIN}/gitlab-nginx"
        _mode_expect=755
    else
        _dest="${CI_USER_BIN}/gitlab-nginx"
        _mode_expect=700
    fi

    _errf="${CI_HOME}/si-err.txt"
    _out=$(
        HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        SCRIPT_URL="http://127.0.0.1:1/gitlab-nginx-unreachable" \
        sh "${SCRIPT}" self-install 2>"${_errf}"
    )
    _ec=$?
    _err=$(cat "${_errf}" 2>/dev/null || true)
    assert_eq "TP-SI-01 self-install exit 0" 0 "${_ec}"
    assert_not_contains "TP-SI-01 self-install is routed" "${_out}${_err}" "Unknown command"
    assert_contains "TP-SI-01 copy says no download" "${_out}" "no download"
    assert_file_exists "TP-SI-01 binary placed" "${_dest}"
    _src=$(sha256sum "${SCRIPT}" | awk '{print $1}')
    _dst=$(sha256sum "${_dest}" | awk '{print $1}')
    assert_eq "TP-SI-01 bytes match the running script" "${_src}" "${_dst}"
    _mode=$(stat -c %a "${_dest}" 2>/dev/null || stat -f %OLp "${_dest}" 2>/dev/null || echo "")
    assert_eq "TP-SI-01 dest mode ${_mode_expect}" "${_mode_expect}" "${_mode}"
    assert_not_contains "TP-SI-01 does not install GitLab" "${_out}${_err}" "Installing GitLab"

    _out=$(
        HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        SCRIPT_URL="http://127.0.0.1:1/gitlab-nginx-unreachable" \
        sh "${SCRIPT}" self-install 2>"${_errf}"
    )
    _ec=$?
    assert_eq "TP-SI-02 already installed exit 0" 0 "${_ec}"
    assert_contains "TP-SI-02 already installed" "${_out}" "already installed"

    printf 'changed\n' >> "${_dest}"
    _out=$(
        HOME="${CI_HOME}" USER_BIN="${CI_USER_BIN}" GLOBAL_BIN="${CI_GLOBAL_BIN}" \
        SCRIPT_URL="http://127.0.0.1:1/gitlab-nginx-unreachable" \
        sh "${SCRIPT}" --force self-install 2>"${_errf}"
    )
    _ec=$?
    assert_eq "TP-SI-03 --force self-install exit 0" 0 "${_ec}"
    _dst=$(sha256sum "${_dest}" | awk '{print $1}')
    assert_eq "TP-SI-03 --force restores script bytes" "${_src}" "${_dst}"

    ci_cleanup_env
}
