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

#if hasFeature(Embedded)
// Embedded Swift has no Foundation for callers to import, so `Data`, `DataProtocol` and `ContiguousBytes`, which the API
// of this module is made of, come with this module.
@_exported public import CryptoEmbeddedFoundation
#endif
