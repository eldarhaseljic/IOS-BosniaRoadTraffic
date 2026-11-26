//
//  Date+Extension.swift
//  BosniaRoadTraffic
//
//  Created by Eldar Haseljic on 5/9/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

extension Date {

    func dateByAddingDays(_ days: Int) -> Date {
        addingTimeInterval(Double(60 * 60 * 24 * days))
    }

    /// Format used by the backend (`yyyy-MM-dd HH:mm:ss`).
    var backendString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(from: self)
    }
}
