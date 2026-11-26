//
//  SubmitReportUseCases.swift
//  Bosnia Road Traffic
//

import Foundation

enum ReportValidationError: Error, Equatable {
    case missingRadarType
    case missingRadarTitle
    case missingRoadType
    case missingConditionType
    case missingRoadConditionTitle
}

struct RadarReportInput {
    var title: String
    var type: RadarType?
    var policeDepartment: PoliceDepartment?
    var road: String
    var text: String
    var coordinate: GeoCoordinate
}

struct SubmitRadarReportUseCase {
    let repository: RadarRepository
    var now: () -> Date = Date.init

    func callAsFunction(_ input: RadarReportInput) async throws {
        guard let type = input.type else { throw ReportValidationError.missingRadarType }
        guard let title = input.title.nilIfBlank else { throw ReportValidationError.missingRadarTitle }

        let currentDate = now()
        let startDate = currentDate.backendString
        // Announced radars are only valid for one day.
        let endDate = type == .announced ? currentDate.dateByAddingDays(1).backendString : nil

        let radar = NewRadar(title: title,
                             type: type,
                             policeDepartment: input.policeDepartment,
                             road: input.road.nilIfBlank,
                             text: input.text.nilIfBlank,
                             coordinate: input.coordinate,
                             validFrom: startDate,
                             validTo: endDate,
                             updatedAt: startDate)
        try await repository.add(radar)
    }
}

struct RoadConditionReportInput {
    var title: String
    var conditionType: ConditionType?
    var roadType: RoadType?
    var road: String
    var text: String
    var coordinate: GeoCoordinate
}

struct SubmitRoadConditionReportUseCase {
    let repository: RoadConditionRepository
    var now: () -> Date = Date.init

    func callAsFunction(_ input: RoadConditionReportInput) async throws {
        guard let roadType = input.roadType else { throw ReportValidationError.missingRoadType }
        guard let conditionType = input.conditionType else { throw ReportValidationError.missingConditionType }
        guard let title = input.title.nilIfBlank else { throw ReportValidationError.missingRoadConditionTitle }

        let currentDate = now()
        let startDate = currentDate.backendString

        let roadCondition = NewRoadCondition(title: title,
                                             conditionType: conditionType,
                                             roadType: roadType,
                                             road: input.road.nilIfBlank,
                                             text: input.text.nilIfBlank,
                                             coordinate: input.coordinate,
                                             validFrom: startDate,
                                             validTo: currentDate.dateByAddingDays(1).backendString,
                                             updatedAt: startDate)
        try await repository.add(roadCondition)
    }
}
