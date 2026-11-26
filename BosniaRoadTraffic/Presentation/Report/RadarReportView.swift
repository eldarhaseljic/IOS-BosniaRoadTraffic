//
//  RadarReportView.swift
//  Bosnia Road Traffic
//

import SwiftUI

struct RadarReportView: View {

    @Bindable var viewModel: RadarReportViewModel
    @FocusState private var focusedField: Field?

    private enum Field {
        case title, road, details
    }

    var body: some View {
        Form {
            Section(RADAR_LOCATION) {
                Text(viewModel.coordinate.stringValue)
                    .textSelection(.enabled)
            }

            Section(INSERT_RADAR_TITLE) {
                TextField(INSERT_RADAR_TITLE, text: $viewModel.title, axis: .vertical)
                    .lineLimit(1...4)
                    .focused($focusedField, equals: .title)
            }

            Section(TYPE_OF_RADAR) {
                Picker(TYPE_OF_RADAR, selection: $viewModel.type) {
                    Text(SELECT_RADAR_TYPE).tag(RadarType?.none)
                    ForEach(RadarType.allCases) { type in
                        Text(type.title).tag(RadarType?.some(type))
                    }
                }
            }

            Section(STREET) {
                TextField(STREET, text: $viewModel.road, axis: .vertical)
                    .lineLimit(1...4)
                    .focused($focusedField, equals: .road)
            }

            Section(POLICE_DEPARTMENT) {
                Picker(POLICE_DEPARTMENT, selection: $viewModel.policeDepartment) {
                    Text(SELECT_POLICE_DEPARTMENT).tag(PoliceDepartment?.none)
                    ForEach(PoliceDepartment.allCases) { department in
                        Text(department.name).tag(PoliceDepartment?.some(department))
                    }
                }
            }

            Section(DETAILS) {
                TextField(DETAILS, text: $viewModel.details, axis: .vertical)
                    .lineLimit(3...8)
                    .focused($focusedField, equals: .details)
            }

            Section {
                Button(REPORT_RADAR) {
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
        .navigationTitle(REPORT_RADAR)
        .appNavigationBar()
    }
}
