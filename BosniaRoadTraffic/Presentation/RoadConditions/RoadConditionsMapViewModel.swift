//
//  RoadConditionsMapViewModel.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 2/16/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

@MainActor
protocol RoadConditionsMapNavigation: AnyObject {
    func showDetails(for roadCondition: RoadCondition)
    func showRoadInformation(_ information: RoadConditionDetails)
    func showFilter(_ filter: FilterViewModel)
    func showReport(at coordinate: GeoCoordinate)
    func closeMap()
}

@MainActor
@Observable
final class RoadConditionsMapViewModel: IdentityHashable {

    let screen = MapScreenState()

    private(set) var visibleRoadConditions: [RoadCondition] = []
    private(set) var roadInformation: RoadConditionDetails?
    private(set) var filter: FilterViewModel?
    var selectedRoadConditionID: String?
    var message: UserMessage?

    weak var navigation: RoadConditionsMapNavigation?

    private var roadConditions: [RoadCondition] = []
    private var hasStarted = false

    private let fetchRoadConditions: FetchRoadConditionsUseCase
    private let requestLocationAccess: RequestLocationAccessUseCase
    private let location: LocationProviding
    private let network: NetworkMonitoring

    init(fetchRoadConditions: FetchRoadConditionsUseCase,
         requestLocationAccess: RequestLocationAccessUseCase,
         location: LocationProviding,
         network: NetworkMonitoring) {
        self.fetchRoadConditions = fetchRoadConditions
        self.requestLocationAccess = requestLocationAccess
        self.location = location
        self.network = network
    }

    var selectedRoadCondition: RoadCondition? {
        visibleRoadConditions.first { $0.id == selectedRoadConditionID }
    }

    // MARK: - Loading

    /// Checks the location access and loads the road conditions. Runs only once.
    func start() async {
        guard !hasStarted else { return }
        hasStarted = true
        screen.isLoading = true

        switch await requestLocationAccess() {
        case .granted:
            let cached = await fetchRoadConditions.cached()
            show(cached.roadConditions.items, information: cached.details)
            await reload()
        case .failed(let failure):
            screen.isLoading = false
            message = UserMessage(title: ERROR_DESCRIPTION, message: failure.text) { [weak self] in
                self?.navigation?.closeMap()
            }
        }
    }

    func reload() async {
        guard hasStarted else { return }
        screen.isReporting = false
        screen.isLoading = true
        screen.isReloadEnabled = false
        let previousCount = roadConditions.count

        let overview = await fetchRoadConditions()
        show(overview.roadConditions.items, information: overview.details)
        message = makeMessage(for: overview.roadConditions, previousCount: previousCount)

        screen.canReport = network.isConnected
        screen.focus(on: location.currentCoordinate)
        screen.isLoading = false
        screen.startReloadCooldown()
    }

    private func makeMessage(for result: FetchResult<RoadCondition>, previousCount: Int) -> UserMessage? {
        switch result.status {
        case .failed(let error):
            return UserMessage(title: ERROR_DESCRIPTION, message: error.text)
        case .offline:
            return UserMessage(title: ROAD_CONDITIONS_INFO, message: YOU_ARE_CURRENTLY_OFFLINE)
        case .empty:
            return UserMessage(title: ROAD_CONDITIONS_INFO, message: NO_ROAD_CONDITIONS_FOUND)
        case .updated:
            return result.items.count > previousCount
                ? UserMessage(title: ROAD_CONDITIONS_INFO, message: NEW_ROAD_CONDITIONS_FOUND)
                : nil
        }
    }

    private func show(_ roadConditions: [RoadCondition], information: RoadConditionDetails?) {
        self.roadConditions = roadConditions
        visibleRoadConditions = roadConditions
        roadInformation = information
        selectedRoadConditionID = nil

        let options = ConditionType.filterOrder.compactMap { type -> FilterViewModel.Option? in
            let count = roadConditions.filter { $0.conditionType == type }.count
            return count > 0 ? FilterViewModel.Option(id: type.id, title: type.title, count: count, isOn: true) : nil
        }
        filter = options.count > 1
            ? FilterViewModel(options: options) { [weak self] ids in self?.applyFilter(ids) }
            : nil
    }

    private func applyFilter(_ typeIDs: Set<String>) {
        visibleRoadConditions = roadConditions.filter { typeIDs.contains($0.conditionType.id) }
        if selectedRoadCondition == nil { selectedRoadConditionID = nil }
    }

    // MARK: - Actions

    func showFilter() {
        guard let filter else { return }
        screen.isReporting = false
        navigation?.showFilter(filter)
    }

    func showRoadInformation() {
        guard let roadInformation else { return }
        screen.isReporting = false
        navigation?.showRoadInformation(roadInformation)
    }

    func showDetailsOfSelectedRoadCondition() {
        guard let roadCondition = selectedRoadCondition else { return }
        screen.isReporting = false
        navigation?.showDetails(for: roadCondition)
    }

    func startReporting() {
        selectedRoadConditionID = nil
        screen.isReporting = true
        screen.focus(on: location.currentCoordinate)
    }

    func cancelReporting() {
        screen.isReporting = false
    }

    func confirmReporting() {
        let coordinate = screen.visibleCenter ?? location.currentCoordinate ?? .zero
        screen.isReporting = false
        navigation?.showReport(at: coordinate)
    }
}
