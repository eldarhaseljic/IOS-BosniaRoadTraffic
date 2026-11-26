//
//  RadarsMapView.swift
//  Bosnia Road Traffic
//

import MapKit
import SwiftUI

struct RadarsMapView: View {

    @Bindable var viewModel: RadarsMapViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var screen = viewModel.screen

        Map(position: $screen.cameraPosition, selection: $viewModel.selectedRadarID) {
            UserAnnotation()
            ForEach(viewModel.visibleRadars) { radar in
                Marker(radar.title, image: "speed_camera", coordinate: radar.coordinate.clCoordinate)
                    .tint(radar.type == .stationary ? Color.red : Color.yellow)
                    .tag(radar.id)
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
                ReportPinOverlay(imageName: "radar_pin")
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
            } else if let radar = viewModel.selectedRadar {
                MapCallout(title: radar.title,
                           subtitle: radar.subtitle,
                           onDetails: viewModel.showDetailsOfSelectedRadar)
            }
        }
        .navigationTitle(RADAR_LOCATIONS.localizedUppercase)
        .appNavigationBar()
        .toolbar {
            if viewModel.filter != nil {
                ToolbarItem(placement: .topBarTrailing) {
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
