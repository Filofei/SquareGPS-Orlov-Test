//
//  TrackerGSM.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TrackerGSM: Decodable {
	let updated: String?
	let signalLevel: Int?
	let networkName: String?
	let roaming: Bool?

	enum CodingKeys: String, CodingKey {
		case updated
		case signalLevel = "signal_level"
		case networkName = "network_name"
		case roaming
	}
}
