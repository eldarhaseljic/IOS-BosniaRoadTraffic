//
//  MapComponents.swift
//  Bosnia Road Traffic
//

import SwiftUI

/// Round button shown on top of the map.
private struct MapRoundButton: View {
    let icon: FAIcon
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            FAIconView(icon: icon, size: 18)
                .frame(width: 44, height: 44)
                .background(.regularMaterial, in: .circle)
                .overlay(Circle().strokeBorder(AppColor.slateGray.color, lineWidth: 1))
        }
        .accessibilityLabel(label)
    }
}

/// Reload, map type and report buttons.
struct MapActionButtons: View {
    let screen: MapScreenState
    let onReload: () -> Void
    let onReport: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            MapRoundButton(icon: .reload,
                           label: RELOAD,
                           action: onReload)
                .disabled(!screen.isReloadEnabled)
                .opacity(screen.isReloadEnabled ? 1 : 0.4)

            MapRoundButton(icon: .map,
                           label: MAP_TYPE,
                           action: screen.toggleMapStyle)

            if screen.canReport && !screen.isReporting {
                MapRoundButton(icon: .report,
                               label: REPORT,
                               action: onReport)
            }
        }
        .padding(.leading)
        .padding(.top, 8)
    }
}

/// Pin in the center of the map that marks the location of a new report.
struct ReportPinOverlay: View {
    let imageName: String

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFit()
            .frame(width: Metrics.reportPinSize, height: Metrics.reportPinSize)
            // The tip of the pin points to the center of the map.
            .offset(y: -Metrics.reportPinSize / 2)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Confirm and cancel buttons shown while the user chooses a location for a new report.
struct ReportConfirmBar: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Button(CANCEL, action: onCancel)
                .buttonStyle(AppButtonStyle())
            Button(REPORT, action: onConfirm)
                .buttonStyle(AppButtonStyle())
        }
        .padding()
        .background(.regularMaterial)
    }
}

/// Short description of the selected marker.
struct MapCallout: View {
    let title: String
    let subtitle: String?
    let onDetails: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
            Button(action: onDetails) {
                FAIconView(icon: .info, size: 22)
            }
            .accessibilityLabel(DETAILS)
        }
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(AppColor.slateGray.color, lineWidth: 1)
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
        .contentShape(.rect)
        .onTapGesture(perform: onDetails)
    }
}
