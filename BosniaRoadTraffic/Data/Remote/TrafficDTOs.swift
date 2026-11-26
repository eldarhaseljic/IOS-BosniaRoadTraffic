//
//  TrafficDTOs.swift
//  Bosnia Road Traffic
//
//  Plain representations of the Firestore documents.
//

import Foundation

private func int(_ value: Any?) -> Int? {
    (value as? NSNumber)?.intValue
}

struct RadarDTO {
    let id: String
    var title: String?
    var coordinates: String?
    var type: Int?
    var road: String?
    var text: String?
    var validFrom: String?
    var validTo: String?
    var policeDepartmentID: Int?
    var policeDepartmentName: String?
    var numberOfDeletions: Int

    init?(data: [String: Any]) {
        guard let id = data["id"] as? String else { return nil }
        self.id = id
        title = data["title"] as? String
        coordinates = data["coordinates"] as? String
        type = int(data["type"])
        road = data["road"] as? String
        text = data["text"] as? String
        validFrom = data["valid_from"] as? String
        validTo = data["valid_to"] as? String
        policeDepartmentID = int(data["category_id"])
        policeDepartmentName = data["category_name"] as? String
        numberOfDeletions = int(data["numberOfDeletions"]) ?? 0
    }
}

struct RoadConditionDTO {
    let id: String
    var title: String?
    var coordinates: String?
    var icon: String?
    var road: String?
    var text: String?
    var validFrom: String?
    var validTo: String?
    var categoryID: Int?
    var categoryName: String?
    var numberOfDeletions: Int

    init?(data: [String: Any]) {
        guard let id = data["id"] as? String else { return nil }
        self.id = id
        title = (data["title"] as? String)?.capitalized
        coordinates = data["coordinates"] as? String
        icon = data["icon"] as? String
        road = data["road"] as? String
        text = data["text"] as? String
        validFrom = data["valid_from"] as? String
        validTo = data["valid_to"] as? String
        categoryID = int(data["category_id"])
        categoryName = data["category_name"] as? String
        numberOfDeletions = int(data["numberOfDeletions"]) ?? 0
    }
}

struct RoadConditionDetailsDTO {
    let id: String
    var title: String?
    var validFrom: String?
    var validTo: String?
    var text: String?
    var categoryID: Int?
    var categoryName: String?
    var numberOfDeletions: Int

    init?(data: [String: Any]) {
        guard let id = data["id"] as? String else { return nil }
        self.id = id
        title = (data["title"] as? String)?.capitalized
        validFrom = data["startDate"] as? String
        validTo = data["endDate"] as? String
        text = data["text"] as? String
        categoryID = int(data["category_id"])
        categoryName = data["category_name"] as? String
        numberOfDeletions = int(data["numberOfDeletions"]) ?? 0
    }
}
