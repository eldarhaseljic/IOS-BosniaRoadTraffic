//
//  FilterViewModelTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class FilterViewModelTests: XCTestCase {

    private var appliedIDs: Set<String>?
    private var sut: FilterViewModel!

    override func setUp() {
        super.setUp()
        appliedIDs = nil
        sut = FilterViewModel(options: [
            .init(id: "a", title: "A", count: 2, isOn: true),
            .init(id: "b", title: "B", count: 1, isOn: true)
        ]) { [unowned self] ids in self.appliedIDs = ids }
    }

    private func isOn(_ id: String) -> Bool? {
        sut.options.first { $0.id == id }?.isOn
    }

    func testOptionsAreExposed() {
        XCTAssertEqual(sut.options.map(\.id), ["a", "b"])
        XCTAssertEqual(sut.options.map(\.count), [2, 1])
    }

    func testSetOptionTogglesTheOption() {
        sut.setOption("a", isOn: false)
        XCTAssertEqual(isOn("a"), false)
        XCTAssertEqual(isOn("b"), true)
    }

    func testUnknownOptionIsIgnored() {
        sut.setOption("unknown", isOn: false)
        XCTAssertEqual(sut.options.map(\.isOn), [true, true])
    }

    func testAtLeastOneOptionStaysOn() {
        sut.setOption("a", isOn: false)
        sut.setOption("b", isOn: false)

        XCTAssertEqual(isOn("a"), true)
        XCTAssertEqual(isOn("b"), false)
    }

    func testApplyReportsTheActiveOptions() {
        sut.setOption("b", isOn: false)
        sut.apply()
        XCTAssertEqual(appliedIDs, ["a"])
    }

    func testCancelDropsChangesThatWereNotApplied() {
        sut.setOption("a", isOn: false)
        sut.cancel()
        XCTAssertEqual(sut.options.map(\.isOn), [true, true])
        XCTAssertNil(appliedIDs)
    }

    func testCancelKeepsChangesThatWereApplied() {
        sut.setOption("a", isOn: false)
        sut.apply()
        sut.cancel()
        XCTAssertEqual(isOn("a"), false)
    }

    func testEmptyFilterDoesNotCrash() {
        let empty = FilterViewModel(options: []) { _ in }
        empty.setOption("a", isOn: false)
        empty.apply()
        empty.cancel()
        XCTAssertTrue(empty.options.isEmpty)
    }
}
