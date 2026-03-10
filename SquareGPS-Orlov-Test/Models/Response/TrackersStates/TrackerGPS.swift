//
//  TrackerGPS.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TrackerGPS: Decodable {
	let updated: String
	let signalLevel: Int?
	let location: TrackerLocation?
	let heading: Int?
	let speed: Int?
	let alt: Int?

	enum CodingKeys: String, CodingKey {
		case updated
		case signalLevel = "signal_level"
		case location
		case heading
		case speed
		case alt
	}
}
