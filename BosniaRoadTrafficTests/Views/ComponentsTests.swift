//
//  ComponentsTests.swift
//  BosniaRoadTrafficTests
//

import SwiftUI
import ViewInspector
import XCTest
@testable import Bosnia_Road_Traffic

@MainActor
final class MapActionButtonsTests: XCTestCase {

    private var screen: MapScreenState!
    private var reloadCount = 0
    private var reportCount = 0

    override func setUp() {
        super.setUp()
        screen = MapScreenState()
        reloadCount = 0
        reportCount = 0
    }

    private func makeSUT() -> MapActionButtons {
        MapActionButtons(screen: screen,
                         onReload: { [unowned self] in self.reloadCount += 1 },
                         onReport: { [unowned self] in self.reportCount += 1 })
    }

    func testReportButtonIsHiddenWhenReportingIsNotPossible() throws {
        screen.canReport = false
        XCTAssertEqual(try makeSUT().inspect().findAll(ViewType.Button.self).count, 2)
    }

    func testReportButtonIsShownWhenReportingIsPossible() throws {
        screen.canReport = true
        XCTAssertEqual(try makeSUT().inspect().findAll(ViewType.Button.self).count, 3)
    }

    func testReportButtonIsHiddenWhileChoosingALocation() throws {
        screen.canReport = true
        screen.isReporting = true
        XCTAssertEqual(try makeSUT().inspect().findAll(ViewType.Button.self).count, 2)
    }

    func testReloadButtonCallsTheAction() throws {
        try makeSUT().inspect().findAll(ViewType.Button.self)[0].tap()
        XCTAssertEqual(reloadCount, 1)
    }

    func testMapStyleButtonTogglesTheMapStyle() throws {
        try makeSUT().inspect().findAll(ViewType.Button.self)[1].tap()
        XCTAssertTrue(screen.isHybrid)
    }

    func testReportButtonCallsTheAction() throws {
        screen.canReport = true
        try makeSUT().inspect().findAll(ViewType.Button.self)[2].tap()
        XCTAssertEqual(reportCount, 1)
    }

    func testReloadButtonIsDisabledDuringTheCooldown() throws {
        screen.isReloadEnabled = false
        XCTAssertTrue(try makeSUT().inspect().findAll(ViewType.Button.self)[0].isDisabled())

        screen.isReloadEnabled = true
        XCTAssertFalse(try makeSUT().inspect().findAll(ViewType.Button.self)[0].isDisabled())
    }
}

@MainActor
final class ReportConfirmBarTests: XCTestCase {

    func testButtonsCallTheirActions() throws {
        var confirmed = 0
        var cancelled = 0
        let sut = ReportConfirmBar(onConfirm: { confirmed += 1 }, onCancel: { cancelled += 1 })

        try sut.inspect().find(button: REPORT).tap()
        try sut.inspect().find(button: CANCEL).tap()
        try sut.inspect().find(button: CANCEL).tap()

        XCTAssertEqual(confirmed, 1)
        XCTAssertEqual(cancelled, 2)
    }
}

@MainActor
final class MapCalloutTests: XCTestCase {

    func testShowsTitleAndSubtitle() throws {
        let sut = MapCallout(title: "Title", subtitle: "Subtitle", onDetails: {})

        XCTAssertNoThrow(try sut.inspect().find(text: "Title"))
        XCTAssertNoThrow(try sut.inspect().find(text: "Subtitle"))
    }

    func testEmptySubtitleIsHidden() throws {
        // The texts are the title and the glyph of the info button.
        XCTAssertEqual(try MapCallout(title: "Title", subtitle: nil, onDetails: {}).inspect()
            .findAll(ViewType.Text.self).count, 2)
        XCTAssertEqual(try MapCallout(title: "Title", subtitle: "", onDetails: {}).inspect()
            .findAll(ViewType.Text.self).count, 2)
        XCTAssertEqual(try MapCallout(title: "Title", subtitle: "Sub", onDetails: {}).inspect()
            .findAll(ViewType.Text.self).count, 3)
    }

    func testInfoButtonOpensTheDetails() throws {
        var opened = 0
        let sut = MapCallout(title: "Title", subtitle: nil, onDetails: { opened += 1 })

        try sut.inspect().find(ViewType.Button.self).tap()

        XCTAssertEqual(opened, 1)
    }

    func testTappingTheCalloutOpensTheDetails() throws {
        var opened = 0
        let sut = MapCallout(title: "Title", subtitle: nil, onDetails: { opened += 1 })

        try sut.inspect().callOnTapGesture()

        XCTAssertEqual(opened, 1)
    }
}

@MainActor
final class ReportPinOverlayTests: XCTestCase {

    func testShowsTheGivenImage() throws {
        let sut = ReportPinOverlay(imageName: "radar_pin")
        XCTAssertEqual(try sut.inspect().find(ViewType.Image.self).actualImage().name(), "radar_pin")
    }
}

@MainActor
final class FAIconViewTests: XCTestCase {

    func testShowsTheGlyphOfTheIcon() throws {
        XCTAssertEqual(try FAIconView(icon: .reload).inspect().text().string(), FAIcon.reload.rawValue)
        XCTAssertEqual(try FAIconView(icon: .filter, size: 30).inspect().text().string(), FAIcon.filter.rawValue)
    }
}

@MainActor
final class AppButtonStyleTests: XCTestCase {

    func testStyledButtonStillWorks() throws {
        var tapped = 0
        let sut = Button("Hello") { tapped += 1 }.buttonStyle(AppButtonStyle())

        try sut.inspect().find(button: "Hello").tap()

        XCTAssertEqual(tapped, 1)
    }
}
