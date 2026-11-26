//
//  CommonTests.swift
//  BosniaRoadTrafficTests
//

import MapKit
import SwiftUI
import UIKit
import XCTest
@testable import Bosnia_Road_Traffic

final class UserMessageTests: XCTestCase {

    func testTitleIsUppercased() {
        XCTAssertEqual(UserMessage(title: "Radars info", message: "m").title, "RADARS INFO")
    }

    func testMessagesHaveUniqueIdentifiers() {
        XCTAssertNotEqual(UserMessage(title: "a", message: "m").id, UserMessage(title: "a", message: "m").id)
    }

    func testDismissActionIsStored() {
        var called = false
        let message = UserMessage(title: "a", message: "m") { called = true }
        message.onDismiss?()
        XCTAssertTrue(called)
        XCTAssertNil(UserMessage(title: "a", message: "m").onDismiss)
    }

    func testDomainErrorTexts() {
        XCTAssertEqual(DomainError.canNotProcessData.text, CAN_NOT_PROCESS_DATA)
        XCTAssertEqual(DomainError.database.text, DATABASE_ERROR)
        XCTAssertEqual(DomainError.internalFailure.text, INTERNAL_ERROR)
        XCTAssertEqual(DomainError.request.text, REQUEST_ERROR)
        XCTAssertEqual(DomainError.invalidID.text, WRONG_ID)
        XCTAssertEqual(DomainError.remote("Server said no").text, "Server said no")
    }

    func testValidationErrorTexts() {
        XCTAssertEqual(ReportValidationError.missingRadarType.text, SELECT_RADAR_TYPE)
        XCTAssertEqual(ReportValidationError.missingRadarTitle.text, ENTER_RADAR_TITLE)
        XCTAssertEqual(ReportValidationError.missingRoadType.text, SELECT_ROAD_TYPE)
        XCTAssertEqual(ReportValidationError.missingConditionType.text, SELECT_CONDITION_SIGN)
        XCTAssertEqual(ReportValidationError.missingRoadConditionTitle.text, ENTER_ROAD_CONDITION_TITLE)
    }

    func testLocationFailureTexts() {
        XCTAssertEqual(LocationAccessFailure.servicesDisabled.text, LOCATION_SERVICE_DISABLED)
        XCTAssertEqual(LocationAccessFailure.denied.text, String(format: LOCATION_SERVICE, DENIED))
        XCTAssertEqual(LocationAccessFailure.restricted.text, String(format: LOCATION_SERVICE, RESTRICTED))
        XCTAssertEqual(LocationAccessFailure.unknown.text, String(format: LOCATION_SERVICE, UNKNOWN))
    }

    func testUserTextOfAnyError() {
        XCTAssertEqual(DomainError.database.userText, DATABASE_ERROR)
        XCTAssertEqual(ReportValidationError.missingRadarTitle.userText, ENTER_RADAR_TITLE)
        let error = NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "Plain"])
        XCTAssertEqual(error.userText, "Plain")
    }
}

final class DomainTitlesTests: XCTestCase {

    func testRadarTypeTitles() {
        XCTAssertEqual(RadarType.stationary.title, STATIONARY)
        XCTAssertEqual(RadarType.announced.title, ANNOUNCED)
    }

    func testConditionTypeTitles() {
        let expected: [ConditionType: String] = [
            .border_crossing: BORDER_CROSSING,
            .road_rehabilitation: ROAD_REHABILITATION,
            .complete_suspension: COMPLETE_SUSPENSION,
            .prohibition_for_trucks: PROHIBITION_FOR_TRUCKS,
            .congestion: CONGESTION,
            .landslide: LANDSIDE,
            .traffic_accident: TRAFFIC_ACCIDENT,
            .glaze: GLAZE,
            .danger: DANGER
        ]
        ConditionType.allCases.forEach { XCTAssertEqual($0.title, expected[$0]) }
    }

    func testRoadTypeTitles() {
        let expected: [RoadType: String] = [
            .border_crossing: BORDER_CROSSING,
            .highway: HIGHWAY,
            .mainway: MAINWAY,
            .regional_road: REGIONAL_ROAD,
            .city_road: CITY_ROAD
        ]
        RoadType.allCases.forEach { XCTAssertEqual($0.title, expected[$0]) }
    }

    func testRoadConditionRoadTypeTitle() {
        XCTAssertEqual(Fixtures.roadCondition(roadType: .highway, roadTypeName: "Raw").roadTypeTitle, HIGHWAY)
        XCTAssertEqual(Fixtures.roadCondition(roadType: nil, roadTypeName: "Raw").roadTypeTitle, "Raw")
        XCTAssertNil(Fixtures.roadCondition(roadType: nil, roadTypeName: nil).roadTypeTitle)
    }

    func testLocalizedStringsAreResolved() {
        // A missing key would return the key itself.
        XCTAssertNotEqual(RELOAD, "reload")
        XCTAssertNotEqual(MAP_TYPE, "map_type")
        XCTAssertNotEqual(FILTER, "filter")
        XCTAssertNotEqual(BOSNIA_ROAD_TRAFFIC, "bosnia_road_traffic")
    }
}

@MainActor
final class IdentityHashableTests: XCTestCase {

    func testInstancesAreComparedByIdentity() {
        let first = FilterViewModel(options: []) { _ in }
        let second = FilterViewModel(options: []) { _ in }

        XCTAssertEqual(first, first)
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(Set([first, second, first]).count, 2)
    }
}

final class AppColorTests: XCTestCase {

    func testColorsAreLoadedFromTheAssetCatalog() {
        XCTAssertEqual(AppColor.slateGray.color, Color("SlateGray"))
        XCTAssertEqual(AppColor.white.rawValue, "White")
        AppColor.allNamedColors.forEach { name in
            XCTAssertNotNil(UIColor(named: name), "Missing color \(name)")
        }
    }
}

private extension AppColor {
    static let allNamedColors = ["Black", "CadetBlueCrayola", "DarkGrey", "DavysGrey", "DavysGreyLight",
                                 "Gunmetal", "Manatee", "SlateGray", "White"]
}

final class GeoCoordinateConversionTests: XCTestCase {

    func testConversionToAndFromCoreLocation() {
        let coordinate = GeoCoordinate(latitude: 44.5, longitude: 17.25)
        let converted = coordinate.clCoordinate

        XCTAssertEqual(converted.latitude, 44.5)
        XCTAssertEqual(converted.longitude, 17.25)
        XCTAssertEqual(GeoCoordinate(converted), coordinate)
    }
}

final class FontAwesomeTests: XCTestCase {

    func testIconsHaveDistinctGlyphs() {
        let icons: [FAIcon] = [.reload, .map, .report, .filter, .info, .flag]
        XCTAssertEqual(Set(icons.map(\.rawValue)).count, icons.count)
    }

    func testBundledFontCanBeRegistered() {
        FontAwesome.register()
        XCTAssertNotNil(UIFont(name: FontAwesome.fontName, size: 12))
    }
}

final class MetricsTests: XCTestCase {

    func testReloadCooldownIsTenSeconds() {
        XCTAssertEqual(Metrics.reloadCooldown, .seconds(10))
    }
}
