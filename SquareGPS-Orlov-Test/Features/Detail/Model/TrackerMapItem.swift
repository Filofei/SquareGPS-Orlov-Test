//
//  TrackerMapItem.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import MapKit

struct TrackerMapItem: Identifiable, Equatable {
	let id: Int
	let title: String
	let coordinate: CLLocationCoordinate2D
	let isCurrent: Bool
	let heading: Double

	static func == (lhs: TrackerMapItem, rhs: TrackerMapItem) -> Bool {
		lhs.id == rhs.id &&
		lhs.title == rhs.title &&
		lhs.coordinate.latitude == rhs.coordinate.latitude &&
		lhs.coordinate.longitude == rhs.coordinate.longitude &&
		lhs.isCurrent == rhs.isCurrent &&
		lhs.heading == rhs.heading
	}
}
