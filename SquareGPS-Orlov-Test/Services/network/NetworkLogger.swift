//
//  NetworkLogger.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation

final class NetworkLogger {
	static let shared = NetworkLogger()

	private init() {}

	func logRequest(_ request: URLRequest) {
		print("")
		print("---------- 🚀 REQUEST ----------")

		if let method = request.httpMethod,
		   let url = request.url?.absoluteString {
			print("\(method) \(url)")
		}

		if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
			print("")
			print("Headers:")
			headers.forEach { key, value in
				print("  \(key): \(value)")
			}
		}

		if let body = request.httpBody, !body.isEmpty {
			print("")
			print("Body:")
			print(prettyPrintedBody(from: body))
		}

		print("-------- END REQUEST --------")
		print("")
	}

	func logResponse(
		data: Data?,
		response: URLResponse?,
		error: Error?
	) {
		print("")
		print("---------- 📦 RESPONSE ----------")

		if let error {
			print("Error: \(error.localizedDescription)")
		}

		guard let httpResponse = response as? HTTPURLResponse else {
			print("Invalid response")
			print("-------- END RESPONSE --------")
			print("")
			return
		}

		print("Status code: \(httpResponse.statusCode)")

		if let url = httpResponse.url?.absoluteString {
			print("URL: \(url)")
		}

		if !httpResponse.allHeaderFields.isEmpty {
			print("")
			print("Headers:")
			httpResponse.allHeaderFields.forEach { key, value in
				print("  \(key): \(value)")
			}
		}

		if let data, !data.isEmpty {
			print("")
			print("Body:")
			print(prettyPrintedBody(from: data))
		}

		print("-------- END RESPONSE --------")
		print("")
	}

	private func prettyPrintedBody(from data: Data) -> String {
		if let jsonObject = try? JSONSerialization.jsonObject(with: data),
		   let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted]),
		   let prettyString = String(data: prettyData, encoding: .utf8) {
			return prettyString
		}

		return String(data: data, encoding: .utf8) ?? "Unable to decode body"
	}
}
