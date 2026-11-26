//
//  CoreLocationService.swift
//  Bosnia Road Traffic
//

import CoreLocation
import Foundation

@MainActor
final class CoreLocationService: NSObject, LocationProviding {

    private let manager = CLLocationManager()
    private var authorizationContinuation: CheckedContinuation<CLAuthorizationStatus, Never>?

    var currentCoordinate: GeoCoordinate? {
        guard let coordinate = manager.location?.coordinate else { return nil }
        return GeoCoordinate(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestAccess() async -> LocationAccessResult {
        let servicesEnabled = await Task.detached { CLLocationManager.locationServicesEnabled() }.value
        guard servicesEnabled else { return .failed(.servicesDisabled) }

        var status = manager.authorizationStatus
        if status == .notDetermined {
            status = await requestAuthorization()
        }

        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
            return .granted
        case .denied:
            return .failed(.denied)
        case .restricted:
            return .failed(.restricted)
        default:
            return .failed(.unknown)
        }
    }

    private func requestAuthorization() async -> CLAuthorizationStatus {
        await withCheckedContinuation { continuation in
            authorizationContinuation = continuation
            manager.requestWhenInUseAuthorization()
        }
    }

    private func authorizationChanged(to status: CLAuthorizationStatus) {
        guard status != .notDetermined, let continuation = authorizationContinuation else { return }
        authorizationContinuation = nil
        continuation.resume(returning: status)
    }
}

extension CoreLocationService: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationChanged(to: status)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {}

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
