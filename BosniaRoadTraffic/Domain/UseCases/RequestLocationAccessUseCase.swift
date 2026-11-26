//
//  RequestLocationAccessUseCase.swift
//  Bosnia Road Traffic
//

import Foundation

@MainActor
struct RequestLocationAccessUseCase {
    let location: LocationProviding

    func callAsFunction() async -> LocationAccessResult {
        await location.requestAccess()
    }
}
