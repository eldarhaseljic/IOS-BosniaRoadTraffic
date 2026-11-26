//
//  Radar.swift
//  Bosnia Road Traffic
//

import Foundation

struct Radar: Identifiable, Equatable, Hashable {
    let id: String
    var title: String
    var coordinate: GeoCoordinate
    var type: RadarType
    var road: String?
    var text: String?
    var validFrom: String?
    var validTo: String?
    var policeDepartmentID: Int?
    var policeDepartmentName: String?
    var numberOfDeletions: Int

    /// Short description shown under the marker.
    var subtitle: String? {
        let name: String?
        if text.isNotNilNotEmpty {
            name = text
        } else if road.isNotNilNotEmpty {
            name = road
        } else {
            name = policeDepartmentName
        }
        return name?.withoutHtmlTags
    }
}
