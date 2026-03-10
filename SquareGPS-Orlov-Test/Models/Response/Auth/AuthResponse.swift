//
//  AuthResponse.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation

struct AuthResponse: Decodable {
	let success: Bool
	let type: String
	let hash: String
}
