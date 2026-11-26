//
//  TrafficRemoteDataSource.swift
//  Bosnia Road Traffic
//

import Foundation

/// Backend collections.
enum TrafficCollection: String {
    case radars = "Radars"
    case roadConditions = "RoadConditions"
    case roadConditionDetails = "RoadConditionReport"
}

/// Remote source of the traffic data. Implemented with Firestore, replaced by a fake in tests.
protocol TrafficRemoteDataSource {
    func fetchRadars() async throws -> [RadarDTO]
    func fetchRoadConditions() async throws -> [RoadConditionDTO]
    func fetchRoadConditionDetails() async throws -> [RoadConditionDetailsDTO]
    func add(_ radar: NewRadar) async throws
    func add(_ roadCondition: NewRoadCondition) async throws
    func setNumberOfDeletions(_ value: Int, id: String, in collection: TrafficCollection) async throws
    func delete(id: String, in collection: TrafficCollection) async throws
}
