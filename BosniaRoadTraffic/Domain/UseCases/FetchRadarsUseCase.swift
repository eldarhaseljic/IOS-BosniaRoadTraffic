//
//  FetchRadarsUseCase.swift
//  Bosnia Road Traffic
//

import Foundation

struct FetchRadarsUseCase {
    let repository: RadarRepository
    let network: NetworkMonitoring

    /// Radars that are already stored on the device.
    func cached() async -> [Radar] {
        await repository.cachedRadars()
    }

    /// Refreshes the radars from the backend. Falls back to the cached radars when that is not possible.
    func callAsFunction() async -> FetchResult<Radar> {
        let cached = await repository.cachedRadars()
        guard network.isConnected else {
            return FetchResult(items: cached, status: .offline)
        }
        do {
            let radars = try await repository.refreshRadars()
            return FetchResult(items: radars, status: radars.isEmpty ? .empty : .updated)
        } catch let error as DomainError {
            return FetchResult(items: cached, status: .failed(error))
        } catch {
            return FetchResult(items: cached, status: .failed(.remote(error.localizedDescription)))
        }
    }
}
