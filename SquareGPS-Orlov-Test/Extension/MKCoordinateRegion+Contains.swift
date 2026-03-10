//
//  MKCoordinateRegion+Contains.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 11. 3. 2026..
//

import MapKit

extension MKCoordinateRegion {
	func contains(_ coordinate: CLLocationCoordinate2D) -> Bool {
		let latMin = center.latitude - span.latitudeDelta / 2
		let latMax = center.latitude + span.latitudeDelta / 2
		let lonMin = center.longitude - span.longitudeDelta / 2
		let lonMax = center.longitude + span.longitudeDelta / 2

		return coordinate.latitude >= latMin &&
			   coordinate.latitude <= latMax &&
			   coordinate.longitude >= lonMin &&
			   coordinate.longitude <= lonMax
	}
}
