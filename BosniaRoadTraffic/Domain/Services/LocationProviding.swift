//
//  LocationProviding.swift
//  Bosnia Road Traffic
//

import Foundation

@MainActor
protocol LocationProviding: AnyObject {
    /// Last known user location, if any.
    var currentCoordinate: GeoCoordinate? { get }
    /// Checks the location services and asks the user for permission when needed.
    func requestAccess() async -> LocationAccessResult
}
