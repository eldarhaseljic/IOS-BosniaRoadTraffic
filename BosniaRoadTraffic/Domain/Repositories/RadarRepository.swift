//
//  RadarRepository.swift
//  Bosnia Road Traffic
//

import Foundation

protocol RadarRepository {
    /// Radars stored on the device.
    func cachedRadars() async -> [Radar]
    /// Downloads radars from the backend, updates the local cache and returns the new content.
    func refreshRadars() async throws -> [Radar]
    func add(_ radar: NewRadar) async throws
    func setNumberOfDeletions(_ value: Int, forRadarWithID id: String) async throws
    func deleteRadar(withID id: String) async throws
}
