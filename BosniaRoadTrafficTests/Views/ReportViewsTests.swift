//
//  ReportViewsTests.swift
//  BosniaRoadTrafficTests
//

import SwiftUI
import ViewInspector
import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class RadarReportViewTests: XCTestCase {

    private var repository: FakeRadarRepository!
    private var viewModel: RadarReportViewModel!
    private var sut: RadarReportView!

    override func setUp() {
        super.setUp()
        repository = FakeRadarRepository()
        viewModel = RadarReportViewModel(coordinate: Fixtures.sarajevo,
                                         submitReport: SubmitRadarReportUseCase(repository: repository))
        sut = RadarReportView(viewModel: viewModel)
    }

    func testShowsTheLocationOfTheReport() throws {
        let view = try sut.inspect()
        XCTAssertNoThrow(try view.find(text: RADAR_LOCATION))
        XCTAssertNoThrow(try view.find(text: Fixtures.sarajevo.stringValue))
    }

    func testShowsAllSections() throws {
        let view = try sut.inspect()
        [INSERT_RADAR_TITLE, TYPE_OF_RADAR, STREET, POLICE_DEPARTMENT, DETAILS].forEach { header in
            XCTAssertNoThrow(try view.find(text: header), header)
        }
    }

    func testShowsThreeTextFieldsAndTwoPickers() throws {
        let view = try sut.inspect()
        XCTAssertEqual(try view.findAll(ViewType.TextField.self).count, 3)
        XCTAssertEqual(try view.findAll(ViewType.Picker.self).count, 2)
    }

    func testPickersOfferTheirOptions() throws {
        let view = try sut.inspect()

        XCTAssertNoThrow(try view.find(text: SELECT_RADAR_TYPE))
        XCTAssertNoThrow(try view.find(text: ANNOUNCED))
        XCTAssertNoThrow(try view.find(text: STATIONARY))
        XCTAssertNoThrow(try view.find(text: SELECT_POLICE_DEPARTMENT))
        PoliceDepartment.allCases.forEach { department in
            XCTAssertNoThrow(try view.find(text: department.name), department.name)
        }
    }

    func testTypingUpdatesTheViewModel() throws {
        let fields = try sut.inspect().findAll(ViewType.TextField.self)

        try fields[0].setInput("My radar")
        try fields[1].setInput("M17")
        try fields[2].setInput("Details")

        XCTAssertEqual(viewModel.title, "My radar")
        XCTAssertEqual(viewModel.road, "M17")
        XCTAssertEqual(viewModel.details, "Details")
    }

    func testSubmitButtonValidatesTheInput() async throws {
        try sut.inspect().find(button: REPORT_RADAR).tap()

        await eventually { self.viewModel.message != nil }
        XCTAssertEqual(viewModel.message?.message, SELECT_RADAR_TYPE)
        XCTAssertTrue(repository.addedRadars.isEmpty)
    }

    func testSubmitButtonSendsTheReport() async throws {
        viewModel.title = "Radar"
        viewModel.type = .stationary

        try sut.inspect().find(button: REPORT_RADAR).tap()

        await eventually { self.repository.addedRadars.count == 1 }
        XCTAssertEqual(viewModel.message?.message, RADAR_SUCCESSFULLY_REPORTED)
    }
}

@MainActor
final class RoadConditionReportViewTests: XCTestCase {

    private var repository: FakeRoadConditionRepository!
    private var viewModel: RoadConditionReportViewModel!
    private var sut: RoadConditionReportView!

    override func setUp() {
        super.setUp()
        repository = FakeRoadConditionRepository()
        viewModel = RoadConditionReportViewModel(coordinate: Fixtures.sarajevo,
                                                 submitReport: SubmitRoadConditionReportUseCase(repository: repository))
        sut = RoadConditionReportView(viewModel: viewModel)
    }

    func testShowsTheLocationOfTheReport() throws {
        let view = try sut.inspect()
        XCTAssertNoThrow(try view.find(text: ROAD_CONDITION_LOCATION))
        XCTAssertNoThrow(try view.find(text: Fixtures.sarajevo.stringValue))
    }

    func testShowsAllSections() throws {
        let view = try sut.inspect()
        [ROAD_TYPE, INSERT_ROAD_CONDITION_TITLE, STREET, TYPE_OF_ROAD_CONDITION, DETAILS].forEach { header in
            XCTAssertNoThrow(try view.find(text: header), header)
        }
    }

    func testShowsThreeTextFieldsAndTwoPickers() throws {
        let view = try sut.inspect()
        XCTAssertEqual(try view.findAll(ViewType.TextField.self).count, 3)
        XCTAssertEqual(try view.findAll(ViewType.Picker.self).count, 2)
    }

    func testPickersOfferTheirOptions() throws {
        let view = try sut.inspect()

        XCTAssertNoThrow(try view.find(text: SELECT_ROAD_TYPE))
        XCTAssertNoThrow(try view.find(text: SELECT_CONDITION_SIGN))
        RoadType.allCases.forEach { XCTAssertNoThrow(try view.find(text: $0.title), $0.title) }
        ConditionType.allCases.forEach { XCTAssertNoThrow(try view.find(text: $0.title), $0.title) }
    }

    func testPreviewOfTheSelectedConditionIsShown() throws {
        XCTAssertThrowsError(try sut.inspect().find(ViewType.Image.self))

        viewModel.conditionType = .glaze

        let image = try sut.inspect().find(ViewType.Image.self)
        XCTAssertEqual(try image.actualImage().name(), "poledica")
    }

    func testTypingUpdatesTheViewModel() throws {
        let fields = try sut.inspect().findAll(ViewType.TextField.self)

        try fields[0].setInput("Ice")
        try fields[1].setInput("M17")
        try fields[2].setInput("Slippery")

        XCTAssertEqual(viewModel.title, "Ice")
        XCTAssertEqual(viewModel.road, "M17")
        XCTAssertEqual(viewModel.details, "Slippery")
    }

    func testSubmitButtonValidatesTheInput() async throws {
        try sut.inspect().find(button: REPORT_ROAD_CONDITION).tap()

        await eventually { self.viewModel.message != nil }
        XCTAssertEqual(viewModel.message?.message, SELECT_ROAD_TYPE)
        XCTAssertTrue(repository.addedRoadConditions.isEmpty)
    }

    func testSubmitButtonSendsTheReport() async throws {
        viewModel.title = "Ice"
        viewModel.roadType = .highway
        viewModel.conditionType = .glaze

        try sut.inspect().find(button: REPORT_ROAD_CONDITION).tap()

        await eventually { self.repository.addedRoadConditions.count == 1 }
        XCTAssertEqual(viewModel.message?.message, ROAD_CONDITION_SUCCESSFULLY_REPORTED)
    }
}
