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

// Base64 (RFC 4648, section 4), with the names that Foundation uses. PEM documents hold private keys, so neither
// direction looks bytes up in a table or branches on their values: both would show in the timing.
extension Data {
    /// Creates a buffer from a Base64 string, or returns `nil` if the string is not valid Base64 with padding.
    public init?(base64Encoded base64String: String) {
        self.init(base64Encoded: Data(base64String.utf8))
    }

    /// Creates a buffer from Base64 text in UTF-8, or returns `nil` if the text is not valid Base64 with padding.
    public init?(base64Encoded base64Data: Data) {
        let input = base64Data.storage
        guard input.count.isMultiple(of: 4) else { return nil }

        let padding = input.suffix(2).reversed().prefix(while: { $0 == UInt8(ascii: "=") }).count
        let characters = input.dropLast(padding)

        var output = [UInt8]()
        output.reserveCapacity(input.count / 4 * 3)

        var bits: UInt32 = 0
        var bitCount = 0
        var invalid: UInt32 = 0
        for character in characters {
            let value = decodedValue(of: character)
            invalid |= value & 0x100
            bits = (bits << 6) | (value & 0x3F)
            bitCount += 6
            if bitCount >= 8 {
                bitCount -= 8
                output.append(UInt8(truncatingIfNeeded: bits >> UInt32(bitCount)))
            }
        }

        guard invalid == 0 else { return nil }
        self.init(output)
    }

    /// The Base64 text of these bytes in UTF-8, with padding.
    public func base64EncodedData() -> Data {
        var output = [UInt8]()
        output.reserveCapacity((self.count + 2) / 3 * 4)

        var index = self.startIndex
        while index < self.endIndex {
            let count = Swift.min(3, self.endIndex - index)
            var bits: UInt32 = 0
            for offset in 0..<3 {
                bits = (bits << 8) | (offset < count ? UInt32(self[index + offset]) : 0)
            }
            for position in 0..<4 {
                if position <= count {
                    output.append(encodedCharacter(of: (bits >> UInt32(18 - 6 * position)) & 0x3F))
                } else {
                    output.append(UInt8(ascii: "="))
                }
            }
            index += count
        }
        return Data(output)
    }

    /// The Base64 text of these bytes, with padding.
    public func base64EncodedString() -> String {
        String(decoding: self.base64EncodedData(), as: UTF8.self)
    }
}

/// All bits set if `lower <= value <= upper`, and no bits otherwise. All arguments are smaller than 256.
private func mask(_ value: UInt32, from lower: UInt32, through upper: UInt32) -> UInt32 {
    // The subtractions borrow, which sets the high bits, exactly if the value is out of range.
    let outOfRange = (value &- lower) | (upper &- value)
    return ~(0 &- (outOfRange >> 31))
}

/// The value of a Base64 character, or a value with bit 8 set if the character is not one.
private func decodedValue(of character: UInt8) -> UInt32 {
    let c = UInt32(character)
    let upper = mask(c, from: 0x41, through: 0x5A)
    let lower = mask(c, from: 0x61, through: 0x7A)
    let digit = mask(c, from: 0x30, through: 0x39)
    let plus = mask(c, from: 0x2B, through: 0x2B)
    let slash = mask(c, from: 0x2F, through: 0x2F)

    var value = upper & (c &- 0x41)
    value |= lower & (c &- 0x61 &+ 26)
    value |= digit & (c &- 0x30 &+ 52)
    value |= plus & 62
    value |= slash & 63
    return value | (~(upper | lower | digit | plus | slash) & 0x100)
}

/// The Base64 character of a value from 0 through 63.
private func encodedCharacter(of value: UInt32) -> UInt8 {
    var character = mask(value, from: 0, through: 25) & (value &+ 0x41)
    character |= mask(value, from: 26, through: 51) & (value &- 26 &+ 0x61)
    character |= mask(value, from: 52, through: 61) & (value &- 52 &+ 0x30)
    character |= mask(value, from: 62, through: 62) & 0x2B
    character |= mask(value, from: 63, through: 63) & 0x2F
    return UInt8(truncatingIfNeeded: character)
}

#endif  // hasFeature(Embedded)
