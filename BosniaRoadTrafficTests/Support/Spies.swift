//
//  Spies.swift
//  BosniaRoadTrafficTests
//

import Foundation
@testable import Bosnia_Road_Traffic

@MainActor
final class StackRouterSpy: StackRouter {
    private(set) var pushedRoutes: [AppRoute] = []
    private(set) var popCount = 0
    private(set) var presentedSheets: [AppSheet] = []
    private(set) var dismissSheetCount = 0

    func push(_ route: AppRoute) { pushedRoutes.append(route) }
    func pop() { popCount += 1 }
    func present(_ sheet: AppSheet) { presentedSheets.append(sheet) }
    func dismissSheet() { dismissSheetCount += 1 }
}

@MainActor
final class HomeNavigationSpy: HomeNavigation {
    private(set) var showRadarsCount = 0
    private(set) var showRoadConditionsCount = 0

    func showRadars() { showRadarsCount += 1 }
    func showRoadConditions() { showRoadConditionsCount += 1 }
}

@MainActor
final class RadarsNavigationSpy: RadarsMapNavigation {
    private(set) var detailsRadars: [Radar] = []
    private(set) var filters: [FilterViewModel] = []
    private(set) var reportCoordinates: [GeoCoordinate] = []
    private(set) var closeCount = 0

    func showDetails(for radar: Radar) { detailsRadars.append(radar) }
    func showFilter(_ filter: FilterViewModel) { filters.append(filter) }
    func showReport(at coordinate: GeoCoordinate) { reportCoordinates.append(coordinate) }
    func closeMap() { closeCount += 1 }
}

@MainActor
final class RoadConditionsNavigationSpy: RoadConditionsMapNavigation {
    private(set) var detailsRoadConditions: [RoadCondition] = []
    private(set) var informations: [RoadConditionDetails] = []
    private(set) var filters: [FilterViewModel] = []
    private(set) var reportCoordinates: [GeoCoordinate] = []
    private(set) var closeCount = 0

    func showDetails(for roadCondition: RoadCondition) { detailsRoadConditions.append(roadCondition) }
    func showRoadInformation(_ information: RoadConditionDetails) { informations.append(information) }
    func showFilter(_ filter: FilterViewModel) { filters.append(filter) }
    func showReport(at coordinate: GeoCoordinate) { reportCoordinates.append(coordinate) }
    func closeMap() { closeCount += 1 }
}

@MainActor
final class DetailsNavigationSpy: DetailsNavigation {
    private(set) var changeCount = 0
    private(set) var deleteCount = 0

    func detailsDidChange() { changeCount += 1 }
    func detailsDidDeleteElement() { deleteCount += 1 }
}

@MainActor
final class ReportNavigationSpy: ReportNavigation {
    private(set) var finishCount = 0

    func reportDidFinish() { finishCount += 1 }
}

/// Builds real screen models on top of fake repositories.
@MainActor
final class FakeViewModelFactory: ViewModelFactory {
    let radarRepository = FakeRadarRepository()
    let roadConditionRepository = FakeRoadConditionRepository()
    let network = FakeNetworkMonitor()
    let location = FakeLocation(currentCoordinate: Fixtures.sarajevo)

    func makeHomeViewModel(navigation: HomeNavigation) -> HomeViewModel {
        HomeViewModel(navigation: navigation)
    }

    func makeRadarsMapViewModel() -> RadarsMapViewModel {
        RadarsMapViewModel(fetchRadars: FetchRadarsUseCase(repository: radarRepository, network: network),
                           requestLocationAccess: RequestLocationAccessUseCase(location: location),
                           location: location,
                           network: network)
    }

    func makeRoadConditionsMapViewModel() -> RoadConditionsMapViewModel {
        RoadConditionsMapViewModel(fetchRoadConditions: FetchRoadConditionsUseCase(repository: roadConditionRepository,
                                                                                   network: network),
                                   requestLocationAccess: RequestLocationAccessUseCase(location: location),
                                   location: location,
                                   network: network)
    }

    func makeRadarReportViewModel(coordinate: GeoCoordinate) -> RadarReportViewModel {
        RadarReportViewModel(coordinate: coordinate,
                             submitReport: SubmitRadarReportUseCase(repository: radarRepository))
    }

    func makeRoadConditionReportViewModel(coordinate: GeoCoordinate) -> RoadConditionReportViewModel {
        RoadConditionReportViewModel(coordinate: coordinate,
                                     submitReport: SubmitRoadConditionReportUseCase(repository: roadConditionRepository))
    }

    func makeDetailsViewModel(content: DetailsContent) -> DetailsViewModel {
        DetailsViewModel(content: content,
                         reportInactive: ReportInactiveElementUseCase(radarRepository: radarRepository,
                                                                      roadConditionRepository: roadConditionRepository))
    }
}
