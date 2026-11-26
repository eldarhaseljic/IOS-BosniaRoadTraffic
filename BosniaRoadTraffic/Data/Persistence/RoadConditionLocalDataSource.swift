//
//  RoadConditionLocalDataSource.swift
//  Bosnia Road Traffic
//

import CoreData

/// Road conditions (and the general road information) cached on the device.
final class RoadConditionLocalDataSource {

    private let context: NSManagedObjectContext

    init(persistence: PersistenceController) {
        context = persistence.context
    }

    func roadConditions() async -> [RoadCondition] {
        await context.perform { [context] in
            let entities = (try? context.fetch(RoadConditionEntity.fetchRequest())) ?? []
            return entities.compactMap(\.domain)
        }
    }

    func details() async -> RoadConditionDetails? {
        await context.perform { [context] in
            let entities = (try? context.fetch(RoadConditionDetailsEntity.fetchRequest())) ?? []
            return entities.compactMap(\.domain).first
        }
    }

    func sync(with dtos: [RoadConditionDTO]) async throws {
        try await context.perform { [context] in
            let existing = try context.fetch(RoadConditionEntity.fetchRequest())
            var entitiesByID: [String: RoadConditionEntity] = [:]
            existing.forEach { entity in
                if let id = entity.id { entitiesByID[id] = entity }
            }

            var newIDs = Set<String>()
            for dto in dtos {
                newIDs.insert(dto.id)
                let entity = entitiesByID[dto.id] ?? Self.insertEntity(id: dto.id, in: context)
                entitiesByID[dto.id] = entity
                entity.update(from: dto)
                if Self.shouldDelete(entity) {
                    context.delete(entity)
                }
            }

            for entity in existing where !newIDs.contains(entity.id ?? "") {
                context.delete(entity)
            }

            do {
                try context.save()
            } catch {
                context.rollback()
                throw DomainError.database
            }
        }
    }

    func syncDetails(with dtos: [RoadConditionDetailsDTO]) async throws {
        try await context.perform { [context] in
            let existing = try context.fetch(RoadConditionDetailsEntity.fetchRequest())

            if dtos.isEmpty {
                existing.forEach { context.delete($0) }
            } else {
                var entitiesByID: [String: RoadConditionDetailsEntity] = [:]
                existing.forEach { entity in
                    if let id = entity.id { entitiesByID[id] = entity }
                }
                for dto in dtos {
                    let entity = entitiesByID[dto.id] ?? Self.insertDetailsEntity(id: dto.id, in: context)
                    entitiesByID[dto.id] = entity
                    entity.update(from: dto)
                }
            }

            do {
                try context.save()
            } catch {
                context.rollback()
                throw DomainError.database
            }
        }
    }

    private static func insertEntity(id: String, in context: NSManagedObjectContext) -> RoadConditionEntity {
        let entity = NSEntityDescription.insertNewObject(forEntityName: RoadConditionEntity.entityName,
                                                         into: context) as! RoadConditionEntity
        entity.id = id
        return entity
    }

    private static func insertDetailsEntity(id: String, in context: NSManagedObjectContext) -> RoadConditionDetailsEntity {
        let entity = NSEntityDescription.insertNewObject(forEntityName: RoadConditionDetailsEntity.entityName,
                                                         into: context) as! RoadConditionDetailsEntity
        entity.id = id
        return entity
    }

    private static func shouldDelete(_ entity: RoadConditionEntity) -> Bool {
        let coordinate = GeoCoordinate(string: entity.coordinates)
        return coordinate.isZero
            || entity.iconTitle.isNilOrEmpty
            || Int(entity.numberOfDeletions) > ReportInactiveElementUseCase.deletionThreshold
    }
}
