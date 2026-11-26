//
//  IdentityHashable.swift
//  Bosnia Road Traffic
//

import Foundation

/// Reference types that are compared and hashed by identity.
/// Lets screen models be used as navigation route values.
protocol IdentityHashable: AnyObject, Hashable {}

extension IdentityHashable {
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs === rhs
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}
