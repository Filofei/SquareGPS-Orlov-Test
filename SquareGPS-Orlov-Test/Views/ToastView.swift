//
//  ToastView.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 11. 3. 2026..
//

import SwiftUI

struct ToastView: View {
	let message: String

	var body: some View {
		Text(message)
			.font(.subheadline)
			.foregroundStyle(.white)
			.padding(.horizontal, 16)
			.padding(.vertical, 12)
			.background(.black.opacity(0.85))
			.clipShape(Capsule())
			.shadow(radius: 6)
			.padding(.horizontal, 16)
	}
}
