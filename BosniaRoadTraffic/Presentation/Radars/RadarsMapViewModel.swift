//
//  RadarsMapViewModel.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 1/30/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

@MainActor
protocol RadarsMapNavigation: AnyObject {
    func showDetails(for radar: Radar)
    func showFilter(_ filter: FilterViewModel)
    func showReport(at coordinate: GeoCoordinate)
    func closeMap()
}

@MainActor
@Observable
final class RadarsMapViewModel: IdentityHashable {

    let screen = MapScreenState()

    private(set) var visibleRadars: [Radar] = []
    private(set) var filter: FilterViewModel?
    var selectedRadarID: String?
    var message: UserMessage?

    weak var navigation: RadarsMapNavigation?

    private var radars: [Radar] = []
    private var hasStarted = false

    private let fetchRadars: FetchRadarsUseCase
    private let requestLocationAccess: RequestLocationAccessUseCase
    private let location: LocationProviding
    private let network: NetworkMonitoring

    init(fetchRadars: FetchRadarsUseCase,
         requestLocationAccess: RequestLocationAccessUseCase,
         location: LocationProviding,
         network: NetworkMonitoring) {
        self.fetchRadars = fetchRadars
        self.requestLocationAccess = requestLocationAccess
        self.location = location
        self.network = network
    }

    var selectedRadar: Radar? {
        visibleRadars.first { $0.id == selectedRadarID }
    }

    // MARK: - Loading

    /// Checks the location access and loads the radars. Runs only once.
    func start() async {
        guard !hasStarted else { return }
        hasStarted = true
        screen.isLoading = true

        switch await requestLocationAccess() {
        case .granted:
            show(await fetchRadars.cached())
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
        let previousCount = radars.count

        let result = await fetchRadars()
        show(result.items)
        message = makeMessage(for: result, previousCount: previousCount)

        screen.canReport = network.isConnected
        screen.focus(on: location.currentCoordinate)
        screen.isLoading = false
        screen.startReloadCooldown()
    }

    private func makeMessage(for result: FetchResult<Radar>, previousCount: Int) -> UserMessage? {
        switch result.status {
        case .failed(let error):
            return UserMessage(title: ERROR_DESCRIPTION, message: error.text)
        case .offline:
            return UserMessage(title: RADARS_INFO, message: YOU_ARE_CURRENTLY_OFFLINE)
        case .empty:
            return UserMessage(title: RADARS_INFO, message: NO_RADARS_FOUND)
        case .updated:
            return result.items.count > previousCount
                ? UserMessage(title: RADARS_INFO, message: NEW_RADARS_FOUND)
                : nil
        }
    }

    private func show(_ radars: [Radar]) {
        self.radars = radars
        visibleRadars = radars
        selectedRadarID = nil

        let options = RadarType.allCases.compactMap { type -> FilterViewModel.Option? in
            let count = radars.filter { $0.type == type }.count
            return count > 0 ? FilterViewModel.Option(id: type.id, title: type.title, count: count, isOn: true) : nil
        }
        filter = options.count > 1
            ? FilterViewModel(options: options) { [weak self] ids in self?.applyFilter(ids) }
            : nil
    }

    private func applyFilter(_ typeIDs: Set<String>) {
        visibleRadars = radars.filter { typeIDs.contains($0.type.id) }
        if selectedRadar == nil { selectedRadarID = nil }
    }

    // MARK: - Actions

    func showFilter() {
        guard let filter else { return }
        screen.isReporting = false
        navigation?.showFilter(filter)
    }

    func showDetailsOfSelectedRadar() {
        guard let radar = selectedRadar else { return }
        screen.isReporting = false
        navigation?.showDetails(for: radar)
    }

    func startReporting() {
        selectedRadarID = nil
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
