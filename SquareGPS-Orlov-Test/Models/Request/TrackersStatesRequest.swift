//
//  TrackersStatesRequest.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TrackersStatesRequest: Encodable {
	let hash: String
	let trackers: [Int]
	let allowNotExist: Bool
	let listBlocked: Bool

	enum CodingKeys: String, CodingKey {
		case hash
		case trackers
		case allowNotExist = "allow_not_exist"
		case listBlocked = "list_blocked"
	}
}
