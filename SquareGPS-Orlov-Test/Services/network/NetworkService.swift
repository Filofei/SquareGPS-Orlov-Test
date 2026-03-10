//
//  NetworkService.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation

final class NetworkService {
	static let shared = NetworkService()

	private init() {}

	enum NetworkError: Error {
		case invalidResponse
		case statusCode(Int)
		case noData
	}

	func request<T: Decodable>(
		url: URL,
		method: HTTPMethod,
		headers: [String: String] = [:],
		body: Data? = nil,
		responseType: T.Type
	) async throws -> T {
		var request = URLRequest(url: url)
		request.httpMethod = method.rawValue
		request.httpBody = body

		headers.forEach { key, value in
			request.setValue(value, forHTTPHeaderField: key)
		}

		return try await perform(request: request, responseType: responseType)
	}

	func request<T: Decodable, Body: Encodable>(
		url: URL,
		method: HTTPMethod,
		headers: [String: String] = [:],
		body: Body,
		responseType: T.Type
	) async throws -> T {
		let bodyData = try JSONEncoder().encode(body)

		var updatedHeaders = headers
		if updatedHeaders["Content-Type"] == nil {
			updatedHeaders["Content-Type"] = "application/json"
		}

		var request = URLRequest(url: url)
		request.httpMethod = method.rawValue
		request.httpBody = bodyData

		updatedHeaders.forEach { key, value in
			request.setValue(value, forHTTPHeaderField: key)
		}

		return try await perform(request: request, responseType: responseType)
	}

	private func perform<T: Decodable>(
		request: URLRequest,
		responseType: T.Type
	) async throws -> T {
		NetworkLogger.shared.logRequest(request)

		do {
			let (data, response) = try await URLSession.shared.data(for: request)

			NetworkLogger.shared.logResponse(
				data: data,
				response: response,
				error: nil
			)

			guard let httpResponse = response as? HTTPURLResponse else {
				throw NetworkError.invalidResponse
			}

			guard 200...299 ~= httpResponse.statusCode else {
				throw NetworkError.statusCode(httpResponse.statusCode)
			}

			guard !data.isEmpty else {
				throw NetworkError.noData
			}

			return try JSONDecoder().decode(T.self, from: data)
		} catch {
			NetworkLogger.shared.logResponse(
				data: nil,
				response: nil,
				error: error
			)
			throw error
		}
	}
}
