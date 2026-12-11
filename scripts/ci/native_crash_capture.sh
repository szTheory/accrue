#!/usr/bin/env bash
#
# native_crash_capture.sh
#
# Make a native crash (a segfault in the BEAM or in a NIF) leave evidence on a
# GitHub-hosted runner. Without this a crash shows only
#   "Segmentation fault (core dumped) mix test"
# with no clue which native library faulted.
#
# Usage (see .github/workflows/ci.yml, "Accrue portal test"):
#   bash scripts/ci/native_crash_capture.sh arm      # before the test command
#   ulimit -c unlimited                              # same shell as the test command
#   mix test ...
#   bash scripts/ci/native_crash_capture.sh report   # in an `if: failure()` step
#   bash scripts/ci/native_crash_capture.sh --self-test
#
# Contract:
#   - arm points kernel.core_pattern at ACCRUE_CORE_DIR (default /tmp/accrue-cores).
#     `ulimit -c` is per-shell, so the caller must raise it in the shell that
#     runs the tests; arm cannot do it for them.
#   - report is diagnostic only: it always exits 0 so it can never turn a green
#     job red or mask the real failure. It prints a bounded gdb backtrace and
#     the loaded shared libraries for each core it finds, or says none was found.
#   - --self-test crashes a throwaway process on purpose and fails unless
#     report finds the core and prints a backtrace. A report that finds nothing
#     proves nothing until it has been shown to find something.

set -uo pipefail

core_dir="${ACCRUE_CORE_DIR:-/tmp/accrue-cores}"

arm() {
  mkdir -p "$core_dir" && chmod 1777 "$core_dir"
  if ! sudo -n sysctl -qw "kernel.core_pattern=$core_dir/core.%e.%p" 2>/dev/null; then
    echo "native_crash_capture: could not set kernel.core_pattern (no passwordless sudo); crash evidence will be missing" >&2
  fi
}

report() {
  shopt -s nullglob
  local cores=("$core_dir"/core.*)
  if [ "${#cores[@]}" -eq 0 ]; then
    echo "native_crash_capture: no core file found in $core_dir"
    echo "kernel.core_pattern=$(cat /proc/sys/kernel/core_pattern 2>/dev/null || echo unknown)"
    return 0
  fi

  if ! command -v gdb >/dev/null 2>&1; then
    { sudo -n apt-get update -qq && sudo -n apt-get install -y -qq gdb; } >/tmp/accrue-gdb-install.log 2>&1 \
      || { echo "native_crash_capture: gdb install failed, listing cores only:"; tail -n 5 /tmp/accrue-gdb-install.log; }
  fi

  local core
  for core in "${cores[@]}"; do
    echo "==== core: $core ($(stat -c %s "$core" 2>/dev/null || echo '?') bytes)"
    if command -v gdb >/dev/null 2>&1; then
      gdb -batch -nx -c "$core" \
        -ex "bt 40" \
        -ex "info sharedlibrary" 2>&1 | head -n 160
    fi
  done
  return 0
}

self_test() {
  local tmp out
  tmp="$(mktemp -d)"
  core_dir="$tmp/cores"
  arm
  (
    ulimit -c unlimited
    sh -c 'kill -SEGV $$' 2>/dev/null
  )
  out="$(report)"
  printf '%s\n' "$out"
  rm -rf "$tmp"
  if ! grep -q "^==== core:" <<<"$out"; then
    echo "native_crash_capture self-test FAILED: deliberate crash left no core file" >&2
    return 1
  fi
  if ! grep -q "^#0" <<<"$out"; then
    echo "native_crash_capture self-test FAILED: core found but no backtrace was printed" >&2
    return 1
  fi
  echo "native_crash_capture self-test passed"
}

case "${1:-}" in
  arm) arm ;;
  report) report ;;
  --self-test) self_test ;;
  *)
    echo "usage: native_crash_capture.sh arm | report | --self-test" >&2
    exit 2
    ;;
esac
