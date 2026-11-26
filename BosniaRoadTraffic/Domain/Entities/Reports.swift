//
//  Reports.swift
//  Bosnia Road Traffic
//

import Foundation

/// Data needed to report a new radar.
struct NewRadar: Equatable {
    var title: String
    var type: RadarType
    var policeDepartment: PoliceDepartment?
    var road: String?
    var text: String?
    var coordinate: GeoCoordinate
    var validFrom: String
    var validTo: String?
    var updatedAt: String
}

/// Data needed to report a new road condition.
struct NewRoadCondition: Equatable {
    var title: String
    var conditionType: ConditionType
    var roadType: RoadType
    var road: String?
    var text: String?
    var coordinate: GeoCoordinate
    var validFrom: String
    var validTo: String
    var updatedAt: String
}

/// Result of reporting an element as inactive.
enum InactiveReportOutcome: Equatable {
    case updated(numberOfDeletions: Int)
    case deleted
}

/// The kind of element shown on the maps.
enum TrafficElementKind: Equatable, Hashable {
    case radar
    case roadCondition
}
