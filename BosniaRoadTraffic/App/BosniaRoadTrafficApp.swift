//
//  BosniaRoadTrafficApp.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 1/3/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import FirebaseCore
import SwiftUI

@main
struct BosniaRoadTrafficApp: App {

    @State private var coordinator: AppCoordinator?

    init() {
        // The unit tests use the app as host, they must not start Firebase or the real data stack.
        guard !Self.isRunningUnitTests else { return }

        // Firebase has to be configured before the container creates the Firestore data source.
        FirebaseApp.configure()
        FontAwesome.register()
        _coordinator = State(initialValue: AppCoordinator(factory: AppContainer()))
    }

    var body: some Scene {
        WindowGroup {
            if let coordinator {
                AppCoordinatorView(coordinator: coordinator)
            }
        }
    }

    private static var isRunningUnitTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }
}
