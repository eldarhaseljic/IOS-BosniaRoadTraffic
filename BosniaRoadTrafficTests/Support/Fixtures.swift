//
//  Fixtures.swift
//  BosniaRoadTrafficTests
//

import Foundation
@testable import Bosnia_Road_Traffic

enum Fixtures {

    static let sarajevo = GeoCoordinate(latitude: 43.8563, longitude: 18.4131)

    static func radar(id: String = "radar-1",
                      title: String = "Radar",
                      coordinate: GeoCoordinate = sarajevo,
                      type: RadarType = .stationary,
                      road: String? = nil,
                      text: String? = nil,
                      validFrom: String? = "2024-01-01 10:00:00",
                      validTo: String? = nil,
                      policeDepartmentID: Int? = nil,
                      policeDepartmentName: String? = nil,
                      numberOfDeletions: Int = 0) -> Radar {
        Radar(id: id,
              title: title,
              coordinate: coordinate,
              type: type,
              road: road,
              text: text,
              validFrom: validFrom,
              validTo: validTo,
              policeDepartmentID: policeDepartmentID,
              policeDepartmentName: policeDepartmentName,
              numberOfDeletions: numberOfDeletions)
    }

    static func roadCondition(id: String = "condition-1",
                              title: String = "Condition",
                              coordinate: GeoCoordinate = sarajevo,
                              conditionType: ConditionType = .congestion,
                              roadType: RoadType? = .highway,
                              roadTypeName: String? = "Highway",
                              road: String? = nil,
                              text: String? = nil,
                              validFrom: String? = "2024-01-01 10:00:00",
                              validTo: String? = "2024-01-02 10:00:00",
                              numberOfDeletions: Int = 0) -> RoadCondition {
        RoadCondition(id: id,
                      title: title,
                      coordinate: coordinate,
                      conditionType: conditionType,
                      roadType: roadType,
                      roadTypeName: roadTypeName,
                      road: road,
                      text: text,
                      validFrom: validFrom,
                      validTo: validTo,
                      numberOfDeletions: numberOfDeletions)
    }

    static func roadInformation(id: String = "info-1") -> RoadConditionDetails {
        RoadConditionDetails(id: id,
                             title: "Road information",
                             categoryName: "Information",
                             text: "<p>Snow on the roads</p>",
                             validFrom: "2024-01-01 10:00:00",
                             validTo: "2024-01-03 10:00:00")
    }

    // MARK: - Backend documents

    static func radarDocument(id: String = "radar-1",
                              coordinates: String = "43.8563,18.4131",
                              type: Int = 1,
                              numberOfDeletions: Int = 0,
                              title: String = "Radar") -> [String: Any] {
        ["id": id,
         "title": title,
         "coordinates": coordinates,
         "type": type,
         "road": "M17",
         "text": "Text",
         "valid_from": "2024-01-01 10:00:00",
         "valid_to": "2024-01-02 10:00:00",
         "category_id": 47,
         "category_name": "MUP Kantona Sarajevo",
         "numberOfDeletions": numberOfDeletions]
    }

    static func radarDTO(id: String = "radar-1",
                         coordinates: String = "43.8563,18.4131",
                         type: Int = 1,
                         numberOfDeletions: Int = 0,
                         title: String = "Radar") -> RadarDTO {
        RadarDTO(data: radarDocument(id: id, coordinates: coordinates, type: type,
                                     numberOfDeletions: numberOfDeletions, title: title))!
    }

    static func roadConditionDocument(id: String = "condition-1",
                                      coordinates: String = "43.8563,18.4131",
                                      icon: String? = "zagusenje.png",
                                      numberOfDeletions: Int = 0,
                                      title: String = "main road") -> [String: Any] {
        var document: [String: Any] = ["id": id,
                                       "title": title,
                                       "coordinates": coordinates,
                                       "road": "M17",
                                       "text": "Text",
                                       "valid_from": "2024-01-01 10:00:00",
                                       "valid_to": "2024-01-02 10:00:00",
                                       "category_id": 40,
                                       "category_name": "Highway",
                                       "numberOfDeletions": numberOfDeletions]
        if let icon { document["icon"] = icon }
        return document
    }

    static func roadConditionDTO(id: String = "condition-1",
                                 coordinates: String = "43.8563,18.4131",
                                 icon: String? = "zagusenje.png",
                                 numberOfDeletions: Int = 0) -> RoadConditionDTO {
        RoadConditionDTO(data: roadConditionDocument(id: id, coordinates: coordinates, icon: icon,
                                                     numberOfDeletions: numberOfDeletions))!
    }

    static func roadConditionDetailsDTO(id: String = "info-1", startDate: String = "2024-01-01 10:00:00") -> RoadConditionDetailsDTO {
        RoadConditionDetailsDTO(data: ["id": id,
                                       "title": "road information",
                                       "startDate": startDate,
                                       "endDate": "2024-01-03 10:00:00",
                                       "text": "Snow",
                                       "category_id": 1,
                                       "category_name": "Information"])!
    }
}
