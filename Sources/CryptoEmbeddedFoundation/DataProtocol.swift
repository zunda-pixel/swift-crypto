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

/// A collection of bytes that consists of one or more contiguous regions.
public protocol DataProtocol: RandomAccessCollection where Element == UInt8, SubSequence: DataProtocol {
    /// The type of the collection of contiguous regions.
    associatedtype Regions: BidirectionalCollection
    where Regions.Element: DataProtocol & ContiguousBytes, Regions.Element.SubSequence: ContiguousBytes

    /// The contiguous regions that make up these bytes, in order.
    var regions: Regions { get }
}

/// A collection of bytes that can be changed.
public protocol MutableDataProtocol: DataProtocol, MutableCollection, RangeReplaceableCollection {
    /// Replaces the bytes at the given positions with zeros.
    mutating func resetBytes<R: RangeExpression>(in range: R) where R.Bound == Index
}

extension MutableDataProtocol {
    public mutating func resetBytes<R: RangeExpression>(in range: R) where R.Bound == Index {
        let range = range.relative(to: self)
        var index = range.lowerBound
        while index < range.upperBound {
            self[index] = 0
            self.formIndex(after: &index)
        }
    }
}

extension DataProtocol {
    /// Copies the first bytes to the given buffer, and returns the number of bytes copied.
    @discardableResult
    public func copyBytes(to pointer: UnsafeMutableRawBufferPointer) -> Int {
        var offset = 0
        for region in self.regions {
            region.withUnsafeBytes { buffer in
                let count = Swift.min(buffer.count, pointer.count - offset)
                guard count > 0 else { return }
                UnsafeMutableRawBufferPointer(rebasing: pointer[offset..<(offset + count)])
                    .copyMemory(from: UnsafeRawBufferPointer(rebasing: buffer[..<count]))
                offset += count
            }
        }
        return offset
    }

    /// Copies the first bytes to the given buffer, and returns the number of bytes copied.
    @discardableResult
    public func copyBytes(to pointer: UnsafeMutableBufferPointer<UInt8>) -> Int {
        self.copyBytes(to: UnsafeMutableRawBufferPointer(pointer))
    }
}

extension Array: DataProtocol where Element == UInt8 {
    public var regions: CollectionOfOne<[UInt8]> { CollectionOfOne(self) }
}

extension Array: MutableDataProtocol where Element == UInt8 {}

extension ArraySlice: DataProtocol where Element == UInt8 {
    public var regions: CollectionOfOne<ArraySlice<UInt8>> { CollectionOfOne(self) }
}

extension ArraySlice: MutableDataProtocol where Element == UInt8 {}

extension ContiguousArray: DataProtocol where Element == UInt8 {
    public var regions: CollectionOfOne<ContiguousArray<UInt8>> { CollectionOfOne(self) }
}

extension ContiguousArray: MutableDataProtocol where Element == UInt8 {}

extension UnsafeRawBufferPointer: DataProtocol {
    public var regions: CollectionOfOne<UnsafeRawBufferPointer> { CollectionOfOne(self) }
}

extension UnsafeMutableRawBufferPointer: DataProtocol {
    public var regions: CollectionOfOne<UnsafeRawBufferPointer> { CollectionOfOne(UnsafeRawBufferPointer(self)) }
}

extension UnsafeBufferPointer: DataProtocol where Element == UInt8 {
    public var regions: CollectionOfOne<UnsafeRawBufferPointer> { CollectionOfOne(UnsafeRawBufferPointer(self)) }
}

extension UnsafeMutableBufferPointer: DataProtocol where Element == UInt8 {
    public var regions: CollectionOfOne<UnsafeRawBufferPointer> { CollectionOfOne(UnsafeRawBufferPointer(self)) }
}

extension EmptyCollection: DataProtocol where Element == UInt8 {
    public var regions: EmptyCollection<Data> { EmptyCollection<Data>() }
}

extension CollectionOfOne: DataProtocol where Element == UInt8 {
    public var regions: CollectionOfOne<Data> { CollectionOfOne<Data>(Data(self)) }
}

extension Repeated: DataProtocol where Element == UInt8 {
    public var regions: CollectionOfOne<Data> { CollectionOfOne(Data(self)) }
}

extension Slice: DataProtocol where Base: DataProtocol {
    public var regions: CollectionOfOne<Data> { CollectionOfOne(Data(self)) }
}

#endif  // hasFeature(Embedded)
