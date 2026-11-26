//
//  MapScreenState.swift
//  Bosnia Road Traffic
//

import MapKit
import SwiftUI

extension GeoCoordinate {
    init(_ coordinate: CLLocationCoordinate2D) {
        self.init(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    var clCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

/// UI state shared by the radars and the road conditions maps.
@MainActor
@Observable
final class MapScreenState {

    static let userRegionDistance: CLLocationDistance = 20_000

    var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    /// Center of the visible map area, used as location of new reports.
    var visibleCenter: GeoCoordinate?
    var isHybrid = false
    var isReporting = false
    var isLoading = false
    var isReloadEnabled = true
    var canReport = false

    private var wasInBackground = false

    var mapStyle: MapStyle {
        isHybrid ? .hybrid(showsTraffic: true) : .standard
    }

    func toggleMapStyle() {
        isHybrid.toggle()
    }

    func focus(on coordinate: GeoCoordinate?) {
        guard let coordinate else { return }
        cameraPosition = .region(MKCoordinateRegion(center: coordinate.clCoordinate,
                                                    latitudinalMeters: Self.userRegionDistance,
                                                    longitudinalMeters: Self.userRegionDistance))
    }

    /// Disables the reload button for a while after the data was loaded.
    func startReloadCooldown() {
        isReloadEnabled = false
        Task {
            try? await Task.sleep(for: Metrics.reloadCooldown)
            isReloadEnabled = true
        }
    }

    /// Returns `true` when the app came back to the foreground and the data should be reloaded.
    func shouldReload(after phase: ScenePhase) -> Bool {
        switch phase {
        case .background:
            wasInBackground = true
            return false
        case .active:
            defer { wasInBackground = false }
            return wasInBackground
        default:
            return false
        }
    }
}
