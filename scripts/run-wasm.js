//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftCrypto open source project
//
// Copyright (c) 2026 Apple Inc. and the SwiftCrypto project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftCrypto project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

// Runs a WASI program, which may read the files of the host, as the tests do for their vectors.
//
// Usage: node run-wasm.js <program> [arguments]
//
// Needs Node.js 24. Node.js 22 crashes now and then while it optimizes a running Wasm program.

const { readFile } = require("node:fs/promises");
const { WASI } = require("node:wasi");

async function run(program, programArguments) {
  const wasi = new WASI({
    version: "preview1",
    args: [program, ...programArguments],
    preopens: { "/": "/" },
    returnOnExit: true,
  });
  const module = await WebAssembly.compile(await readFile(program));
  const instance = await WebAssembly.instantiate(module, wasi.getImportObject());
  process.exitCode = wasi.start(instance);
}

if (Number(process.versions.node.split(".")[0]) < 24) {
  console.error("run-wasm.js needs Node.js 24 or later.");
  process.exit(1);
}

const [program, ...programArguments] = process.argv.slice(2);
run(program, programArguments);
