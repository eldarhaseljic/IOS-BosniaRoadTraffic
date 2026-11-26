//
//  RoadConditionRepositoryImpl.swift
//  Bosnia Road Traffic
//

import Foundation

final class RoadConditionRepositoryImpl: RoadConditionRepository {

    private let remote: TrafficRemoteDataSource
    private let local: RoadConditionLocalDataSource

    init(remote: TrafficRemoteDataSource, local: RoadConditionLocalDataSource) {
        self.remote = remote
        self.local = local
    }

    func cachedRoadConditions() async -> [RoadCondition] {
        await local.roadConditions()
    }

    func refreshRoadConditions() async throws -> [RoadCondition] {
        let dtos = try await remote.fetchRoadConditions()
        try await local.sync(with: dtos)
        return await local.roadConditions()
    }

    func cachedDetails() async -> RoadConditionDetails? {
        await local.details()
    }

    func refreshDetails() async throws -> RoadConditionDetails? {
        let dtos = try await remote.fetchRoadConditionDetails()
        try await local.syncDetails(with: dtos)
        return await local.details()
    }

    func add(_ roadCondition: NewRoadCondition) async throws {
        try await remote.add(roadCondition)
    }

    func setNumberOfDeletions(_ value: Int, forRoadConditionWithID id: String) async throws {
        try await remote.setNumberOfDeletions(value, id: id, in: .roadConditions)
    }

    func deleteRoadCondition(withID id: String) async throws {
        try await remote.delete(id: id, in: .roadConditions)
    }
}
