//
//  RadarLocalDataSource.swift
//  Bosnia Road Traffic
//

import CoreData

/// Radars cached on the device.
final class RadarLocalDataSource {

    private let context: NSManagedObjectContext

    init(persistence: PersistenceController) {
        context = persistence.context
    }

    func radars() async -> [Radar] {
        await context.perform { [context] in
            let entities = (try? context.fetch(RadarEntity.fetchRequest())) ?? []
            return entities.compactMap(\.domain)
        }
    }

    /// Mirrors the backend content in the cache.
    func sync(with dtos: [RadarDTO]) async throws {
        try await context.perform { [context] in
            let existing = try context.fetch(RadarEntity.fetchRequest())
            var entitiesByID: [String: RadarEntity] = [:]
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

    private static func insertEntity(id: String, in context: NSManagedObjectContext) -> RadarEntity {
        let entity = NSEntityDescription.insertNewObject(forEntityName: RadarEntity.entityName,
                                                         into: context) as! RadarEntity
        entity.id = id
        return entity
    }

    private static func shouldDelete(_ entity: RadarEntity) -> Bool {
        let coordinate = GeoCoordinate(string: entity.coordinates)
        return coordinate.isZero
            || Int(entity.numberOfDeletions) >= ReportInactiveElementUseCase.deletionThreshold
    }
}
