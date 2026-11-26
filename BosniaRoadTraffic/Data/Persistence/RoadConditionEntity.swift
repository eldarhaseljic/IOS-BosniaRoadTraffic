//
//  RoadConditionEntity.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 1/16/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import CoreData

final class RoadConditionEntity: NSManagedObject {

    static let entityName = "RoadCondition"

    @NSManaged var id: String?
    @NSManaged var title: String?
    @NSManaged var coordinates: String?
    @NSManaged var iconTitle: String?
    @NSManaged var road: String?
    @NSManaged var roadID: NSNumber?
    @NSManaged var roadType: String?
    @NSManaged var text: String?
    @NSManaged var validFrom: String?
    @NSManaged var validTo: String?
    @NSManaged var numberOfDeletions: Int32
}

extension RoadConditionEntity {

    static func fetchRequest() -> NSFetchRequest<RoadConditionEntity> {
        let request = NSFetchRequest<RoadConditionEntity>(entityName: entityName)
        request.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
        return request
    }

    func update(from dto: RoadConditionDTO) {
        if let roadID = dto.categoryID { self.roadID = NSNumber(value: roadID) }
        if let roadType = dto.categoryName { self.roadType = roadType }
        if let coordinates = dto.coordinates { self.coordinates = coordinates }
        if let road = dto.road { self.road = road }
        if let validFrom = dto.validFrom { self.validFrom = validFrom }
        if let validTo = dto.validTo { self.validTo = validTo }
        if let text = dto.text { self.text = text }
        if let title = dto.title { self.title = title }
        if let icon = dto.icon { self.iconTitle = icon }
        numberOfDeletions = Int32(dto.numberOfDeletions)
    }

    var domain: RoadCondition? {
        guard let id else { return nil }
        let roadTypeID = roadID?.intValue
        return RoadCondition(id: id,
                             title: title ?? "",
                             coordinate: GeoCoordinate(string: coordinates),
                             conditionType: ConditionType(remoteIcon: iconTitle),
                             roadType: RoadType(remoteID: roadTypeID),
                             roadTypeName: roadType,
                             road: road,
                             text: text,
                             validFrom: validFrom,
                             validTo: validTo,
                             numberOfDeletions: Int(numberOfDeletions))
    }
}
