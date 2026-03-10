//
//  APIEndpoint.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation

enum APIEndpoint {
	static let baseURL = URL(string: "https://api.eu.navixy.com/v2/")!

	case auth
	case trackerList
	case states

	var path: String {
		switch self {
		case .auth:
			return "user/auth"
		case .trackerList:
			return "tracker/list"
		case .states:
			return "tracker/get_states"
		}
	}

	var url: URL {
		APIEndpoint.baseURL.appendingPathComponent(path)
	}
}
