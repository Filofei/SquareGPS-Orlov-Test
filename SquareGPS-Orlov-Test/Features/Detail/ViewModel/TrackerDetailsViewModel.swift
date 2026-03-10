//
//  TrackerDetailsViewModel.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation
import Combine
import MapKit

@MainActor
final class TrackerDetailsViewModel: ObservableObject {
	@Published var trackersStates: TrackersStatesResponse?
	@Published var isLoading = false
	@Published var errorMessage: String?

	let currentTracker: TrackerItem
	let allTrackers: [TrackerItem]

	var currentTrackerGPS: TrackerGPS? {
		trackersStates?.states.first(
			where: { $0.key == String(currentTracker.id) }
		)?.value.gps
	}

	var mapItems: [TrackerMapItem] {
		allTrackers.compactMap { tracker in
			guard
				let state = trackersStates?.states[String(tracker.id)],
				let lat = state.gps?.location?.lat,
				let lng = state.gps?.location?.lng
			else {
				return nil
			}

			return TrackerMapItem(
				id: tracker.id,
				title: tracker.label,
				coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng),
				isCurrent: tracker.id == currentTracker.id,
				heading: Double(state.gps?.heading ?? 0)
			)
		}
	}

	var mapRegion: MKCoordinateRegion? {
		guard !mapItems.isEmpty else { return nil }

		if let current = mapItems.first(where: { $0.isCurrent }) {
			return MKCoordinateRegion(
				center: current.coordinate,
				span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
			)
		}

		return MKCoordinateRegion(
			center: mapItems[0].coordinate,
			span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
		)
	}

	private var pollingTask: Task<Void, Never>?

	private let authError = "Не удалось войти в аккаунт"
	private let fetchStatesError = "Не удалось загрузить состояние трекеров"

	init(currentTracker: TrackerItem, allTrackers: [TrackerItem]) {
		self.currentTracker = currentTracker
		self.allTrackers = allTrackers
	}

	deinit {
		pollingTask?.cancel()
	}

	func startPolling() {
		guard pollingTask == nil else { return }

		pollingTask = Task { [weak self] in
			guard let self else { return }

			await self.loadStates()

			while !Task.isCancelled {
				do {
					try await Task.sleep(for: .seconds(5))
					await self.loadStates()
				} catch {
					break
				}
			}
		}
	}

	func stopPolling() {
		pollingTask?.cancel()
		pollingTask = nil
	}

	func loadStates() async {
		guard let hash = try? AuthStorage.shared.getHash() else {
			errorMessage = authError
			return
		}

		let trackerIDs = allTrackers.map(\.id)

		guard !trackerIDs.isEmpty else {
			trackersStates = nil
			return
		}

		isLoading = true
		errorMessage = nil

		do {
			let request = TrackersStatesRequest(
				hash: hash,
				trackers: trackerIDs,
				allowNotExist: true,
				listBlocked: true
			)

			let response = try await NetworkService.shared.request(
				url: APIEndpoint.states.url,
				method: .post,
				body: request,
				responseType: TrackersStatesResponse.self
			)

			trackersStates = response
		} catch {
			errorMessage = fetchStatesError
		}

		isLoading = false
	}
}
