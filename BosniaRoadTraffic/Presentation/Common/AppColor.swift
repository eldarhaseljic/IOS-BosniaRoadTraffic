//
//  AppColor.swift
//  BosniaRoadTraffic
//
//  Created by Eldar Haseljic on 31/5/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import SwiftUI

/// Named colors from `Colors.xcassets`.
enum AppColor: String {
    case black = "Black"
    case cadetBlueCrayola = "CadetBlueCrayola"
    case darkGrey = "DarkGrey"
    case davysGrey = "DavysGrey"
    case davysGreyLight = "DavysGreyLight"
    case gunmetal = "Gunmetal"
    case manatee = "Manatee"
    case slateGray = "SlateGray"
    case white = "White"

    var color: Color {
        Color(rawValue)
    }
}

enum Metrics {
    static let borderWidth: CGFloat = 2
    static let cornerRadius: CGFloat = 8
    static let shadowRadius: CGFloat = 3
    static let reportPinSize: CGFloat = 45
    static let reloadCooldown: Duration = .seconds(10)
}
