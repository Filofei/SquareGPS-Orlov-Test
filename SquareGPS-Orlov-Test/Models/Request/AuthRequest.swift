//
//  AuthRequest.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation

struct AuthRequest: Encodable {
	let login: String
	let password: String
}
