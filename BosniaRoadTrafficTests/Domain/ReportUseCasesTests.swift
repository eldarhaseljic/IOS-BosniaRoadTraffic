//
//  ReportUseCasesTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class SubmitRadarReportUseCaseTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private var repository: FakeRadarRepository!
    private var sut: SubmitRadarReportUseCase!

    override func setUp() {
        super.setUp()
        repository = FakeRadarRepository()
        sut = SubmitRadarReportUseCase(repository: repository, now: { [now] in now })
    }

    private func input(title: String = "Radar",
                       type: RadarType? = .announced,
                       department: PoliceDepartment? = nil,
                       road: String = "",
                       text: String = "") -> RadarReportInput {
        RadarReportInput(title: title, type: type, policeDepartment: department,
                         road: road, text: text, coordinate: Fixtures.sarajevo)
    }

    func testMissingTypeIsRejectedFirst() async {
        await XCTAssertThrowsAsync(ReportValidationError.missingRadarType) {
            try await sut(input(title: "", type: nil))
        }
        XCTAssertTrue(repository.addedRadars.isEmpty)
    }

    func testBlankTitleIsRejected() async {
        await XCTAssertThrowsAsync(ReportValidationError.missingRadarTitle) {
            try await sut(input(title: "   "))
        }
        XCTAssertTrue(repository.addedRadars.isEmpty)
    }

    func testAnnouncedRadarIsValidForOneDay() async throws {
        try await sut(input(type: .announced))

        let radar = try XCTUnwrap(repository.addedRadars.first)
        XCTAssertEqual(radar.validFrom, now.backendString)
        XCTAssertEqual(radar.validTo, now.dateByAddingDays(1).backendString)
        XCTAssertEqual(radar.updatedAt, now.backendString)
    }

    func testStationaryRadarHasNoEndDate() async throws {
        try await sut(input(type: .stationary))

        let radar = try XCTUnwrap(repository.addedRadars.first)
        XCTAssertNil(radar.validTo)
        XCTAssertEqual(radar.type, .stationary)
    }

    func testInputIsTrimmedAndBlankValuesBecomeNil() async throws {
        try await sut(input(title: "  Radar  ", department: .sarajevski_kanton, road: "  ", text: " Text "))

        let radar = try XCTUnwrap(repository.addedRadars.first)
        XCTAssertEqual(radar.title, "Radar")
        XCTAssertNil(radar.road)
        XCTAssertEqual(radar.text, "Text")
        XCTAssertEqual(radar.policeDepartment, .sarajevski_kanton)
        XCTAssertEqual(radar.coordinate, Fixtures.sarajevo)
    }

    func testRepositoryErrorIsPropagated() async {
        repository.addError = DomainError.remote("down")
        await XCTAssertThrowsAsync(DomainError.remote("down")) {
            try await sut(input())
        }
    }
}

final class SubmitRoadConditionReportUseCaseTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private var repository: FakeRoadConditionRepository!
    private var sut: SubmitRoadConditionReportUseCase!

    override func setUp() {
        super.setUp()
        repository = FakeRoadConditionRepository()
        sut = SubmitRoadConditionReportUseCase(repository: repository, now: { [now] in now })
    }

    private func input(title: String = "Condition",
                       conditionType: ConditionType? = .glaze,
                       roadType: RoadType? = .highway,
                       road: String = "",
                       text: String = "") -> RoadConditionReportInput {
        RoadConditionReportInput(title: title, conditionType: conditionType, roadType: roadType,
                                 road: road, text: text, coordinate: Fixtures.sarajevo)
    }

    func testValidationOrder() async {
        await XCTAssertThrowsAsync(ReportValidationError.missingRoadType) {
            try await sut(input(title: "", conditionType: nil, roadType: nil))
        }
        await XCTAssertThrowsAsync(ReportValidationError.missingConditionType) {
            try await sut(input(title: "", conditionType: nil))
        }
        await XCTAssertThrowsAsync(ReportValidationError.missingRoadConditionTitle) {
            try await sut(input(title: " "))
        }
        XCTAssertTrue(repository.addedRoadConditions.isEmpty)
    }

    func testRoadConditionIsValidForOneDay() async throws {
        try await sut(input(title: " Ice ", road: "M17", text: ""))

        let condition = try XCTUnwrap(repository.addedRoadConditions.first)
        XCTAssertEqual(condition.title, "Ice")
        XCTAssertEqual(condition.road, "M17")
        XCTAssertNil(condition.text)
        XCTAssertEqual(condition.conditionType, .glaze)
        XCTAssertEqual(condition.roadType, .highway)
        XCTAssertEqual(condition.validFrom, now.backendString)
        XCTAssertEqual(condition.validTo, now.dateByAddingDays(1).backendString)
        XCTAssertEqual(condition.updatedAt, now.backendString)
        XCTAssertEqual(condition.coordinate, Fixtures.sarajevo)
    }

    func testRepositoryErrorIsPropagated() async {
        repository.addError = DomainError.remote("down")
        await XCTAssertThrowsAsync(DomainError.remote("down")) {
            try await sut(input())
        }
    }
}

