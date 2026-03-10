//
//  TrackerCellView.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import SwiftUI

struct TrackerCellView: View {
	let title: String
	let subtitle: String

	var body: some View {
		VStack(alignment: .leading, spacing: 6) {
			Text(title)
				.font(.headline)

			Text(subtitle)
				.font(.subheadline)
				.foregroundColor(.secondary)
		}
		.padding(.vertical, 8)
	}
}
