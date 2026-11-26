//
//  RadarRepositoryImpl.swift
//  Bosnia Road Traffic
//

import Foundation

final class RadarRepositoryImpl: RadarRepository {

    private let remote: TrafficRemoteDataSource
    private let local: RadarLocalDataSource

    init(remote: TrafficRemoteDataSource, local: RadarLocalDataSource) {
        self.remote = remote
        self.local = local
    }

    func cachedRadars() async -> [Radar] {
        await local.radars()
    }

    func refreshRadars() async throws -> [Radar] {
        let dtos = try await remote.fetchRadars()
        try await local.sync(with: dtos)
        return await local.radars()
    }

    func add(_ radar: NewRadar) async throws {
        try await remote.add(radar)
    }

    func setNumberOfDeletions(_ value: Int, forRadarWithID id: String) async throws {
        try await remote.setNumberOfDeletions(value, id: id, in: .radars)
    }

    func deleteRadar(withID id: String) async throws {
        try await remote.delete(id: id, in: .radars)
    }
}
