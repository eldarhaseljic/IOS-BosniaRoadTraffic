//
//  RadarEntity.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 1/16/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import CoreData

final class RadarEntity: NSManagedObject {

    static let entityName = "Radar"

    @NSManaged var id: String?
    @NSManaged var title: String?
    @NSManaged var coordinates: String?
    @NSManaged var type: NSNumber?
    @NSManaged var road: String?
    @NSManaged var text: String?
    @NSManaged var validFrom: String?
    @NSManaged var validTo: String?
    @NSManaged var policeDepartmentID: NSNumber?
    @NSManaged var policeDepartmentName: String?
    @NSManaged var numberOfDeletions: Int32
}

extension RadarEntity {

    static func fetchRequest() -> NSFetchRequest<RadarEntity> {
        let request = NSFetchRequest<RadarEntity>(entityName: entityName)
        request.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
        return request
    }

    /// Copies the values that are present in the backend document.
    func update(from dto: RadarDTO) {
        if let policeDepartmentID = dto.policeDepartmentID { self.policeDepartmentID = NSNumber(value: policeDepartmentID) }
        if let policeDepartmentName = dto.policeDepartmentName { self.policeDepartmentName = policeDepartmentName }
        if let coordinates = dto.coordinates { self.coordinates = coordinates }
        if let road = dto.road { self.road = road }
        if let validFrom = dto.validFrom { self.validFrom = validFrom }
        if let validTo = dto.validTo { self.validTo = validTo }
        if let text = dto.text { self.text = text }
        if let type = dto.type { self.type = NSNumber(value: type) }
        if let title = dto.title { self.title = title }
        numberOfDeletions = Int32(dto.numberOfDeletions)
    }

    var domain: Radar? {
        guard let id else { return nil }
        return Radar(id: id,
                     title: title ?? "",
                     coordinate: GeoCoordinate(string: coordinates),
                     type: RadarType(remoteValue: type?.intValue),
                     road: road,
                     text: text,
                     validFrom: validFrom,
                     validTo: validTo,
                     policeDepartmentID: policeDepartmentID?.intValue,
                     policeDepartmentName: policeDepartmentName,
                     numberOfDeletions: Int(numberOfDeletions))
    }
}
