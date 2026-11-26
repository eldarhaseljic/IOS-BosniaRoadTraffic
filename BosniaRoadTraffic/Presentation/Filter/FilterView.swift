//
//  FilterView.swift
//  Bosnia Road Traffic
//

import SwiftUI

struct FilterView: View {

    let viewModel: FilterViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(viewModel.options) { option in
                Toggle(isOn: Binding(get: { option.isOn },
                                     set: { viewModel.setOption(option.id, isOn: $0) })) {
                    Text(String(format: NUMBER_OF_TYPE, option.title, option.count))
                }
                .tint(AppColor.slateGray.color)
            }
            .appNavigationBar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(CANCEL) {
                        viewModel.cancel()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(APPLY) {
                        viewModel.apply()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        // Swiping the sheet away discards the changes as well.
        .onDisappear { viewModel.cancel() }
    }
}
