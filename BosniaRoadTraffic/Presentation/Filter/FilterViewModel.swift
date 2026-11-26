//
//  FilterViewModel.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 2/12/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

@MainActor
@Observable
final class FilterViewModel: IdentityHashable {

    struct Option: Identifiable, Equatable {
        let id: String
        let title: String
        let count: Int
        var isOn: Bool
    }

    private(set) var options: [Option]
    private var appliedOptions: [Option]
    private let onApply: (Set<String>) -> Void

    init(options: [Option], onApply: @escaping (Set<String>) -> Void) {
        self.options = options
        self.appliedOptions = options
        self.onApply = onApply
    }

    func setOption(_ id: String, isOn: Bool) {
        guard let index = options.firstIndex(where: { $0.id == id }) else { return }
        options[index].isOn = isOn
        // At least one filter has to stay active.
        if !options.contains(where: \.isOn), !options.isEmpty {
            options[0].isOn = true
        }
    }

    /// Drops the changes that were not applied.
    func cancel() {
        options = appliedOptions
    }

    func apply() {
        appliedOptions = options
        onApply(Set(options.filter(\.isOn).map(\.id)))
    }
}
