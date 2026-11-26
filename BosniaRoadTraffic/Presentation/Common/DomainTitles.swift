//
//  DomainTitles.swift
//  Bosnia Road Traffic
//
//  Localized texts for the domain types.
//

import Foundation

extension RadarType {
    var title: String {
        switch self {
        case .stationary: return STATIONARY
        case .announced: return ANNOUNCED
        }
    }
}

extension ConditionType {
    var title: String {
        switch self {
        case .border_crossing: return BORDER_CROSSING
        case .road_rehabilitation: return ROAD_REHABILITATION
        case .complete_suspension: return COMPLETE_SUSPENSION
        case .prohibition_for_trucks: return PROHIBITION_FOR_TRUCKS
        case .congestion: return CONGESTION
        case .landslide: return LANDSIDE
        case .traffic_accident: return TRAFFIC_ACCIDENT
        case .glaze: return GLAZE
        case .danger: return DANGER
        }
    }
}

extension RoadType {
    var title: String {
        switch self {
        case .border_crossing: return BORDER_CROSSING
        case .highway: return HIGHWAY
        case .mainway: return MAINWAY
        case .regional_road: return REGIONAL_ROAD
        case .city_road: return CITY_ROAD
        }
    }
}

extension RoadCondition {
    var roadTypeTitle: String? {
        roadType?.title ?? roadTypeName
    }
}
