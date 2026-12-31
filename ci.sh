#!/bin/sh
# Checks the package: format, types, tests, examples and memory.
# `LIYANA` names the compiler. Without it, this is `liyana`.
set -eu
cd "$(dirname "$0")"
LIYANA="${LIYANA:-liyana}"

"$LIYANA" fmt . --check
"$LIYANA" check .
"$LIYANA" test .
for example in examples/*.liy; do
    echo "run $example"
    "$LIYANA" run "$example" --check-leaks
done
# These use up all tasks, or make and lose many pools.
echo "run tests/programs/many_calls.liy"
"$LIYANA" run tests/programs/many_calls.liy --check-leaks
echo "run tests/programs/no_task.liy"
LIYANA_RT_LIMIT_CONC_TASKS=1 "$LIYANA" run tests/programs/no_task.liy --check-leaks
