//
//  AppContainer.swift
//  Bosnia Road Traffic
//

import Foundation

/// Creates and wires the data layer, the use cases and the screen models.
@MainActor
final class AppContainer: ViewModelFactory {

    // MARK: - Data

    private let persistence = PersistenceController()
    private let remote = FirestoreTrafficDataSource()
    private let network: NetworkMonitoring = ReachabilityNetworkMonitor()
    private let location: LocationProviding = CoreLocationService()

    private lazy var radarRepository: RadarRepository = RadarRepositoryImpl(
        remote: remote,
        local: RadarLocalDataSource(persistence: persistence)
    )

    private lazy var roadConditionRepository: RoadConditionRepository = RoadConditionRepositoryImpl(
        remote: remote,
        local: RoadConditionLocalDataSource(persistence: persistence)
    )

    // MARK: - Use cases

    private var requestLocationAccess: RequestLocationAccessUseCase {
        RequestLocationAccessUseCase(location: location)
    }

    private var fetchRadars: FetchRadarsUseCase {
        FetchRadarsUseCase(repository: radarRepository, network: network)
    }

    private var fetchRoadConditions: FetchRoadConditionsUseCase {
        FetchRoadConditionsUseCase(repository: roadConditionRepository, network: network)
    }

    private var reportInactiveElement: ReportInactiveElementUseCase {
        ReportInactiveElementUseCase(radarRepository: radarRepository,
                                     roadConditionRepository: roadConditionRepository)
    }

    // MARK: - ViewModelFactory

    func makeHomeViewModel(navigation: HomeNavigation) -> HomeViewModel {
        HomeViewModel(navigation: navigation)
    }

    func makeRadarsMapViewModel() -> RadarsMapViewModel {
        RadarsMapViewModel(fetchRadars: fetchRadars,
                           requestLocationAccess: requestLocationAccess,
                           location: location,
                           network: network)
    }

    func makeRoadConditionsMapViewModel() -> RoadConditionsMapViewModel {
        RoadConditionsMapViewModel(fetchRoadConditions: fetchRoadConditions,
                                   requestLocationAccess: requestLocationAccess,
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
        DetailsViewModel(content: content, reportInactive: reportInactiveElement)
    }
}
