//
//  RadarLocalDataSourceTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class RadarLocalDataSourceTests: XCTestCase {

    private var sut: RadarLocalDataSource!

    override func setUp() async throws {
        try await super.setUp()
        try await TestPersistence.reset()
        sut = RadarLocalDataSource(persistence: TestPersistence.shared)
    }

    func testCacheIsEmptyInitially() async {
        let radars = await sut.radars()
        XCTAssertTrue(radars.isEmpty)
    }

    func testSyncStoresAndMapsRadars() async throws {
        try await sut.sync(with: [Fixtures.radarDTO(id: "a", type: 1), Fixtures.radarDTO(id: "b", type: 2)])

        let radars = await sut.radars()

        XCTAssertEqual(radars.map(\.id), ["a", "b"])
        let first = try XCTUnwrap(radars.first)
        XCTAssertEqual(first.title, "Radar")
        XCTAssertEqual(first.type, .stationary)
        XCTAssertEqual(first.coordinate, GeoCoordinate(latitude: 43.8563, longitude: 18.4131))
        XCTAssertEqual(first.road, "M17")
        XCTAssertEqual(first.policeDepartmentID, 47)
        XCTAssertEqual(first.policeDepartmentName, "MUP Kantona Sarajevo")
        XCTAssertEqual(first.validFrom, "2024-01-01 10:00:00")
        XCTAssertEqual(radars.last?.type, .announced)
    }

    func testSyncUpdatesExistingRadars() async throws {
        try await sut.sync(with: [Fixtures.radarDTO(id: "a", title: "Old")])
        try await sut.sync(with: [Fixtures.radarDTO(id: "a", title: "New", numberOfDeletions: 3)])

        let radars = await sut.radars()

        XCTAssertEqual(radars.count, 1)
        XCTAssertEqual(radars.first?.title, "New")
        XCTAssertEqual(radars.first?.numberOfDeletions, 3)
    }

    func testSyncRemovesRadarsThatAreNotInTheBackendAnymore() async throws {
        try await sut.sync(with: [Fixtures.radarDTO(id: "a"), Fixtures.radarDTO(id: "b")])
        try await sut.sync(with: [Fixtures.radarDTO(id: "b")])

        let radars = await sut.radars()
        XCTAssertEqual(radars.map(\.id), ["b"])
    }

    func testSyncWithEmptyListClearsTheCache() async throws {
        try await sut.sync(with: [Fixtures.radarDTO(id: "a")])
        try await sut.sync(with: [])

        let radars = await sut.radars()
        XCTAssertTrue(radars.isEmpty)
    }

    func testRadarsWithoutCoordinatesAreNotStored() async throws {
        try await sut.sync(with: [Fixtures.radarDTO(id: "zero", coordinates: "0,0"),
                                  Fixtures.radarDTO(id: "invalid", coordinates: "abc"),
                                  Fixtures.radarDTO(id: "valid")])

        let radars = await sut.radars()
        XCTAssertEqual(radars.map(\.id), ["valid"])
    }

    func testRadarsReportedFiveTimesAreNotStored() async throws {
        try await sut.sync(with: [Fixtures.radarDTO(id: "gone", numberOfDeletions: 5),
                                  Fixtures.radarDTO(id: "kept", numberOfDeletions: 4)])

        let radars = await sut.radars()
        XCTAssertEqual(radars.map(\.id), ["kept"])
    }

    func testMissingFieldsKeepTheirStoredValue() async throws {
        try await sut.sync(with: [Fixtures.radarDTO(id: "a", title: "Title")])
        let partial = try XCTUnwrap(RadarDTO(data: ["id": "a", "coordinates": "43.8563,18.4131"]))
        try await sut.sync(with: [partial])

        let radars = await sut.radars()
        XCTAssertEqual(radars.first?.title, "Title")
    }
}
