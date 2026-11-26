//
//  RadarsCoordinator.swift
//  Bosnia Road Traffic
//

import Foundation

/// Flow of the radars map: details, filter and reporting a new radar.
@MainActor
final class RadarsCoordinator: Coordinator {

    private weak var router: StackRouter?
    private let factory: ViewModelFactory
    private weak var mapViewModel: RadarsMapViewModel?

    init(router: StackRouter, factory: ViewModelFactory) {
        self.router = router
        self.factory = factory
    }

    func makeMapViewModel() -> RadarsMapViewModel {
        let viewModel = factory.makeRadarsMapViewModel()
        viewModel.navigation = self
        mapViewModel = viewModel
        return viewModel
    }

    private func reloadMap() {
        guard let mapViewModel else { return }
        Task { await mapViewModel.reload() }
    }
}

extension RadarsCoordinator: RadarsMapNavigation {

    func showDetails(for radar: Radar) {
        let viewModel = factory.makeDetailsViewModel(content: DetailsContent(radar: radar))
        viewModel.navigation = self
        router?.present(.details(viewModel))
    }

    func showFilter(_ filter: FilterViewModel) {
        router?.present(.filter(filter))
    }

    func showReport(at coordinate: GeoCoordinate) {
        let viewModel = factory.makeRadarReportViewModel(coordinate: coordinate)
        viewModel.navigation = self
        router?.push(.radarReport(viewModel))
    }

    func closeMap() {
        router?.pop()
    }
}

extension RadarsCoordinator: ReportNavigation {

    func reportDidFinish() {
        router?.pop()
        reloadMap()
    }
}

extension RadarsCoordinator: DetailsNavigation {

    func detailsDidChange() {
        reloadMap()
    }

    func detailsDidDeleteElement() {
        router?.dismissSheet()
        reloadMap()
    }
}
