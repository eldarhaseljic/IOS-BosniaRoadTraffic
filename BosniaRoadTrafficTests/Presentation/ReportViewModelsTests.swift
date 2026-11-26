//
//  ReportViewModelsTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class RadarReportViewModelTests: XCTestCase {

    private var repository: FakeRadarRepository!
    private var navigation: ReportNavigationSpy!
    private var sut: RadarReportViewModel!

    override func setUp() {
        super.setUp()
        repository = FakeRadarRepository()
        navigation = ReportNavigationSpy()
        sut = RadarReportViewModel(coordinate: Fixtures.sarajevo,
                                   submitReport: SubmitRadarReportUseCase(repository: repository))
        sut.navigation = navigation
    }

    func testInitialState() {
        XCTAssertEqual(sut.coordinate, Fixtures.sarajevo)
        XCTAssertEqual(sut.title, "")
        XCTAssertNil(sut.type)
        XCTAssertNil(sut.policeDepartment)
        XCTAssertFalse(sut.isSubmitting)
        XCTAssertNil(sut.message)
    }

    func testMissingTypeShowsAValidationMessage() async {
        sut.title = "Radar"

        await sut.submit()

        XCTAssertEqual(sut.message?.title, ERROR_DESCRIPTION.localizedUppercase)
        XCTAssertEqual(sut.message?.message, SELECT_RADAR_TYPE)
        XCTAssertTrue(repository.addedRadars.isEmpty)
        XCTAssertFalse(sut.isSubmitting)
    }

    func testMissingTitleShowsAValidationMessage() async {
        sut.type = .stationary

        await sut.submit()

        XCTAssertEqual(sut.message?.message, ENTER_RADAR_TITLE)
    }

    func testSuccessfulSubmitReportsTheRadarAndFinishesOnDismiss() async {
        sut.title = "Radar"
        sut.type = .announced
        sut.policeDepartment = .sarajevski_kanton
        sut.road = "M17"
        sut.details = "Details"

        await sut.submit()

        let radar = repository.addedRadars.first
        XCTAssertEqual(radar?.title, "Radar")
        XCTAssertEqual(radar?.type, .announced)
        XCTAssertEqual(radar?.policeDepartment, .sarajevski_kanton)
        XCTAssertEqual(radar?.road, "M17")
        XCTAssertEqual(radar?.text, "Details")
        XCTAssertEqual(radar?.coordinate, Fixtures.sarajevo)
        XCTAssertEqual(sut.message?.title, RADARS_INFO.localizedUppercase)
        XCTAssertEqual(sut.message?.message, RADAR_SUCCESSFULLY_REPORTED)
        XCTAssertFalse(sut.isSubmitting)
        XCTAssertEqual(navigation.finishCount, 0)

        sut.message?.onDismiss?()
        XCTAssertEqual(navigation.finishCount, 1)
    }

    func testBackendFailureStaysOnTheForm() async {
        repository.addError = DomainError.remote("down")
        sut.title = "Radar"
        sut.type = .stationary

        await sut.submit()

        XCTAssertEqual(sut.message?.title, RADARS_INFO.localizedUppercase)
        XCTAssertEqual(sut.message?.message, "down")
        XCTAssertNil(sut.message?.onDismiss)
        XCTAssertEqual(navigation.finishCount, 0)
    }
}

@MainActor
final class RoadConditionReportViewModelTests: XCTestCase {

    private var repository: FakeRoadConditionRepository!
    private var navigation: ReportNavigationSpy!
    private var sut: RoadConditionReportViewModel!

    override func setUp() {
        super.setUp()
        repository = FakeRoadConditionRepository()
        navigation = ReportNavigationSpy()
        sut = RoadConditionReportViewModel(coordinate: Fixtures.sarajevo,
                                           submitReport: SubmitRoadConditionReportUseCase(repository: repository))
        sut.navigation = navigation
    }

    func testInitialState() {
        XCTAssertEqual(sut.coordinate, Fixtures.sarajevo)
        XCTAssertNil(sut.roadType)
        XCTAssertNil(sut.conditionType)
        XCTAssertFalse(sut.isSubmitting)
        XCTAssertNil(sut.message)
    }

    func testValidationMessagesFollowTheFieldOrder() async {
        await sut.submit()
        XCTAssertEqual(sut.message?.message, SELECT_ROAD_TYPE)

        sut.roadType = .highway
        await sut.submit()
        XCTAssertEqual(sut.message?.message, SELECT_CONDITION_SIGN)

        sut.conditionType = .glaze
        await sut.submit()
        XCTAssertEqual(sut.message?.message, ENTER_ROAD_CONDITION_TITLE)

        XCTAssertTrue(repository.addedRoadConditions.isEmpty)
    }

    func testSuccessfulSubmitReportsTheRoadConditionAndFinishesOnDismiss() async {
        sut.title = "Ice"
        sut.roadType = .mainway
        sut.conditionType = .glaze
        sut.road = "M17"
        sut.details = "Slippery"

        await sut.submit()

        let condition = repository.addedRoadConditions.first
        XCTAssertEqual(condition?.title, "Ice")
        XCTAssertEqual(condition?.roadType, .mainway)
        XCTAssertEqual(condition?.conditionType, .glaze)
        XCTAssertEqual(condition?.road, "M17")
        XCTAssertEqual(condition?.text, "Slippery")
        XCTAssertEqual(sut.message?.title, ROAD_CONDITIONS_INFO.localizedUppercase)
        XCTAssertEqual(sut.message?.message, ROAD_CONDITION_SUCCESSFULLY_REPORTED)
        XCTAssertFalse(sut.isSubmitting)

        sut.message?.onDismiss?()
        XCTAssertEqual(navigation.finishCount, 1)
    }

    func testBackendFailureStaysOnTheForm() async {
        repository.addError = DomainError.remote("down")
        sut.title = "Ice"
        sut.roadType = .mainway
        sut.conditionType = .glaze

        await sut.submit()

        XCTAssertEqual(sut.message?.message, "down")
        XCTAssertNil(sut.message?.onDismiss)
        XCTAssertEqual(navigation.finishCount, 0)
    }
}
