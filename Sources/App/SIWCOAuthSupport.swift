import Darwin
import Foundation
import Security

final class SIWCHTTPResultBox {
    private let lock = NSLock()
    private var value: Result<(Data, HTTPURLResponse), Error>?

    func set(_ result: Result<(Data, HTTPURLResponse), Error>) {
        lock.lock()
        value = result
        lock.unlock()
    }

    func get() -> Result<(Data, HTTPURLResponse), Error>? {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}

enum SIWCHTTP {
    static func perform(_ request: URLRequest, timeout: TimeInterval = 30) throws -> (Data, HTTPURLResponse) {
        var request = request
        request.httpShouldHandleCookies = false
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout + 5
        let session = URLSession(configuration: configuration)
        let semaphore = DispatchSemaphore(value: 0)
        let box = SIWCHTTPResultBox()

        let task = session.dataTask(with: request) { data, response, error in
            defer { semaphore.signal() }
            if let error {
                box.set(.failure(error))
                return
            }
            guard let http = response as? HTTPURLResponse else {
                box.set(.failure(SIWCError("服务器返回了无效的 HTTP 响应", code: "invalid_http_response")))
                return
            }
            box.set(.success((data ?? Data(), http)))
        }
        task.resume()
        if semaphore.wait(timeout: .now() + timeout + 2) == .timedOut {
            task.cancel()
            session.invalidateAndCancel()
            throw SIWCError("网络请求超时", code: "network_timeout", retryable: true)
        }
        session.finishTasksAndInvalidate()
        guard let result = box.get() else {
            throw SIWCError("网络请求未返回结果", code: "network_no_result", retryable: true)
        }
        return try result.get()
    }
}

final class SIWCLoopbackCallbackServer {
    private let lock = NSLock()
    private let queue = DispatchQueue(label: "local.chatgpt.plus.siwc.callback")
    private var listenFD: Int32 = -1
    private var cancelled = false
    private(set) var port: UInt16 = 0

    deinit {
        cancel()
    }

    func start(preferredPort: UInt16 = 0) throws -> URL {
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        guard fd >= 0 else {
            throw SIWCError("无法创建本地 OAuth 回调监听器：\(posixMessage())", code: "callback_socket_failed")
        }

        var reuse: Int32 = 1
        setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))

        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = preferredPort.bigEndian
        address.sin_addr = in_addr(s_addr: inet_addr("127.0.0.1"))

        let bindResult = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard bindResult == 0 else {
            let message = posixMessage()
            close(fd)
            throw SIWCError("无法绑定本地 OAuth 回调端口：\(message)", code: "callback_bind_failed")
        }
        guard listen(fd, 8) == 0 else {
            let message = posixMessage()
            close(fd)
            throw SIWCError("无法监听本地 OAuth 回调端口：\(message)", code: "callback_listen_failed")
        }

