#!/bin/bash
##===----------------------------------------------------------------------===##
##
## This source file is part of the SwiftCrypto open source project
##
## Copyright (c) 2026 Apple Inc. and the SwiftCrypto project authors
## Licensed under Apache License v2.0
##
## See LICENSE.txt for license information
## See CONTRIBUTORS.txt for the list of SwiftCrypto project authors
##
## SPDX-License-Identifier: Apache-2.0
##
##===----------------------------------------------------------------------===##

# Builds the tests for WASI and runs them in Node.js.
#
# Usage: run-wasm-tests.sh <Swift SDK> [additional arguments of swift build]
#
# Node.js and not WasmKit, which comes with the toolchain, because an interpreter needs very long for the test vectors
# of PBKDF2 and scrypt.
set -eu

sdk="$1"
shift

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here/.."

set -- --swift-sdk "$sdk" -c release -Xswiftc -enable-testing "$@"
swift build --build-tests "$@"
products="$(swift build "$@" --show-bin-path)"

for tests in CXKCPTests CryptoBoringWrapperTests CryptoTests CryptoExtrasTests; do
    node --no-warnings "$here/run-wasm.mjs" "$products/$tests-test-runner.wasm"
done
