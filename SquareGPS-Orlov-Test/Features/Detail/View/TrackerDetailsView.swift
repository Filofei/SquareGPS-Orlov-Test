//
//  TrackerDetailsView.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import SwiftUI
import Combine
import MapKit

struct TrackerDetailsView: View {
	@StateObject private var viewModel: TrackerDetailsViewModel
	@Environment(\.scenePhase) private var scenePhase

	@State private var position: MapCameraPosition = .automatic
	@State private var visibleRegion: MKCoordinateRegion?
	@State private var didSetInitialRegion = false
	@State private var animatedCurrentCoordinate: CLLocationCoordinate2D?
	@State private var animationTask: Task<Void, Never>?

	init(currentTracker: TrackerItem, allTrackers: [TrackerItem]) {
		_viewModel = StateObject(
			wrappedValue: TrackerDetailsViewModel(
				currentTracker: currentTracker,
				allTrackers: allTrackers
			)
		)
	}

	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Text(viewModel.currentTracker.label)
					.font(.largeTitle)
					.fontWeight(.bold)

				VStack(alignment: .leading, spacing: 8) {
					Text("ID: \(String(viewModel.currentTracker.id))")
					Text("Model: \(viewModel.currentTracker.source.model ?? "")")
					Text("Device ID: \(viewModel.currentTracker.source.deviceId ?? "")")
					Spacer()
						.frame(height: 16)
					if let latitude = viewModel.currentTrackerGPS?.location?.lat {
						Text("LAT: \(latitude)")
					}
					if let longitude = viewModel.currentTrackerGPS?.location?.lng {
						Text("LAT: \(longitude)")
					}
					if let heading = viewModel.currentTrackerGPS?.heading {
						Text("Heading: \(heading)")
					}
				}
				.font(.body)

				if !viewModel.mapItems.isEmpty {
					Map(position: $position) {
						ForEach(viewModel.mapItems) { item in
							if item.isCurrent {
								if let animatedCurrentCoordinate {
									Annotation(item.title, coordinate: animatedCurrentCoordinate, anchor: .bottom) {
										Image(systemName: "location.circle.fill")
											.font(.title)
											.rotationEffect(.degrees(item.heading - 35))
									}
								}
							} else {
								Marker(item.title, coordinate: item.coordinate)
									.tint(.gray)
							}
						}
					}
					.frame(height: 300)
					.clipShape(RoundedRectangle(cornerRadius: 12))
					.onAppear {
						guard !didSetInitialRegion else { return }
						guard let region = viewModel.mapRegion else { return }

						position = .region(region)
						visibleRegion = region
						didSetInitialRegion = true

						if let currentItem = viewModel.mapItems.first(where: { $0.isCurrent }) {
							animatedCurrentCoordinate = currentItem.coordinate
						}
					}
					.onMapCameraChange(frequency: .continuous) { context in
						visibleRegion = context.region
					}
					.onChange(of: viewModel.mapItems) { _, newItems in
						guard let currentItem = newItems.first(where: { $0.isCurrent }) else { return }

						animateCurrentMarker(to: currentItem.coordinate)

						guard let visibleRegion else { return }
						if !visibleRegion.contains(currentItem.coordinate) {
							let newRegion = MKCoordinateRegion(
								center: currentItem.coordinate,
								span: visibleRegion.span
							)
							position = .region(newRegion)
						}
					}
					.onDisappear {
						animationTask?.cancel()
					}
				}
			}
			.frame(maxWidth: .infinity, alignment: .leading)
			.padding(.horizontal, 20)
		}
		.navigationTitle("Описание трекера")
		.navigationBarTitleDisplayMode(.inline)
		.task {
			viewModel.startPolling()
		}
		.onDisappear {
			viewModel.stopPolling()
		}
		.onChange(of: scenePhase) { _, newPhase in
			switch newPhase {
			case .active:
				viewModel.startPolling()
			case .inactive, .background:
				viewModel.stopPolling()
			@unknown default:
				viewModel.stopPolling()
			}
		}
	}

	@MainActor
	private func animateCurrentMarker(
		to newCoordinate: CLLocationCoordinate2D,
		duration: TimeInterval = 3.0,
		steps: Int = 180
	) {
		animationTask?.cancel()

		guard let oldCoordinate = animatedCurrentCoordinate else {
			animatedCurrentCoordinate = newCoordinate
			return
		}

		animationTask = Task { @MainActor in
			for step in 1...steps {
				if Task.isCancelled { return }

				let progress = Double(step) / Double(steps)

				let lat = oldCoordinate.latitude + (newCoordinate.latitude - oldCoordinate.latitude) * progress
				let lon = oldCoordinate.longitude + (newCoordinate.longitude - oldCoordinate.longitude) * progress
				let calculatedDuration = Int(duration * 1000 / Double(steps))

				animatedCurrentCoordinate = CLLocationCoordinate2D(
					latitude: lat,
					longitude: lon
				)

				try? await Task.sleep(for: .milliseconds(calculatedDuration))
			}

			animatedCurrentCoordinate = newCoordinate
		}
	}
}
