//
//  ReportInactiveElementUseCase.swift
//  Bosnia Road Traffic
//

import Foundation

/// Lets users flag a radar or a road condition as no longer active.
/// After `deletionThreshold` reports the element is removed.
struct ReportInactiveElementUseCase {
    static let deletionThreshold = 5

    let radarRepository: RadarRepository
    let roadConditionRepository: RoadConditionRepository

    func callAsFunction(kind: TrafficElementKind,
                        id: String?,
                        numberOfDeletions: Int) async throws -> InactiveReportOutcome {
        guard let id else { throw DomainError.invalidID }

        let newCount = numberOfDeletions + 1
        let shouldDelete = newCount >= Self.deletionThreshold

        switch kind {
        case .radar:
            if shouldDelete {
                try await radarRepository.deleteRadar(withID: id)
            } else {
                try await radarRepository.setNumberOfDeletions(newCount, forRadarWithID: id)
            }
        case .roadCondition:
            if shouldDelete {
                try await roadConditionRepository.deleteRoadCondition(withID: id)
            } else {
                try await roadConditionRepository.setNumberOfDeletions(newCount, forRoadConditionWithID: id)
            }
        }
        return shouldDelete ? .deleted : .updated(numberOfDeletions: newCount)
    }
}
