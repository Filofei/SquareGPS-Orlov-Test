//
//  MainView.swift
//  SquareGPS-Orlov-Test
//
//  Created by Roman on 10. 3. 2026..
//

import CoreData
import SwiftUI

struct MainView: View {
	@StateObject private var viewModel: MainViewModel
	@State private var didAppear = false

	var statusBarHeight: CGFloat {
		UIApplication.shared.connectedScenes
			.compactMap { $0 as? UIWindowScene }
			.first?
			.statusBarManager?
			.statusBarFrame.height ?? 0
	}

	init(context: NSManagedObjectContext) {
		_viewModel = StateObject(wrappedValue: MainViewModel(context: context))
	}

	var body: some View {
		NavigationView {
			ZStack(alignment: .top) {
				contentView

				toastOverlay
			}
			.navigationTitle("Список трекеров")
			.task {
				guard !didAppear else { return }
				didAppear = true

				viewModel.loadCachedItems()
				await viewModel.authenticate()
				await viewModel.loadItems()
			}
			.task(id: viewModel.toastMessage) {
				guard viewModel.toastMessage != nil else { return }

				try? await Task.sleep(for: .seconds(2))

				withAnimation(.easeInOut(duration: 0.2)) {
					viewModel.toastMessage = nil
				}
			}
		}
	}

	@ViewBuilder
	private var contentView: some View {
		if viewModel.isLoading && viewModel.trackersList.isEmpty {
			ProgressView()
		} else if let errorMessage = viewModel.errorMessage {
			Text(errorMessage)
		} else {
			List(viewModel.trackersList, id: \.id) { item in
				NavigationLink {
					TrackerDetailsView(
						currentTracker: item,
						allTrackers: viewModel.trackersList
					)
				} label: {
					TrackerCellView(
						title: item.label,
						subtitle: "ID: \(item.id)"
					)
				}
			}
			.refreshable {
				await viewModel.loadItems()
			}
		}
	}

	private var toastOverlay: some View {
		VStack {
			if let message = viewModel.toastMessage {
				ToastView(message: message)
					.padding(.top, statusBarHeight + 16)
					.padding(.horizontal, 16)
					.transition(.opacity)
			}

			Spacer()
		}
		.ignoresSafeArea(edges: .top)
		.allowsHitTesting(false)
		.zIndex(1000)
		.animation(.easeInOut(duration: 0.2), value: viewModel.toastMessage)
	}
}
