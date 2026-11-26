//
//  HomeViewModelTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class HomeViewModelTests: XCTestCase {

    func testActionsAreForwardedToTheNavigation() {
        let navigation = HomeNavigationSpy()
        let sut = HomeViewModel(navigation: navigation)

        sut.showRadars()
        sut.showRoadConditions()
        sut.showRoadConditions()

        XCTAssertEqual(navigation.showRadarsCount, 1)
        XCTAssertEqual(navigation.showRoadConditionsCount, 2)
    }

    func testMissingNavigationIsHandled() {
        let sut = HomeViewModel(navigation: nil)
        sut.showRadars()
        sut.showRoadConditions()
    }

    func testSocialNetworks() {
        XCTAssertEqual(SocialNetwork.allCases.count, 4)
        SocialNetwork.allCases.forEach { network in
            XCTAssertFalse(network.title.isEmpty)
            XCTAssertFalse(network.imageName.isEmpty)
            XCTAssertEqual(network.url.scheme, "https")
        }
        XCTAssertEqual(Set(SocialNetwork.allCases.map(\.imageName)).count, 4)
        XCTAssertEqual(SocialNetwork.facebook.url.host, "www.facebook.com")
    }
}
