//
//  FirestoreTrafficDataSource.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 1/16/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import FirebaseFirestore
import Foundation

/// Reads from and writes to the Firestore database.
final class FirestoreTrafficDataSource: TrafficRemoteDataSource {

    private let database: Firestore

    init(database: Firestore = Firestore.firestore()) {
        self.database = database
    }

    // MARK: - Reading

    func fetchRadars() async throws -> [RadarDTO] {
        try await documents(in: .radars).compactMap(RadarDTO.init(data:))
    }

    func fetchRoadConditions() async throws -> [RoadConditionDTO] {
        try await documents(in: .roadConditions).compactMap(RoadConditionDTO.init(data:))
    }

    func fetchRoadConditionDetails() async throws -> [RoadConditionDetailsDTO] {
        try await documents(in: .roadConditionDetails).compactMap(RoadConditionDetailsDTO.init(data:))
    }

    // MARK: - Writing

    func add(_ radar: NewRadar) async throws {
        let collection = database.collection(TrafficCollection.radars.rawValue)
        let documentID = "RadarID-\(collection.document().documentID)"
        let data: [String: Any] = [
            "id": documentID,
            "title": radar.title,
            "coordinates": radar.coordinate.stringValue,
            "type": radar.type.remoteValue,
            "road": radar.road ?? NSNull(),
            "valid_from": radar.validFrom,
            "valid_to": radar.validTo ?? NSNull(),
            "text": radar.text ?? NSNull(),
            "numberOfDeletions": 0,
            "category_id": radar.policeDepartment?.remoteID ?? NSNull(),
            "category_name": radar.policeDepartment?.name ?? NSNull(),
            "updated_at": radar.updatedAt
        ]
        try await write(data, to: collection.document(documentID))
    }

    func add(_ roadCondition: NewRoadCondition) async throws {
        let collection = database.collection(TrafficCollection.roadConditions.rawValue)
        let documentID = "RoadConditionID-\(collection.document().documentID)"
        let data: [String: Any] = [
            "id": documentID,
            "title": roadCondition.title,
            "coordinates": roadCondition.coordinate.stringValue,
            "icon": roadCondition.conditionType.remoteIcon,
            "road": roadCondition.road ?? NSNull(),
            "valid_from": roadCondition.validFrom,
            "valid_to": roadCondition.validTo,
            "text": roadCondition.text ?? NSNull(),
            "category_id": roadCondition.roadType.remoteID,
            "numberOfDeletions": 0,
            "category_name": roadCondition.roadType.remoteName,
            "updated_at": roadCondition.updatedAt
        ]
        try await write(data, to: collection.document(documentID))
    }

    func setNumberOfDeletions(_ value: Int, id: String, in collection: TrafficCollection) async throws {
        try await write(["numberOfDeletions": value],
                        to: database.collection(collection.rawValue).document(id))
    }

    func delete(id: String, in collection: TrafficCollection) async throws {
        do {
            try await database.collection(collection.rawValue).document(id).delete()
        } catch {
            throw DomainError.remote(error.localizedDescription)
        }
    }

    // MARK: - Helpers

    private func documents(in collection: TrafficCollection) async throws -> [[String: Any]] {
        do {
            let snapshot = try await database.collection(collection.rawValue).getDocuments()
            return snapshot.documents.map { $0.data() }
        } catch {
            throw DomainError.remote(error.localizedDescription)
        }
    }

    private func write(_ data: [String: Any], to document: DocumentReference) async throws {
        do {
            try await document.setData(data, merge: true)
        } catch {
            throw DomainError.remote(error.localizedDescription)
        }
    }
}
