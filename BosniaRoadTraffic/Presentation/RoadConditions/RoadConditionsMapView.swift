//
//  RoadConditionsMapView.swift
//  Bosnia Road Traffic
//

import MapKit
import SwiftUI

struct RoadConditionsMapView: View {

    @Bindable var viewModel: RoadConditionsMapViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var screen = viewModel.screen

        Map(position: $screen.cameraPosition, selection: $viewModel.selectedRoadConditionID) {
            UserAnnotation()
            ForEach(viewModel.visibleRoadConditions) { roadCondition in
                Annotation(roadCondition.title, coordinate: roadCondition.coordinate.clCoordinate) {
                    Image(roadCondition.conditionType.assetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 34, height: 34)
                }
                .annotationTitles(.hidden)
                .tag(roadCondition.id)
            }
        }
        .mapStyle(screen.mapStyle)
        .mapControls {
            MapUserLocationButton()
            MapCompass()
            MapScaleView()
        }
        .onMapCameraChange(frequency: .onEnd) { context in
            screen.visibleCenter = GeoCoordinate(context.region.center)
        }
        .overlay {
            if screen.isReporting {
                ReportPinOverlay(imageName: "road_condition_pin")
            }
        }
        .overlay(alignment: .topLeading) {
            MapActionButtons(screen: screen,
                             onReload: { Task { await viewModel.reload() } },
                             onReport: viewModel.startReporting)
        }
        .safeAreaInset(edge: .bottom) {
            if screen.isReporting {
                ReportConfirmBar(onConfirm: viewModel.confirmReporting,
                                 onCancel: viewModel.cancelReporting)
            } else if let roadCondition = viewModel.selectedRoadCondition {
                MapCallout(title: roadCondition.title,
                           subtitle: roadCondition.subtitle,
                           onDetails: viewModel.showDetailsOfSelectedRoadCondition)
            }
        }
        .navigationTitle(ROAD_CONDITIONS.localizedUppercase)
        .appNavigationBar()
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if viewModel.roadInformation != nil {
                    Button(action: viewModel.showRoadInformation) {
                        FAIconView(icon: .info)
                    }
                    .accessibilityLabel(DETAILS)
                }
                if viewModel.filter != nil {
                    Button(action: viewModel.showFilter) {
                        FAIconView(icon: .filter)
                    }
                    .accessibilityLabel(FILTER)
                }
            }
        }
        .loadingOverlay(screen.isLoading)
        .userMessageAlert($viewModel.message)
        .task { await viewModel.start() }
        .onChange(of: scenePhase) { _, phase in
            if screen.shouldReload(after: phase) {
                Task { await viewModel.reload() }
            }
        }
    }
}
