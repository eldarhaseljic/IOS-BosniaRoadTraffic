//
//  ConditionType.swift
//  Bosnia Road Traffic
//

import Foundation

enum ConditionType: String, CaseIterable, Identifiable, Hashable {
    case border_crossing
    case road_rehabilitation
    case complete_suspension
    case prohibition_for_trucks
    case congestion
    case landslide
    case traffic_accident
    case glaze
    case danger

    var id: String { rawValue }

    /// Order used by the filter list.
    static let filterOrder: [ConditionType] = [.danger,
                                               .border_crossing,
                                               .road_rehabilitation,
                                               .complete_suspension,
                                               .prohibition_for_trucks,
                                               .congestion,
                                               .landslide,
                                               .traffic_accident,
                                               .glaze]

    /// Icon file name stored in the backend (`icon` field).
    var remoteIcon: String {
        switch self {
        case .border_crossing: return "carina.png"
        case .road_rehabilitation: return "sanacija_kolovoza.png"
        case .complete_suspension: return "potpuna_obustava.png"
        case .prohibition_for_trucks: return "zabrana_za_teretna_vozila.png"
        case .congestion: return "zagusenje.png"
        case .landslide: return "odron.png"
        case .traffic_accident: return "saobracajna_nezgoda.png"
        case .glaze: return "poledica.png"
        case .danger: return "opasnost.png"
        }
    }

    /// Name of the image in the asset catalog.
    var assetName: String {
        String(remoteIcon.dropLast(".png".count))
    }

    /// Unknown or missing icons are treated as `.danger`.
    init(remoteIcon: String?) {
        self = ConditionType.allCases.first(where: { $0.remoteIcon == remoteIcon }) ?? .danger
    }
}
