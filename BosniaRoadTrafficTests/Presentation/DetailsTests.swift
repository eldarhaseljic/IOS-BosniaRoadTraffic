//
//  DetailsTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class DetailsContentTests: XCTestCase {

    func testRadarContent() {
        let radar = Fixtures.radar(id: "r1", title: "Radar title", type: .stationary,
                                   road: "M17", text: "Text", validTo: nil,
                                   policeDepartmentName: "MUP", numberOfDeletions: 2)

        let content = DetailsContent(radar: radar)

        XCTAssertEqual(content.kind, .radar)
        XCTAssertEqual(content.id, "r1")
        XCTAssertEqual(content.title, "Radar title")
        XCTAssertEqual(content.subtitle, "MUP")
        XCTAssertEqual(content.radarType, STATIONARY)
        XCTAssertEqual(content.numberOfDeletions, 2)
    }

    func testRoadConditionContent() {
        let condition = Fixtures.roadCondition(id: "c1", title: "Title", roadType: .highway, numberOfDeletions: 1)

        let content = DetailsContent(roadCondition: condition)

        XCTAssertEqual(content.kind, .roadCondition)
        XCTAssertEqual(content.id, "c1")
        XCTAssertEqual(content.subtitle, HIGHWAY)
        XCTAssertNil(content.radarType)
        XCTAssertEqual(content.numberOfDeletions, 1)
    }

    func testRoadInformationContent() {
        let content = DetailsContent(roadInformation: Fixtures.roadInformation())

        XCTAssertEqual(content.kind, .roadInformation)
        XCTAssertEqual(content.subtitle, "Information")
        XCTAssertEqual(content.numberOfDeletions, 0)
        XCTAssertNil(content.reportsText)
    }

    func testTextsAreFormatted() {
        let content = DetailsContent(radar: Fixtures.radar(road: "<b>M17</b>", text: "<p>Careful</p>",
                                                           validFrom: "from", validTo: "to"))

        XCTAssertEqual(content.roadText, String(format: STREET_NAME, "M17"))
        XCTAssertEqual(content.descriptionText, String(format: DETAILS_DESCRIPTION, "Careful"))
        XCTAssertEqual(content.durationText, String(format: DETAILS_DURATION, "from", "to"))
        XCTAssertEqual(content.radarTypeText, String(format: RADAR_TYPE, STATIONARY))
    }

    func testMissingEndDateIsShownAsNotDefined() {
        let content = DetailsContent(radar: Fixtures.radar(validFrom: "from", validTo: nil))
        XCTAssertEqual(content.durationText, String(format: DETAILS_DURATION, "from", NOT_DEFINED))

        let emptyEnd = DetailsContent(radar: Fixtures.radar(validFrom: "from", validTo: ""))
        XCTAssertEqual(emptyEnd.durationText, String(format: DETAILS_DURATION, "from", NOT_DEFINED))
    }

    func testEmptyValuesProduceNoTexts() {
        let content = DetailsContent(radar: Fixtures.radar(road: "", text: "", validFrom: nil))

        XCTAssertNil(content.roadText)
        XCTAssertNil(content.descriptionText)
        XCTAssertNil(content.durationText)
    }

    func testReportsTextNamesTheElement() {
        let radar = DetailsContent(radar: Fixtures.radar(numberOfDeletions: 3))
        XCTAssertEqual(radar.reportsText, String(format: NUMBER_OF_REPORTS, RADAR, 3, RADAR))

        let condition = DetailsContent(roadCondition: Fixtures.roadCondition(numberOfDeletions: 1))
        XCTAssertEqual(condition.reportsText, String(format: NUMBER_OF_REPORTS, ROAD_CONDITION, 1, ROAD_CONDITION))
    }

    func testElementKind() {
        XCTAssertEqual(DetailsKind.radar.elementKind, .radar)
        XCTAssertEqual(DetailsKind.roadCondition.elementKind, .roadCondition)
        XCTAssertNil(DetailsKind.roadInformation.elementKind)
    }
}

@MainActor
final class DetailsViewModelTests: XCTestCase {

    private var radars: FakeRadarRepository!
    private var roadConditions: FakeRoadConditionRepository!
    private var navigation: DetailsNavigationSpy!

    override func setUp() {
        super.setUp()
        radars = FakeRadarRepository()
        roadConditions = FakeRoadConditionRepository()
        navigation = DetailsNavigationSpy()
    }

    private func makeSUT(_ content: DetailsContent) -> DetailsViewModel {
        let sut = DetailsViewModel(content: content,
                                   reportInactive: ReportInactiveElementUseCase(radarRepository: radars,
                                                                                roadConditionRepository: roadConditions))
        sut.navigation = navigation
        return sut
    }

    func testRoadInformationCanNotBeReported() async {
        let sut = makeSUT(DetailsContent(roadInformation: Fixtures.roadInformation()))

        XCTAssertFalse(sut.canReportInactive)
        await sut.reportElementAsInactive()

        XCTAssertNil(sut.message)
        XCTAssertTrue(radars.updatedDeletions.isEmpty)
        XCTAssertTrue(roadConditions.updatedDeletions.isEmpty)
    }

    func testRadarAndRoadConditionsCanBeReported() {
        XCTAssertTrue(makeSUT(DetailsContent(radar: Fixtures.radar())).canReportInactive)
        XCTAssertTrue(makeSUT(DetailsContent(roadCondition: Fixtures.roadCondition())).canReportInactive)
    }

    func testReportingUpdatesTheCounterAndShowsAMessage() async {
        let sut = makeSUT(DetailsContent(radar: Fixtures.radar(id: "r1", numberOfDeletions: 1)))

        await sut.reportElementAsInactive()

        XCTAssertEqual(sut.content.numberOfDeletions, 2)
        XCTAssertEqual(radars.updatedDeletions.first?.id, "r1")
        XCTAssertEqual(radars.updatedDeletions.first?.value, 2)
        XCTAssertEqual(sut.message?.title, SUCCESSFULLY_REPORTED.localizedUppercase)
        XCTAssertEqual(sut.message?.message, THANKS)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(navigation.changeCount, 0)

        sut.message?.onDismiss?()
        XCTAssertEqual(navigation.changeCount, 1)
        XCTAssertEqual(navigation.deleteCount, 0)
    }

    func testTheFifthReportDeletesTheElement() async {
        let sut = makeSUT(DetailsContent(roadCondition: Fixtures.roadCondition(id: "c1", numberOfDeletions: 4)))

        await sut.reportElementAsInactive()

        XCTAssertEqual(roadConditions.deletedIDs, ["c1"])
        XCTAssertEqual(sut.message?.title, SUCCESSFULLY_DELETED.localizedUppercase)

        sut.message?.onDismiss?()
        XCTAssertEqual(navigation.deleteCount, 1)
        XCTAssertEqual(navigation.changeCount, 0)
    }

    func testFailureShowsAnErrorAndKeepsTheCounter() async {
        radars.updateError = DomainError.remote("down")
        let sut = makeSUT(DetailsContent(radar: Fixtures.radar(numberOfDeletions: 1)))

        await sut.reportElementAsInactive()

        XCTAssertEqual(sut.content.numberOfDeletions, 1)
        XCTAssertEqual(sut.message?.title, ERROR_DESCRIPTION.localizedUppercase)
        XCTAssertEqual(sut.message?.message, "down")
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.message?.onDismiss)
    }
}
