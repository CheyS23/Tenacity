import Foundation
import Security

/// Stores small secrets (the AI voice service key) in the phone's keychain rather
/// than in plain settings.
enum Keychain {
    private static let service = "com.example.tenacity"

    private static func query(for key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
    }

    /// Saves a value, replacing any earlier one. An empty value deletes it.
    static func set(_ value: String, for key: String) {
        SecItemDelete(query(for: key) as CFDictionary)
        guard !value.isEmpty else { return }
        var item = query(for: key)
        item[kSecValueData as String] = Data(value.utf8)
        // Readable with the phone locked, so commentary keeps working mid-run.
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(item as CFDictionary, nil)
    }

    static func get(_ key: String) -> String? {
        var item = query(for: key)
        item[kSecReturnData as String] = true
        item[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(item as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
