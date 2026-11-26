//
//  DetailsViewModel.swift
//  BosniaRoadTraffic
//
//  Created by Eldar Haseljic on 1/6/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

@MainActor
protocol DetailsNavigation: AnyObject {
    /// The shown element changed, the map has to be refreshed.
    func detailsDidChange()
    /// The shown element was removed, close the details and refresh the map.
    func detailsDidDeleteElement()
}

enum DetailsKind: Equatable {
    case radar
    case roadCondition
    case roadInformation

    var elementKind: TrafficElementKind? {
        switch self {
        case .radar: return .radar
        case .roadCondition: return .roadCondition
        case .roadInformation: return nil
        }
    }
}

/// Everything the details screen shows.
struct DetailsContent: Equatable {
    var kind: DetailsKind
    var id: String?
    var title: String
    var subtitle: String?
    var road: String?
    var text: String?
    var validFrom: String?
    var validTo: String?
    var radarType: String?
    var numberOfDeletions: Int

    init(radar: Radar) {
        kind = .radar
        id = radar.id
        title = radar.title
        subtitle = radar.policeDepartmentName
        road = radar.road
        text = radar.text
        validFrom = radar.validFrom
        validTo = radar.validTo
        radarType = radar.type.title
        numberOfDeletions = radar.numberOfDeletions
    }

    init(roadCondition: RoadCondition) {
        kind = .roadCondition
        id = roadCondition.id
        title = roadCondition.title
        subtitle = roadCondition.roadTypeTitle
        road = roadCondition.road
        text = roadCondition.text
        validFrom = roadCondition.validFrom
        validTo = roadCondition.validTo
        numberOfDeletions = roadCondition.numberOfDeletions
    }

    init(roadInformation: RoadConditionDetails) {
        kind = .roadInformation
        id = roadInformation.id
        title = roadInformation.title
        subtitle = roadInformation.categoryName
        text = roadInformation.text
        validFrom = roadInformation.validFrom
        validTo = roadInformation.validTo
        numberOfDeletions = .zero
    }

    // MARK: - Texts

    var roadText: String? {
        guard let road, !road.isEmpty else { return nil }
        return String(format: STREET_NAME, road.withoutHtmlTags)
    }

    var descriptionText: String? {
        guard let text, !text.isEmpty else { return nil }
        return String(format: DETAILS_DESCRIPTION, text.withoutHtmlTags)
    }

    var durationText: String? {
        guard let validFrom, !validFrom.isEmpty else { return nil }
        let end = self.validTo.isNotNilNotEmpty ? (self.validTo ?? NOT_DEFINED) : NOT_DEFINED
        return String(format: DETAILS_DURATION, validFrom, end)
    }

    var radarTypeText: String? {
        guard let radarType, !radarType.isEmpty else { return nil }
        return String(format: RADAR_TYPE, radarType)
    }

    var reportsText: String? {
        guard kind != .roadInformation else { return nil }
        let name = kind == .radar ? RADAR : ROAD_CONDITION
        return String(format: NUMBER_OF_REPORTS, name, numberOfDeletions, name)
    }
}

@MainActor
@Observable
final class DetailsViewModel: IdentityHashable {

    private(set) var content: DetailsContent
    private(set) var isLoading = false
    var message: UserMessage?

    weak var navigation: DetailsNavigation?
    private let reportInactive: ReportInactiveElementUseCase

    var canReportInactive: Bool {
        content.kind != .roadInformation
    }

    init(content: DetailsContent, reportInactive: ReportInactiveElementUseCase) {
        self.content = content
        self.reportInactive = reportInactive
    }

    /// Reports the shown element as inactive.
    func reportElementAsInactive() async {
        guard let kind = content.kind.elementKind, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let outcome = try await reportInactive(kind: kind,
                                                   id: content.id,
                                                   numberOfDeletions: content.numberOfDeletions)
            switch outcome {
            case .updated(let numberOfDeletions):
                content.numberOfDeletions = numberOfDeletions
                message = UserMessage(title: SUCCESSFULLY_REPORTED, message: THANKS) { [weak self] in
                    self?.navigation?.detailsDidChange()
                }
            case .deleted:
                message = UserMessage(title: SUCCESSFULLY_DELETED, message: THANKS) { [weak self] in
                    self?.navigation?.detailsDidDeleteElement()
                }
            }
        } catch {
            message = UserMessage(title: ERROR_DESCRIPTION, message: error.userText)
        }
    }
}
