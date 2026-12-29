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

// These come from OpenSSL, so that they check more than that this package agrees with itself. The keys belong to nobody.
// The input is `message` and bytes that count up, as `bytes(from:count:)` makes them.
enum Fixture {
    static let message = "The quick brown fox jumps over the lazy dog"
    static let md5 = "9e107d9d372bb6826bd81d3542a419d6"
    static let sha1 = "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12"
    static let sha256 = "d7a8fbb307d7809469ca9abcb0082e4f8d5651e46d3cdb762d02d0bf37c9e592"
    static let sha384 = "ca737f1014a48f4c0b6dd43cb177b0afd9e5169367544c494011e3317dbf9a509cb1e5dc1e85a941bbee3d7f2afbc9b1"
    static let sha512 = """
        07e547d9586f6a73f73fbac0435ed76951218fb7d0c8d788a309d785436bbb642e93a252a954f23912547d1e8a3b5ed6\
        e1bfd7097821233fa0538f3db854fee6
        """
    static let sha3_256 = "69070dda01975c8c120c3aada1b282394e7f032fa9cf32f4cb2259a0897dfc04"
    static let sha3_384 = "7063465e08a93bce31cd89d2e3ca8f602498696e253592ed26f07bf7e703cf328581e1471a7ba7ab119b1a9ebdf8be41"
    static let sha3_512 = """
        01dedd5de4ef14642445ba5f5b97c15e47b9ad931326e4b0727cd94cefc44fff23f07bf543139939b49128caf436dc1b\
        dee54fcb24023a08d9403f9b4bf0d450
        """
    static let sha512_256 = "dd9d67b371519c339ed8dbd25af90e976a1eeefd4ad3d889005e532fc5bef04d"
    static let hmacSHA256 = "f87ad256151fc7b4c5dffa4adb3ebe911a8eeb8a8ebdee3c2a4a8e5f5ec02c32"
    static let hmacLongKeySHA512 = """
        35c1cc9d221994b5f6fef4cb786d1b2fa9ce383560fa6ee7080ad0801400bf1e49201749ec16c8dd454458a46e62ef60\
        9b2602ebf35b9ff37c00867b9bbea0ed
        """
    static let hkdfSHA256 = "194109eabd17e0cb6c156d2bcbb8e54f9aa71ab5cdcf4a730b827c03ee4090f4f15a82b81a3b5856e57c"
    static let aesGCM = """
        6465666768696a6b6c6d6e6f1c73bb46089c3ffd55423d9ab51204dd24ad7e2ae1199e02d4f1c33e9ed1853cfc8c60ac\
        2d68e224999c1f68ed6b6c9e967cc9aad5ee0f75575a7c
        """
    static let aes128GCM = """
        6465666768696a6b6c6d6e6f4e0a2b85aa77d199f01e3562e9bd45cc56e700dff8dcb02a874fdee1d980d787d2997248\
        ea625eb1ee3740d6d93c0a82ac4290e4ff9b3090f90435
        """
    static let chaChaPoly = """
        6465666768696a6b6c6d6e6f6079deeae9d01f3190fe770d9dfeb6b316a9ea14f52586ddb51f99c49f40ec87a2dc928c\
        ce403353fb80ad832c7868bebcd866c18c3411df5172a7
        """
    static let aesGCMSIV = """
        6465666768696a6b6c6d6e6f8bd368d3d2e52ea9b0cc8e95e2a910e1266009ba9488bf63849514fe56afd4afe915ffdd\
        49e64477e72ef0736f481139fc52242341a9bf3506e51a
        """
    static let wrappedKey = "9b09b24dc3e05346df9c3ac72d57f04beb352acfa6057b480a9584ef5a5438741003f5687bfdf8f8"
    static let aesCBC = "849ba46505f593d7c5c014234a0078511f8c1cd6f197aecab70681df084707fbed761014b09aa6d389a086de000fae8b"
    static let aesCTR = "d9a668d655f908a8a83c01cf9921b5ffae7ffedf2049b19bb1d06afde1315f4fabe63697ee5abd1c471bf5"
    static let aesCFB = "d9a668d655f908a8a83c01cf9921b5ffe7dd35303df116d03316da18f350abda7946ac7bb9940507d6f644"
    static let cmac = "19067591107ccf588536188e76d04618"
    static let chaCha20CTR = "6079deeae9d01f3190fe770d9dfeb6b316a9ea14f52586ddb51f99c49f40ec87a2dc928cce403353fb80ad"
    static let pbkdf2 = "d2f225c757ad2915d7fac1d6a29e0730826052d7afdb3035fccbbaf2f7971eca"
    static let scrypt = "1bc18e177d7cccda71db43995282221168b725cedd37face46edbb5632391c10"
    static let ed25519PublicKey = "03a107bff3ce10be1d70dd18e74bc09967e4d6309ba50d5f1ddc8664125531b8"
    static let ed25519Signature = """
        2fd4e6cefe0d3acb46e556deecb67499c27baa573d5b9bf1394edfb9fa8edd8cece6c29f03a6b8279ea54e52eb735832\
        a2d4079dcd379ba28b121fe365bfcb04
        """
    static let x25519PeerPublicKey = "95d2b57c9f49b01106f95b1dd593d4ac11c9a7623bedd06f32d5e00bda17e90e"
    static let x25519HKDF = "6b1376927b1553967e94d593a6135a09accbe2c728ddb6b39e8e43237e76d7ac"
    static let x25519X963 = "aea8eff1d59977560a6eb769280bedfbcdbccfad40cdb95fdd344335cd0f38cd"
    static let p256Signature = """
        304502200ef1167fec0a3a98f3cd17f18525c65ebf5e016dbb47c28c6954223edcea8ac2022100c77aa5da09281453ff\
        4b8ff3c774c1e9b52a7b1b4028b2dc2ec621dc27719e9f
        """
    static let p256SharedSecret = "275cb42f75b5d6ffa0ba620d411d530aced6587c882a35db0c8c321d152ed527"
    static let p384Signature = """
        3065023100bfee01d2b173171632346ad6e28f40c5fdd7570516319c052b6edb5081485231537fa88b3950f7c6d43079\
        9cbf71c66902302bcd40a293e2f2a5772ed1498b9d16c7d3a6622f3a2f701c1b3f0c4190ca8393d5025598d8d57ef7bc\
        ee35e9eb56b689
        """
    static let p384SharedSecret = "e241e71e3e652b7649366d94c642bb03867363026faf7c0b696e26a6999d20152a4cfd93e53b23b3528fae18ec38c743"
    static let p521Signature = """
        30818802420088fa04e5344614697a95b95c1a1beb7c5737ecfc8a5875ab644e852c6d8b5f427c82e58c3b00b0bfa970\
        9a498541015aaf92b38b27bb72a607aa1d5861bee1c00402420101495ee86034c9bbf5b513d1494b9e57e27a8534c7fb\
        5096af60e55f3adbba39f8c7e9f1adb8edfd4ebd5cd11b5d7d58bcbd3708ea1605c5c298089feac625579a
        """
    static let p521SharedSecret = """
        00343419d3a7f76ad8c29989f67e73edc6ef7e03db335a8473f5a6eea24445974784c51a32bf2cdec9332cdeb0cc44bb\
        7696891cee734f4cb7598ca09cc72f9af121
        """
    static let rsaPKCS1Signature = """
        927aed0c2b77e17d41f702bc0924198e16a3845133e365631f9b102bfc47eb47babd0ae6ee40a1f93d39539f65a2ea28\
        cdc7e4ad18dd950025783adcb862190ca10b48d8747563807ffdf5f8e297914f08c959cc78c34b746af36ce27bf0284f\
        752b4915ccbe3f219dd87e1e6e69ab87feaa80b7ff1f596aa007aa515ca3d8eabcf10435ff9aae2f476cf738a6012e41\
        0dcdffe1d17d151e67d039b9e311fba516c796a27543ac15d934ef5f183bfd732ba910d536ee8c28b5fec7cfe34f4b07\
        573a058f9bf30320f0f20d0204ecd4f7b36bc4de598c5e069882b8f2344f34fd3386622065a3ba2571be440ee7324044\
        330f4a4e0ba7bdc86f0969bfba7de822
        """
    static let rsaPSSSignature = """
        2023cf36110ba405c6fe239e075d67b3590fb56ce810ab543b6b6a5f7e9551b25cfc048dc39489822d45cc6d01417e5d\
        d25e0eade2b6cea7d97cf776f315c1ce3a16853d1861d3ceba7d29658558bfa3d0fa52ff13c7beb56283317acd87e9ac\
        242efb616e91ca4e0e96ee94718bcef4bfbed620f4a08a54a878fee8bb0b29aa96625cda681be51e2ba76d9ee9ff94ae\
        c11275b085449391a935719ece05b8e322f77a106a25cd74adf7ebc79f24232cc4cb1df01160daa65582a3a699be24fb\
        86bef34a8235f0edf94ec2a81060144b2e91b2c50e70725f85898715041ae4251b4b9c6a4769bfc88936389b5248d5d9\
        0fae80492137f5fb33cb76bc9a2977cf
        """
    static let rsaOAEP = """
        a3eefccaaf7fed8473169c4f5b02c1bda5e0449e98e78e5e8d4031c7b4ba6ef94e4e13e82c6a4f5ac39a9f5bb8ec604f\
        b7f86d4e4aad9034e3f7f3bf5ded40a2fe70947f74b1790c87b038f6065c81ced59a76deefe89f3ffcc3de530a59adae\
        794b4369d5b81e94ea0a125807b1bc09583fc10927051a140a75bc461d1475929571022458a2c632e7c3f589b30318df\
        b0c54a6188f84e99070984008d1707bb1be773d462cd8ed54cd1815e4bcd44181f447eda0f2af0f366d3501133141823\
        8930cc8699b1553f0530655c739c1eac8405e1e05101bfa44e9f4ddbc9ee68c0455df5da85069bdcce9d1a9d0baadab7\
        810a66d686109b758a7a350143bf4e36
        """
    static let mldsa65PublicKeySHA256 = "d666806e11cee19a7c989f7445f90dd419cf4d2d51db8c0fdb4c0f0a542238c9"
    static let mldsa87PublicKeySHA256 = "91dc389cfaa01470b7f66eee45a4ae9026d154817c754dfe22298b3fa241ffcd"
    static let mlkem768PublicKeySHA256 = "0b7934c83125c788995e2ba6bd761e33046b3e40571be53e023309a29f398cc9"
    static let mlkem768SharedSecret = "4e416baf4ed6c25545c4a6428bcf2b80a9c6d8c1ae0c693d35928938159bd139"
    static let mlkem768Encapsulated = """
        1df9658201e8aa1382b7922e1590c5e1711bfb3395777c8f56dc413e49ed6e5905ada6c3fad943c9289ed5c2ed32bf3d\
        ab562ed7db6d0e7ccd433984c35ece87089b0296e64e5a74e57c14a690cf391d78f3c258d213053407f4e34d8e99b2cf\
        11b3d81ea4d5e1160ebb7688244a981a41375e6c0ff5da67e96354016753c3fd0c8e2891893668d9440b712abf955dd3\
        0e8b73feb5614b895f5d3078976e136eabab57c79d0fbf765346b4d19b2d6655b075a2adbe765528f2e1efc6bf032044\
        c5abbde7872a6b3a4b2bffb744ecd1f6d6f16ce90bd7a77afb8dc9a1b5da86110df414fa3568ade2227e347afcdc9b20\
        68f1a605f50796865d46f2c314d032f7eb3c858dd3dec4834aa17df97f99b5c9a2c6a8c6a5ac1aa796960dabc96ef4b5\
        4f51b9b12f59d9602259812cb039d138a42f2dab1f48092d811cd42a02a9fa119ecee1e5e2d766d324202e0771aec5f1\
        bc8d82fd5ee700b03593ba5b59a9b2a67d418cc1fc8cb352180a2af95cae631a800e6814255b7ddd16e16d17cf0ed893\
        e4d8af9a8e810fcbf0564925a0b0a4588c4022171e5451a65804d8d914171345b83849280066589388e0dda726cceea5\
        9d3c6ce6db27b0a0ec862dc99a2ddeda593fca7409cdad322f71e9b5461cc9f52be9d26ca2b5580f4e36f168f8aaad1f\
        087e174f6efad6a5ec84f449c2232698bce0a75b0b73c7e499e72e5dd3ab6bcae6bbde6f1bc5dbb21ada222f99e12dae\
        61e156a10742934a26431025f5b25da3beae3b819105d776c1ffc3654919eba46c8be6ea3ce23450ee64f7cee9ababce\
        0156b026a8723d14b22502c10c4eb7a6e7c086ad605a5c7e958b19a31d0ec429fda637c19837a2d9886b83761d21c3c9\
        d770fe061f8b02d35706cdd7748bca7caadfa67a514cfe920dc93a44f99095a7f89f01ddee73622de1432480e4c9a475\
        98fed2788a2f1adc82481d217f6b07c37055c77703f0addf3be6e65390f94e3ac6d6cb0d7ccbf18ac7e7ffbdf7ab8cec\
        6564fd155952458b911cc1adaeeee3f65f27dc5995f5b23c0f94bfde1c886736232804483115231adc282a1af7ff816e\
        639498ff157acdf4066d581646d49c8847fd4b7bf8a0c9ea1e79df3365f86fab7bac488a47289f958f99138b9d50beb4\
        e3ca75223e73b9d5cfc0bcdccae794b8cfe9a307be0391054b439970e883aea7f988fc9cb996042d39633d97bc7372f6\
        e27a956bd48ba47b7efdcb1ab2f7eb41805add5e3064161ccf18d6171d0e504ad3ed0b389388ae7cbd2ae24ead5a9ff8\
        b89907dbff49ecd2bbed86e8297a8286bf816e4f2b96949e9387162fd0b996e2981eeca8a96afffe8a7410c3757bf231\
        85a86f084af6b2f9bfd866b1db28127481b2e84130c5a60d4e767f10a28c82bda4d2b882a703c9085eb1909fe6cdb847\
        7930db006e229cf5542fb71424b35bea20894a92628591288cef3154ea9438216fa4553553be854be3519f198dd99dcf\
        e07d3de8df4c71c001027a3b42bd39381141cef9e17f93aff6457d575bdb11f0
        """
    static let mlkem1024PublicKeySHA256 = "c7b8fa0aa471d5ae18922d6ccad5b31e1d84f92ae723abfd13747018740a8530"
    static let mlkem1024SharedSecret = "22fc693cda459678038c9d027e0b1c8b6d3f9aada1996e660e62ce733a908c44"
    static let mlkem1024Encapsulated = """
        ad75f0c8330c1992576456b1c0e0b5be2914c31f406b74c0059dc8803aec2de811bb436551e58bb883ec9801ab740bac\
        edabd79d376b4f7c1d2620467e92fe8d100c2854aa5c0136713acdf85b647fbc738f80ac0e0a4b49cd35007b97d57677\
        3da28a00fc1e7890b044fb326411ddeed1aef1ca41731136c240eca32f7b49266bef09195fb3fdc3f3f18ee44f31e2ff\
        2fe626995a7cf3bdcc09722b096f9504a71f0986b56ff638945cf0e943ad07c298f898358010cf4e5b92b6e63e89686b\
        f82db8f74e5c8d9c3832065cb4599b8bea567720b42d2f0bd86a9ec5f06b19cf79efd2d7d36dd34d2c92eae8bc4920ae\
        3bec3fe5ab1b6e830876bf51d94a6082fb2e2008fce94086e8340e6c80e75bb5be6d8dcc77db524d9bd485ab69d555b3\
        b7aa963ae32adb33361c1e77d30cab1028cb31945cf1714c06b35c5a9fad41d4ffdae0a4c71bfd1fdda0990c2701c0d4\
        0e0107075fd709bd4d9e667be7c70248a99965c4729613236006ba4f2674ba6ea7bcc6d6970be23b1e0c89a43a41ff40\
        d6bb523e5a21ae0d81a799f9b3e3bae447646076e0897620cd2bd82661a787e61a94eb5cd4a5faeedb81deaa50298cee\
        afd817faca3b240fcd771550132a3a1ae55d12946e4ed4330ab4ff0431d315b171309f5eb6158947f4c57581391a66c1\
        6822f6165779e29b7952582f5ce50558dc547e5e2baa0f10e450cbfc9bbb3525fc5b3391f5cbec1fbcfc2d837f8cd0f5\
        4ea3baf6eded858deb844499d066b026c80dd3802c0bcc4335e36d5c85c2067a4e6c6482cc38ebbd15a3ddaef049affd\
        676de4ce0cfc1c2ce899bab8864b987ed215aa3569a08dc78c8ad8d0130ce8302cdd772c5a4ec662ff4cb2f602c2f12d\
        7d00a67c7e3ac29eaf2af27eba89c346961fe96b6ff8754812a16e532bbba885c2d01ac511deed53acbea4569574c540\
        8392ae144659c9cc45f296a1bd4bfd6dd1536e696412067fe330e6cfec0720166890e0fa1d80d1be28b08f1fa936972e\
        f1ea6d5e114c5d06c11b3eca81dd684c8106242db848b2cc9f2db8a10d83719fb7783636fae4040ba6728ea2bbb611d2\
        1e65927995b33b4498eac7e2f1284532369524bf931cfa2236d8d2ce7dbf18fd09cc472f5fb38628c50d860594ba3b1c\
        d85b0238abc6ff60e5c8c66babe20e59eb1217aefc4b2eabae3d7f709178b27e8cf14e8fe1461203314d6a7a8269cd6b\
        d2dfee560619a6206752da6f534b387fc2130e4ac91264dce423c74c2c15a5809a50accc3dd7bc1e787a54f7e4e0de23\
        b25b1eac14ed38632c2296531d5c9d98bc4ea4d8067e0e5d0b39bc016cf647aba9ac29a926b6cfd1de7cd5ca4a0e7eb7\
        cede006e4e739d63970a96d1db3fa884c18cfe2bb0f0aa41b56403b2609b55e4ccd385bf94810c0c0bdf4279f6b4f168\
        b5f9d6ef2f50bc3ddf0a1b1a00593fe37f3c4013eac6024ab83416c4ab755f515468cf707b782f27822720f89159492c\
        7543172f2a4792fba7e0f7db8c4a0ed54081e419b05fb077a3fb09fdfd23dcb7462a96eac06f0d3f6aab58149d723eab\
        d5a6fa6c171841d06d52b374beaa7df7a70c3555c256548720f7f78523e3f6f57d67a700b326b5d49b8e340cb66150bf\
        93e3a50f79392b0e2d8f4678a71242a6bdb6d2c2b8a04e7425d84e3354b0f70c21996ed8335455b66c07110241eef0ef\
        32f208491173f43c739096e1d2ee61041e67eac8465efdd6ba82cc36ea2ab79a4b4fa16a220be6d741f1e8b34641e433\
        6b69cc20af4fcdf4f9cea854c9c16bfd693d4a01b1e7d6feace312897124c1fb671d00970e2ef7e6090567086750f68e\
        9806551a5d92abe0e90e1dc6013f8c7ea2e7ae284fe04b6b2a53503774bbb8ad6e1d7c509cdcbbd4a11ba81249572636\
        ed0ce101a0e63c32f07e540892adee074d14b3961072f52d63c2e9978c2522dfeb624fb1d4b5b5c71e94bb644f56b4d8\
        cf21f60e7d8ad971dae0363d8b1fc7c2bd2783cdcd248a7ca921a1d633920370a52db2c312a86adea2b0d7d4b89b37a8\
        90cd632d28978ca241ea5ff74dd712d2ca577fc865f1723588020484922df276afe9e081654dec9c985413db73925058\
        475f4852cc2e094298cac26cda08066161259a079d6696f4e425526660cc2ed3a446880a11d3cf0879f2fbcbe762baf0\
        80dec1e98a7f611fb6b392ad5d8520a31546c61c72233f76e7e2f28fb6b8ddca
        """
    static let ed25519PEM = """
        -----BEGIN PRIVATE KEY-----
        MC4CAQAwBQYDK2VwBCIEIAABAgMEBQYHCAkKCwwNDg8QERITFBUWFxgZGhscHR4f
        -----END PRIVATE KEY-----
        """
    static let x25519PEM = """
        -----BEGIN PRIVATE KEY-----
        MC4CAQAwBQYDK2VuBCIEIAABAgMEBQYHCAkKCwwNDg8QERITFBUWFxgZGhscHR4f
        -----END PRIVATE KEY-----
        """
    static let ed25519PublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MCowBQYDK2VwAyEAA6EHv/POEL4dcN0Y50vAmWfk1jCbpQ1fHdyGZBJVMbg=
        -----END PUBLIC KEY-----
        """
    static let p256PEM = """
        -----BEGIN PRIVATE KEY-----
        MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQg5xaBamnOeNQE/B4c
        pBKfFOa2hBAXujWkMBOUuDDeoyehRANCAASfn77pkMU78V7DAJIHOawdH7HxVHAA
        5UqfLkqr06HRe1IaoYIjpin7vdYAB7P4fuAkv6SkOwzc0wiSxktb0VFF
        -----END PRIVATE KEY-----
        """
    static let p256SEC1PEM = """
        -----BEGIN EC PRIVATE KEY-----
        MHcCAQEEIOcWgWppznjUBPweHKQSnxTmtoQQF7o1pDATlLgw3qMnoAoGCCqGSM49
        AwEHoUQDQgAEn5++6ZDFO/FewwCSBzmsHR+x8VRwAOVKny5Kq9Oh0XtSGqGCI6Yp
        +73WAAez+H7gJL+kpDsM3NMIksZLW9FRRQ==
        -----END EC PRIVATE KEY-----
        """
    static let p256PublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEn5++6ZDFO/FewwCSBzmsHR+x8VRw
        AOVKny5Kq9Oh0XtSGqGCI6Yp+73WAAez+H7gJL+kpDsM3NMIksZLW9FRRQ==
        -----END PUBLIC KEY-----
        """
    static let p256PeerPublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEPPgDHWXg13sgrvUoQu2KUomDNnn2
        OPez4M7g3FNrDsOp+h68krhemVsROxqmAFfp6Rb9Sy0FQCpTD4PcGijAGw==
        -----END PUBLIC KEY-----
        """
    static let p384PEM = """
        -----BEGIN PRIVATE KEY-----
        MIG2AgEAMBAGByqGSM49AgEGBSuBBAAiBIGeMIGbAgEBBDAGreTr7I0QM9U3/g7o
        JV1L18Z9xdMkqffa0WyKPQz3YSup5itTwHxRL23PKssx67GhZANiAATg7MnuUg6u
        H/3jjWX9xySfsh2cmLVrG4dKLPKw0K3PUe/PVPKMXTNFvatagSlo6Oxh+qg+luip
        RJG6XE9vJjfqpmFhoni385RZ+5BoeKiMLaAER7eVX3C64CZBnyE+QVo=
        -----END PRIVATE KEY-----
        """
    static let p384SEC1PEM = """
        -----BEGIN EC PRIVATE KEY-----
        MIGkAgEBBDAGreTr7I0QM9U3/g7oJV1L18Z9xdMkqffa0WyKPQz3YSup5itTwHxR
        L23PKssx67GgBwYFK4EEACKhZANiAATg7MnuUg6uH/3jjWX9xySfsh2cmLVrG4dK
        LPKw0K3PUe/PVPKMXTNFvatagSlo6Oxh+qg+luipRJG6XE9vJjfqpmFhoni385RZ
        +5BoeKiMLaAER7eVX3C64CZBnyE+QVo=
        -----END EC PRIVATE KEY-----
        """
    static let p384PublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MHYwEAYHKoZIzj0CAQYFK4EEACIDYgAE4OzJ7lIOrh/9441l/cckn7IdnJi1axuH
        SizysNCtz1Hvz1TyjF0zRb2rWoEpaOjsYfqoPpboqUSRulxPbyY36qZhYaJ4t/OU
        WfuQaHiojC2gBEe3lV9wuuAmQZ8hPkFa
        -----END PUBLIC KEY-----
        """
    static let p384PeerPublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MHYwEAYHKoZIzj0CAQYFK4EEACIDYgAEEzLm2g6eQfGYt+QRCQvt9V5EtASQl2Gx
        bUR3pRhNYpklgCgYUw7q/YMAAycDaJP+ln0sOllrKCjA52xw/nVbmuNAVNRdm43G
        NpitoT29CzdRjKjoSP34BkT+ZXRhq8Ct
        -----END PUBLIC KEY-----
        """
    static let p521PEM = """
        -----BEGIN PRIVATE KEY-----
        MIHuAgEAMBAGByqGSM49AgEGBSuBBAAjBIHWMIHTAgEBBEIAob49y2yZPqlbHmDY
        UFuclkOzOB0Cq7mArjwDCgFBd9nJ83QEgPR12jMRE1iTzviY3M6RFVY3s721JxVl
        /vZHDlqhgYkDgYYABAEU1HDv5eB9VaJGFaLcwfmXaKIzAfPtW/MgLNr2bn5GZugR
        KZpuvw/zLoXhPLv+U1wePlhHjwr461KQF++ke30VbQG3tmX2VVI58jV2j3owrBZW
        +7pAQVMrJqEqVwuybWrFggL9Qjteb1x+gEy4TAbPWFixRixdNypTHSzHNq1FIq4e
        GA==
        -----END PRIVATE KEY-----
        """
    static let p521SEC1PEM = """
        -----BEGIN EC PRIVATE KEY-----
        MIHcAgEBBEIAob49y2yZPqlbHmDYUFuclkOzOB0Cq7mArjwDCgFBd9nJ83QEgPR1
        2jMRE1iTzviY3M6RFVY3s721JxVl/vZHDlqgBwYFK4EEACOhgYkDgYYABAEU1HDv
        5eB9VaJGFaLcwfmXaKIzAfPtW/MgLNr2bn5GZugRKZpuvw/zLoXhPLv+U1wePlhH
        jwr461KQF++ke30VbQG3tmX2VVI58jV2j3owrBZW+7pAQVMrJqEqVwuybWrFggL9
        Qjteb1x+gEy4TAbPWFixRixdNypTHSzHNq1FIq4eGA==
        -----END EC PRIVATE KEY-----
        """
    static let p521PublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MIGbMBAGByqGSM49AgEGBSuBBAAjA4GGAAQBFNRw7+XgfVWiRhWi3MH5l2iiMwHz
        7VvzICza9m5+RmboESmabr8P8y6F4Ty7/lNcHj5YR48K+OtSkBfvpHt9FW0Bt7Zl
        9lVSOfI1do96MKwWVvu6QEFTKyahKlcLsm1qxYIC/UI7Xm9cfoBMuEwGz1hYsUYs
        XTcqUx0sxzatRSKuHhg=
        -----END PUBLIC KEY-----
        """
    static let p521PeerPublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MIGbMBAGByqGSM49AgEGBSuBBAAjA4GGAAQB47wPOY+OYRsfBbPBdA05o+gAZ2fU
        L53mtHmw7SAe81mGRr6KI3MMHVIwwqUjPr1SVxOhaQZ936M2XL3N0+aVctAAO+OM
        Yg2yEJ7nCeex9EB3nY0giNywgZIfRXFUS2uZRTcg1f/NdHT/kEvqjLelxLmoxKQO
        YvB5PGEbqo3wHF2vv0I=
        -----END PUBLIC KEY-----
        """
    static let rsaPEM = """
        -----BEGIN PRIVATE KEY-----
        MIIEvwIBADANBgkqhkiG9w0BAQEFAASCBKkwggSlAgEAAoIBAQCw2SgUmHvmkYm7
        33clZjZXyYf8qP+byhUcNa+NoJ4D+q05YQ6LDkc1ckDqJr8OfE9lqyk+bIweRKA0
        HkieQbT27iw14AVp8yN8NPqjq6x+ySmLhmWqwMEXc5kb80EErVo/Jz2Tkqle3YhN
        uPP+zR0mRNKtRHY/bXNUbPstDsUstOpM2b0Qc6RYUuXN2Xg3vNr94OuRjORNU5Nk
        7BePAPXnZpc+IdtD+GrzWr5l5bXoh+5VVtdkbzNCdzIkThiguE8AodfCypdlENAw
        MmGQgJI17uAe2ZfQlpXPlxMWxGNdZsn18QzI4e3Tg7nCX9x41RH5/Mmdc+mSLo+t
        NhJ4HcQbAgMBAAECggEAF9jbPsERHsD2rGQwfNU7nrreS4O+dBOGpTctZREI6HXK
        cLerGQqOhPZ91RVEeNTqdUXkrzY+mWuc7r+RVfB7ppCXWux1I8RVlKTQPMx5hjSP
        avEZ5IdO17VkKrtdQ8mHJzJIwLhA0+Srl090F3fb5mfWwOaVIMMcOiuNSJYlSycg
        zeE1zEiyIt3ZsXoOg9KTyZdywqLaKiYZgu8MbF4BMdJ5oF8D+Fhu2SPR1S8ytqO9
        fVOjHFhBih8zTlmzrl8O9d4CK8r0Q3jDirdBExLW3NI5S3/Y+6/3v3/1qciq8QXd
        ixrZ91T6xulGJMMCfS0uI2ImqhKmP6/r5Jp14adAgQKBgQDXI46oMUPJpbk1TVeS
        czeUhMLnXamACVmpw8oVhBzmE27GiukpE5wAbHyEp1/ivEyrczPpc3EqOhTmGkNN
        P8NL2Zql/P84jgy4s24vj8J4rIFLawmcKZw3oQTxkxBm73yYT8s1Irk1sK6vlYC9
        rPrfOKfW6h/8FYtlBgh99sewNQKBgQDSb9byzQABms7vjk2tl69jAulI0NkiEta8
        aM2EamBY6N+JZRroNCxQXxXV1Vu6SMfjOCh6iIhe3RqH5nCz+HA5FVlO18ya1HnE
        4rrknDTtq3aE2vGwFBoYNer4mYkNwt1B/1udVz36iK6n0XQnSca2hibFiuOZhx5t
        ksFImxDNDwKBgQCHMfEUAOF4doxM0q2VepIS4tsYSeOackXGSSNVIhCHBO84FVMw
        XQJLweD9+7Bl667Cj0KwEburrZQ0hYyFnuw7XiOw66v2/k1ARIGZod2zt7QIkNsZ
        J4zj6GwS4zgLd7P0gzBP0+JPuxgLfwfIKkv8ur2+cKJo56ERexkbD1mtgQKBgQCP
        sm9FPVdTwTKtwq6oa3wIUGScpIChE9wurCIq2bkQ/XQnjjLhfT8FYui2LAuHGUvl
        jOOXSMRWgwUq5+DuBCgd0sY5YIMG9zBvkaOtmD1MTlmQPzHq2s822Rqqx60fCIGu
        H4Gf34MjIVKiphR6/5YB7XlsS3s/y1Sr3hq+SaUfYQKBgQCuylYar9mXDJOYKBcX
        c0dTP4Q+svF/4YwU8MYv+hxlK45hhr0ZCsiUQt3JZKwlWrsw4pcHm+Ldb7kTrpeB
        1wJLlNO6+6/XvTapaFQdRDRqRJkM/Obnc+Z4muZNgGxBzjxBpwT60nkOSE2JCCw7
        CrrGlM7nHPXDHySG6FHSzCjnMw==
        -----END PRIVATE KEY-----
        """
    static let rsaPublicPEM = """
        -----BEGIN PUBLIC KEY-----
        MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAsNkoFJh75pGJu993JWY2
        V8mH/Kj/m8oVHDWvjaCeA/qtOWEOiw5HNXJA6ia/DnxPZaspPmyMHkSgNB5InkG0
        9u4sNeAFafMjfDT6o6usfskpi4ZlqsDBF3OZG/NBBK1aPyc9k5KpXt2ITbjz/s0d
        JkTSrUR2P21zVGz7LQ7FLLTqTNm9EHOkWFLlzdl4N7za/eDrkYzkTVOTZOwXjwD1
        52aXPiHbQ/hq81q+ZeW16IfuVVbXZG8zQncyJE4YoLhPAKHXwsqXZRDQMDJhkICS
        Ne7gHtmX0JaVz5cTFsRjXWbJ9fEMyOHt04O5wl/ceNUR+fzJnXPpki6PrTYSeB3E
        GwIDAQAB
        -----END PUBLIC KEY-----
        """
    static let rsaEncryptedPEM = """
        -----BEGIN ENCRYPTED PRIVATE KEY-----
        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
        -----END ENCRYPTED PRIVATE KEY-----
        """
}
