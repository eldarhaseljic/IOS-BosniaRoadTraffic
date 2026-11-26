//
//  RoadConditionReportView.swift
//  Bosnia Road Traffic
//

import SwiftUI

struct RoadConditionReportView: View {

    @Bindable var viewModel: RoadConditionReportViewModel
    @FocusState private var focusedField: Field?

    private enum Field {
        case title, road, details
    }

    var body: some View {
        Form {
            Section(ROAD_CONDITION_LOCATION) {
                Text(viewModel.coordinate.stringValue)
                    .textSelection(.enabled)
            }

            Section(ROAD_TYPE) {
                Picker(ROAD_TYPE, selection: $viewModel.roadType) {
                    Text(SELECT_ROAD_TYPE).tag(RoadType?.none)
                    ForEach(RoadType.allCases) { type in
                        Text(type.title).tag(RoadType?.some(type))
                    }
                }
            }

            Section(INSERT_ROAD_CONDITION_TITLE) {
                TextField(INSERT_ROAD_CONDITION_TITLE, text: $viewModel.title, axis: .vertical)
                    .lineLimit(1...4)
                    .focused($focusedField, equals: .title)
            }

            Section(STREET) {
                TextField(STREET, text: $viewModel.road, axis: .vertical)
                    .lineLimit(1...4)
                    .focused($focusedField, equals: .road)
            }

            Section(TYPE_OF_ROAD_CONDITION) {
                Picker(TYPE_OF_ROAD_CONDITION, selection: $viewModel.conditionType) {
                    Text(SELECT_CONDITION_SIGN).tag(ConditionType?.none)
                    ForEach(ConditionType.allCases) { type in
                        Text(type.title).tag(ConditionType?.some(type))
                    }
                }
                if let conditionType = viewModel.conditionType {
                    Image(conditionType.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 56)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                }
            }

            Section(DETAILS) {
                TextField(DETAILS, text: $viewModel.details, axis: .vertical)
                    .lineLimit(3...8)
                    .focused($focusedField, equals: .details)
            }

            Section {
                Button(REPORT_ROAD_CONDITION) {
                    focusedField = nil
                    Task { await viewModel.submit() }
                }
                .buttonStyle(AppButtonStyle())
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        // Tapping outside of the input fields closes the keyboard.
        .onTapGesture { focusedField = nil }
        .disabled(viewModel.isSubmitting)
        .loadingOverlay(viewModel.isSubmitting)
        .userMessageAlert($viewModel.message)
        .navigationTitle(REPORT_ROAD_CONDITION)
        .appNavigationBar()
    }
}
