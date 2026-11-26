//
//  RadarsCoordinatorTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class RadarsCoordinatorTests: XCTestCase {

    private var router: StackRouterSpy!
    private var factory: FakeViewModelFactory!
    private var sut: RadarsCoordinator!

    override func setUp() {
        super.setUp()
        router = StackRouterSpy()
        factory = FakeViewModelFactory()
        sut = RadarsCoordinator(router: router, factory: factory)
    }

    func testMapViewModelIsConnectedToTheCoordinator() {
        let viewModel = sut.makeMapViewModel()
        XCTAssertTrue((viewModel.navigation as AnyObject?) === sut)
    }

    func testShowDetailsPresentsTheDetailsSheet() {
        let radar = Fixtures.radar(id: "r1", title: "Radar")

        sut.showDetails(for: radar)

        XCTAssertEqual(router.presentedSheets.count, 1)
        guard case .details(let viewModel)? = router.presentedSheets.first else { return XCTFail("Expected details") }
        XCTAssertEqual(viewModel.content.id, "r1")
        XCTAssertEqual(viewModel.content.kind, .radar)
        XCTAssertTrue((viewModel.navigation as AnyObject?) === sut)
    }

    func testShowFilterPresentsTheFilterSheet() {
        let filter = FilterViewModel(options: []) { _ in }

        sut.showFilter(filter)

        guard case .filter(let presented)? = router.presentedSheets.first else { return XCTFail("Expected a filter") }
        XCTAssertTrue(presented === filter)
    }

    func testShowReportPushesTheReportScreen() {
        sut.showReport(at: Fixtures.sarajevo)

        XCTAssertEqual(router.pushedRoutes.count, 1)
        guard case .radarReport(let viewModel)? = router.pushedRoutes.first else { return XCTFail("Expected a report") }
        XCTAssertEqual(viewModel.coordinate, Fixtures.sarajevo)
        XCTAssertTrue((viewModel.navigation as AnyObject?) === sut)
    }

    func testCloseMapPopsTheStack() {
        sut.closeMap()
        XCTAssertEqual(router.popCount, 1)
    }

    func testFinishedReportPopsAndReloadsTheMap() async {
        let viewModel = sut.makeMapViewModel()
        await viewModel.start()
        XCTAssertEqual(factory.radarRepository.refreshCallCount, 1)

        sut.reportDidFinish()

        XCTAssertEqual(router.popCount, 1)
        await eventually { self.factory.radarRepository.refreshCallCount == 2 }
    }

    func testChangedDetailsReloadTheMap() async {
        let viewModel = sut.makeMapViewModel()
        await viewModel.start()

        sut.detailsDidChange()

        await eventually { self.factory.radarRepository.refreshCallCount == 2 }
        XCTAssertEqual(router.dismissSheetCount, 0)
    }

    func testDeletedElementDismissesTheSheetAndReloadsTheMap() async {
        let viewModel = sut.makeMapViewModel()
        await viewModel.start()

        sut.detailsDidDeleteElement()

        XCTAssertEqual(router.dismissSheetCount, 1)
        await eventually { self.factory.radarRepository.refreshCallCount == 2 }
    }

    func testReloadWithoutMapDoesNotCrash() {
        sut.reportDidFinish()
        sut.detailsDidChange()
        sut.detailsDidDeleteElement()
        XCTAssertEqual(router.popCount, 1)
    }
}
