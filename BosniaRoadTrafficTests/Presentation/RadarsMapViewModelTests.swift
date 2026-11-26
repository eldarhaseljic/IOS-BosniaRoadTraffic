//
//  RadarsMapViewModelTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class RadarsMapViewModelTests: XCTestCase {

    private var repository: FakeRadarRepository!
    private var network: FakeNetworkMonitor!
    private var location: FakeLocation!
    private var navigation: RadarsNavigationSpy!
    private var sut: RadarsMapViewModel!

    private let stationary = Fixtures.radar(id: "s1", title: "Stationary", type: .stationary)
    private let announced = Fixtures.radar(id: "a1", title: "Announced", type: .announced)

    override func setUp() {
        super.setUp()
        repository = FakeRadarRepository()
        network = FakeNetworkMonitor()
        location = FakeLocation(currentCoordinate: Fixtures.sarajevo)
        navigation = RadarsNavigationSpy()
        sut = RadarsMapViewModel(fetchRadars: FetchRadarsUseCase(repository: repository, network: network),
                                 requestLocationAccess: RequestLocationAccessUseCase(location: location),
                                 location: location,
                                 network: network)
        sut.navigation = navigation
    }

    // MARK: - Loading

    func testStartLoadsRadars() async {
        repository.refreshResult = .success([stationary, announced])

        await sut.start()

        XCTAssertEqual(sut.visibleRadars.map(\.id), ["s1", "a1"])
        XCTAssertFalse(sut.screen.isLoading)
        XCTAssertTrue(sut.screen.canReport)
        XCTAssertFalse(sut.screen.isReloadEnabled)
        XCTAssertEqual(location.requestCount, 1)
    }

    func testStartRunsOnlyOnce() async {
        repository.refreshResult = .success([stationary])

        await sut.start()
        await sut.start()

        XCTAssertEqual(repository.refreshCallCount, 1)
        XCTAssertEqual(location.requestCount, 1)
    }

    func testStartFocusesTheUser() async throws {
        repository.refreshResult = .success([stationary])

        await sut.start()

        let region = try XCTUnwrap(sut.screen.cameraPosition.region)
        XCTAssertEqual(region.center.latitude, Fixtures.sarajevo.latitude, accuracy: 0.0001)
    }

    func testDeniedLocationShowsAnErrorAndClosesTheMapOnDismiss() async {
        location.accessResult = .failed(.denied)

        await sut.start()

        XCTAssertEqual(repository.refreshCallCount, 0)
        XCTAssertFalse(sut.screen.isLoading)
        XCTAssertEqual(sut.message?.title, ERROR_DESCRIPTION.localizedUppercase)
        XCTAssertEqual(sut.message?.message, LocationAccessFailure.denied.text)
        XCTAssertEqual(navigation.closeCount, 0)

        sut.message?.onDismiss?()
        XCTAssertEqual(navigation.closeCount, 1)
    }

    func testReloadBeforeStartDoesNothing() async {
        await sut.reload()
        XCTAssertEqual(repository.refreshCallCount, 0)
    }

    func testReloadFetchesAgainAndStopsReporting() async {
        repository.refreshResult = .success([stationary])
        await sut.start()
        sut.startReporting()

        repository.refreshResult = .success([stationary, announced])
        await sut.reload()

        XCTAssertEqual(repository.refreshCallCount, 2)
        XCTAssertEqual(sut.visibleRadars.count, 2)
        XCTAssertFalse(sut.screen.isReporting)
    }

    // MARK: - Messages

    func testNewRadarsAreAnnounced() async {
        repository.refreshResult = .success([stationary, announced])

        await sut.start()

        XCTAssertEqual(sut.message?.title, RADARS_INFO.localizedUppercase)
        XCTAssertEqual(sut.message?.message, NEW_RADARS_FOUND)
    }

    func testNoMessageWhenNothingChanged() async {
        repository.cached = [stationary]
        repository.refreshResult = .success([stationary])

        await sut.start()

        XCTAssertNil(sut.message)
    }

    func testOfflineShowsTheCachedRadarsAndAMessage() async {
        network.isConnected = false
        repository.cached = [stationary]

        await sut.start()

        XCTAssertEqual(sut.visibleRadars.map(\.id), ["s1"])
        XCTAssertEqual(sut.message?.message, YOU_ARE_CURRENTLY_OFFLINE)
        XCTAssertFalse(sut.screen.canReport)
        XCTAssertEqual(repository.refreshCallCount, 0)
    }

    func testEmptyResultShowsAMessage() async {
        repository.refreshResult = .success([])

        await sut.start()

        XCTAssertEqual(sut.message?.title, RADARS_INFO.localizedUppercase)
        XCTAssertEqual(sut.message?.message, NO_RADARS_FOUND)
    }

    func testFailureShowsAnErrorAndKeepsTheCachedRadars() async {
        repository.cached = [stationary]
        repository.refreshResult = .failure(DomainError.remote("down"))

        await sut.start()

        XCTAssertEqual(sut.visibleRadars.map(\.id), ["s1"])
        XCTAssertEqual(sut.message?.title, ERROR_DESCRIPTION.localizedUppercase)
        XCTAssertEqual(sut.message?.message, "down")
    }

    // MARK: - Filter

    func testFilterIsOfferedWhenThereAreSeveralTypes() async throws {
        repository.refreshResult = .success([stationary, announced, Fixtures.radar(id: "s2", type: .stationary)])

        await sut.start()

        let filter = try XCTUnwrap(sut.filter)
        XCTAssertEqual(filter.options.map(\.id), ["announced", "stationary"])
        XCTAssertEqual(filter.options.map(\.count), [1, 2])
        XCTAssertEqual(filter.options.map(\.title), [ANNOUNCED, STATIONARY])
    }

    func testFilterIsHiddenWithASingleType() async {
        repository.refreshResult = .success([stationary, Fixtures.radar(id: "s2", type: .stationary)])
        await sut.start()
        XCTAssertNil(sut.filter)
    }

    func testApplyingTheFilterLimitsTheVisibleRadars() async throws {
        repository.refreshResult = .success([stationary, announced])
        await sut.start()
        let filter = try XCTUnwrap(sut.filter)

        filter.setOption("announced", isOn: false)
        filter.apply()

        XCTAssertEqual(sut.visibleRadars.map(\.id), ["s1"])
    }

    func testFilteringClearsASelectionThatIsNoLongerVisible() async throws {
        repository.refreshResult = .success([stationary, announced])
        await sut.start()
        sut.selectedRadarID = "a1"
        let filter = try XCTUnwrap(sut.filter)

        filter.setOption("announced", isOn: false)
        filter.apply()

        XCTAssertNil(sut.selectedRadarID)
    }

    func testShowFilterNavigates() async {
        repository.refreshResult = .success([stationary, announced])
        await sut.start()
        sut.startReporting()

        sut.showFilter()

        XCTAssertEqual(navigation.filters.count, 1)
        XCTAssertFalse(sut.screen.isReporting)
    }

    func testShowFilterWithoutFilterDoesNothing() {
        sut.showFilter()
        XCTAssertTrue(navigation.filters.isEmpty)
    }

    // MARK: - Selection and details

    func testSelectedRadar() async {
        repository.refreshResult = .success([stationary, announced])
        await sut.start()

        XCTAssertNil(sut.selectedRadar)
        sut.selectedRadarID = "a1"
        XCTAssertEqual(sut.selectedRadar?.id, "a1")
    }

    func testShowDetailsOfTheSelectedRadar() async {
        repository.refreshResult = .success([stationary, announced])
        await sut.start()
        sut.selectedRadarID = "s1"

        sut.showDetailsOfSelectedRadar()

        XCTAssertEqual(navigation.detailsRadars.map(\.id), ["s1"])
    }

    func testShowDetailsWithoutSelectionDoesNothing() {
        sut.showDetailsOfSelectedRadar()
        XCTAssertTrue(navigation.detailsRadars.isEmpty)
    }

    // MARK: - Reporting

    func testStartReporting() {
        sut.selectedRadarID = "s1"

        sut.startReporting()

        XCTAssertTrue(sut.screen.isReporting)
        XCTAssertNil(sut.selectedRadarID)
        XCTAssertNotNil(sut.screen.cameraPosition.region)
    }

    func testCancelReporting() {
        sut.startReporting()
        sut.cancelReporting()
        XCTAssertFalse(sut.screen.isReporting)
    }

    func testConfirmReportingUsesTheVisibleMapCenter() {
        let center = GeoCoordinate(latitude: 44.0, longitude: 17.0)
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
