import Darwin
import Foundation
import Security

private let service = "local.chatgpt.plus.siwc.v4"
private let account = "profile-v1"
private let expectedParent = "/Applications/ChatGPT Plus.app/Contents/MacOS/ChatGPTPlusNative"
private let maximumPayloadBytes = 2 * 1024 * 1024

private let noInteraction: [String: Any] = [
    kSecUseAuthenticationUI as String: kSecUseAuthenticationUIFail,
]

private func fail(_ message: String, code: Int32 = 1) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(code)
}

private func processPath(_ pid: pid_t) -> String? {
    var buffer = [CChar](repeating: 0, count: 4096)
    let length = proc_pidpath(pid, &buffer, UInt32(buffer.count))
    guard length > 0 else { return nil }
    return String(cString: buffer)
}

private func verifyCaller() {
    let parent = processPath(getppid()) ?? ""
    guard parent == expectedParent else {
        fail("Keychain helper rejected caller: \(parent)", code: 77)
    }
}

private func baseQuery() -> [String: Any] {
    [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service,
        kSecAttrAccount as String: account,
    ].merging(noInteraction) { _, value in value }
}

private func readCredential() -> Never {
    var query = baseQuery()
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status == errSecItemNotFound || status == errSecAuthFailed || status == errSecInteractionNotAllowed {
        exit(2)
    }
    guard status == errSecSuccess, let data = item as? Data else {
        fail("Keychain read failed: \(status)")
    }
    FileHandle.standardOutput.write(data)
    exit(0)
}

private func saveCredential() -> Never {
    let input = FileHandle.standardInput.readDataToEndOfFile()
    guard !input.isEmpty else { fail("Keychain save payload is empty") }
    guard input.count <= maximumPayloadBytes else { fail("Keychain save payload is too large") }

    let query = baseQuery()
    let update: [String: Any] = [kSecValueData as String: input]
    let updateStatus = SecItemUpdate(query as CFDictionary, update as CFDictionary)
    if updateStatus == errSecSuccess { exit(0) }
    guard updateStatus == errSecItemNotFound else {
        fail("Keychain update failed: \(updateStatus)")
    }

    var trust: SecTrustedApplication?
    let executablePath = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath().path
    let trustStatus = SecTrustedApplicationCreateFromPath(executablePath, &trust)
    var access: SecAccess?
    let accessStatus: OSStatus
    if trustStatus == errSecSuccess, let trust {
        accessStatus = SecAccessCreate("ChatGPT Plus OAuth 登录凭据" as CFString, [trust] as CFArray, &access)
    } else {
        accessStatus = trustStatus
    }
    guard accessStatus == errSecSuccess, let access else {
        fail("Keychain ACL creation failed: \(accessStatus)")
    }

    var add = query
    add[kSecValueData as String] = input
    add[kSecAttrAccess as String] = access
    add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    let addStatus = SecItemAdd(add as CFDictionary, nil)
    guard addStatus == errSecSuccess else {
        fail("Keychain add failed: \(addStatus)")
    }
    exit(0)
}

private func deleteCredential() -> Never {
    let status = SecItemDelete(baseQuery() as CFDictionary)
    guard status == errSecSuccess || status == errSecItemNotFound else {
        fail("Keychain delete failed: \(status)")
    }
    exit(0)
}

verifyCaller()
let command = CommandLine.arguments.dropFirst().first ?? ""
switch command {
case "read": readCredential()
case "save": saveCredential()
case "delete": deleteCredential()
default: fail("Unsupported Keychain helper command: \(command)", code: 64)
}
