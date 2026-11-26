//
//  RadarType.swift
//  Bosnia Road Traffic
//

import Foundation

enum RadarType: String, CaseIterable, Identifiable, Hashable {
    case announced
    case stationary

    var id: String { rawValue }

    /// Value stored in the backend (`type` field).
    var remoteValue: Int {
        switch self {
        case .stationary: return 1
        case .announced: return 2
        }
    }

    init(remoteValue: Int?) {
        self = remoteValue == 1 ? .stationary : .announced
    }
}
