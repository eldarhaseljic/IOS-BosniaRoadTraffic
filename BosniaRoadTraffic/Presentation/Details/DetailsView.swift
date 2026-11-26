//
//  DetailsView.swift
//  Bosnia Road Traffic
//

import SwiftUI

struct DetailsView: View {

    @Bindable var viewModel: DetailsViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(viewModel.content.title)
                        .font(.title2.bold())

                    if let subtitle = viewModel.content.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }

                    ForEach(lines, id: \.self) { line in
                        Text(line)
                    }

                    if let reports = viewModel.content.reportsText {
                        Divider()
                        Text(reports)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .navigationTitle(viewModel.content.title)
            .appNavigationBar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(CLOSE) { dismiss() }
                }
                if viewModel.canReportInactive {
                    ToolbarItem(placement: .confirmationAction) {
                        Button {
                            Task { await viewModel.reportElementAsInactive() }
                        } label: {
                            FAIconView(icon: .flag)
                        }
                        .disabled(viewModel.isLoading)
                        .accessibilityLabel(REPORT)
                    }
                }
            }
            .loadingOverlay(viewModel.isLoading)
            .userMessageAlert($viewModel.message)
        }
        .presentationDetents([.medium, .large])
    }

    private var lines: [String] {
        [viewModel.content.roadText,
         viewModel.content.descriptionText,
         viewModel.content.durationText,
         viewModel.content.radarTypeText].compactMap { $0 }
    }
}