        var bound = sockaddr_in()
        var addressLength = socklen_t(MemoryLayout<sockaddr_in>.size)
        let nameResult = withUnsafeMutablePointer(to: &bound) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                getsockname(fd, $0, &addressLength)
            }
        }
        guard nameResult == 0 else {
            let message = posixMessage()
            close(fd)
            throw SIWCError("无法读取本地 OAuth 回调端口：\(message)", code: "callback_port_failed")
        }

        port = UInt16(bigEndian: bound.sin_port)
        listenFD = fd
        guard let url = URL(string: "http://127.0.0.1:\(port)/auth/callback") else {
            close(fd)
            listenFD = -1
            throw SIWCError("无法生成本地 OAuth 回调地址", code: "callback_url_failed")
        }
        return url
    }

    func waitForCallback(
        timeout: TimeInterval,
        completion: @escaping (Result<[String: String], Error>) -> Void
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            defer { self.closeListener() }
            let deadline = Date().addingTimeInterval(timeout)

            while Date() < deadline {
                if self.isCancelled {
                    self.deliver(.failure(SIWCError("ChatGPT 登录已取消", code: "cancelled")), completion)
                    return
                }

                let fd = self.currentListenerFD
                guard fd >= 0 else {
                    self.deliver(.failure(SIWCError("本地 OAuth 回调监听器已关闭", code: "callback_closed")), completion)
                    return
                }

                var descriptor = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
                let pollResult = poll(&descriptor, 1, 400)
                if pollResult < 0 {
                    if errno == EINTR { continue }
                    self.deliver(.failure(SIWCError("等待 OAuth 回调失败：\(posixMessage())", code: "callback_poll_failed")), completion)
                    return
                }
                guard pollResult > 0, (descriptor.revents & Int16(POLLIN)) != 0 else { continue }

                var clientAddress = sockaddr_storage()
                var clientLength = socklen_t(MemoryLayout<sockaddr_storage>.size)
                let clientFD = withUnsafeMutablePointer(to: &clientAddress) { pointer in
                    pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                        accept(fd, $0, &clientLength)
                    }
                }
                guard clientFD >= 0 else { continue }

                var noSigPipe: Int32 = 1
                setsockopt(clientFD, SOL_SOCKET, SO_NOSIGPIPE, &noSigPipe, socklen_t(MemoryLayout<Int32>.size))
                var receiveTimeout = timeval(tv_sec: 5, tv_usec: 0)
                setsockopt(clientFD, SOL_SOCKET, SO_RCVTIMEO, &receiveTimeout, socklen_t(MemoryLayout<timeval>.size))

                let requestData = self.readRequest(clientFD)
                let requestText = String(data: requestData, encoding: .utf8) ?? ""
                let requestLine = requestText.components(separatedBy: "\r\n").first ?? ""
                let parts = requestLine.split(separator: " ")
                let target = parts.count >= 2 ? String(parts[1]) : ""

                if let targetURL = URL(string: "http://127.0.0.1\(target)"),
                   targetURL.path == "/auth/callback" {
                    let query = self.queryValues(from: targetURL)
                    self.sendResponse(
                        clientFD,
                        status: "200 OK",
                        body: "<!doctype html><html><head><meta charset=\"utf-8\"><title>ChatGPT Plus</title></head><body style=\"font-family:-apple-system;padding:40px\"><h1>ChatGPT Plus 登录完成</h1><p>可以关闭此页面并返回 ChatGPT Plus 客户端。</p></body></html>"
                    )
                    close(clientFD)
                    self.deliver(.success(query), completion)
                    return
                } else {
                    self.sendResponse(clientFD, status: "404 Not Found", body: "Not found")
                    close(clientFD)
                }
            }

            self.deliver(.failure(SIWCError("等待 ChatGPT 登录回调超时", code: "callback_timeout")), completion)
        }
    }

    func cancel() {
        lock.lock()
        cancelled = true
        let fd = listenFD
        lock.unlock()
        if fd >= 0 {
            shutdown(fd, SHUT_RDWR)
        }
    }

    private var isCancelled: Bool {
        lock.lock()
        defer { lock.unlock() }
        return cancelled
    }

    private var currentListenerFD: Int32 {
        lock.lock()
        defer { lock.unlock() }
        return listenFD
    }

    private func closeListener() {
        lock.lock()
        let fd = listenFD
        listenFD = -1
        lock.unlock()
        if fd >= 0 { close(fd) }
    }

    private func readRequest(_ fd: Int32) -> Data {
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        let terminator = Data([13, 10, 13, 10])
        while data.count < 32_768 {
            let bufferCount = buffer.count
            let count = buffer.withUnsafeMutableBytes { rawBuffer -> Int in
                guard let base = rawBuffer.baseAddress else { return -1 }
                return recv(fd, base, bufferCount, 0)
            }
            if count <= 0 { break }
            data.append(buffer, count: count)
            if data.range(of: terminator) != nil { break }
        }
        return data
    }

    private func queryValues(from url: URL) -> [String: String] {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return [:] }
        var values: [String: String] = [:]
        for item in components.queryItems ?? [] {
            var value = item.value ?? ""
            if item.name == "scope" {
                value = value.replacingOccurrences(of: "+", with: " ")
            }
            values[item.name] = value
        }
        return values
    }

    private func sendResponse(_ fd: Int32, status: String, body: String) {
        let bodyData = Data(body.utf8)
        let headers = "HTTP/1.1 \(status)\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: \(bodyData.count)\r\nConnection: close\r\nCache-Control: no-store\r\n\r\n"
        var payload = Data(headers.utf8)
        payload.append(bodyData)
        var sent = 0
        while sent < payload.count {
            let count = payload.withUnsafeBytes { rawBuffer -> Int in
                guard let base = rawBuffer.baseAddress else { return 0 }
                return send(fd, base.advanced(by: sent), payload.count - sent, 0)
            }
            if count <= 0 {
                if errno == EINTR { continue }
                break
            }
            sent += count
        }
    }

    private func deliver(_ result: Result<[String: String], Error>, _ completion: @escaping (Result<[String: String], Error>) -> Void) {
        DispatchQueue.main.async { completion(result) }
    }

    private func posixMessage() -> String {
        String(cString: strerror(errno))
    }
}

struct SIWCIDTokenClaims {
    let subject: String
    let email: String?
    let name: String?
    let chatgptAccountId: String?
    let chatgptPlanType: String?
}

struct SIWCOIDCConfiguration {
    let issuer: String
    let authorizationEndpoint: URL
    let tokenEndpoint: URL
    let revocationEndpoint: URL?
    let jwksURI: URL
}

