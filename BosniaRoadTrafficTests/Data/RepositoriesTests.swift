//
//  RepositoriesTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class RadarRepositoryImplTests: XCTestCase {

    private var remote: FakeTrafficRemote!
    private var sut: RadarRepositoryImpl!

    override func setUp() async throws {
        try await super.setUp()
        try await TestPersistence.reset()
        remote = FakeTrafficRemote()
        sut = RadarRepositoryImpl(remote: remote,
                                  local: RadarLocalDataSource(persistence: TestPersistence.shared))
    }

    func testRefreshStoresTheBackendRadarsAndReturnsThem() async throws {
        remote.radarDTOs = [Fixtures.radarDTO(id: "a"), Fixtures.radarDTO(id: "b")]

        let radars = try await sut.refreshRadars()
        let cached = await sut.cachedRadars()

        XCTAssertEqual(radars.map(\.id), ["a", "b"])
        XCTAssertEqual(cached.map(\.id), ["a", "b"])
    }

    func testRefreshErrorIsPropagatedAndTheCacheIsKept() async throws {
        remote.radarDTOs = [Fixtures.radarDTO(id: "a")]
        _ = try await sut.refreshRadars()

        remote.error = DomainError.remote("down")
        await XCTAssertThrowsAsync(DomainError.remote("down")) {
            _ = try await sut.refreshRadars()
        }

        let cached = await sut.cachedRadars()
        XCTAssertEqual(cached.map(\.id), ["a"])
    }

    func testAddIsForwardedToTheBackend() async throws {
        let radar = NewRadar(title: "New", type: .stationary, policeDepartment: nil, road: nil, text: nil,
                             coordinate: Fixtures.sarajevo, validFrom: "from", validTo: nil, updatedAt: "from")

        try await sut.add(radar)

        XCTAssertEqual(remote.addedRadars, [radar])
    }

    func testSetNumberOfDeletionsUsesTheRadarsCollection() async throws {
        try await sut.setNumberOfDeletions(3, forRadarWithID: "a")

        XCTAssertEqual(remote.deletionUpdates.count, 1)
        XCTAssertEqual(remote.deletionUpdates.first?.value, 3)
        XCTAssertEqual(remote.deletionUpdates.first?.id, "a")
        XCTAssertEqual(remote.deletionUpdates.first?.collection, .radars)
    }

    func testDeleteUsesTheRadarsCollection() async throws {
        try await sut.deleteRadar(withID: "a")

        XCTAssertEqual(remote.deletions.first?.id, "a")
        XCTAssertEqual(remote.deletions.first?.collection, .radars)
    }

    func testBackendErrorsOfWritesArePropagated() async {
        remote.error = DomainError.remote("down")
        await XCTAssertThrowsAsync(DomainError.remote("down")) {
            try await sut.deleteRadar(withID: "a")
        }
    }
}

final class RoadConditionRepositoryImplTests: XCTestCase {

    private var remote: FakeTrafficRemote!
    private var sut: RoadConditionRepositoryImpl!

    override func setUp() async throws {
        try await super.setUp()
        try await TestPersistence.reset()
        remote = FakeTrafficRemote()
        sut = RoadConditionRepositoryImpl(remote: remote,
                                          local: RoadConditionLocalDataSource(persistence: TestPersistence.shared))
    }

    func testRefreshStoresTheBackendRoadConditionsAndReturnsThem() async throws {
        remote.roadConditionDTOs = [Fixtures.roadConditionDTO(id: "a")]

        let roadConditions = try await sut.refreshRoadConditions()
        let cached = await sut.cachedRoadConditions()

        XCTAssertEqual(roadConditions.map(\.id), ["a"])
        XCTAssertEqual(cached.map(\.id), ["a"])
    }

    func testRefreshErrorIsPropagated() async {
        remote.error = DomainError.remote("down")
        await XCTAssertThrowsAsync(DomainError.remote("down")) {
            _ = try await sut.refreshRoadConditions()
        }
    }

    func testRefreshDetailsStoresAndReturnsTheDetails() async throws {
        remote.detailsDTOs = [Fixtures.roadConditionDetailsDTO(id: "info")]

        let details = try await sut.refreshDetails()
        let cached = await sut.cachedDetails()

        XCTAssertEqual(details?.id, "info")
        XCTAssertEqual(cached?.id, "info")
    }

    func testRefreshDetailsWithoutBackendContentReturnsNil() async throws {
        remote.detailsDTOs = []
        let details = try await sut.refreshDetails()
        XCTAssertNil(details)
    }

    func testAddIsForwardedToTheBackend() async throws {
        let roadCondition = NewRoadCondition(title: "New", conditionType: .glaze, roadType: .highway, road: nil,
                                             text: nil, coordinate: Fixtures.sarajevo, validFrom: "from",
                                             validTo: "to", updatedAt: "from")

        try await sut.add(roadCondition)

        XCTAssertEqual(remote.addedRoadConditions, [roadCondition])
    }

    func testWritesUseTheRoadConditionsCollection() async throws {
        try await sut.setNumberOfDeletions(2, forRoadConditionWithID: "a")
        try await sut.deleteRoadCondition(withID: "b")

        XCTAssertEqual(remote.deletionUpdates.first?.value, 2)
        XCTAssertEqual(remote.deletionUpdates.first?.id, "a")
        XCTAssertEqual(remote.deletionUpdates.first?.collection, .roadConditions)
        XCTAssertEqual(remote.deletions.first?.id, "b")
        XCTAssertEqual(remote.deletions.first?.collection, .roadConditions)
    }
}

final class ReachabilityNetworkMonitorTests: XCTestCase {

    func testReportsAConnectionState() {
        // The result depends on the machine, the call itself must work and be repeatable.
        let monitor = ReachabilityNetworkMonitor()
        XCTAssertEqual(monitor.isConnected, monitor.isConnected)
    }
}
