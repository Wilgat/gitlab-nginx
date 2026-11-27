# =============================================================================
# tests/helpers.sh — shared assertions for gitlab-nginx CI tests
# =============================================================================
# Source from test scripts (POSIX /bin/sh). Does not modify product code.
# =============================================================================

# shellcheck disable=SC2034
: "${TESTS_ROOT:=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"
: "${REPO_ROOT:=$(CDPATH= cd -- "${TESTS_ROOT}/.." && pwd)}"
: "${SCRIPT:=${REPO_ROOT}/gitlab-nginx}"
: "${PASS:=0}"
: "${FAIL:=0}"
: "${SKIP:=0}"
# Product VERSION SSOT from ship unit (keep tests free of frozen semver literals)
PRODUCT_VERSION=$(grep '^VERSION="' "${SCRIPT}" 2>/dev/null | head -n1 | cut -d'"' -f2)
: "${PRODUCT_VERSION:=unknown}"

# --- output ---
t_info()  { printf '  · %s\n' "$*"; }
t_pass()  { PASS=$((PASS + 1)); printf '  PASS  %s\n' "$*"; }
t_fail()  { FAIL=$((FAIL + 1)); printf '  FAIL  %s\n' "$*" >&2; }
t_skip()  { SKIP=$((SKIP + 1)); printf '  SKIP  %s\n' "$*"; }
t_header() { printf '\n== %s ==\n' "$*"; }

# --- assertions ---
assert_eq() {
    # assert_eq <label> <expected> <actual>
    _lab="$1"; _exp="$2"; _act="$3"
    if [ "$_exp" = "$_act" ]; then
        t_pass "$_lab"
    else
        t_fail "$_lab (expected='$(_trunc "$_exp")' actual='$(_trunc "$_act")')"
    fi
}

assert_contains() {
    # assert_contains <label> <haystack> <needle>
    _lab="$1"; _hay="$2"; _ndl="$3"
    case "$_hay" in
        *"$_ndl"*) t_pass "$_lab" ;;
        *) t_fail "$_lab (missing '$(_trunc "$_ndl")' in '$(_trunc "$_hay")')" ;;
    esac
}

assert_not_contains() {
    # assert_not_contains <label> <haystack> <needle>
    _lab="$1"; _hay="$2"; _ndl="$3"
    case "$_hay" in
        *"$_ndl"*) t_fail "$_lab (unexpected '$(_trunc "$_ndl")')" ;;
        *) t_pass "$_lab" ;;
    esac
}

assert_exit() {
    # assert_exit <label> <expected_code> <command...>
    _lab="$1"; _exp="$2"; shift 2
    "$@" >/dev/null 2>&1
    _act=$?
    assert_eq "$_lab" "$_exp" "$_act"
}

assert_file_exists() {
    _lab="$1"; _path="$2"
    if [ -e "$_path" ]; then
        t_pass "$_lab"
    else
        t_fail "$_lab (missing $_path)"
    fi
}

assert_file_missing() {
    _lab="$1"; _path="$2"
    if [ -e "$_path" ]; then
        t_fail "$_lab (still exists: $_path)"
    else
        t_pass "$_lab"
    fi
}

_trunc() {
    # keep assertion noise small
    printf '%s' "$1" | tr '\n' ' ' | cut -c1-160
}

# --- isolation helpers ---
# Start a local HTTP channel serving REPO_ROOT/gitlab-nginx (+ .sha256).
# Sets: CI_HTTP_PID, CI_SCRIPT_URL, CI_CHANNEL_DIR, CI_PORT
# Caller must call ci_stop_channel on cleanup.
ci_start_channel() {
    CI_CHANNEL_DIR=$(mktemp -d "${TMPDIR:-/tmp}/gln-channel.XXXXXX")
    cp "${SCRIPT}" "${CI_CHANNEL_DIR}/gitlab-nginx"
    # Always derive companion from the bytes under test (not a possibly stale repo sidecar)
    sha256sum "${CI_CHANNEL_DIR}/gitlab-nginx" | awk '{print $1}' > "${CI_CHANNEL_DIR}/gitlab-nginx.sha256"

    CI_PORT=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')
    (
        cd "${CI_CHANNEL_DIR}" || exit 1
        exec python3 -m http.server "${CI_PORT}" --bind 127.0.0.1
    ) >/dev/null 2>&1 &
    CI_HTTP_PID=$!
    CI_SCRIPT_URL="http://127.0.0.1:${CI_PORT}/gitlab-nginx"

    # Wait until the server answers
    _i=0
    while [ "$_i" -lt 50 ]; do
        if curl -fsS "${CI_SCRIPT_URL}" >/dev/null 2>&1; then
            return 0
        fi
        sleep 0.1
        _i=$((_i + 1))
    done
    t_fail "local channel failed to start on port ${CI_PORT}"
    return 1
}

