//
//  PersistenceController.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 1/16/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import CoreData

/// Owns the Core Data stack that caches the backend content on the device.
final class PersistenceController {

    let container: NSPersistentContainer

    /// Context used for every read and write of the cache.
    private(set) lazy var context: NSManagedObjectContext = {
        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }()

    init(modelName: String = "BosniaRoadTraffic", inMemory: Bool = false) {
        container = NSPersistentContainer(name: modelName)
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
    }
}
