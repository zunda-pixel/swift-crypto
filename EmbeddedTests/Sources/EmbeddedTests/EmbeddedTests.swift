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

import Crypto
import CryptoExtras

#if hasFeature(Embedded)
import WASILibc
#else
import Foundation
#endif

/// Uses the public API of `Crypto` and `CryptoExtras` in Embedded Swift, and compares the results with those of OpenSSL.
///
/// The program builds without Embedded Swift too, where it uses Foundation. That shows that code runs unchanged on both,
/// and that the types that stand in for those of Foundation behave the same.
@main
struct EmbeddedTests {
    static func main() {
        run("Data", data)
        run("Base64", base64)
        run("hash functions", hashFunctions)
        run("message authentication codes", messageAuthenticationCodes)
        run("key derivation", keyDerivation)
        run("AEADs", authenticatedEncryption)
        run("ciphers", ciphers)
        run("Curve25519", curve25519)
        run("NIST curves", nistCurves)
        run("ML-KEM", mlkem)
        run("ML-DSA", mldsa)
        run("X-Wing", xwing)
        run("HPKE", hpke)
        run("RSA", rsa)
        run("RSA blind signatures", rsaBlindSignatures)
        run("VOPRF", voprf)
        run("ARC", arc)
        print("passed")
    }

    static let message = Data(Fixture.message.utf8)
    static let key = SymmetricKey(data: bytes(count: 32))

    // MARK: - The types that stand in for Foundation

