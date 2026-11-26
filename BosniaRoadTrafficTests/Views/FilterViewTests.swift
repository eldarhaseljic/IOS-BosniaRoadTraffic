//
//  FilterViewTests.swift
//  BosniaRoadTrafficTests
//

import SwiftUI
import ViewInspector
import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class FilterViewTests: XCTestCase {

    private var viewModel: FilterViewModel!
    private var sut: FilterView!

    override func setUp() {
        super.setUp()
        viewModel = FilterViewModel(options: [
            .init(id: "a", title: "Announced", count: 3, isOn: true),
            .init(id: "b", title: "Stationary", count: 1, isOn: true)
        ]) { _ in }
        sut = FilterView(viewModel: viewModel)
    }

    func testShowsAToggleForEveryOption() throws {
        let toggles = try sut.inspect().findAll(ViewType.Toggle.self)
        XCTAssertEqual(toggles.count, 2)
    }

    func testToggleLabelsContainTheTitleAndTheCount() throws {
        let labels = try sut.inspect().findAll(ViewType.Toggle.self).map {
            try $0.labelView().text().string()
        }
        XCTAssertEqual(labels, [String(format: NUMBER_OF_TYPE, "Announced", 3),
                                String(format: NUMBER_OF_TYPE, "Stationary", 1)])
    }

    func testTogglesReflectTheOptions() throws {
        let states = try sut.inspect().findAll(ViewType.Toggle.self).map { try $0.isOn() }
        XCTAssertEqual(states, [true, true])
    }

    func testTappingAToggleChangesTheOption() throws {
        try sut.inspect().findAll(ViewType.Toggle.self)[1].tap()

        XCTAssertEqual(viewModel.options.map(\.isOn), [true, false])
    }
}
