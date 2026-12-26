#!/bin/sh
# Checks the package: format, types, tests, examples and memory.
# `AIC` names the compiler. Without it, this is `aic`.
set -eu
cd "$(dirname "$0")"
AIC="${AIC:-aic}"

"$AIC" fmt . --check
"$AIC" check .
"$AIC" test .
for example in examples/*.aic; do
    echo "run $example"
    "$AIC" run "$example" --check-leaks
done
# These use up all tasks, or make and lose many pools.
echo "run tests/programs/many_calls.aic"
"$AIC" run tests/programs/many_calls.aic --check-leaks
echo "run tests/programs/no_task.aic"
AIC_RT_LIMIT_CONC_TASKS=1 "$AIC" run tests/programs/no_task.aic --check-leaks
