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

/// A buffer of bytes.
///
/// This type has the parts of Foundation's `Data` that make sense without a file system or `Codable`. As with
/// Foundation's type, a slice is a `Data` too and keeps the indices of the collection that it was made from.
public struct Data: Hashable, Sendable {
    public typealias Index = Int
    public typealias Indices = Range<Int>

    @usableFromInline
    var storage: ArraySlice<UInt8>

    @inlinable
    init(storage: ArraySlice<UInt8>) {
        self.storage = storage
    }

    /// Creates an empty buffer.
    @inlinable
    public init() {
        self.storage = []
    }

    /// Creates an empty buffer with space for the given number of bytes.
    @inlinable
    public init(capacity: Int) {
        self.storage = []
        self.storage.reserveCapacity(capacity)
    }

    /// Creates a buffer of zeros.
    @inlinable
    public init(count: Int) {
        self.storage = ArraySlice(repeating: 0, count: count)
    }

    /// Creates a buffer with a copy of the given bytes.
    @inlinable
    public init(bytes: UnsafeRawPointer, count: Int) {
        self.init(UnsafeRawBufferPointer(start: bytes, count: count))
    }

    /// Creates a buffer with a copy of the memory of the given elements.
    @inlinable
    public init<SourceType>(buffer: UnsafeBufferPointer<SourceType>) {
        self.init(UnsafeRawBufferPointer(buffer))
    }

    /// Creates a buffer with a copy of the memory of the given elements.
    @inlinable
    public init<SourceType>(buffer: UnsafeMutableBufferPointer<SourceType>) {
        self.init(UnsafeRawBufferPointer(buffer))
    }

    /// Creates a buffer from the given bytes.
    @inlinable
    public init(_ elements: [UInt8]) {
        self.storage = elements[...]
    }

    /// Creates a buffer from the given bytes, with indices that start at zero.
    @inlinable
    public init(_ elements: ArraySlice<UInt8>) {
        self.storage = Array(elements)[...]
    }

    /// Creates a buffer from the given bytes, with indices that start at zero.
    @inlinable
    public init(_ elements: Data) {
        self.storage = elements.storage.startIndex == 0 ? elements.storage : Array(elements.storage)[...]
    }

    @inlinable
    public static func == (lhs: Data, rhs: Data) -> Bool {
        lhs.storage == rhs.storage
    }

    @inlinable
    public func hash(into hasher: inout Hasher) {
        self.withUnsafeBytes { hasher.combine(bytes: $0) }
    }
}

extension Data: RandomAccessCollection, MutableCollection, RangeReplaceableCollection {
    @inlinable
    public var startIndex: Int { self.storage.startIndex }

    @inlinable
    public var endIndex: Int { self.storage.endIndex }

    /// The number of bytes. Setting it removes bytes at the end, or adds zeros there.
    @inlinable
    public var count: Int {
        get { self.storage.count }
        set {
            let difference = newValue - self.storage.count
            if difference >= 0 {
                self.storage.append(contentsOf: repeatElement(0, count: difference))
            } else {
                self.storage.removeLast(-difference)
            }
        }
    }

    @inlinable
    public func index(after index: Int) -> Int { index + 1 }

    @inlinable
    public func index(before index: Int) -> Int { index - 1 }

    @inlinable
    public subscript(index: Int) -> UInt8 {
        get { self.storage[index] }
        set { self.storage[index] = newValue }
    }

    @inlinable
    public subscript(bounds: Range<Int>) -> Data {
        get { Data(storage: self.storage[bounds]) }
        set { self.replaceSubrange(bounds, with: newValue) }
    }

    @inlinable
    public init<S: Sequence>(_ elements: S) where S.Element == UInt8 {
        self.storage = Array(elements)[...]
    }

    @inlinable
    public init(repeating repeatedValue: UInt8, count: Int) {
        self.storage = ArraySlice(repeating: repeatedValue, count: count)
    }

    @inlinable
    public mutating func reserveCapacity(_ minimumCapacity: Int) {
        self.storage.reserveCapacity(minimumCapacity)
    }

    @inlinable
    public mutating func replaceSubrange<C: Collection>(_ subrange: Range<Int>, with newElements: C)
    where C.Element == UInt8 {
        self.storage.replaceSubrange(subrange, with: newElements)
    }

    @inlinable
    public mutating func append(_ newElement: UInt8) {
        self.storage.append(newElement)
    }

    @inlinable
    public mutating func append(contentsOf newElements: some Sequence<UInt8>) {
        self.storage.append(contentsOf: newElements)
    }

    /// Appends the given bytes.
    @inlinable
    public mutating func append(_ other: Data) {
        self.storage.append(contentsOf: other.storage)
    }

    /// Appends the given bytes.
    @inlinable
    public mutating func append(_ bytes: UnsafePointer<UInt8>, count: Int) {
        self.storage.append(contentsOf: UnsafeBufferPointer(start: bytes, count: count))
    }

    @inlinable
    public func withContiguousStorageIfAvailable<R>(
        _ body: (UnsafeBufferPointer<UInt8>) throws -> R
    ) rethrows -> R? {
        try self.storage.withContiguousStorageIfAvailable(body)
    }

    /// A copy of the given range, with indices that start at zero.
    @inlinable
    public func subdata(in range: Range<Int>) -> Data {
        Data(self.storage[range])
    }
}

extension Data: ContiguousBytes, MutableDataProtocol {
    @inlinable
    public var regions: CollectionOfOne<Data> { CollectionOfOne(self) }

    @inlinable
    public func withUnsafeBytes<R, E: Error>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R {
        try self.storage.withUnsafeBufferPointer { (buffer) throws(E) -> R in
            try body(UnsafeRawBufferPointer(buffer))
        }
    }

    /// Calls the given closure with the contents of the buffer, which the closure can change.
    @inlinable
    public mutating func withUnsafeMutableBytes<R, E: Error>(
        _ body: (UnsafeMutableRawBufferPointer) throws(E) -> R
    ) throws(E) -> R {
        try self.storage.withUnsafeMutableBufferPointer { (buffer) throws(E) -> R in
            try body(UnsafeMutableRawBufferPointer(buffer))
        }
    }

    /// The bytes of the buffer.
    @inlinable
    public var span: Span<UInt8> {
        @_lifetime(borrow self)
        get { self.storage.span }
    }

    /// The bytes of the buffer.
    @inlinable
    public var bytes: RawSpan {
        @_lifetime(borrow self)
        get { self.storage.span.bytes }
    }

    /// The bytes of the buffer, which can be changed.
    @inlinable
    public var mutableSpan: MutableSpan<UInt8> {
        @_lifetime(&self)
        mutating get { self.storage.mutableSpan }
    }

    /// The bytes of the buffer, which can be changed.
    @inlinable
    public var mutableBytes: MutableRawSpan {
        @_lifetime(&self)
        mutating get {
            // The buffer stays where it is until the next mutation, which the lifetime of the span rules out.
            let buffer = self.storage.withUnsafeMutableBytes { $0 }
            let bytes = MutableRawSpan(_unsafeBytes: buffer)
            return _overrideLifetime(bytes, mutating: &self)
        }
    }
}

extension Data: CustomStringConvertible, CustomDebugStringConvertible {
    /// The number of bytes, but not the bytes themselves.
    public var description: String {
        self.count == 1 ? "1 byte" : "\(self.count) bytes"
    }

    public var debugDescription: String { self.description }
}

#endif  // hasFeature(Embedded)
