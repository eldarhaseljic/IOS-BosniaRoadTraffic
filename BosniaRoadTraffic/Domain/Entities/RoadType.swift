//
//  RoadType.swift
//  Bosnia Road Traffic
//

import Foundation

enum RoadType: String, CaseIterable, Identifiable, Hashable {
    case border_crossing
    case city_road
    case highway
    case mainway
    case regional_road

    var id: String { rawValue }

    var remoteID: Int {
        switch self {
        case .border_crossing: return 39
        case .highway: return 40
        case .mainway: return 41
        case .regional_road: return 42
        case .city_road: return 43
        }
    }

    var remoteName: String {
        switch self {
        case .border_crossing: return "Border crossing"
        case .highway: return "Highway"
        case .mainway: return "Mainway"
        case .regional_road: return "Regional road"
        case .city_road: return "City road"
        }
    }

    init?(remoteID: Int?) {
        guard let type = RoadType.allCases.first(where: { $0.remoteID == remoteID }) else { return nil }
        self = type
    }
}
