//
//  DomainError.swift
//  Bosnia Road Traffic
//

import Foundation

enum DomainError: Error, Equatable {
    case canNotProcessData
    case database
    case internalFailure
    case request
    case invalidID
    case remote(String)
}

/// Why the app can not use the user's location.
enum LocationAccessFailure: Equatable {
    case servicesDisabled
    case denied
    case restricted
    case unknown
}

enum LocationAccessResult: Equatable {
    case granted
    case failed(LocationAccessFailure)
}

/// Outcome of loading data from the backend into the local cache.
enum FetchStatus: Equatable {
    case updated
    case offline
    case empty
    case failed(DomainError)
}

struct FetchResult<Element> {
    var items: [Element]
    var status: FetchStatus
}
