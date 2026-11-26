//
//  AppCoordinator.swift
//  Bosnia Road Traffic
//

import SwiftUI

/// Root coordinator. Owns the navigation stack and the modal presentation,
/// starts the feature flows and builds the views for routes and sheets.
@MainActor
@Observable
final class AppCoordinator: Coordinator, StackRouter {

    var path: [AppRoute] = []
    var sheet: AppSheet?

    @ObservationIgnored private let factory: ViewModelFactory
    @ObservationIgnored private var children: [ObjectIdentifier: Coordinator] = [:]
    @ObservationIgnored private(set) lazy var homeViewModel: HomeViewModel = factory.makeHomeViewModel(navigation: self)

    init(factory: ViewModelFactory) {
        self.factory = factory
    }

    // MARK: - StackRouter

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func present(_ sheet: AppSheet) {
        self.sheet = sheet
    }

    func dismissSheet() {
        sheet = nil
    }

    // MARK: - Views

    @ViewBuilder
    func view(for route: AppRoute) -> some View {
        switch route {
        case .radars(let viewModel):
            RadarsMapView(viewModel: viewModel)
        case .roadConditions(let viewModel):
            RoadConditionsMapView(viewModel: viewModel)
        case .radarReport(let viewModel):
            RadarReportView(viewModel: viewModel)
        case .roadConditionReport(let viewModel):
            RoadConditionReportView(viewModel: viewModel)
        }
    }

    @ViewBuilder
    func view(for sheet: AppSheet) -> some View {
        switch sheet {
        case .filter(let viewModel):
            FilterView(viewModel: viewModel)
        case .details(let viewModel):
            DetailsView(viewModel: viewModel)
        }
    }

    // MARK: - Child coordinators

    /// Child coordinators live as long as their root screen is on the navigation stack.
    /// Called whenever the stack changes, including swipe-back gestures.
    func pathDidChange() {
        let activeIDs: Set<ObjectIdentifier> = Set(path.compactMap { route in
            switch route {
            case .radars(let viewModel): return ObjectIdentifier(viewModel)
            case .roadConditions(let viewModel): return ObjectIdentifier(viewModel)
            case .radarReport, .roadConditionReport: return nil
            }
        })
        children = children.filter { activeIDs.contains($0.key) }
    }
}

// MARK: - Home

extension AppCoordinator: HomeNavigation {

    func showRadars() {
        let coordinator = RadarsCoordinator(router: self, factory: factory)
        let viewModel = coordinator.makeMapViewModel()
        children[ObjectIdentifier(viewModel)] = coordinator
        push(.radars(viewModel))
    }

    func showRoadConditions() {
        let coordinator = RoadConditionsCoordinator(router: self, factory: factory)
        let viewModel = coordinator.makeMapViewModel()
        children[ObjectIdentifier(viewModel)] = coordinator
        push(.roadConditions(viewModel))
    }
}
