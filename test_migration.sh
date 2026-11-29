#!/usr/bin/env bash

set -uo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
NOTEBOOK="${1:-02_numpy_pandas.ipynb}"
LOG_FILE="${2:-$ROOT/test-results/migration-$(date +%Y%m%d-%H%M%S).log}"
PYTHON="$ROOT/.venv/bin/python"
FAILURES=0

if [[ "$LOG_FILE" != /* ]]; then
    LOG_FILE="$ROOT/$LOG_FILE"
fi

mkdir -p -- "$(dirname -- "$LOG_FILE")"
exec > >(tee "$LOG_FILE") 2>&1

cd "$ROOT"
printf 'Migration test started: %s\n' "$(date --iso-8601=seconds)"
printf 'Repository: %s\nNotebook: %s\nLog: %s\n\n' "$ROOT" "$NOTEBOOK" "$LOG_FILE"

if [[ ! -f "$NOTEBOOK" ]]; then
    printf 'ERROR: Notebook not found: %s\n' "$NOTEBOOK"
    exit 2
fi

check_python_environment() {
    if [[ ! -x "$PYTHON" ]]; then
        printf 'ERROR: Project Python not found at %s\n' "$PYTHON"
        return 1
    fi

    "$PYTHON" -c '
import sys
from pathlib import Path

expected = Path(sys.argv[1]).resolve()
actual = Path(sys.prefix).resolve()
print(f"Python: {sys.version.split()[0]}")
print(f"Environment: {actual}")
if actual != expected:
    print(f"ERROR: Expected environment {expected}")
    raise SystemExit(1)
' "$ROOT/.venv"
}

check_imports() {
    "$PYTHON" -c '
import jupyterlab, numpy, pandas, matplotlib, seaborn, sklearn, scipy
print("Core imports: OK")
'
}

execute_notebook() {
    local output_dir
    local output_name
    output_dir="$(mktemp -d "${TMPDIR:-/tmp}/python-guide-notebook.XXXXXX")" || return 1
    output_name="$(basename "${NOTEBOOK%.ipynb}").executed.ipynb"

    "$ROOT/.venv/bin/jupyter" nbconvert --to notebook --execute "$NOTEBOOK" \
        --output "$output_name" \
        --output-dir "$output_dir" \
        --ExecutePreprocessor.timeout=120
    local result=$?
    rm -rf -- "$output_dir"
    return "$result"
}

run_check() {
    local name="$1"
    shift

    printf '==> %s\n' "$name"
    if "$@"; then
        printf 'PASS: %s\n\n' "$name"
    else
        local result=$?
        printf 'FAIL: %s (exit %s)\n\n' "$name" "$result"
        FAILURES=$((FAILURES + 1))
    fi
}

run_check "Project Python environment" check_python_environment
run_check "Package dependency consistency" "$PYTHON" -m pip check
run_check "Core package imports" check_imports
run_check "Notebook execution: $NOTEBOOK" execute_notebook

printf 'Migration test finished: %s\n' "$(date --iso-8601=seconds)"
if (( FAILURES > 0 )); then
    printf 'RESULT: FAIL (%s check(s) failed)\n' "$FAILURES"
    exit 1
fi

printf 'RESULT: PASS (all checks passed)\n'
