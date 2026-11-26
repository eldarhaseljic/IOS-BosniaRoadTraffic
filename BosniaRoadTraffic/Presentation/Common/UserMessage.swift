//
//  UserMessage.swift
//  Bosnia Road Traffic
//

import Foundation

/// A message shown to the user in an alert.
struct UserMessage: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    /// Called when the user dismisses the alert.
    var onDismiss: (() -> Void)?

    init(title: String, message: String, onDismiss: (() -> Void)? = nil) {
        self.title = title.localizedUppercase
        self.message = message
        self.onDismiss = onDismiss
    }
}

// MARK: - Texts for domain failures

extension DomainError {
    var text: String {
        switch self {
        case .canNotProcessData: return CAN_NOT_PROCESS_DATA
        case .database: return DATABASE_ERROR
        case .internalFailure: return INTERNAL_ERROR
        case .request: return REQUEST_ERROR
        case .invalidID: return WRONG_ID
        case .remote(let message): return message
        }
    }
}

extension ReportValidationError {
    var text: String {
        switch self {
        case .missingRadarType: return SELECT_RADAR_TYPE
        case .missingRadarTitle: return ENTER_RADAR_TITLE
        case .missingRoadType: return SELECT_ROAD_TYPE
        case .missingConditionType: return SELECT_CONDITION_SIGN
        case .missingRoadConditionTitle: return ENTER_ROAD_CONDITION_TITLE
        }
    }
}

extension LocationAccessFailure {
    var text: String {
        switch self {
        case .servicesDisabled: return LOCATION_SERVICE_DISABLED
        case .denied: return String(format: LOCATION_SERVICE, DENIED)
        case .restricted: return String(format: LOCATION_SERVICE, RESTRICTED)
        case .unknown: return String(format: LOCATION_SERVICE, UNKNOWN)
        }
    }
}

extension Error {
    /// Text that can be shown to the user for any error.
    var userText: String {
        if let error = self as? DomainError { return error.text }
        if let error = self as? ReportValidationError { return error.text }
        return localizedDescription
    }
}
