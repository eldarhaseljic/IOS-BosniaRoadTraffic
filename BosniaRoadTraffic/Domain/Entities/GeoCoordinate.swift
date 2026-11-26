//
//  GeoCoordinate.swift
//  Bosnia Road Traffic
//

import Foundation

/// Framework-free coordinate used by the domain layer.
struct GeoCoordinate: Equatable, Hashable {
    var latitude: Double
    var longitude: Double

    static let zero = GeoCoordinate(latitude: .zero, longitude: .zero)

    var isZero: Bool {
        latitude.isZero && longitude.isZero
    }

    /// Backend representation: `"<latitude>,<longitude>"`.
    var stringValue: String {
        "\(latitude),\(longitude)"
    }

    init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }

    init(string: String?) {
        let parts = string?.split(separator: ",") ?? []
        let latitude = parts[safeIndex: 0].flatMap { Double($0.trimmingCharacters(in: .whitespaces)) }
        let longitude = parts[safeIndex: 1].flatMap { Double($0.trimmingCharacters(in: .whitespaces)) }
        self.init(latitude: latitude ?? .zero, longitude: longitude ?? .zero)
    }
}
