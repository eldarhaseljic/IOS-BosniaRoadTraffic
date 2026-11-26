//
//  RoadConditionRepository.swift
//  Bosnia Road Traffic
//

import Foundation

protocol RoadConditionRepository {
    func cachedRoadConditions() async -> [RoadCondition]
    func refreshRoadConditions() async throws -> [RoadCondition]
    func cachedDetails() async -> RoadConditionDetails?
    func refreshDetails() async throws -> RoadConditionDetails?
    func add(_ roadCondition: NewRoadCondition) async throws
    func setNumberOfDeletions(_ value: Int, forRoadConditionWithID id: String) async throws
    func deleteRoadCondition(withID id: String) async throws
}
