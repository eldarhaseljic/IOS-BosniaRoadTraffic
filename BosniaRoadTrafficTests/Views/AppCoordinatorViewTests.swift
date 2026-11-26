//
//  AppCoordinatorViewTests.swift
//  BosniaRoadTrafficTests
//

import SwiftUI
import ViewInspector
import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class AppCoordinatorViewTests: XCTestCase {

    private var coordinator: AppCoordinator!
    private var sut: AppCoordinatorView!

    override func setUp() {
        super.setUp()
        coordinator = AppCoordinator(factory: FakeViewModelFactory())
        sut = AppCoordinatorView(coordinator: coordinator)
    }

    func testStartsWithTheHomeScreen() throws {
        XCTAssertNoThrow(try sut.inspect().find(HomeView.self))
    }

    func testHomeButtonsDriveTheCoordinator() throws {
        try sut.inspect().find(button: RADAR_LOCATIONS).tap()

        XCTAssertEqual(coordinator.path.count, 1)
        guard case .radars? = coordinator.path.first else { return XCTFail("Expected the radars route") }

        try sut.inspect().find(button: ROAD_CONDITIONS).tap()

        XCTAssertEqual(coordinator.path.count, 2)
        guard case .roadConditions? = coordinator.path.last else { return XCTFail("Expected the road conditions route") }
    }
}
