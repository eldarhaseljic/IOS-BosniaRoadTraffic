//
//  RoadConditionReportViewModel.swift
//  BosniaRoadTraffic
//
//  Created by Eldar Haseljic on 1/6/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

@MainActor
@Observable
final class RoadConditionReportViewModel: IdentityHashable {

    let coordinate: GeoCoordinate

    var title = ""
    var road = ""
    var details = ""
    var conditionType: ConditionType?
    var roadType: RoadType?

    private(set) var isSubmitting = false
    var message: UserMessage?

    weak var navigation: ReportNavigation?
    private let submitReport: SubmitRoadConditionReportUseCase

    init(coordinate: GeoCoordinate, submitReport: SubmitRoadConditionReportUseCase) {
        self.coordinate = coordinate
        self.submitReport = submitReport
    }

    func submit() async {
        guard !isSubmitting else { return }
        isSubmitting = true
        defer { isSubmitting = false }

        let input = RoadConditionReportInput(title: title,
                                             conditionType: conditionType,
                                             roadType: roadType,
                                             road: road,
                                             text: details,
                                             coordinate: coordinate)
        do {
            try await submitReport(input)
            message = UserMessage(title: ROAD_CONDITIONS_INFO, message: ROAD_CONDITION_SUCCESSFULLY_REPORTED) { [weak self] in
                self?.navigation?.reportDidFinish()
            }
        } catch let error as ReportValidationError {
            message = UserMessage(title: ERROR_DESCRIPTION, message: error.text)
        } catch {
            message = UserMessage(title: ROAD_CONDITIONS_INFO, message: error.userText)
        }
    }
}
