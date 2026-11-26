//
//  RadarReportViewModel.swift
//  BosniaRoadTraffic
//
//  Created by Eldar Haseljic on 5/8/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

@MainActor
@Observable
final class RadarReportViewModel: IdentityHashable {

    let coordinate: GeoCoordinate

    var title = ""
    var road = ""
    var details = ""
    var type: RadarType?
    var policeDepartment: PoliceDepartment?

    private(set) var isSubmitting = false
    var message: UserMessage?

    weak var navigation: ReportNavigation?
    private let submitReport: SubmitRadarReportUseCase

    init(coordinate: GeoCoordinate, submitReport: SubmitRadarReportUseCase) {
        self.coordinate = coordinate
        self.submitReport = submitReport
    }

    func submit() async {
        guard !isSubmitting else { return }
        isSubmitting = true
        defer { isSubmitting = false }

        let input = RadarReportInput(title: title,
                                     type: type,
                                     policeDepartment: policeDepartment,
                                     road: road,
                                     text: details,
                                     coordinate: coordinate)
        do {
            try await submitReport(input)
            message = UserMessage(title: RADARS_INFO, message: RADAR_SUCCESSFULLY_REPORTED) { [weak self] in
                self?.navigation?.reportDidFinish()
            }
        } catch let error as ReportValidationError {
            message = UserMessage(title: ERROR_DESCRIPTION, message: error.text)
        } catch {
            message = UserMessage(title: RADARS_INFO, message: error.userText)
        }
    }
}
