//
//  TrackersResponse.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation

struct TrackersResponse: Decodable {
	let success: Bool
	let list: [TrackerItem]
}
