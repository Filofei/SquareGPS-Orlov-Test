//
//  TrackersStatesResponse.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TrackersStatesResponse: Decodable {
	let userTime: String
	let states: [String: TrackerState]
	let blocked: [Int]?
	let notExist: [Int]?
	let success: Bool

	enum CodingKeys: String, CodingKey {
		case userTime = "user_time"
		case states
		case blocked
		case notExist = "not_exist"
		case success
	}
}
