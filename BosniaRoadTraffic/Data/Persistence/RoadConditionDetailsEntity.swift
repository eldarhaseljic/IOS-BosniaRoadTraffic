//
//  RoadConditionDetailsEntity.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 1/16/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import CoreData

final class RoadConditionDetailsEntity: NSManagedObject {

    static let entityName = "RoadConditionDetails"

    @NSManaged var id: String?
    @NSManaged var title: String?
    @NSManaged var validFrom: String?
    @NSManaged var validTo: String?
    @NSManaged var text: String?
    @NSManaged var roadConditionID: NSNumber?
    @NSManaged var roadConditionType: String?
    @NSManaged var numberOfDeletions: Int32
}

extension RoadConditionDetailsEntity {

    static func fetchRequest() -> NSFetchRequest<RoadConditionDetailsEntity> {
        let request = NSFetchRequest<RoadConditionDetailsEntity>(entityName: entityName)
        request.sortDescriptors = [NSSortDescriptor(key: "validFrom", ascending: true)]
        return request
    }

    func update(from dto: RoadConditionDetailsDTO) {
        if let categoryID = dto.categoryID { roadConditionID = NSNumber(value: categoryID) }
        if let categoryName = dto.categoryName { roadConditionType = categoryName }
        if let validFrom = dto.validFrom { self.validFrom = validFrom }
        if let validTo = dto.validTo { self.validTo = validTo }
        if let text = dto.text { self.text = text }
        if let title = dto.title { self.title = title }
        numberOfDeletions = Int32(dto.numberOfDeletions)
    }

    var domain: RoadConditionDetails? {
        guard let id else { return nil }
        return RoadConditionDetails(id: id,
                                    title: title ?? "",
                                    categoryName: roadConditionType,
                                    text: text,
                                    validFrom: validFrom,
                                    validTo: validTo)
    }
}
