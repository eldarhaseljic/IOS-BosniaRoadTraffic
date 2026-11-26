//
//  Fakes.swift
//  BosniaRoadTrafficTests
//

import Foundation
@testable import Bosnia_Road_Traffic

final class FakeRadarRepository: RadarRepository {
    var cached: [Radar] = []
    var refreshResult: Result<[Radar], Error> = .success([])
    var addError: Error?
    var updateError: Error?
    var deleteError: Error?

    private(set) var refreshCallCount = 0
    private(set) var addedRadars: [NewRadar] = []
    private(set) var updatedDeletions: [(id: String, value: Int)] = []
    private(set) var deletedIDs: [String] = []

    func cachedRadars() async -> [Radar] { cached }

    func refreshRadars() async throws -> [Radar] {
        refreshCallCount += 1
        return try refreshResult.get()
    }

    func add(_ radar: NewRadar) async throws {
        if let addError { throw addError }
        addedRadars.append(radar)
    }

    func setNumberOfDeletions(_ value: Int, forRadarWithID id: String) async throws {
        if let updateError { throw updateError }
        updatedDeletions.append((id, value))
    }

    func deleteRadar(withID id: String) async throws {
        if let deleteError { throw deleteError }
        deletedIDs.append(id)
    }
}

final class FakeRoadConditionRepository: RoadConditionRepository {
    var cachedConditions: [RoadCondition] = []
    var cachedDetailsValue: RoadConditionDetails?
    var refreshConditionsResult: Result<[RoadCondition], Error> = .success([])
    var refreshDetailsResult: Result<RoadConditionDetails?, Error> = .success(nil)
    var addError: Error?
    var updateError: Error?
    var deleteError: Error?

    private(set) var refreshConditionsCallCount = 0
    private(set) var refreshDetailsCallCount = 0
    private(set) var addedRoadConditions: [NewRoadCondition] = []
    private(set) var updatedDeletions: [(id: String, value: Int)] = []
    private(set) var deletedIDs: [String] = []

    func cachedRoadConditions() async -> [RoadCondition] { cachedConditions }

    func refreshRoadConditions() async throws -> [RoadCondition] {
        refreshConditionsCallCount += 1
        return try refreshConditionsResult.get()
    }

    func cachedDetails() async -> RoadConditionDetails? { cachedDetailsValue }

    func refreshDetails() async throws -> RoadConditionDetails? {
        refreshDetailsCallCount += 1
        return try refreshDetailsResult.get()
    }

    func add(_ roadCondition: NewRoadCondition) async throws {
        if let addError { throw addError }
        addedRoadConditions.append(roadCondition)
    }

    func setNumberOfDeletions(_ value: Int, forRoadConditionWithID id: String) async throws {
        if let updateError { throw updateError }
        updatedDeletions.append((id, value))
    }

    func deleteRoadCondition(withID id: String) async throws {
        if let deleteError { throw deleteError }
        deletedIDs.append(id)
    }
}

final class FakeNetworkMonitor: NetworkMonitoring {
    var isConnected: Bool

    init(isConnected: Bool = true) {
        self.isConnected = isConnected
    }
}

@MainActor
final class FakeLocation: LocationProviding {
    var currentCoordinate: GeoCoordinate?
    var accessResult: LocationAccessResult = .granted
    private(set) var requestCount = 0

    init(currentCoordinate: GeoCoordinate? = nil) {
        self.currentCoordinate = currentCoordinate
    }

    func requestAccess() async -> LocationAccessResult {
        requestCount += 1
        return accessResult
    }
}

final class FakeTrafficRemote: TrafficRemoteDataSource {
    var radarDTOs: [RadarDTO] = []
    var roadConditionDTOs: [RoadConditionDTO] = []
    var detailsDTOs: [RoadConditionDetailsDTO] = []
    var error: Error?

    private(set) var addedRadars: [NewRadar] = []
    private(set) var addedRoadConditions: [NewRoadCondition] = []
    private(set) var deletionUpdates: [(value: Int, id: String, collection: TrafficCollection)] = []
    private(set) var deletions: [(id: String, collection: TrafficCollection)] = []

    func fetchRadars() async throws -> [RadarDTO] {
        if let error { throw error }
        return radarDTOs
    }

    func fetchRoadConditions() async throws -> [RoadConditionDTO] {
        if let error { throw error }
        return roadConditionDTOs
    }

    func fetchRoadConditionDetails() async throws -> [RoadConditionDetailsDTO] {
        if let error { throw error }
        return detailsDTOs
    }

    func add(_ radar: NewRadar) async throws {
        if let error { throw error }
        addedRadars.append(radar)
    }

    func add(_ roadCondition: NewRoadCondition) async throws {
        if let error { throw error }
        addedRoadConditions.append(roadCondition)
    }

    func setNumberOfDeletions(_ value: Int, id: String, in collection: TrafficCollection) async throws {
        if let error { throw error }
        deletionUpdates.append((value, id, collection))
    }

    func delete(id: String, in collection: TrafficCollection) async throws {
        if let error { throw error }
        deletions.append((id, collection))
    }
}

/// One in-memory Core Data stack for all tests. Creating several stacks from the same model confuses Core Data.
enum TestPersistence {
    static let shared = PersistenceController(inMemory: true)

    /// Removes everything from the cache.
    static func reset() async throws {
        try await RadarLocalDataSource(persistence: shared).sync(with: [])
        let roadConditions = RoadConditionLocalDataSource(persistence: shared)
        try await roadConditions.sync(with: [])
        try await roadConditions.syncDetails(with: [])
    }
}