    static func data() throws {
        var data = Data([1, 2, 3, 4, 5])
        data.append(6)
        data.append(contentsOf: [7, 8])
        data.append(Data([9]))
        require(data == Data([1, 2, 3, 4, 5, 6, 7, 8, 9]), "append")
        require(data.count == 9 && data.first == 1 && data.last == 9, "ends")

        // A slice keeps the indices of the whole, and does not change it.
        var slice = data[2..<5]
        require(slice.startIndex == 2 && slice.endIndex == 5 && slice[2] == 3, "indices of a slice")
        require(slice == Data([3, 4, 5]), "equality ignores the indices")
        require(Data(slice).startIndex == 0, "a copy starts at zero")
        slice[2] = 0
        require(slice == Data([0, 4, 5]) && data[2] == 3, "copy on write")
        require(data.subdata(in: 2..<5).startIndex == 0, "subdata")
        require(data.prefix(2) == Data([1, 2]) && data.suffix(2) == Data([8, 9]), "prefix and suffix")

        data.replaceSubrange(1..<8, with: [0])
        require(data == Data([1, 0, 9]), "replaceSubrange")
        data.resetBytes(in: 1..<3)
        require(data == Data([1, 0, 0]), "resetBytes")
        data.count = 5
        data.count = 4
        require(data == Data([1, 0, 0, 0]), "count")
        data.removeFirst(1)
        require(data == Data([0, 0, 0]) && data == Data(count: 3), "removeFirst")
        data.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) in buffer[1] = 7 }
        require(data.withUnsafeBytes { Array($0) } == [0, 7, 0], "unsafe bytes")
        require(data.span[1] == 7 && data.bytes.byteCount == 3, "spans")
        require(Data() + Data([1]) + [2] == Data([1, 2]), "concatenation")
        require(Data([1, 2]).hashValue == Data([0, 1, 2])[1...].hashValue, "hashes")

        // Every type that the API accepts gives the same result, with one region or with many.
        let bytes = Array(message)
        let expected = SHA256.hash(data: message)
        require(SHA256.hash(data: bytes) == expected, "Array")
        require(SHA256.hash(data: bytes[...]) == expected, "ArraySlice")
        require(SHA256.hash(data: ContiguousArray(bytes)) == expected, "ContiguousArray")
        require(bytes.withUnsafeBytes { SHA256.hash(data: $0) } == expected, "UnsafeRawBufferPointer")
        require(SHA256.hash(data: Regions(bytes)) == expected, "discontiguous data")
        require(Regions(bytes).count == bytes.count && Array(Regions(bytes)) == bytes, "regions")
        require(expected == SHA256.hash(data: message) && expected != SHA256.hash(data: Data()), "digests")
    }

    static func base64() throws {
        // RFC 4648, section 10.
        let vectors = [
            ("", ""), ("f", "Zg=="), ("fo", "Zm8="), ("foo", "Zm9v"), ("foob", "Zm9vYg=="), ("fooba", "Zm9vYmE="),
            ("foobar", "Zm9vYmFy"),
        ]
        for (text, encoded) in vectors {
            require(isEqual(Data(text.utf8).base64EncodedString(), encoded), "encoding")
            require(Data(base64Encoded: encoded) == Data(text.utf8), "decoding")
        }
        let all = Data(bytes(count: 256))
        require(Data(base64Encoded: all.base64EncodedString()) == all, "all bytes")
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        require(isEqual(Data(base64Encoded: alphabet)!.base64EncodedString(), alphabet), "all characters")
        // Not "Zg===" and the like: Foundation accepts too much padding.
        for invalid in ["Z", "Zg", "Zg=", "=Zg=", "Zm9v!mFy", "Zm9-", "Zm9_", "Zm 9v", "Zg==Zg=="] {
            require(Data(base64Encoded: invalid) == nil, "invalid text")
        }
    }

    // MARK: - Crypto

    static func hashFunctions() throws {
        func check<H: HashFunction>(_ hashFunction: H.Type, _ expected: String, _ name: StaticString) {
            require(H.hash(data: message) == hex(expected), name)
            var hasher = H()
            for byte in message {
                hasher.update(data: [byte])
            }
            require(hasher.finalize() == hex(expected), name)
            require(Array(H.hash(data: message)).count == H.Digest.byteCount, name)
        }
        check(Insecure.MD5.self, Fixture.md5, "MD5")
        check(Insecure.SHA1.self, Fixture.sha1, "SHA-1")
        check(SHA256.self, Fixture.sha256, "SHA-256")
        check(SHA384.self, Fixture.sha384, "SHA-384")
        check(SHA512.self, Fixture.sha512, "SHA-512")
        check(SHA3_256.self, Fixture.sha3_256, "SHA3-256")
        check(SHA3_384.self, Fixture.sha3_384, "SHA3-384")
        check(SHA3_512.self, Fixture.sha3_512, "SHA3-512")
        check(SHA512256.self, Fixture.sha512_256, "SHA-512/256")

        require(isEqual(SHA256.hash(data: message).description, "SHA256 digest: " + Fixture.sha256), "description")
    }

    static func messageAuthenticationCodes() throws {
        let code = HMAC<SHA256>.authenticationCode(for: message, using: key)
        require(code == hex(Fixture.hmacSHA256), "HMAC")
        require(HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: message, using: key), "valid HMAC")
        require(!HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: Data(), using: key), "other message")
        require(code.description.utf8.suffix(64).elementsEqual(Fixture.hmacSHA256.utf8), "description")

        // Longer than a block, so the key is hashed first.
        let longKey = SymmetricKey(data: bytes(count: 200))
        let longKeyCode = HMAC<SHA512>.authenticationCode(for: Regions(Array(message)), using: longKey)
        require(longKeyCode == hex(Fixture.hmacLongKeySHA512), "HMAC with a long key")

        var cmac = try AES.CMAC(key: key)
        cmac.update(data: message.prefix(20))
        cmac.update(data: message.dropFirst(20))
        require(cmac.finalize() == hex(Fixture.cmac), "CMAC")
    }

    static func keyDerivation() throws {
        let hkdf = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: key,
            salt: bytes(count: 13),
            info: bytes(from: 240, count: 10),
            outputByteCount: 42
        )
        require(hkdf == SymmetricKey(data: hex(Fixture.hkdfSHA256)), "HKDF")

        let pbkdf2 = try KDF.Insecure.PBKDF2.deriveKey(
            from: Data("passphrase".utf8),
            salt: bytes(count: 16),
            using: .sha256,
            outputByteCount: 32,
            unsafeUncheckedRounds: 1000
        )
        require(pbkdf2 == SymmetricKey(data: hex(Fixture.pbkdf2)), "PBKDF2")

        let scrypt = try KDF.Scrypt.deriveKey(
            from: Data("passphrase".utf8),
            salt: bytes(count: 16),
            outputByteCount: 32,
            rounds: 1024,
            blockSize: 8,
            parallelism: 2
        )
        require(scrypt == SymmetricKey(data: hex(Fixture.scrypt)), "scrypt")
    }

    static func authenticatedEncryption() throws {
        let header = Data("header".utf8)
        let nonce = bytes(from: 100, count: 12)

        let gcm = try AES.GCM.seal(message, using: key, nonce: .init(data: nonce), authenticating: header)
        require(gcm.combined == hex(Fixture.aesGCM), "AES-GCM")
        try require(AES.GCM.open(gcm, using: key, authenticating: header) == message, "AES-GCM opens")
        let gcm128 = try AES.GCM.SealedBox(combined: hex(Fixture.aes128GCM))
        try require(AES.GCM.open(gcm128, using: SymmetricKey(data: bytes(count: 16))) == message, "AES-128-GCM opens")
        requireError("AES-GCM without the header") { _ = try AES.GCM.open(gcm, using: key) }

        let chaCha = try ChaChaPoly.seal(message, using: key, nonce: .init(data: nonce), authenticating: header)
        require(chaCha.combined == hex(Fixture.chaChaPoly), "ChaChaPoly")
        try require(ChaChaPoly.open(chaCha, using: key, authenticating: header) == message, "ChaChaPoly opens")
        requireError("ChaChaPoly without the header") { _ = try ChaChaPoly.open(chaCha, using: key) }

        let siv = try AES.GCM._SIV.seal(message, using: key, nonce: .init(data: nonce), authenticating: header)
        try require(AES.GCM._SIV.open(siv, using: key, authenticating: header) == message, "AES-GCM-SIV opens")
        require(nonce + siv.ciphertext + siv.tag == hex(Fixture.aesGCMSIV), "AES-GCM-SIV")

        // Random nonces and keys must not repeat.
        require(SymmetricKey(size: .bits256) != SymmetricKey(size: .bits256), "random keys")
        require(Array(AES.GCM.Nonce()) != Array(AES.GCM.Nonce()), "random AES-GCM nonces")
        require(Array(ChaChaPoly.Nonce()) != Array(ChaChaPoly.Nonce()), "random ChaChaPoly nonces")

        // Every platform throws the same type of error, so that the same `catch` works.
        do {
            _ = try AES.GCM.SealedBox(combined: Data(count: 27))
            require(false, "short box")
        } catch CryptoKitError.incorrectParameterSize {
        }
    }

    static func ciphers() throws {
        let keyEncryptionKey = SymmetricKey(data: bytes(from: 16, count: 16))
        let wrapped = try AES.KeyWrap.wrap(key, using: keyEncryptionKey)
        require(wrapped == hex(Fixture.wrappedKey), "key wrap")
        try require(AES.KeyWrap.unwrap(wrapped, using: keyEncryptionKey) == key, "key unwrap")

        let iv = bytes(from: 50, count: 16)
        let cbc = try AES._CBC.encrypt(message, using: key, iv: .init(ivBytes: iv))
        require(cbc == hex(Fixture.aesCBC), "AES-CBC")
        try require(AES._CBC.decrypt(cbc, using: key, iv: .init(ivBytes: iv)) == message, "AES-CBC decrypts")
        let ctr = try AES._CTR.encrypt(Regions(Array(message)), using: key, nonce: .init(nonceBytes: iv))
        require(ctr == hex(Fixture.aesCTR), "AES-CTR")
        let cfb = try AES._CFB.encrypt(message, using: key, iv: .init(ivBytes: iv))
        require(cfb == hex(Fixture.aesCFB), "AES-CFB")
        try require(AES._CFB.decrypt(cfb, using: key, iv: .init(ivBytes: iv)) == message, "AES-CFB decrypts")

        let chaCha20 = try Insecure.ChaCha20CTR.encrypt(
            message,
            using: key,
            counter: .init(offset: 1),
            nonce: .init(data: bytes(from: 100, count: 12))
        )
        require(chaCha20 == hex(Fixture.chaCha20CTR), "ChaCha20")

        var block = bytes(count: 16)
        try AES.permute(&block, key: key)
        require(block != bytes(count: 16), "AES block")
        try AES.inversePermute(&block, key: key)
        require(block == bytes(count: 16), "AES block decrypts")
    }

    static func curve25519() throws {
        let signingKey = try Curve25519.Signing.PrivateKey(rawRepresentation: bytes(count: 32))
        let publicKey = signingKey.publicKey
        require(publicKey.rawRepresentation == hex(Fixture.ed25519PublicKey), "Ed25519 public key")
        require(publicKey.isValidSignature(hex(Fixture.ed25519Signature), for: message), "Ed25519 verifies")
        let signature = try signingKey.signature(for: message)
        require(publicKey.isValidSignature(signature, for: message), "Ed25519 signs")
        require(!publicKey.isValidSignature(signature, for: Data()), "Ed25519 rejects")

        require(isEqual(signingKey.pemRepresentation, Fixture.ed25519PEM), "Ed25519 PEM")
        require(isEqual(publicKey.pemRepresentation, Fixture.ed25519PublicPEM), "Ed25519 public PEM")
        let parsed = try Curve25519.Signing.PrivateKey(pemRepresentation: Fixture.ed25519PEM)
        require(parsed.rawRepresentation == signingKey.rawRepresentation, "Ed25519 PEM parses")

        let agreementKey = try Curve25519.KeyAgreement.PrivateKey(pemRepresentation: Fixture.x25519PEM)
        let peer = try Curve25519.KeyAgreement.PublicKey(rawRepresentation: hex(Fixture.x25519PeerPublicKey))
        let secret = try agreementKey.sharedSecretFromKeyAgreement(with: peer)
        let hkdf = secret.hkdfDerivedSymmetricKey(
            using: SHA256.self,
            salt: Data("salt".utf8),
            sharedInfo: Data("info".utf8),
            outputByteCount: 32
        )
        require(hkdf == SymmetricKey(data: hex(Fixture.x25519HKDF)), "X25519 with HKDF")
        let x963 = secret.x963DerivedSymmetricKey(
            using: SHA256.self,
            sharedInfo: Data("info".utf8),
            outputByteCount: 32
        )
        require(x963 == SymmetricKey(data: hex(Fixture.x25519X963)), "X25519 with X9.63")

        let generated = Curve25519.Signing.PrivateKey()
        try require(
            generated.publicKey.isValidSignature(try generated.signature(for: message), for: message),
            "generated"
        )
    }

    static func nistCurves() throws {
        // P-256
        do {
            let key = try P256.Signing.PrivateKey(pemRepresentation: Fixture.p256PEM)
            require(isEqual(key.pemRepresentation, Fixture.p256PEM), "P-256 PEM")
            require(isEqual(key.publicKey.pemRepresentation, Fixture.p256PublicPEM), "P-256 public PEM")
            let sec1 = try P256.Signing.PrivateKey(pemRepresentation: Fixture.p256SEC1PEM)
            require(sec1.rawRepresentation == key.rawRepresentation, "P-256 SEC1 PEM")
            let signature = try P256.Signing.ECDSASignature(derRepresentation: hex(Fixture.p256Signature))
            require(key.publicKey.isValidSignature(signature, for: message), "P-256 verifies")
            require(!key.publicKey.isValidSignature(signature, for: Data()), "P-256 rejects")
            try require(key.publicKey.isValidSignature(try key.signature(for: message), for: message), "P-256 signs")
            let x963 = try P256.Signing.PublicKey(x963Representation: key.publicKey.x963Representation)
            let compressed = try P256.Signing.PublicKey(compressedRepresentation: x963.compressedRepresentation)
            require(compressed.derRepresentation == key.publicKey.derRepresentation, "P-256 public keys")

            let agreementKey = try P256.KeyAgreement.PrivateKey(pemRepresentation: Fixture.p256PEM)
            let peer = try P256.KeyAgreement.PublicKey(pemRepresentation: Fixture.p256PeerPublicPEM)
            let secret = try agreementKey.sharedSecretFromKeyAgreement(with: peer)
            require(secret == hex(Fixture.p256SharedSecret), "P-256 key agreement")
        }

        // P-384
        do {
            let key = try P384.Signing.PrivateKey(pemRepresentation: Fixture.p384PEM)
            require(isEqual(key.pemRepresentation, Fixture.p384PEM), "P-384 PEM")
            require(isEqual(key.publicKey.pemRepresentation, Fixture.p384PublicPEM), "P-384 public PEM")
            let sec1 = try P384.Signing.PrivateKey(pemRepresentation: Fixture.p384SEC1PEM)
            require(sec1.rawRepresentation == key.rawRepresentation, "P-384 SEC1 PEM")
            let signature = try P384.Signing.ECDSASignature(derRepresentation: hex(Fixture.p384Signature))
            require(key.publicKey.isValidSignature(signature, for: message), "P-384 verifies")
            require(!key.publicKey.isValidSignature(signature, for: Data()), "P-384 rejects")
            try require(key.publicKey.isValidSignature(try key.signature(for: message), for: message), "P-384 signs")

            let agreementKey = try P384.KeyAgreement.PrivateKey(pemRepresentation: Fixture.p384PEM)
            let peer = try P384.KeyAgreement.PublicKey(pemRepresentation: Fixture.p384PeerPublicPEM)
            let secret = try agreementKey.sharedSecretFromKeyAgreement(with: peer)
            require(secret == hex(Fixture.p384SharedSecret), "P-384 key agreement")
        }

        // P-521
        do {
            let key = try P521.Signing.PrivateKey(pemRepresentation: Fixture.p521PEM)
            require(isEqual(key.pemRepresentation, Fixture.p521PEM), "P-521 PEM")
            require(isEqual(key.publicKey.pemRepresentation, Fixture.p521PublicPEM), "P-521 public PEM")
            let sec1 = try P521.Signing.PrivateKey(pemRepresentation: Fixture.p521SEC1PEM)
            require(sec1.rawRepresentation == key.rawRepresentation, "P-521 SEC1 PEM")
            let signature = try P521.Signing.ECDSASignature(derRepresentation: hex(Fixture.p521Signature))
            require(key.publicKey.isValidSignature(signature, for: message), "P-521 verifies")
            require(!key.publicKey.isValidSignature(signature, for: Data()), "P-521 rejects")
            try require(key.publicKey.isValidSignature(try key.signature(for: message), for: message), "P-521 signs")

            let agreementKey = try P521.KeyAgreement.PrivateKey(pemRepresentation: Fixture.p521PEM)
            let peer = try P521.KeyAgreement.PublicKey(pemRepresentation: Fixture.p521PeerPublicPEM)
            let secret = try agreementKey.sharedSecretFromKeyAgreement(with: peer)
            require(secret == hex(Fixture.p521SharedSecret), "P-521 key agreement")
        }

        // PEM documents with other line endings, of another type, and cut anywhere.
        var windows = ""
        for line in Fixture.p256PEM.utf8.split(separator: UInt8(ascii: "\n")) {
            windows += Substring(line)
            windows += "\r\n"
        }
        _ = try P256.Signing.PrivateKey(pemRepresentation: windows)
        for invalid in [Fixture.p256PublicPEM, Fixture.rsaPEM, "", "-----BEGIN PRIVATE KEY-----"] {
            requireError("PEM") { _ = try P256.Signing.PrivateKey(pemRepresentation: invalid) }
        }
        for count in 0..<Fixture.p256PEM.utf8.count {
            let cut = String(decoding: Fixture.p256PEM.utf8.prefix(count), as: UTF8.self)
            requireError("cut PEM") { _ = try P256.Signing.PrivateKey(pemRepresentation: cut) }
        }
    }

    static func mlkem() throws {
        let seed = bytes(count: 64)
        let key768 = try MLKEM768.PrivateKey(seedRepresentation: seed, publicKey: nil)
        require(
            SHA256.hash(data: key768.publicKey.rawRepresentation) == hex(Fixture.mlkem768PublicKeySHA256),
            "ML-KEM-768 public key"
        )
        let secret768 = try key768.decapsulate(hex(Fixture.mlkem768Encapsulated))
        require(secret768 == SymmetricKey(data: hex(Fixture.mlkem768SharedSecret)), "ML-KEM-768 decapsulates")
        let result768 = try key768.publicKey.encapsulate()
        try require(key768.decapsulate(result768.encapsulated) == result768.sharedSecret, "ML-KEM-768 encapsulates")

        let key1024 = try MLKEM1024.PrivateKey(seedRepresentation: seed, publicKey: nil)
        require(
            SHA256.hash(data: key1024.publicKey.rawRepresentation) == hex(Fixture.mlkem1024PublicKeySHA256),
            "ML-KEM-1024 public key"
        )
        let secret1024 = try key1024.decapsulate(hex(Fixture.mlkem1024Encapsulated))
        require(secret1024 == SymmetricKey(data: hex(Fixture.mlkem1024SharedSecret)), "ML-KEM-1024 decapsulates")
        let result1024 = try key1024.publicKey.encapsulate()
        try require(
            key1024.decapsulate(result1024.encapsulated) == result1024.sharedSecret,
            "ML-KEM-1024 encapsulates"
        )
    }

    static func mldsa() throws {
        let context = Data("context".utf8)

        let key65 = try MLDSA65.PrivateKey(seedRepresentation: bytes(count: 32), publicKey: nil)
        require(
            SHA256.hash(data: key65.publicKey.rawRepresentation) == hex(Fixture.mldsa65PublicKeySHA256),
            "ML-DSA-65 public key"
        )
        let signature65 = try key65.signature(for: message, context: context)
        require(key65.publicKey.isValidSignature(signature65, for: message, context: context), "ML-DSA-65")
        require(!key65.publicKey.isValidSignature(signature65, for: message), "ML-DSA-65 without the context")

        let key87 = try MLDSA87.PrivateKey(seedRepresentation: bytes(count: 32), publicKey: nil)
        require(
            SHA256.hash(data: key87.publicKey.rawRepresentation) == hex(Fixture.mldsa87PublicKeySHA256),
            "ML-DSA-87 public key"
        )
        let signature87 = try key87.signature(for: message)
        require(key87.publicKey.isValidSignature(signature87, for: message), "ML-DSA-87")
        require(!key87.publicKey.isValidSignature(signature87, for: Data()), "ML-DSA-87 rejects")
    }

    static func xwing() throws {
        let key = try XWingMLKEM768X25519.PrivateKey.generate()
        let restored = try XWingMLKEM768X25519.PrivateKey(
            integrityCheckedRepresentation: key.integrityCheckedRepresentation
        )
        let result = try key.publicKey.encapsulate()
        try require(restored.decapsulate(result.encapsulated) == result.sharedSecret, "X-Wing")
    }

    static func hpke() throws {
        let info = Data("info".utf8)
        let header = Data("header".utf8)

        func check<Key: HPKEDiffieHellmanPrivateKey>(
            _ key: Key,
            _ senderKey: Key,
            _ ciphersuite: HPKE.Ciphersuite,
            _ name: StaticString
        ) throws {
            var sender = try HPKE.Sender(recipientKey: key.publicKey, ciphersuite: ciphersuite, info: info)
            var recipient = try HPKE.Recipient(
                privateKey: key,
                ciphersuite: ciphersuite,
                info: info,
                encapsulatedKey: sender.encapsulatedKey
            )
            for _ in 0..<3 {
                let sealed = try sender.seal(message, authenticating: header)
                try require(recipient.open(sealed, authenticating: header) == message, name)
            }
            let exported = try sender.exportSecret(context: header, outputByteCount: 32)
            try require(recipient.exportSecret(context: header, outputByteCount: 32) == exported, name)

            // With the key of the sender and with a preshared key.
            var authenticatedSender = try HPKE.Sender(
                recipientKey: key.publicKey,
                ciphersuite: ciphersuite,
                info: info,
                authenticatedBy: senderKey,
                presharedKey: Self.key,
                presharedKeyIdentifier: Data("identifier".utf8)
            )
            var authenticatedRecipient = try HPKE.Recipient(
                privateKey: key,
                ciphersuite: ciphersuite,
                info: info,
                encapsulatedKey: authenticatedSender.encapsulatedKey,
                authenticatedBy: senderKey.publicKey,
                presharedKey: Self.key,
                presharedKeyIdentifier: Data("identifier".utf8)
            )
            try require(authenticatedRecipient.open(authenticatedSender.seal(message)) == message, name)
        }

        try check(
            Curve25519.KeyAgreement.PrivateKey(),
            Curve25519.KeyAgreement.PrivateKey(),
            .Curve25519_SHA256_ChachaPoly,
            "HPKE with X25519"
        )
        try check(
            P256.KeyAgreement.PrivateKey(),
            P256.KeyAgreement.PrivateKey(),
            .P256_SHA256_AES_GCM_256,
            "HPKE with P-256"
        )
        try check(
            P384.KeyAgreement.PrivateKey(),
            P384.KeyAgreement.PrivateKey(),
            .P384_SHA384_AES_GCM_256,
            "HPKE with P-384"
        )
        try check(
            P521.KeyAgreement.PrivateKey(),
            P521.KeyAgreement.PrivateKey(),
            .P521_SHA512_AES_GCM_256,
            "HPKE with P-521"
        )

        let key = try XWingMLKEM768X25519.PrivateKey.generate()
        let ciphersuite = HPKE.Ciphersuite.XWingMLKEM768X25519_SHA256_AES_GCM_256
        var sender = try HPKE.Sender(recipientKey: key.publicKey, ciphersuite: ciphersuite, info: info)
        var recipient = try HPKE.Recipient(
            privateKey: key,
            ciphersuite: ciphersuite,
            info: info,
            encapsulatedKey: sender.encapsulatedKey
        )
        try require(recipient.open(sender.seal(message)) == message, "HPKE with X-Wing")
    }

    // MARK: - CryptoExtras

    static func rsa() throws {
        let key = try _RSA.Signing.PrivateKey(pemRepresentation: Fixture.rsaPEM)
        let publicKey = try _RSA.Signing.PublicKey(pemRepresentation: Fixture.rsaPublicPEM)
        require(isEqual(key.pkcs8PEMRepresentation, Fixture.rsaPEM + "\n"), "PEM")
        require(isEqual(key.publicKey.pemRepresentation, Fixture.rsaPublicPEM), "public PEM")
        require(key.keySizeInBits == 2048, "key size")

        let pkcs1 = _RSA.Signing.RSASignature(rawRepresentation: hex(Fixture.rsaPKCS1Signature))
        require(publicKey.isValidSignature(pkcs1, for: message, padding: .insecurePKCS1v1_5), "PKCS#1 v1.5 verifies")
        require(!publicKey.isValidSignature(pkcs1, for: Data(), padding: .insecurePKCS1v1_5), "PKCS#1 v1.5 rejects")
        try require(
            key.signature(for: message, padding: .insecurePKCS1v1_5).rawRepresentation == pkcs1.rawRepresentation,
            "PKCS#1 v1.5 signs"
        )
        let pss = _RSA.Signing.RSASignature(rawRepresentation: hex(Fixture.rsaPSSSignature))
        require(publicKey.isValidSignature(pss, for: message), "PSS verifies")
        try require(publicKey.isValidSignature(try key.signature(for: message), for: message), "PSS signs")

        let encryptionKey = try _RSA.Encryption.PrivateKey(derRepresentation: key.derRepresentation)
        try require(
            encryptionKey.decrypt(hex(Fixture.rsaOAEP), padding: .PKCS1_OAEP_SHA256) == message,
            "OAEP decrypts"
        )
        let encrypted = try encryptionKey.publicKey.encrypt(Regions(Array(message)), padding: .PKCS1_OAEP)
        try require(encryptionKey.decrypt(encrypted, padding: .PKCS1_OAEP) == message, "OAEP encrypts")

        // The passphrase goes through C, which knows nothing about the generic type of the closure.
        let decrypted = try _RSA.Signing.PrivateKey(encryptedPEMRepresentation: Fixture.rsaEncryptedPEM) {
            $0("passphrase".utf8)
        }
        require(decrypted.derRepresentation == key.derRepresentation, "encrypted PEM")
        requireError("wrong passphrase") {
            _ = try _RSA.Signing.PrivateKey(encryptedPEMRepresentation: Fixture.rsaEncryptedPEM) { $0("wrong".utf8) }
        }
    }

    static func rsaBlindSignatures() throws {
        let key = try _RSA.BlindSigning.PrivateKey<SHA384>(pemRepresentation: Fixture.rsaPEM)
        let prepared = key.publicKey.prepare(message)
        let blinded = try key.publicKey.blind(prepared)
        let blindSignature = try key.blindSignature(for: blinded.blindedMessage)
        let signature = try key.publicKey.finalize(blindSignature, for: prepared, blindingInverse: blinded.inverse)
        require(key.publicKey.isValidSignature(signature, for: prepared), "signature")
        require(!key.publicKey.isValidSignature(signature, for: key.publicKey.prepare(message)), "other message")
    }

    static func voprf() throws {
        let key = P384._VOPRF.PrivateKey()
        let publicKey = try P384._VOPRF.PublicKey(pemRepresentation: key.publicKey.pemRepresentation)
        let blinded = try publicKey.blind(message)
        let evaluation = try key.evaluate(blinded.blindedElement)
        let received = try P384._VOPRF.BlindEvaluation(rawRepresentation: evaluation.rawRepresentation)
        try require(publicKey.finalize(blinded, using: received) == key.evaluate(message), "output")
        let otherEvaluation = try P384._VOPRF.PrivateKey().evaluate(blinded.blindedElement)
        requireError("proof of another key") { _ = try publicKey.finalize(blinded, using: otherEvaluation) }
    }

    static func arc() throws {
        let key = P256._ARCV1.PrivateKey()
        let publicKey = try P256._ARCV1.PublicKey(rawRepresentation: key.publicKey.rawRepresentation)
        let requestContext = Data("request".utf8)
        let presentationContext = Data("presentation".utf8)

        let precredential = try publicKey.prepareCredentialRequest(requestContext: requestContext)
        let response = try key.issue(precredential.credentialRequest)
        var credential = try publicKey.finalize(response, for: precredential)
        for _ in 0..<2 {
            let (presentation, nonce) = try credential.makePresentation(
                context: presentationContext,
                presentationLimit: 2
            )
            let isValid = try key.verify(
                P256._ARCV1.Presentation(rawRepresentation: presentation.rawRepresentation),
                requestContext: requestContext,
                presentationContext: presentationContext,
                presentationLimit: 2,
                nonce: nonce
            )
            require(isValid, "presentation")
        }
        requireError("presentation limit") {
            _ = try credential.makePresentation(context: presentationContext, presentationLimit: 2)
        }
    }

    // MARK: - Helpers

    static func run(_ name: StaticString, _ test: () throws -> Void) {
        print(name)
        do {
            try test()
        } catch {
            print("failed: \(name) threw an error")
            exit(1)
        }
    }

    static func require(
        _ condition: @autoclosure () throws -> Bool,
        _ message: StaticString,
        line: UInt = #line
    ) rethrows {
        guard try condition() else {
            // Not `fatalError`: a trap in Wasm loses what was printed before.
            print("failed: \(message), line \(line)")
            exit(1)
        }
    }

    static func requireError(_ message: StaticString, line: UInt = #line, _ body: () throws -> Void) {
        do {
            try body()
        } catch {
            return
        }
        require(false, message, line: line)
    }

    /// Whether two strings have the same bytes. `==` would need Unicode tables, which Embedded Swift leaves out.
    static func isEqual(_ lhs: String, _ rhs: String) -> Bool {
        lhs.utf8.elementsEqual(rhs.utf8)
    }

    /// Bytes that count up.
    static func bytes(from start: UInt8 = 0, count: Int) -> [UInt8] {
        (0..<count).map { start &+ UInt8(truncatingIfNeeded: $0) }
    }

    static func hex(_ string: String) -> Data {
        func value(_ character: UInt8) -> UInt8 {
            character <= UInt8(ascii: "9") ? character - UInt8(ascii: "0") : character - UInt8(ascii: "a") + 10
        }
        let characters = Array(string.utf8)
        return Data(
            stride(from: 0, to: characters.count, by: 2).map {
                value(characters[$0]) << 4 | value(characters[$0 + 1])
            }
        )
    }
}

/// Bytes in regions of at most seven, as a type of a caller of this package.
struct Regions: DataProtocol {
    let regions: [Data]

    init(_ bytes: [UInt8]) {
        self.regions = stride(from: 0, to: bytes.count, by: 7).map { Data(bytes[$0..<Swift.min($0 + 7, bytes.count)]) }
    }

    var startIndex: Int { 0 }
    var endIndex: Int { self.regions.reduce(0) { $0 + $1.count } }
    subscript(index: Int) -> UInt8 { self.regions[index / 7][index % 7] }
}
