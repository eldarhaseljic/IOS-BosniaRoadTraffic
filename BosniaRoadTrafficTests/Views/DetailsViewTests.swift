//
//  DetailsViewTests.swift
//  BosniaRoadTrafficTests
//

import SwiftUI
import ViewInspector
import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class DetailsViewTests: XCTestCase {

    private func makeView(_ content: DetailsContent) -> DetailsView {
        let repositories = (FakeRadarRepository(), FakeRoadConditionRepository())
        let viewModel = DetailsViewModel(content: content,
                                         reportInactive: ReportInactiveElementUseCase(radarRepository: repositories.0,
                                                                                      roadConditionRepository: repositories.1))
        return DetailsView(viewModel: viewModel)
    }

    func testRadarDetailsAreShown() throws {
        let radar = Fixtures.radar(title: "Radar title", type: .stationary, road: "M17", text: "Careful",
                                   validFrom: "from", validTo: "to", policeDepartmentName: "MUP", numberOfDeletions: 2)
        let content = DetailsContent(radar: radar)
        let sut = makeView(content)

        let view = try sut.inspect()

        XCTAssertNoThrow(try view.find(text: "Radar title"))
        XCTAssertNoThrow(try view.find(text: "MUP"))
        XCTAssertNoThrow(try view.find(text: String(format: STREET_NAME, "M17")))
        XCTAssertNoThrow(try view.find(text: String(format: DETAILS_DESCRIPTION, "Careful")))
        XCTAssertNoThrow(try view.find(text: String(format: DETAILS_DURATION, "from", "to")))
        XCTAssertNoThrow(try view.find(text: String(format: RADAR_TYPE, STATIONARY)))
        XCTAssertNoThrow(try view.find(text: String(format: NUMBER_OF_REPORTS, RADAR, 2, RADAR)))
    }

    func testRoadConditionDetailsAreShown() throws {
        let condition = Fixtures.roadCondition(title: "Condition title", roadType: .highway, numberOfDeletions: 1)
        let sut = makeView(DetailsContent(roadCondition: condition))

        let view = try sut.inspect()

        XCTAssertNoThrow(try view.find(text: "Condition title"))
        XCTAssertNoThrow(try view.find(text: HIGHWAY))
        XCTAssertNoThrow(try view.find(text: String(format: NUMBER_OF_REPORTS, ROAD_CONDITION, 1, ROAD_CONDITION)))
        XCTAssertThrowsError(try view.find(text: String(format: RADAR_TYPE, STATIONARY)))
    }

    func testRoadInformationHasNoReportsText() throws {
        let sut = makeView(DetailsContent(roadInformation: Fixtures.roadInformation()))

        let view = try sut.inspect()

        XCTAssertNoThrow(try view.find(text: "Road information"))
        XCTAssertNoThrow(try view.find(text: String(format: DETAILS_DESCRIPTION, "Snow on the roads")))
        XCTAssertThrowsError(try view.find(text: String(format: NUMBER_OF_REPORTS, RADAR, 0, RADAR)))
        XCTAssertThrowsError(try view.find(text: String(format: NUMBER_OF_REPORTS, ROAD_CONDITION, 0, ROAD_CONDITION)))
    }

    func testEmptyValuesAreNotShown() throws {
        let sut = makeView(DetailsContent(radar: Fixtures.radar(title: "Only title", road: "", text: "", validFrom: nil)))

        let view = try sut.inspect()

        XCTAssertNoThrow(try view.find(text: "Only title"))
        XCTAssertThrowsError(try view.find(text: String(format: STREET_NAME, "")))
    }
}
