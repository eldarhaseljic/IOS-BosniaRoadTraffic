//
//  FetchRoadConditionsUseCase.swift
//  Bosnia Road Traffic
//

import Foundation

struct RoadConditionsOverview {
    var roadConditions: FetchResult<RoadCondition>
    var details: RoadConditionDetails?
}

struct FetchRoadConditionsUseCase {
    let repository: RoadConditionRepository
    let network: NetworkMonitoring

    func cached() async -> RoadConditionsOverview {
        RoadConditionsOverview(
            roadConditions: FetchResult(items: await repository.cachedRoadConditions(), status: .updated),
            details: await repository.cachedDetails()
        )
    }

    func callAsFunction() async -> RoadConditionsOverview {
        let cachedConditions = await repository.cachedRoadConditions()
        let cachedDetails = await repository.cachedDetails()
        guard network.isConnected else {
            return RoadConditionsOverview(roadConditions: FetchResult(items: cachedConditions, status: .offline),
                                          details: cachedDetails)
        }

        // The general information is optional, a failure must not block the road conditions.
        let details = (try? await repository.refreshDetails()) ?? cachedDetails

        do {
            let conditions = try await repository.refreshRoadConditions()
            return RoadConditionsOverview(
                roadConditions: FetchResult(items: conditions, status: conditions.isEmpty ? .empty : .updated),
                details: details
            )
        } catch let error as DomainError {
            return RoadConditionsOverview(roadConditions: FetchResult(items: cachedConditions, status: .failed(error)),
                                          details: details)
        } catch {
            return RoadConditionsOverview(
                roadConditions: FetchResult(items: cachedConditions, status: .failed(.remote(error.localizedDescription))),
                details: details
            )
        }
    }
}
