//
//  MainViewModel.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import Foundation
import Combine
import CoreData

@MainActor
final class MainViewModel: ObservableObject {
	@Published var trackersList: [TrackerItem] = []
	@Published var isLoading = false
	@Published var errorMessage: String?
	@Published var toastMessage: String?

	private let authError = "Не удалось войти в аккаунт"
	private let fetchTrackersError = "Не удалось загрузить список трекеров"
	private let fetchCachedTrackersError = "Не удалось загрузить список сохраненных трекеров"
	private let refreshTrackersError = "Не удалось обновить список трекеров"

	private let storage: TrackerStorage

	init(context: NSManagedObjectContext) {
		self.storage = TrackerStorage(context: context)
	}

	func authenticate() async {
		guard !AuthStorage.shared.isAuthorized else {
			return
		}

		isLoading = true

		do {
			let login = "demo-eu@navixy.com"
			let password = "123456"
			let authRequest = AuthRequest(login: login, password: password)

			let authResponse = try await NetworkService.shared.request(
				url: APIEndpoint.auth.url,
				method: .post,
				body: authRequest,
				responseType: AuthResponse.self
			)

			try AuthStorage.shared.saveHash(authResponse.hash)
		} catch {
			errorMessage = authError
		}

		isLoading = false
	}

	func loadItems() async {
		guard let hash = try? AuthStorage.shared.getHash() else {
			do {
				trackersList = try storage.fetchTrackers()
				errorMessage = nil
			} catch {
				errorMessage = authError
			}
			return
		}

		isLoading = true
		errorMessage = nil

		do {
			let trackersRequest = TrackersRequest(hash: hash)

			let trackersResponse = try await NetworkService.shared.request(
				url: APIEndpoint.trackerList.url,
				method: .post,
				body: trackersRequest,
				responseType: TrackersResponse.self
			)

			try storage.save(trackers: trackersResponse.list)
			trackersList = try storage.fetchTrackers()
			errorMessage = nil
		} catch {
			do {
				let cachedTrackers = try storage.fetchTrackers()
				trackersList = cachedTrackers

				if cachedTrackers.isEmpty {
					errorMessage = fetchTrackersError
				} else {
					toastMessage = refreshTrackersError
				}
			} catch {
				errorMessage = fetchTrackersError
			}
		}

		isLoading = false
	}

	func loadCachedItems() {
		do {
			trackersList = try storage.fetchTrackers()
		} catch {
			print("\(fetchCachedTrackersError) \(error)")
		}
	}
}
