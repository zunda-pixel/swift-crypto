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

#if canImport(CryptoKit)
@_exported import CryptoKit
#else

#if hasFeature(Embedded)
import CryptoEmbeddedFoundation
#elseif canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

extension ASN1 {
    /// A PEM document is some data, and a discriminator type that is used to advertise the content.
    struct PEMDocument {
        private static let lineLength = 64

        /// The type of the content. This compares bytes, because comparing strings needs Unicode tables, which
        /// Embedded Swift leaves out.
        struct Discriminator: Equatable, ExpressibleByStringLiteral {
            var name: String

            init(stringLiteral value: String) {
                self.name = value
            }

            static func == (lhs: Discriminator, rhs: Discriminator) -> Bool {
                lhs.name.utf8.elementsEqual(rhs.name.utf8)
            }
        }

        var type: Discriminator

        var derBytes: Data

        init(pemString: String) throws {
            // A PEM document looks like this:
            //
            // -----BEGIN <SOME DISCRIMINATOR>-----
            // <base64 encoded bytes, 64 characters per line>
            // -----END <SOME DISCRIMINATOR>-----
            //
            // This function attempts to parse this string as a PEM document, and returns the discriminator type
            // and the base64 decoded bytes.
            #if hasFeature(Embedded)
            // Embedded Swift leaves the Unicode tables out that splitting a string into characters needs.
            var lines = pemString.utf8.split { (0x0A...0x0D).contains($0) }.map { Substring($0) }[...]
            #else
            var lines = pemString.split { $0.isNewline }[...]
            #endif
            guard let first = lines.first, let last = lines.last else {
                throw CryptoKitASN1Error.invalidPEMDocument
            }

            guard let discriminator = first.pemStartDiscriminator, let endDiscriminator = last.pemEndDiscriminator,
                discriminator.utf8.elementsEqual(endDiscriminator.utf8)
            else {
                throw CryptoKitASN1Error.invalidPEMDocument
            }

            // All but the last line must be 64 bytes. The force unwrap is safe because we require the lines to be
            // greater than zero.
            lines = lines.dropFirst().dropLast()
            guard lines.count > 0,
                lines.dropLast().allSatisfy({ $0.utf8.count == PEMDocument.lineLength }),
                lines.last!.utf8.count <= PEMDocument.lineLength else {
                throw CryptoKitASN1Error.invalidPEMDocument
            }

            guard let derBytes = Data(base64Encoded: lines.reduce(into: "") { $0 += $1 }) else {
                throw CryptoKitASN1Error.invalidPEMDocument
            }

            self.type = Discriminator(stringLiteral: discriminator)
            self.derBytes = derBytes
        }

        init(type: Discriminator, derBytes: Data) {
            self.type = type
            self.derBytes = derBytes
        }

        var pemString: String {
            var encoded = self.derBytes.base64EncodedString().utf8[...]
            var pem = "-----BEGIN \(self.type.name)-----\n"

            while !encoded.isEmpty {
                pem += Substring(encoded.prefix(PEMDocument.lineLength))
                pem += "\n"
                encoded = encoded.dropFirst(PEMDocument.lineLength)
            }

            pem += "-----END \(self.type.name)-----"
            return pem
        }
    }
}

extension Substring {
    fileprivate var pemStartDiscriminator: String? {
        return self.pemDiscriminator(expectedPrefix: "-----BEGIN ", expectedSuffix: "-----")
    }

    fileprivate var pemEndDiscriminator: String? {
        return self.pemDiscriminator(expectedPrefix: "-----END ", expectedSuffix: "-----")
    }

    private func pemDiscriminator(expectedPrefix: String, expectedSuffix: String) -> String? {
        var utf8Bytes = self.utf8[...]

        // We want to split this sequence into three parts: the prefix, the middle, and the end
        let prefixSize = expectedPrefix.utf8.count
        let suffixSize = expectedSuffix.utf8.count

        let prefix = utf8Bytes.prefix(prefixSize)
        utf8Bytes = utf8Bytes.dropFirst(prefixSize)
        let suffix = utf8Bytes.suffix(suffixSize)
        utf8Bytes = utf8Bytes.dropLast(suffixSize)

        guard prefix.elementsEqual(expectedPrefix.utf8), suffix.elementsEqual(expectedSuffix.utf8) else {
            return nil
        }

        return String(utf8Bytes)
    }
}

#endif // canImport(CryptoKit)
