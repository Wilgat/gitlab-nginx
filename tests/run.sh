#!/bin/sh
# =============================================================================
# tests/run.sh — CI entrypoint for gitlab-nginx
# =============================================================================
#
# GENERAL PURPOSE:
# Run one subject, or the whole suite. One subject is one run_test_* function.
#
# Usage:
#   sh tests/run.sh
#   sh tests/run.sh cli-menu
#
# Subjects: all, cli-surface, cli-storage, cli-menu, uname, lifecycle,
#           domain-read, domain-root, self-install
#
# Exit 0 when assertions pass. Exit 1 when any fail. Exit 2 when the ship
# unit is missing or the subject name is unknown. A skip is not a fail.
# =============================================================================

set -u

TESTS_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${TESTS_ROOT}/.." && pwd)
export TESTS_ROOT REPO_ROOT
SCRIPT="${REPO_ROOT}/gitlab-nginx"
export SCRIPT
APP_NAME="gitlab-nginx"
export APP_NAME

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"
# shellcheck source=test_cli_surface.sh
. "${TESTS_ROOT}/test_cli_surface.sh"
# shellcheck source=test_cli_storage.sh
. "${TESTS_ROOT}/test_cli_storage.sh"
# shellcheck source=test_cli_menu.sh
. "${TESTS_ROOT}/test_cli_menu.sh"
# shellcheck source=test_uname.sh
. "${TESTS_ROOT}/test_uname.sh"
# shellcheck source=test_install_lifecycle.sh
. "${TESTS_ROOT}/test_install_lifecycle.sh"
# shellcheck source=test_domain_read.sh
. "${TESTS_ROOT}/test_domain_read.sh"
# shellcheck source=test_domain_root.sh
. "${TESTS_ROOT}/test_domain_root.sh"
# shellcheck source=test_self_install.sh
. "${TESTS_ROOT}/test_self_install.sh"

PASS=0
FAIL=0
SKIP=0

_cleanup() {
    ci_stop_channel 2>/dev/null || true
    ci_cleanup_env 2>/dev/null || true
}
trap _cleanup EXIT INT HUP TERM

printf 'gitlab-nginx CI tests (Type 0 + domain)\n'
printf 'script: %s\n' "${SCRIPT}"
printf 'subject: %s\n' "${1:-all}"

if [ ! -f "${SCRIPT}" ]; then
    printf 'ERROR: ship unit missing: %s\n' "${SCRIPT}" >&2
    exit 2
fi
if [ ! -x "${SCRIPT}" ]; then
    chmod +x "${SCRIPT}" 2>/dev/null || true
fi

case "${1:-all}" in
    all)
        run_test_cli_surface
        run_test_cli_storage
        run_test_cli_menu
        run_test_uname
        run_test_install_lifecycle
        run_test_domain_read
        run_test_domain_root
        run_test_self_install
        ;;
    cli-surface) run_test_cli_surface ;;
    cli-storage) run_test_cli_storage ;;
    cli-menu) run_test_cli_menu ;;
    uname) run_test_uname ;;
    lifecycle) run_test_install_lifecycle ;;
    domain-read) run_test_domain_read ;;
    domain-root) run_test_domain_root ;;
    self-install) run_test_self_install ;;
    *)
        printf 'Unknown subject: %s\n' "$1" >&2
        printf 'Next: pass all, cli-surface, cli-storage, cli-menu, uname, lifecycle, domain-read, domain-root, or self-install.\n' >&2
        exit 2
        ;;
esac

printf '\n== summary ==\n'
printf 'PASS=%s FAIL=%s SKIP=%s\n' "${PASS}" "${FAIL}" "${SKIP}"

if [ "${FAIL}" -gt 0 ]; then
    printf 'RESULT: FAILED\n' >&2
    exit 1
fi

printf 'RESULT: OK\n'
exit 0
