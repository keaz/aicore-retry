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
