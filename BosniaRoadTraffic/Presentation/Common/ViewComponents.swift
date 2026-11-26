//
//  ViewComponents.swift
//  Bosnia Road Traffic
//

import SwiftUI

// MARK: - Button style

/// Slate gray button with a black border, used for the main actions.
struct AppButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(AppColor.white.color)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.horizontal)
            .background(AppColor.slateGray.color, in: .rect(cornerRadius: Metrics.cornerRadius))
            .shadow(color: AppColor.davysGrey.color, radius: Metrics.shadowRadius)
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.4)
    }
}

// MARK: - Navigation bar

private struct AppNavigationBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColor.slateGray.color, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

// MARK: - Loading

private struct LoadingOverlayModifier: ViewModifier {
    let isLoading: Bool

    func body(content: Content) -> some View {
        content
            .overlay {
                if isLoading {
                    ProgressView()
                        .controlSize(.large)
                        .padding(24)
                        .background(.ultraThinMaterial, in: .rect(cornerRadius: 16))
                        .transition(.opacity)
                }
            }
            .animation(.default, value: isLoading)
    }
}

// MARK: - Alerts

private struct UserMessageAlertModifier: ViewModifier {
    @Binding var message: UserMessage?

    func body(content: Content) -> some View {
        content
            .alert(message?.title ?? "",
                   isPresented: Binding(get: { message != nil },
                                        set: { if !$0 { message = nil } }),
                   presenting: message) { presented in
                Button(OK) {
                    presented.onDismiss?()
                }
            } message: { presented in
                Text(presented.message)
            }
    }
}

extension View {
    func appNavigationBar() -> some View {
        modifier(AppNavigationBarModifier())
    }

    func loadingOverlay(_ isLoading: Bool) -> some View {
        modifier(LoadingOverlayModifier(isLoading: isLoading))
    }

    func userMessageAlert(_ message: Binding<UserMessage?>) -> some View {
        modifier(UserMessageAlertModifier(message: message))
    }
}
