//
//  RoadConditionsMapViewModelTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class RoadConditionsMapViewModelTests: XCTestCase {

    private var repository: FakeRoadConditionRepository!
    private var network: FakeNetworkMonitor!
    private var location: FakeLocation!
    private var navigation: RoadConditionsNavigationSpy!
    private var sut: RoadConditionsMapViewModel!

    private let congestion = Fixtures.roadCondition(id: "c1", title: "Congestion", conditionType: .congestion)
    private let glaze = Fixtures.roadCondition(id: "g1", title: "Glaze", conditionType: .glaze)

    override func setUp() {
        super.setUp()
        repository = FakeRoadConditionRepository()
        network = FakeNetworkMonitor()
        location = FakeLocation(currentCoordinate: Fixtures.sarajevo)
        navigation = RoadConditionsNavigationSpy()
        sut = RoadConditionsMapViewModel(fetchRoadConditions: FetchRoadConditionsUseCase(repository: repository,
                                                                                         network: network),
                                         requestLocationAccess: RequestLocationAccessUseCase(location: location),
                                         location: location,
                                         network: network)
        sut.navigation = navigation
    }

    // MARK: - Loading

    func testStartLoadsRoadConditionsAndInformation() async {
        repository.refreshConditionsResult = .success([congestion, glaze])
        repository.refreshDetailsResult = .success(Fixtures.roadInformation())

        await sut.start()

        XCTAssertEqual(sut.visibleRoadConditions.map(\.id), ["c1", "g1"])
        XCTAssertEqual(sut.roadInformation, Fixtures.roadInformation())
        XCTAssertFalse(sut.screen.isLoading)
        XCTAssertTrue(sut.screen.canReport)
    }

    func testStartRunsOnlyOnce() async {
        await sut.start()
        await sut.start()

        XCTAssertEqual(repository.refreshConditionsCallCount, 1)
        XCTAssertEqual(location.requestCount, 1)
    }

    func testDeniedLocationShowsAnErrorAndClosesTheMapOnDismiss() async {
        location.accessResult = .failed(.servicesDisabled)

        await sut.start()

        XCTAssertEqual(repository.refreshConditionsCallCount, 0)
        XCTAssertEqual(sut.message?.message, LOCATION_SERVICE_DISABLED)
        sut.message?.onDismiss?()
        XCTAssertEqual(navigation.closeCount, 1)
    }

    func testReloadBeforeStartDoesNothing() async {
        await sut.reload()
        XCTAssertEqual(repository.refreshConditionsCallCount, 0)
    }

    // MARK: - Messages

    func testNewRoadConditionsAreAnnounced() async {
        repository.refreshConditionsResult = .success([congestion])

        await sut.start()

        XCTAssertEqual(sut.message?.title, ROAD_CONDITIONS_INFO.localizedUppercase)
        XCTAssertEqual(sut.message?.message, NEW_ROAD_CONDITIONS_FOUND)
    }

    func testNoMessageWhenNothingChanged() async {
        repository.cachedConditions = [congestion]
        repository.refreshConditionsResult = .success([congestion])

        await sut.start()

        XCTAssertNil(sut.message)
    }

    func testOfflineShowsCachedContentAndAMessage() async {
        network.isConnected = false
        repository.cachedConditions = [congestion]
        repository.cachedDetailsValue = Fixtures.roadInformation()

        await sut.start()

        XCTAssertEqual(sut.visibleRoadConditions.map(\.id), ["c1"])
        XCTAssertNotNil(sut.roadInformation)
        XCTAssertEqual(sut.message?.message, YOU_ARE_CURRENTLY_OFFLINE)
        XCTAssertFalse(sut.screen.canReport)
    }

    func testEmptyResultShowsAMessage() async {
        repository.refreshConditionsResult = .success([])
        await sut.start()
        XCTAssertEqual(sut.message?.message, NO_ROAD_CONDITIONS_FOUND)
    }

    func testFailureShowsAnError() async {
        repository.cachedConditions = [congestion]
        repository.refreshConditionsResult = .failure(DomainError.remote("down"))

        await sut.start()

        XCTAssertEqual(sut.visibleRoadConditions.map(\.id), ["c1"])
        XCTAssertEqual(sut.message?.title, ERROR_DESCRIPTION.localizedUppercase)
        XCTAssertEqual(sut.message?.message, "down")
    }

    // MARK: - Filter

    func testFilterOptionsFollowTheFilterOrder() async throws {
        repository.refreshConditionsResult = .success([congestion, glaze, Fixtures.roadCondition(id: "g2", conditionType: .glaze)])

        await sut.start()

        let filter = try XCTUnwrap(sut.filter)
        XCTAssertEqual(filter.options.map(\.id), ["congestion", "glaze"])
        XCTAssertEqual(filter.options.map(\.count), [1, 2])
    }

    func testFilterIsHiddenWithASingleType() async {
        repository.refreshConditionsResult = .success([congestion])
        await sut.start()
        XCTAssertNil(sut.filter)
    }

    func testApplyingTheFilterLimitsTheVisibleRoadConditions() async throws {
        repository.refreshConditionsResult = .success([congestion, glaze])
        await sut.start()
        sut.selectedRoadConditionID = "c1"
        let filter = try XCTUnwrap(sut.filter)

        filter.setOption("congestion", isOn: false)
        filter.apply()

        XCTAssertEqual(sut.visibleRoadConditions.map(\.id), ["g1"])
        XCTAssertNil(sut.selectedRoadConditionID)
    }

    func testShowFilterNavigates() async {
        repository.refreshConditionsResult = .success([congestion, glaze])
        await sut.start()

        sut.showFilter()

        XCTAssertEqual(navigation.filters.count, 1)
    }

    // MARK: - Information, details and reporting

    func testShowRoadInformation() async {
        repository.refreshConditionsResult = .success([congestion])
        repository.refreshDetailsResult = .success(Fixtures.roadInformation())
        await sut.start()

        sut.showRoadInformation()

        XCTAssertEqual(navigation.informations, [Fixtures.roadInformation()])
    }

    func testShowRoadInformationWithoutInformationDoesNothing() {
        sut.showRoadInformation()
        XCTAssertTrue(navigation.informations.isEmpty)
    }

    func testShowDetailsOfTheSelectedRoadCondition() async {
        repository.refreshConditionsResult = .success([congestion, glaze])
        await sut.start()
        sut.selectedRoadConditionID = "g1"

        XCTAssertEqual(sut.selectedRoadCondition?.id, "g1")
        sut.showDetailsOfSelectedRoadCondition()

        XCTAssertEqual(navigation.detailsRoadConditions.map(\.id), ["g1"])
    }

    func testShowDetailsWithoutSelectionDoesNothing() {
        sut.showDetailsOfSelectedRoadCondition()
        XCTAssertTrue(navigation.detailsRoadConditions.isEmpty)
    }

    func testReportingFlow() {
        sut.selectedRoadConditionID = "c1"
        sut.startReporting()
        XCTAssertTrue(sut.screen.isReporting)
        XCTAssertNil(sut.selectedRoadConditionID)

        sut.cancelReporting()
        XCTAssertFalse(sut.screen.isReporting)

        let center = GeoCoordinate(latitude: 44, longitude: 17)
        sut.screen.visibleCenter = center
        sut.startReporting()
        sut.confirmReporting()

        XCTAssertEqual(navigation.reportCoordinates, [center])
        XCTAssertFalse(sut.screen.isReporting)
    }

    func testConfirmReportingFallsBackToTheUserLocationThenZero() {
        sut.confirmReporting()
        XCTAssertEqual(navigation.reportCoordinates.last, Fixtures.sarajevo)

        location.currentCoordinate = nil
        sut.confirmReporting()
        XCTAssertEqual(navigation.reportCoordinates.last, .zero)
    }
}
