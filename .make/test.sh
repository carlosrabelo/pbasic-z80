#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

# 1. Source tracking check: every .asm / .inc in src/ must be listed in .make/build.sh
if [[ -d src ]]; then
    for f in src/*.asm src/*.inc; do
        if [[ -f "$f" ]]; then
            if ! grep -q "$f" .make/build.sh; then
                echo "Error: $f is not listed in .make/build.sh" >&2
                exit 1
            fi
        fi
    done
fi

echo "Source tracking check passed."

# 2. Public symbol verification
MANDATORY_SYMBOLS=(
    main
    INCHAR
    OUTCHAR
    READ_LINE
    PRINT_STR
    PRINT_TOKENS
    PROG_INIT
    LINE_FIND
    LINE_STORE
    MEM_OPEN_HOLE
    MEM_CLOSE_HOLE
    MEM_PROG_LIMIT
    VAR_INIT
    VAR_GET
    VAR_SET
    MUL16
    DIV16
    MOD16
    TOKENIZE
    MATCH_KEYWORD
    EVAL_EXPR
    EVAL_FACTOR
    EVAL_TERM
    EVAL_COND
    REPL_DISPATCH
    DO_PRINT
    DO_LET
    DO_NEW
    DO_REM
    DO_FREE
    DO_RUN
    DO_END
    DO_EXIT
    DO_GOTO
    DO_GOSUB
    DO_RETURN
    DO_IF
    DO_INPUT
)

for sym in "${MANDATORY_SYMBOLS[@]}"; do
    if ! grep -Eq "^[[:space:]]*${sym}[:[:space:]]" src/*.asm src/*.inc; then
        echo "Error: Mandatory symbol '$sym' not found in src/" >&2
        exit 1
    fi
done

echo "Public symbol verification passed (${#MANDATORY_SYMBOLS[@]} symbols checked)."

# 3. Check build
./.make/build.sh
echo "Build succeeded."

# 4. Simulator tests when a Mojave CLI is available
SIM=""
if command -v mojave >/dev/null 2>&1; then
    SIM="mojave"
elif command -v mojave-tty >/dev/null 2>&1; then
    SIM="mojave-tty"
fi

run_demo_test() {
    local file="$1"
    shift
    local output
    output=$("$SIM" --machine z80 --load-bin bin/pbasic.bin < "$file" 2>&1 || true)
    for expected in "$@"; do
        if ! echo "$output" | grep -q -- "$expected"; then
            echo "Regression test failed for $file: '$expected' not found in simulator output" >&2
            echo "$output"
            exit 1
        fi
    done
    echo "Regression test passed for $file."
}

if [[ -n "$SIM" ]]; then
    if [[ -f demos/99_test.bas ]]; then
        echo "Running simulator regression test..."
        run_demo_test demos/99_test.bas \
            "--- TEST COMPLETE ---" \
            "IN SUBROUTINE!" \
            "ABS OF -15 IS: 15" \
            "NEG FIFTEEN IS: -15" \
            "INPUT VALUE: 42"
    fi

    if [[ -f demos/01_hello.bas ]]; then
        echo "Running hello demo regression test..."
        run_demo_test demos/01_hello.bas \
            "HELLO FROM PBASIC Z80!" \
            "COUNT: 5" \
            "DONE COUNTING!"
    fi

    if [[ -f demos/02_math.bas ]]; then
        echo "Running math demo regression test..."
        run_demo_test demos/02_math.bas \
            "A = 1000, B = 250" \
            "A + B = 1250" \
            "100 / 7 = 14" \
            "100 % 7 = 2" \
            "32-BIT SUM (50000 + 50000): 100000"
    fi
fi

echo "All checks passed."