final class ReportInactiveElementUseCaseTests: XCTestCase {

    private var radars: FakeRadarRepository!
    private var roadConditions: FakeRoadConditionRepository!
    private var sut: ReportInactiveElementUseCase!

    override func setUp() {
        super.setUp()
        radars = FakeRadarRepository()
        roadConditions = FakeRoadConditionRepository()
        sut = ReportInactiveElementUseCase(radarRepository: radars, roadConditionRepository: roadConditions)
    }

    func testThresholdIsFive() {
        XCTAssertEqual(ReportInactiveElementUseCase.deletionThreshold, 5)
    }

    func testMissingIDThrows() async {
        await XCTAssertThrowsAsync(DomainError.invalidID) {
            _ = try await sut(kind: .radar, id: nil, numberOfDeletions: 0)
        }
    }

    func testRadarReportIncrementsTheCounter() async throws {
        let outcome = try await sut(kind: .radar, id: "r1", numberOfDeletions: 2)

        XCTAssertEqual(outcome, .updated(numberOfDeletions: 3))
        XCTAssertEqual(radars.updatedDeletions.first?.id, "r1")
        XCTAssertEqual(radars.updatedDeletions.first?.value, 3)
        XCTAssertTrue(radars.deletedIDs.isEmpty)
    }

    func testRadarIsDeletedOnTheFifthReport() async throws {
        let outcome = try await sut(kind: .radar, id: "r1", numberOfDeletions: 4)

        XCTAssertEqual(outcome, .deleted)
        XCTAssertEqual(radars.deletedIDs, ["r1"])
        XCTAssertTrue(radars.updatedDeletions.isEmpty)
    }

    func testRoadConditionReportIncrementsTheCounter() async throws {
        let outcome = try await sut(kind: .roadCondition, id: "c1", numberOfDeletions: 0)

        XCTAssertEqual(outcome, .updated(numberOfDeletions: 1))
        XCTAssertEqual(roadConditions.updatedDeletions.first?.id, "c1")
        XCTAssertEqual(roadConditions.updatedDeletions.first?.value, 1)
    }

    func testRoadConditionIsDeletedOnTheFifthReport() async throws {
        let outcome = try await sut(kind: .roadCondition, id: "c1", numberOfDeletions: 4)

        XCTAssertEqual(outcome, .deleted)
        XCTAssertEqual(roadConditions.deletedIDs, ["c1"])
    }

    func testRepositoryErrorsArePropagated() async {
        radars.updateError = DomainError.remote("down")
        await XCTAssertThrowsAsync(DomainError.remote("down")) {
            _ = try await sut(kind: .radar, id: "r1", numberOfDeletions: 0)
        }

        roadConditions.deleteError = DomainError.remote("gone")
        await XCTAssertThrowsAsync(DomainError.remote("gone")) {
            _ = try await sut(kind: .roadCondition, id: "c1", numberOfDeletions: 4)
        }
    }
}

@MainActor
final class RequestLocationAccessUseCaseTests: XCTestCase {

    func testReturnsTheResultOfTheLocationService() async {
        let location = FakeLocation()
        let sut = RequestLocationAccessUseCase(location: location)

        location.accessResult = .granted
        var result = await sut()
        XCTAssertEqual(result, .granted)

        location.accessResult = .failed(.denied)
        result = await sut()
        XCTAssertEqual(result, .failed(.denied))
        XCTAssertEqual(location.requestCount, 2)
    }
}
