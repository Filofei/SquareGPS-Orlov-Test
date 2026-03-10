//
//  AuthStorage.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation
import Security

final class AuthStorage {
	static let shared = AuthStorage()

	private let service = "com.squaregps.orlov.auth"
	private let account = "auth_hash"

	private init() {}

	func saveHash(_ hash: String) throws {
		guard let data = hash.data(using: .utf8) else { return }

		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrService as String: service,
			kSecAttrAccount as String: account
		]

		let attributes: [String: Any] = [
			kSecValueData as String: data
		]

		let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

		if status == errSecItemNotFound {
			var addQuery = query
			addQuery[kSecValueData as String] = data

			let addStatus = SecItemAdd(addQuery as CFDictionary, nil)

			guard addStatus == errSecSuccess else {
				throw KeychainError.unhandledError(addStatus)
			}

			return
		}

		guard status == errSecSuccess else {
			throw KeychainError.unhandledError(status)
		}
	}

	func getHash() throws -> String? {
		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrService as String: service,
			kSecAttrAccount as String: account,
			kSecReturnData as String: true,
			kSecMatchLimit as String: kSecMatchLimitOne
		]

		var result: AnyObject?
		let status = SecItemCopyMatching(query as CFDictionary, &result)

		if status == errSecItemNotFound {
			return nil
		}

		guard status == errSecSuccess else {
			throw KeychainError.unhandledError(status)
		}

		guard let data = result as? Data,
			  let hash = String(data: data, encoding: .utf8) else {
			return nil
		}

		return hash
	}

	func clearHash() throws {
		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrService as String: service,
			kSecAttrAccount as String: account
		]

		let status = SecItemDelete(query as CFDictionary)

		guard status == errSecSuccess || status == errSecItemNotFound else {
			throw KeychainError.unhandledError(status)
		}
	}

	var isAuthorized: Bool {
		(try? getHash()) != nil
	}
}

enum KeychainError: Error {
	case unhandledError(OSStatus)
}
