//
//  AppCoordinatorView.swift
//  Bosnia Road Traffic
//

import SwiftUI

/// Hosts the navigation stack that is driven by the `AppCoordinator`.
struct AppCoordinatorView: View {

    @Bindable var coordinator: AppCoordinator

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView(viewModel: coordinator.homeViewModel)
                .navigationDestination(for: AppRoute.self) { route in
                    coordinator.view(for: route)
                }
        }
        .onChange(of: coordinator.path) { _, _ in
            coordinator.pathDidChange()
        }
        .sheet(item: $coordinator.sheet) { sheet in
            coordinator.view(for: sheet)
        }
    }
}
