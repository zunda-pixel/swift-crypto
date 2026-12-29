// swift-tools-version:6.5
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

import PackageDescription

// A program instead of a test target, because neither XCTest nor Swift Testing supports Embedded Swift.
let package = Package(
    name: "EmbeddedTests",
    platforms: [
        .macOS(.v26)
    ],
    dependencies: [
        .package(name: "swift-crypto", path: "..")
    ],
    targets: [
        .executableTarget(
            name: "EmbeddedTests",
            dependencies: [
                .product(name: "Crypto", package: "swift-crypto"),
                .product(name: "CryptoExtras", package: "swift-crypto"),
            ]
        )
    ]
)