final class SIWCJWTVerifier {
    private var configuration: SIWCOIDCConfiguration?
    private var jwks: [[String: Any]] = []
    private var jwksFetchedAt: Date?

    func discovery() throws -> SIWCOIDCConfiguration {
        if let configuration { return configuration }
        guard let url = URL(string: "https://auth.openai.com/.well-known/openid-configuration") else {
            throw SIWCError("OpenAI 登录配置地址无效", code: "discovery_url_invalid")
        }
        let (data, response) = try SIWCHTTP.perform(URLRequest(url: url))
        guard response.statusCode == 200, let object = SIWCJSON.object(data),
              let issuer = object["issuer"] as? String,
              issuer == "https://auth.openai.com",
              let authorization = object["authorization_endpoint"] as? String,
              let token = object["token_endpoint"] as? String,
              let jwks = object["jwks_uri"] as? String,
              let authorizationURL = URL(string: authorization),
              let tokenURL = URL(string: token),
              let jwksURL = URL(string: jwks) else {
            throw SIWCError("无法读取 OpenAI 登录配置", code: "discovery_failed")
        }
        let revocation = (object["revocation_endpoint"] as? String).flatMap(URL.init(string:))
        let configuration = SIWCOIDCConfiguration(
            issuer: issuer,
            authorizationEndpoint: authorizationURL,
            tokenEndpoint: tokenURL,
            revocationEndpoint: revocation,
            jwksURI: jwksURL
        )
        self.configuration = configuration
        return configuration
    }

    func verify(
        idToken: String,
        expectedClientId: String,
        expectedNonce: String?
    ) throws -> SIWCIDTokenClaims {
        let segments = idToken.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        guard segments.count == 3,
              let headerData = SIWCBase64URL.decode(segments[0]),
              let payloadData = SIWCBase64URL.decode(segments[1]),
              let signatureData = SIWCBase64URL.decode(segments[2]),
              let header = SIWCJSON.object(headerData),
              let payload = SIWCJSON.object(payloadData) else {
            throw SIWCError("ID token 格式无效", code: "invalid_id_token")
        }

        guard let algorithm = header["alg"] as? String, algorithm == "RS256",
              let keyID = header["kid"] as? String else {
            throw SIWCError("ID token 签名算法或密钥标识无效", code: "invalid_id_token_header")
        }

        let publicKey = try signingKey(for: keyID)
        let signedData = Data("\(segments[0]).\(segments[1])".utf8)
        var verificationError: Unmanaged<CFError>?
        let verified = SecKeyVerifySignature(
            publicKey,
            SecKeyAlgorithm.rsaSignatureMessagePKCS1v15SHA256,
            signedData as CFData,
            signatureData as CFData,
            &verificationError
        )
        guard verified else {
            throw SIWCError("ChatGPT ID token 签名验证失败", code: "id_token_signature_invalid")
        }

        let configuration = try discovery()
        guard let issuer = payload["iss"] as? String, issuer == configuration.issuer else {
            throw SIWCError("ChatGPT ID token 签发方不匹配", code: "id_token_issuer_invalid")
        }
        try verifyAudience(payload: payload, expectedClientId: expectedClientId)
        guard let expiration = SIWCJSON.number(payload["exp"]),
              expiration > Date().timeIntervalSince1970 - 5 else {
            throw SIWCError("ChatGPT 登录凭据已过期", code: "id_token_expired")
        }
        if let issuedAt = SIWCJSON.number(payload["iat"]),
           issuedAt > Date().timeIntervalSince1970 + 300 {
            throw SIWCError("ChatGPT ID token 签发时间异常", code: "id_token_iat_invalid")
        }
        if let expectedNonce {
            guard let nonce = payload["nonce"] as? String, nonce == expectedNonce else {
                throw SIWCError("ChatGPT 登录 nonce 验证失败", code: "id_token_nonce_invalid")
            }
        }
        guard let subject = payload["sub"] as? String, !subject.isEmpty else {
            throw SIWCError("ChatGPT ID token 缺少用户身份", code: "id_token_subject_missing")
        }
        let authClaims = SIWCJWTAuthClaims.parse(payload: payload)
        return SIWCIDTokenClaims(
            subject: subject,
            email: payload["email"] as? String,
            name: payload["name"] as? String,
            chatgptAccountId: authClaims.accountId,
            chatgptPlanType: authClaims.planType
        )
    }

    func validateJWKForTesting(_ jwk: [String: Any]) throws -> Bool {
        _ = try publicKey(from: jwk)
        return true
    }

