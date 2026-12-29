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

// Embedded Swift has no Foundation. This module declares the few Foundation types that the API of this package is made
// of, with the same names and behaviour, so that code using this package stays the same on every platform.
//
// Everything here is compiled for Embedded Swift only: elsewhere the package uses Foundation's own types.
#if hasFeature(Embedded)

/// A type whose bytes can be accessed as one contiguous buffer.
///
/// Unlike the protocol of the same name in Foundation, ``withUnsafeBytes(_:)`` uses typed throws, because an untyped
/// `rethrows` requirement is not available to generic code in Embedded Swift.
public protocol ContiguousBytes {
    /// Calls the given closure with the contents of the underlying storage.
    ///
    /// - Parameter body: A closure that receives the bytes. The buffer is valid only while the closure runs.
    func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R
}

// The standard library has methods of the same name on some of these types. `@_disfavoredOverload` keeps calls to them
// unambiguous in every module that imports this one.

extension Array: ContiguousBytes where Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try self.withUnsafeBufferPointer { (buffer) throws(E) -> R in
            try body(UnsafeRawBufferPointer(buffer))
        }
    }
}

extension ArraySlice: ContiguousBytes where Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try self.withUnsafeBufferPointer { (buffer) throws(E) -> R in
            try body(UnsafeRawBufferPointer(buffer))
        }
    }
}

extension ContiguousArray: ContiguousBytes where Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try self.withUnsafeBufferPointer { (buffer) throws(E) -> R in
            try body(UnsafeRawBufferPointer(buffer))
        }
    }
}

extension UnsafeRawBufferPointer: ContiguousBytes {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try body(self)
    }
}

extension UnsafeMutableRawBufferPointer: ContiguousBytes {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try body(UnsafeRawBufferPointer(self))
    }
}

extension UnsafeBufferPointer: ContiguousBytes where Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try body(UnsafeRawBufferPointer(self))
    }
}

extension UnsafeMutableBufferPointer: ContiguousBytes where Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try body(UnsafeRawBufferPointer(self))
    }
}

extension EmptyCollection: ContiguousBytes where Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try body(UnsafeRawBufferPointer(start: nil, count: 0))
    }
}

extension CollectionOfOne: ContiguousBytes where Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try Swift.withUnsafeBytes(of: self[0]) { (buffer) throws(E) -> R in
            try body(buffer)
        }
    }
}

extension Slice: ContiguousBytes where Base: ContiguousBytes, Base.Element == UInt8 {
    @_disfavoredOverload
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        let lowerBound = self.base.distance(from: self.base.startIndex, to: self.startIndex)
        let count = self.count
        return try self.base.withUnsafeBytes { (buffer) throws(E) -> R in
            try body(UnsafeRawBufferPointer(rebasing: buffer[lowerBound..<(lowerBound + count)]))
        }
    }
}

#endif  // hasFeature(Embedded)
