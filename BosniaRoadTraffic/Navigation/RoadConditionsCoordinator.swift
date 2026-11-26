//
//  RoadConditionsCoordinator.swift
//  Bosnia Road Traffic
//

import Foundation

/// Flow of the road conditions map: details, general information, filter and reporting a new road condition.
@MainActor
final class RoadConditionsCoordinator: Coordinator {

    private weak var router: StackRouter?
    private let factory: ViewModelFactory
    private weak var mapViewModel: RoadConditionsMapViewModel?

    init(router: StackRouter, factory: ViewModelFactory) {
        self.router = router
        self.factory = factory
    }

    func makeMapViewModel() -> RoadConditionsMapViewModel {
        let viewModel = factory.makeRoadConditionsMapViewModel()
        viewModel.navigation = self
        mapViewModel = viewModel
        return viewModel
    }

    private func reloadMap() {
        guard let mapViewModel else { return }
        Task { await mapViewModel.reload() }
    }
}

extension RoadConditionsCoordinator: RoadConditionsMapNavigation {

    func showDetails(for roadCondition: RoadCondition) {
        let viewModel = factory.makeDetailsViewModel(content: DetailsContent(roadCondition: roadCondition))
        viewModel.navigation = self
        router?.present(.details(viewModel))
    }

    func showRoadInformation(_ information: RoadConditionDetails) {
        let viewModel = factory.makeDetailsViewModel(content: DetailsContent(roadInformation: information))
        viewModel.navigation = self
        router?.present(.details(viewModel))
    }

    func showFilter(_ filter: FilterViewModel) {
        router?.present(.filter(filter))
    }

    func showReport(at coordinate: GeoCoordinate) {
        let viewModel = factory.makeRoadConditionReportViewModel(coordinate: coordinate)
        viewModel.navigation = self
        router?.push(.roadConditionReport(viewModel))
    }

    func closeMap() {
        router?.pop()
    }
}

extension RoadConditionsCoordinator: ReportNavigation {

    func reportDidFinish() {
        router?.pop()
        reloadMap()
    }
}

extension RoadConditionsCoordinator: DetailsNavigation {

    func detailsDidChange() {
        reloadMap()
    }

    func detailsDidDeleteElement() {
        router?.dismissSheet()
        reloadMap()
    }
}
