//
//  HomeView.swift
//  Bosnia Road Traffic
//

import SwiftUI

struct HomeView: View {

    let viewModel: HomeViewModel

    var body: some View {
        VStack(spacing: 20) {
            Image("trafficSign")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 240)
                .accessibilityHidden(true)

            Spacer(minLength: 0)

            Button(RADAR_LOCATIONS) {
                viewModel.showRadars()
            }
            .buttonStyle(AppButtonStyle())

            Button(ROAD_CONDITIONS) {
                viewModel.showRoadConditions()
            }
            .buttonStyle(AppButtonStyle())

            Spacer(minLength: 0)

            HStack(spacing: 28) {
                ForEach(SocialNetwork.allCases) { network in
                    Link(destination: network.url) {
                        Image(network.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                    }
                    .accessibilityLabel(network.title)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.white.color.ignoresSafeArea())
        .navigationTitle(BOSNIA_ROAD_TRAFFIC.localizedUppercase)
        .appNavigationBar()
    }
}
