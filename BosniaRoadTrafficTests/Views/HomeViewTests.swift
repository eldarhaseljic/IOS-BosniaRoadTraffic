//
//  HomeViewTests.swift
//  BosniaRoadTrafficTests
//

import SwiftUI
import ViewInspector
import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class HomeViewTests: XCTestCase {

    private var navigation: HomeNavigationSpy!
    private var sut: HomeView!

    override func setUp() {
        super.setUp()
        navigation = HomeNavigationSpy()
        sut = HomeView(viewModel: HomeViewModel(navigation: navigation))
    }

    func testShowsTheTrafficSignImage() throws {
        let image = try sut.inspect().find(ViewType.Image.self)
        XCTAssertEqual(try image.actualImage().name(), "trafficSign")
    }

    func testRadarsButtonOpensTheRadars() throws {
        try sut.inspect().find(button: RADAR_LOCATIONS).tap()

        XCTAssertEqual(navigation.showRadarsCount, 1)
        XCTAssertEqual(navigation.showRoadConditionsCount, 0)
    }

    func testRoadConditionsButtonOpensTheRoadConditions() throws {
        try sut.inspect().find(button: ROAD_CONDITIONS).tap()

        XCTAssertEqual(navigation.showRoadConditionsCount, 1)
        XCTAssertEqual(navigation.showRadarsCount, 0)
    }

    func testShowsOneLinkPerSocialNetwork() throws {
        let links = try sut.inspect().findAll(ViewType.Link.self)

        XCTAssertEqual(links.count, SocialNetwork.allCases.count)
        let urls = try links.map { try $0.url() }
        XCTAssertEqual(urls, SocialNetwork.allCases.map(\.url))
    }

    func testSocialNetworkImages() throws {
        let names = try sut.inspect().findAll(ViewType.Link.self).map { link in
            try link.find(ViewType.Image.self).actualImage().name()
        }
        XCTAssertEqual(names, SocialNetwork.allCases.map(\.imageName))
    }
}
