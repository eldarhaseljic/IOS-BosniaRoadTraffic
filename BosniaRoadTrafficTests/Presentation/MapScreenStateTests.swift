//
//  MapScreenStateTests.swift
//  BosniaRoadTrafficTests
//

import SwiftUI
import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class MapScreenStateTests: XCTestCase {

    private var sut: MapScreenState!

    override func setUp() {
        super.setUp()
        sut = MapScreenState()
    }

    func testInitialState() {
        XCTAssertFalse(sut.isHybrid)
        XCTAssertFalse(sut.isReporting)
        XCTAssertFalse(sut.isLoading)
        XCTAssertTrue(sut.isReloadEnabled)
        XCTAssertFalse(sut.canReport)
        XCTAssertNil(sut.visibleCenter)
    }

    func testToggleMapStyle() {
        sut.toggleMapStyle()
        XCTAssertTrue(sut.isHybrid)
        sut.toggleMapStyle()
        XCTAssertFalse(sut.isHybrid)
    }

    func testFocusOnCoordinateSetsTheCameraRegion() throws {
        sut.focus(on: Fixtures.sarajevo)

        let region = try XCTUnwrap(sut.cameraPosition.region)
        XCTAssertEqual(region.center.latitude, Fixtures.sarajevo.latitude, accuracy: 0.0001)
        XCTAssertEqual(region.center.longitude, Fixtures.sarajevo.longitude, accuracy: 0.0001)
    }

    func testFocusOnNilKeepsTheCamera() {
        sut.focus(on: nil)
        XCTAssertNil(sut.cameraPosition.region)
    }

    func testCooldownDisablesReloadImmediately() {
        sut.startReloadCooldown()
        XCTAssertFalse(sut.isReloadEnabled)
    }

    func testReloadHappensOnlyWhenComingBackFromTheBackground() {
        XCTAssertFalse(sut.shouldReload(after: .active))
        XCTAssertFalse(sut.shouldReload(after: .inactive))

        XCTAssertFalse(sut.shouldReload(after: .background))
        XCTAssertFalse(sut.shouldReload(after: .inactive))
        XCTAssertTrue(sut.shouldReload(after: .active))
        XCTAssertFalse(sut.shouldReload(after: .active))
    }
}
