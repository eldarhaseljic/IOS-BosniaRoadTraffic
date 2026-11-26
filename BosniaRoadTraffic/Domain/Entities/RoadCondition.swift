//
//  RoadCondition.swift
//  Bosnia Road Traffic
//

import Foundation

struct RoadCondition: Identifiable, Equatable, Hashable {
    let id: String
    var title: String
    var coordinate: GeoCoordinate
    var conditionType: ConditionType
    var roadType: RoadType?
    /// Raw category name from the backend, used when `roadType` is unknown.
    var roadTypeName: String?
    var road: String?
    var text: String?
    var validFrom: String?
    var validTo: String?
    var numberOfDeletions: Int

    var subtitle: String? {
        let name: String?
        if text.isNotNilNotEmpty {
            name = text
        } else if road.isNotNilNotEmpty {
            name = road
        } else {
            name = roadTypeName
        }
        return name?.withoutHtmlTags
    }
}

/// General information about the current road conditions in the country.
struct RoadConditionDetails: Identifiable, Equatable, Hashable {
    let id: String
    var title: String
    var categoryName: String?
    var text: String?
    var validFrom: String?
    var validTo: String?
}
