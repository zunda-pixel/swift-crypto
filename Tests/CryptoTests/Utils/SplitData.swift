//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftCrypto open source project
//
// Copyright (c) 2019-2020 Apple Inc. and the SwiftCrypto project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftCrypto project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
#if canImport(Dispatch)
import Dispatch
#else
/// Stands in for the discontiguous data of Dispatch on platforms without it, such as WASI.
struct DispatchData: RandomAccessCollection, DataProtocol {
    static let empty = DispatchData(regions: [])

    private(set) var regions: [Data]

    private init(regions: [Data]) {
        self.regions = regions
    }

    init(bytes: UnsafeRawBufferPointer) {
        self.regions = bytes.isEmpty ? [] : [Data(bytes)]
    }

    mutating func append(_ other: DispatchData) {
        self.regions.append(contentsOf: other.regions)
    }

    var startIndex: Int { 0 }
    var endIndex: Int { self.regions.reduce(0) { $0 + $1.count } }

    subscript(index: Int) -> UInt8 {
        var offset = index
        for region in self.regions {
            if offset < region.count { return region[region.startIndex + offset] }
            offset -= region.count
        }
        preconditionFailure("Index out of range")
    }
}
#endif

// A testing utility that creates one contiguous and one discontiguous representation of the given Data.
extension Array where Element == UInt8 {
    func asDataProtocols() -> (contiguous: Data, discontiguous: DispatchData) {
        guard self.count > 0 else {
            // We can't really have discontiguous options here, so we just return empty versions
            // of both.
            return (Data(), DispatchData.empty)
        }

        let contiguous = Data(self)
        let discontiguous: DispatchData = self.withUnsafeBytes { bytesPointer in
            let pivot = bytesPointer.count / 2
            var data = DispatchData.empty
            data.append(DispatchData(bytes: UnsafeRawBufferPointer(rebasing: bytesPointer[..<pivot])))
            data.append(DispatchData(bytes: UnsafeRawBufferPointer(rebasing: bytesPointer[pivot...])))
            return data
        }

        return (contiguous: contiguous, discontiguous: discontiguous)
    }
}
