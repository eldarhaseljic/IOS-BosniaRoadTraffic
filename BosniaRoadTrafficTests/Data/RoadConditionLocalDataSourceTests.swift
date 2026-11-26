//
//  RoadConditionLocalDataSourceTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class RoadConditionLocalDataSourceTests: XCTestCase {

    private var sut: RoadConditionLocalDataSource!

    override func setUp() async throws {
        try await super.setUp()
        try await TestPersistence.reset()
        sut = RoadConditionLocalDataSource(persistence: TestPersistence.shared)
    }

    func testCacheIsEmptyInitially() async {
        let roadConditions = await sut.roadConditions()
        let details = await sut.details()
        XCTAssertTrue(roadConditions.isEmpty)
        XCTAssertNil(details)
    }

    func testSyncStoresAndMapsRoadConditions() async throws {
        try await sut.sync(with: [Fixtures.roadConditionDTO(id: "a")])

        let roadConditions = await sut.roadConditions()

        let condition = try XCTUnwrap(roadConditions.first)
        XCTAssertEqual(condition.id, "a")
        XCTAssertEqual(condition.title, "Main Road")
        XCTAssertEqual(condition.conditionType, .congestion)
        XCTAssertEqual(condition.roadType, .highway)
        XCTAssertEqual(condition.roadTypeName, "Highway")
        XCTAssertEqual(condition.coordinate, GeoCoordinate(latitude: 43.8563, longitude: 18.4131))
        XCTAssertEqual(condition.road, "M17")
        XCTAssertEqual(condition.validTo, "2024-01-02 10:00:00")
    }

    func testSyncUpdatesAndRemovesRoadConditions() async throws {
        try await sut.sync(with: [Fixtures.roadConditionDTO(id: "a"), Fixtures.roadConditionDTO(id: "b")])
        try await sut.sync(with: [Fixtures.roadConditionDTO(id: "b", numberOfDeletions: 2)])

        let roadConditions = await sut.roadConditions()

        XCTAssertEqual(roadConditions.map(\.id), ["b"])
        XCTAssertEqual(roadConditions.first?.numberOfDeletions, 2)
    }

    func testInvalidRoadConditionsAreNotStored() async throws {
        try await sut.sync(with: [Fixtures.roadConditionDTO(id: "zero", coordinates: "0,0"),
                                  Fixtures.roadConditionDTO(id: "no-icon", icon: nil),
                                  Fixtures.roadConditionDTO(id: "empty-icon", icon: ""),
                                  Fixtures.roadConditionDTO(id: "valid")])

        let roadConditions = await sut.roadConditions()
        XCTAssertEqual(roadConditions.map(\.id), ["valid"])
    }

    func testRoadConditionsAreRemovedAfterMoreThanFiveReports() async throws {
        try await sut.sync(with: [Fixtures.roadConditionDTO(id: "kept", numberOfDeletions: 5),
                                  Fixtures.roadConditionDTO(id: "gone", numberOfDeletions: 6)])

        let roadConditions = await sut.roadConditions()
        XCTAssertEqual(roadConditions.map(\.id), ["kept"])
    }

    func testUnknownIconIsMappedToDanger() async throws {
        try await sut.sync(with: [Fixtures.roadConditionDTO(id: "a", icon: "something-new.png")])

        let roadConditions = await sut.roadConditions()
        XCTAssertEqual(roadConditions.first?.conditionType, .danger)
    }

    // MARK: - Details

    func testSyncDetailsStoresTheFirstDetailsByStartDate() async throws {
        try await sut.syncDetails(with: [Fixtures.roadConditionDetailsDTO(id: "late", startDate: "2024-02-01 10:00:00"),
                                         Fixtures.roadConditionDetailsDTO(id: "early", startDate: "2024-01-01 10:00:00")])

        let details = await sut.details()

        XCTAssertEqual(details?.id, "early")
        XCTAssertEqual(details?.title, "Road Information")
        XCTAssertEqual(details?.categoryName, "Information")
        XCTAssertEqual(details?.text, "Snow")
    }

    func testSyncDetailsWithEmptyListClearsTheCache() async throws {
        try await sut.syncDetails(with: [Fixtures.roadConditionDetailsDTO()])
        try await sut.syncDetails(with: [])

        let details = await sut.details()
        XCTAssertNil(details)
    }

    func testSyncDetailsUpdatesExistingDetails() async throws {
        try await sut.syncDetails(with: [Fixtures.roadConditionDetailsDTO(id: "a")])
        let updated = try XCTUnwrap(RoadConditionDetailsDTO(data: ["id": "a", "title": "new title"]))
        try await sut.syncDetails(with: [updated])

        let details = await sut.details()
        XCTAssertEqual(details?.title, "New Title")
    }
}