ci_stop_channel() {
    if [ -n "${CI_HTTP_PID:-}" ]; then
        kill "${CI_HTTP_PID}" 2>/dev/null || true
        wait "${CI_HTTP_PID}" 2>/dev/null || true
        CI_HTTP_PID=
    fi
    if [ -n "${CI_CHANNEL_DIR:-}" ] && [ -d "${CI_CHANNEL_DIR}" ]; then
        rm -rf "${CI_CHANNEL_DIR}"
        CI_CHANNEL_DIR=
    fi
}

# Isolated HOME + USER_BIN + GLOBAL_BIN for install tests.
# GLOBAL_BIN isolation is required so a host install under /usr/local/bin/${APP_NAME}
# does not make inst_is_installed() true during CI (shadows local channel tests).
# Sets CI_HOME, CI_USER_BIN, CI_GLOBAL_BIN.
ci_isolated_env() {
    CI_HOME=$(mktemp -d "${TMPDIR:-/tmp}/gln-home.XXXXXX")
    CI_USER_BIN="${CI_HOME}/.local/bin"
    CI_GLOBAL_BIN="${CI_HOME}/global-bin"
    mkdir -p "${CI_USER_BIN}" "${CI_GLOBAL_BIN}"
    export HOME="${CI_HOME}"
    export USER_BIN="${CI_USER_BIN}"
    export GLOBAL_BIN="${CI_GLOBAL_BIN}"
    # Prevent accidental use of developer install / real channel unless set later
    unset CHECKSUM 2>/dev/null || true
    # Prefer user path for non-root isolate (do not FORCE_GLOBAL)
    unset FORCE_GLOBAL 2>/dev/null || true
    unset FORCE_USER 2>/dev/null || true
}

ci_cleanup_env() {
    if [ -n "${CI_HOME:-}" ] && [ -d "${CI_HOME}" ]; then
        _gone="${CI_HOME}"
        CI_HOME=
        CI_USER_BIN=
        CI_GLOBAL_BIN=
        # The fixture was exported as HOME. A home-guard refuses to remove
        # the login home, so point HOME back at the real account first.
        if [ "${HOME:-}" = "${_gone}" ]; then
            unset HOME
            if command -v getent >/dev/null 2>&1; then
                HOME=$(getent passwd "$(id -un 2>/dev/null || echo "")" 2>/dev/null | cut -d: -f6)
            fi
            if [ -n "${HOME:-}" ] && [ -d "${HOME}" ]; then
                export HOME
            else
                unset HOME
            fi
        fi
        rm -rf "${_gone}"
        unset _gone
    fi
    unset GLOBAL_BIN 2>/dev/null || true
}

# Run product under isolated env; args are script argv after script path.
# Usage: ci_run [env assignments already exported] -- args...
# Actually simpler: just invoke "$SCRIPT" with exported vars.
ci_strip_ansi() {
    _esc=$(printf '\033')
    printf '%s' "$1" | sed "s/${_esc}\\[[0-9;]*m//g"
}

ci_run() {
    sh "${SCRIPT}" "$@"
}

# Run the ship unit on a PTY (stdin and stdout are terminals). Writes PTY_IN
# (default "9") after a short pause, then returns combined output.
# Requires python3. Example: _out=$(PTY_IN=9 ci_pty_run menu)
ci_pty_run() {
    PTY_IN="${PTY_IN:-9}" python3 - "${SCRIPT}" "$@" <<'PY'
import os, pty, select, signal, sys, time
script = sys.argv[1]
cmd = sys.argv[2:]
raw = os.environ.get("PTY_IN", "9")
if not raw.endswith("\n"):
    raw += "\n"
payload = raw.encode()
pid, fd = pty.fork()
if pid == 0:
    os.execv("/bin/sh", ["sh", script] + cmd)
time.sleep(0.2)
try:
    os.write(fd, payload)
except OSError:
    pass
out = bytearray()
end = time.time() + 6
while time.time() < end:
    r, _, _ = select.select([fd], [], [], 0.2)
    if fd in r:
        try:
            chunk = os.read(fd, 4096)
        except OSError:
            break
        if not chunk:
            break
        out += chunk
    wpid, _st = os.waitpid(pid, os.WNOHANG)
    if wpid:
        break
else:
    try:
        os.kill(pid, signal.SIGTERM)
        time.sleep(0.2)
        os.kill(pid, signal.SIGKILL)
    except OSError:
        pass
try:
    os.waitpid(pid, 0)
except ChildProcessError:
    pass
sys.stdout.buffer.write(out.replace(b"\r\n", b"\n").replace(b"\r", b"\n"))
PY
}

# Capture stdout/stderr/exit of a command into files + vars.
# ci_capture <stdout_file> <stderr_file> -- <cmd...>
# Sets CI_EXIT.
ci_capture() {
    _out="$1"; _err="$2"; shift 2
    if [ "$1" = "--" ]; then shift; fi
    "$@" >"$_out" 2>"$_err"
    CI_EXIT=$?
}

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        t_fail "required command missing: $1"
        return 1
    fi
    return 0
}