    private func verifyAudience(payload: [String: Any], expectedClientId: String) throws {
        let audiences: [String]
        if let aud = payload["aud"] as? String {
            audiences = [aud]
        } else if let aud = payload["aud"] as? [String] {
            audiences = aud
        } else {
            throw SIWCError("ChatGPT ID token 缺少 audience", code: "id_token_audience_missing")
        }
        guard audiences.contains(expectedClientId) else {
            throw SIWCError("ChatGPT ID token audience 不匹配", code: "id_token_audience_invalid")
        }
        if let azp = payload["azp"] as? String {
            guard azp == expectedClientId else {
                throw SIWCError("ChatGPT ID token azp 不匹配", code: "id_token_azp_invalid")
            }
        } else if audiences.count > 1 {
            throw SIWCError("ChatGPT ID token 缺少 azp", code: "id_token_azp_missing")
        }
    }

    private func signingKey(for keyID: String) throws -> SecKey {
        if let keyObject = try fetchJWKSIfNeeded(keyID: keyID) {
            return try publicKey(from: keyObject)
        }
        // Refresh once in case OpenAI rotated keys.
        jwks = []
        jwksFetchedAt = nil
        guard let keyObject = try fetchJWKSIfNeeded(keyID: keyID) else {
            throw SIWCError("未找到用于验证 ChatGPT ID token 的公钥", code: "jwks_key_missing")
        }
        return try publicKey(from: keyObject)
    }

    private func fetchJWKSIfNeeded(keyID: String) throws -> [String: Any]? {
        if let fetched = jwksFetchedAt, Date().timeIntervalSince(fetched) < 3600,
           let match = jwks.first(where: { ($0["kid"] as? String) == keyID }) {
            return match
        }
        let configuration = try discovery()
        let (data, response) = try SIWCHTTP.perform(URLRequest(url: configuration.jwksURI))
        guard response.statusCode == 200,
              let object = SIWCJSON.object(data),
              let keys = object["keys"] as? [[String: Any]] else {
            throw SIWCError("无法读取 OpenAI 签名公钥", code: "jwks_fetch_failed")
        }
        jwks = keys
        jwksFetchedAt = Date()
        return keys.first(where: { ($0["kid"] as? String) == keyID })
    }

    private func publicKey(from jwk: [String: Any]) throws -> SecKey {
        if let chain = jwk["x5c"] as? [String],
           let first = chain.first,
           let certificateData = Data(base64Encoded: first),
           let certificate = SecCertificateCreateWithData(nil, certificateData as CFData),
           let key = SecCertificateCopyKey(certificate) {
            return key
        }

        guard let modulusString = jwk["n"] as? String,
              let exponentString = jwk["e"] as? String,
              let modulus = SIWCBase64URL.decode(modulusString),
              let exponent = SIWCBase64URL.decode(exponentString) else {
            throw SIWCError("OpenAI 公钥格式无效", code: "jwks_key_invalid")
        }

        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
            kSecAttrKeyClass as String: kSecAttrKeyClassPublic,
        ]
        let candidates = [
            rsaPublicKeyDER(modulus: modulus, exponent: exponent, spki: true),
            rsaPublicKeyDER(modulus: modulus, exponent: exponent, spki: false),
        ]
        for candidate in candidates {
            var error: Unmanaged<CFError>?
            if let key = SecKeyCreateWithData(candidate as CFData, attributes as CFDictionary, &error) {
                return key
            }
        }
        throw SIWCError("无法构造 OpenAI RSA 公钥", code: "jwks_key_create_failed")
    }

    private func rsaPublicKeyDER(modulus: Data, exponent: Data, spki: Bool) -> Data {
        let rsaKey = derTLV(0x30, derInteger(modulus) + derInteger(exponent))
        guard spki else { return rsaKey }
        let algorithmIdentifier = derTLV(
            0x30,
            derTLV(0x06, Data([0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01])) + derTLV(0x05, Data())
        )
        let bitString = derTLV(0x03, Data([0x00]) + rsaKey)
        return derTLV(0x30, algorithmIdentifier + bitString)
    }

    private func derInteger(_ data: Data) -> Data {
        var bytes = data
        while bytes.count > 1 && bytes.first == 0 {
            bytes.removeFirst()
        }
        if let first = bytes.first, (first & 0x80) != 0 {
            bytes.insert(0, at: 0)
        }
        return derTLV(0x02, bytes)
    }

    private func derTLV(_ tag: UInt8, _ content: Data) -> Data {
        var result = Data([tag])
        result.append(derLength(content.count))
        result.append(content)
        return result
    }

    private func derLength(_ length: Int) -> Data {
        if length < 0x80 {
            return Data([UInt8(length)])
        }
        var value = length
        var bytes: [UInt8] = []
        while value > 0 {
            bytes.insert(UInt8(value & 0xFF), at: 0)
            value >>= 8
        }
        return Data([0x80 | UInt8(bytes.count)] + bytes)
    }
}
