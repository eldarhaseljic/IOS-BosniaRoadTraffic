//
//  AppCoordinatorTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class AppCoordinatorTests: XCTestCase {

    private var factory: FakeViewModelFactory!
    private var sut: AppCoordinator!

    override func setUp() {
        super.setUp()
        factory = FakeViewModelFactory()
        sut = AppCoordinator(factory: factory)
    }

    // MARK: - Stack and sheets

    func testPushAndPop() {
        let first = factory.makeRadarsMapViewModel()
        let second = factory.makeRoadConditionsMapViewModel()

        sut.push(.radars(first))
        sut.push(.roadConditions(second))
        XCTAssertEqual(sut.path, [.radars(first), .roadConditions(second)])

        sut.pop()
        XCTAssertEqual(sut.path, [.radars(first)])
    }

    func testPopOnEmptyStackDoesNothing() {
        sut.pop()
        XCTAssertTrue(sut.path.isEmpty)
    }

    func testPresentAndDismissSheet() {
        let filter = FilterViewModel(options: []) { _ in }

        sut.present(.filter(filter))
        guard case .filter(let presented)? = sut.sheet else { return XCTFail("Expected a filter sheet") }
        XCTAssertTrue(presented === filter)

        sut.dismissSheet()
        XCTAssertNil(sut.sheet)
    }

    func testSheetIdentifiersAreStablePerScreenModel() {
        let filter = FilterViewModel(options: []) { _ in }
        let other = FilterViewModel(options: []) { _ in }

        XCTAssertEqual(AppSheet.filter(filter).id, AppSheet.filter(filter).id)
        XCTAssertNotEqual(AppSheet.filter(filter).id, AppSheet.filter(other).id)
    }

    // MARK: - Home

    func testHomeViewModelIsCreatedOnce() {
        XCTAssertTrue(sut.homeViewModel === sut.homeViewModel)
    }

    func testHomeNavigatesToRadars() {
        sut.homeViewModel.showRadars()

        XCTAssertEqual(sut.path.count, 1)
        guard case .radars(let viewModel)? = sut.path.first else { return XCTFail("Expected the radars route") }
        XCTAssertNotNil(viewModel.navigation)
    }

    func testHomeNavigatesToRoadConditions() {
        sut.showRoadConditions()

        XCTAssertEqual(sut.path.count, 1)
        guard case .roadConditions(let viewModel)? = sut.path.first else { return XCTFail("Expected the road conditions route") }
        XCTAssertNotNil(viewModel.navigation)
    }

    // MARK: - Child coordinators

    func testChildCoordinatorLivesWhileItsScreenIsOnTheStack() throws {
        sut.showRadars()
        guard case .radars(let viewModel)? = sut.path.first else { return XCTFail("Expected the radars route") }

        sut.pathDidChange()

        XCTAssertNotNil(viewModel.navigation)
    }

    func testChildCoordinatorIsReleasedWhenItsScreenLeavesTheStack() {
        sut.showRadars()
        guard case .radars(let viewModel)? = sut.path.first else { return XCTFail("Expected the radars route") }

        sut.pop()
        sut.pathDidChange()

        XCTAssertNil(viewModel.navigation)
    }

    func testRoadConditionsChildCoordinatorIsReleasedToo() {
        sut.showRoadConditions()
        guard case .roadConditions(let viewModel)? = sut.path.first else { return XCTFail("Expected the route") }

        sut.path.removeAll()
        sut.pathDidChange()

        XCTAssertNil(viewModel.navigation)
    }

    // MARK: - Views

    func testViewsCanBeBuiltForEveryRouteAndSheet() {
        let routes: [AppRoute] = [
            .radars(factory.makeRadarsMapViewModel()),
            .roadConditions(factory.makeRoadConditionsMapViewModel()),
            .radarReport(factory.makeRadarReportViewModel(coordinate: Fixtures.sarajevo)),
            .roadConditionReport(factory.makeRoadConditionReportViewModel(coordinate: Fixtures.sarajevo))
        ]
        routes.forEach { _ = sut.view(for: $0) }

        _ = sut.view(for: .filter(FilterViewModel(options: []) { _ in }))
        _ = sut.view(for: .details(factory.makeDetailsViewModel(content: DetailsContent(radar: Fixtures.radar()))))
    }
}
