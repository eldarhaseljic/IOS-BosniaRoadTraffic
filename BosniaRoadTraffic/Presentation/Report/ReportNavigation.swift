//
//  ReportNavigation.swift
//  Bosnia Road Traffic
//

import Foundation

@MainActor
protocol ReportNavigation: AnyObject {
    /// The report was sent, leave the report screen and refresh the map.
    func reportDidFinish()
}
