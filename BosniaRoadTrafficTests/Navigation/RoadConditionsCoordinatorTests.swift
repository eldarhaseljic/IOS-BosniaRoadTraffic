//
//  RoadConditionsCoordinatorTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class RoadConditionsCoordinatorTests: XCTestCase {

    private var router: StackRouterSpy!
    private var factory: FakeViewModelFactory!
    private var sut: RoadConditionsCoordinator!

    override func setUp() {
        super.setUp()
        router = StackRouterSpy()
        factory = FakeViewModelFactory()
        sut = RoadConditionsCoordinator(router: router, factory: factory)
    }

    func testMapViewModelIsConnectedToTheCoordinator() {
        let viewModel = sut.makeMapViewModel()
        XCTAssertTrue((viewModel.navigation as AnyObject?) === sut)
    }

    func testShowDetailsPresentsTheDetailsSheet() {
        sut.showDetails(for: Fixtures.roadCondition(id: "c1"))

        guard case .details(let viewModel)? = router.presentedSheets.first else { return XCTFail("Expected details") }
        XCTAssertEqual(viewModel.content.id, "c1")
        XCTAssertEqual(viewModel.content.kind, .roadCondition)
        XCTAssertTrue((viewModel.navigation as AnyObject?) === sut)
    }

    func testShowRoadInformationPresentsTheDetailsSheet() {
        sut.showRoadInformation(Fixtures.roadInformation(id: "info"))

        guard case .details(let viewModel)? = router.presentedSheets.first else { return XCTFail("Expected details") }
        XCTAssertEqual(viewModel.content.id, "info")
        XCTAssertEqual(viewModel.content.kind, .roadInformation)
        XCTAssertFalse(viewModel.canReportInactive)
    }

    func testShowFilterPresentsTheFilterSheet() {
        let filter = FilterViewModel(options: []) { _ in }

        sut.showFilter(filter)

        guard case .filter(let presented)? = router.presentedSheets.first else { return XCTFail("Expected a filter") }
        XCTAssertTrue(presented === filter)
    }

    func testShowReportPushesTheReportScreen() {
        sut.showReport(at: Fixtures.sarajevo)

        guard case .roadConditionReport(let viewModel)? = router.pushedRoutes.first else { return XCTFail("Expected a report") }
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
        XCTAssertEqual(factory.roadConditionRepository.refreshConditionsCallCount, 1)

        sut.reportDidFinish()

        XCTAssertEqual(router.popCount, 1)
        await eventually { self.factory.roadConditionRepository.refreshConditionsCallCount == 2 }
    }

    func testChangedDetailsReloadTheMap() async {
        let viewModel = sut.makeMapViewModel()
        await viewModel.start()

        sut.detailsDidChange()

        await eventually { self.factory.roadConditionRepository.refreshConditionsCallCount == 2 }
        XCTAssertEqual(router.dismissSheetCount, 0)
    }

    func testDeletedElementDismissesTheSheetAndReloadsTheMap() async {
        let viewModel = sut.makeMapViewModel()
        await viewModel.start()

        sut.detailsDidDeleteElement()

        XCTAssertEqual(router.dismissSheetCount, 1)
        await eventually { self.factory.roadConditionRepository.refreshConditionsCallCount == 2 }
    }
}
