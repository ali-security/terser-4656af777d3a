#!/bin/bash

set -exuo pipefail

workdir=$(pwd)
# for tests that need terser-under-test path and @terser/require-terser
export TERSER_PATH="$workdir"

# build terser
npm run build -- --configTest

# grab the functional tests, pinned to the commit that was HEAD when terser 4.8.1 was released
# (HEAD later moved to tests for node 16 / terser 5)
rm -rf terser-functional-tests
git clone https://github.com/terser/terser-functional-tests terser-functional-tests
cd terser-functional-tests
git checkout 7e44745883a4c4f6f739aa7fc414468b6f3898a8

# install packages and link terser in (can't npm link .., it crashes)
npm ci
(cd node_modules && rm -rf terser && ln -s ../.. terser)

npm t

# Skip report: the React suite (jest) vendored in terser-functional-tests ships these
# tests disabled with xit/it.skip upstream in React itself; they are not terser tests.
set +x
echo "=== Skipped tests (React's own xit/it.skip in the vendored react tree) ==="
grep -rnE "^\s*(xit|it\.skip|xdescribe|describe\.skip|test\.skip|xtest)\(" react/packages --include=*.js \
    | grep __tests__ \
    | sed -E "s/^([^:]+):[0-9]+:\s*(xit|it\.skip|xdescribe|describe\.skip|test\.skip|xtest)\((['\"\`])(.*)\3.*$/SKIPPED: \1 :: \4 (reason: disabled upstream in React with \2)/"
