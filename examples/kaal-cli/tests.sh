#!/usr/bin/env bash
# Smoke tests for the kaal CLI: one line of output per command, plus the
# facet exit status for bad arguments.
set -uo pipefail
cd "$(dirname "$0")"

failed=0

check() {
    local want="$1"
    shift
    local got
    got=$("$@" 2>&1)
    if [ "$got" != "$want" ]; then
        printf 'FAIL %s\n  got:  %s\n  want: %s\n' "$*" "$got" "$want"
        failed=1
    else
        printf 'ok   %s -> %s\n' "$*" "$got"
    fi
}

check "2024-02-29 (Thursday)
day number 19782, ISO 2024-W9-4" ./run.sh date 2024-02-29
check "2024-02-29" ./run.sh add-days 2024-02-28 1
check "2024-02-29" ./run.sh add-months 2024-01-31 1
check "2023-11-14 22:13:20.500 UTC
rfc3339 2023-11-14T22:13:20.500Z, weekday 2" ./run.sh at 2023-11-14T22:13:20.5Z
check "2023-11-15T22:13:20Z" ./run.sh ts-add-days 2023-11-14T22:13:20Z 1
check "2024-01-14T22:13:20Z" ./run.sh ts-add-months 2023-11-14T22:13:20Z 2
check "93600000 ms" ./run.sh span P1DT2H
check "PT1H30M" ./run.sh span-format 5400000
check "kaal 0.1.1" ./run.sh --version

# Bad arguments exit 2 (facet's contract), and still say why.
if ./run.sh date nope >/dev/null 2>&1; then
    echo "FAIL bad date exited 0"
    failed=1
else
    status=$?
    if [ "$status" -eq 2 ]; then
        echo "ok   bad date exits 2"
    else
        echo "FAIL bad date exits $status, want 2"
        failed=1
    fi
fi

if ./run.sh >/dev/null 2>&1; then
    echo "FAIL no subcommand exited 0"
    failed=1
else
    echo "ok   no subcommand exits non-zero"
fi

if [ "$failed" -ne 0 ]; then
    exit 1
fi
echo "all kaal-cli tests passed"
