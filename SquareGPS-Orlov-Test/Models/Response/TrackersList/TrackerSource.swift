//
//  TrackerSource.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

struct TrackerSource: Decodable {
	let id: Int
	let deviceId: String?
	let model: String?
	let blocked: Bool?
	let tariffId: Int?
	let statusListingId: Int?
	let creationDate: String?
	let tariffEndDate: String?
	let phone: String?

	enum CodingKeys: String, CodingKey {
		case id
		case deviceId = "device_id"
		case model
		case blocked
		case tariffId = "tariff_id"
		case statusListingId = "status_listing_id"
		case creationDate = "creation_date"
		case tariffEndDate = "tariff_end_date"
		case phone
	}
}
