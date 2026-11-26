//
//  EntitiesTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class GeoCoordinateTests: XCTestCase {

    func testParsesCoordinateString() {
        XCTAssertEqual(GeoCoordinate(string: "44.5,17.25"), GeoCoordinate(latitude: 44.5, longitude: 17.25))
    }

    func testParsesCoordinateStringWithSpaces() {
        XCTAssertEqual(GeoCoordinate(string: " 44.5 , 17.25 "), GeoCoordinate(latitude: 44.5, longitude: 17.25))
    }

    func testInvalidStringsGiveZero() {
        XCTAssertEqual(GeoCoordinate(string: nil), .zero)
        XCTAssertEqual(GeoCoordinate(string: ""), .zero)
        XCTAssertEqual(GeoCoordinate(string: "abc,def"), .zero)
    }

    func testMissingLongitudeFallsBackToZero() {
        XCTAssertEqual(GeoCoordinate(string: "44.5"), GeoCoordinate(latitude: 44.5, longitude: 0))
    }

    func testIsZero() {
        XCTAssertTrue(GeoCoordinate.zero.isZero)
        XCTAssertFalse(GeoCoordinate(latitude: 1, longitude: 0).isZero)
        XCTAssertFalse(GeoCoordinate(latitude: 0, longitude: 1).isZero)
    }

    func testStringValueRoundTrip() {
        let coordinate = GeoCoordinate(latitude: 44.5, longitude: 17.25)
        XCTAssertEqual(coordinate.stringValue, "44.5,17.25")
        XCTAssertEqual(GeoCoordinate(string: coordinate.stringValue), coordinate)
    }
}

final class RadarTypeTests: XCTestCase {

    func testRemoteValueMapping() {
        XCTAssertEqual(RadarType(remoteValue: 1), .stationary)
        XCTAssertEqual(RadarType(remoteValue: 2), .announced)
        XCTAssertEqual(RadarType(remoteValue: 99), .announced)
        XCTAssertEqual(RadarType(remoteValue: nil), .announced)
    }

    func testRemoteValueRoundTrip() {
        RadarType.allCases.forEach { type in
            XCTAssertEqual(RadarType(remoteValue: type.remoteValue), type)
        }
    }

    func testIdentifiers() {
        XCTAssertEqual(RadarType.stationary.id, "stationary")
        XCTAssertEqual(RadarType.announced.id, "announced")
        XCTAssertEqual(RadarType.allCases, [.announced, .stationary])
    }
}

final class ConditionTypeTests: XCTestCase {

    func testIconRoundTrip() {
        ConditionType.allCases.forEach { type in
            XCTAssertEqual(ConditionType(remoteIcon: type.remoteIcon), type)
        }
    }

    func testUnknownIconsAreDanger() {
        XCTAssertEqual(ConditionType(remoteIcon: nil), .danger)
        XCTAssertEqual(ConditionType(remoteIcon: "unknown.png"), .danger)
    }

    func testAssetNameHasNoExtension() {
        XCTAssertEqual(ConditionType.border_crossing.assetName, "carina")
        XCTAssertEqual(ConditionType.glaze.assetName, "poledica")
        ConditionType.allCases.forEach { XCTAssertFalse($0.assetName.contains(".")) }
    }

    func testIconsAreUnique() {
        XCTAssertEqual(Set(ConditionType.allCases.map(\.remoteIcon)).count, ConditionType.allCases.count)
    }

    func testFilterOrderContainsEveryType() {
        XCTAssertEqual(Set(ConditionType.filterOrder), Set(ConditionType.allCases))
        XCTAssertEqual(ConditionType.filterOrder.count, ConditionType.allCases.count)
        XCTAssertEqual(ConditionType.filterOrder.first, .danger)
    }
}

final class RoadTypeTests: XCTestCase {

    func testRemoteIDMapping() {
        XCTAssertEqual(RoadType(remoteID: 39), .border_crossing)
        XCTAssertEqual(RoadType(remoteID: 40), .highway)
        XCTAssertEqual(RoadType(remoteID: 41), .mainway)
        XCTAssertEqual(RoadType(remoteID: 42), .regional_road)
        XCTAssertEqual(RoadType(remoteID: 43), .city_road)
        XCTAssertNil(RoadType(remoteID: 1))
        XCTAssertNil(RoadType(remoteID: nil))
    }

    func testRemoteNamesAreUnique() {
        XCTAssertEqual(Set(RoadType.allCases.map(\.remoteName)).count, RoadType.allCases.count)
    }
}

final class PoliceDepartmentTests: XCTestCase {

    func testHasTwelveDepartments() {
        XCTAssertEqual(PoliceDepartment.allCases.count, 12)
    }

    func testIDsAndNamesAreUnique() {
        XCTAssertEqual(Set(PoliceDepartment.allCases.map(\.remoteID)).count, 12)
        XCTAssertEqual(Set(PoliceDepartment.allCases.map(\.name)).count, 12)
    }

    func testKnownDepartment() {
        XCTAssertEqual(PoliceDepartment.sarajevski_kanton.remoteID, 47)
        XCTAssertEqual(PoliceDepartment.sarajevski_kanton.name, "MUP Kantona Sarajevo")
    }
}

final class TrafficEntitiesTests: XCTestCase {

    func testRadarSubtitlePrefersText() {
        let radar = Fixtures.radar(road: "M17", text: "<b>Bold</b> text", policeDepartmentName: "MUP")
        XCTAssertEqual(radar.subtitle, "Bold text")
    }

    func testRadarSubtitleFallsBackToRoadThenDepartment() {
        XCTAssertEqual(Fixtures.radar(road: "M17", text: "", policeDepartmentName: "MUP").subtitle, "M17")
        XCTAssertEqual(Fixtures.radar(road: nil, text: nil, policeDepartmentName: "MUP").subtitle, "MUP")
        XCTAssertNil(Fixtures.radar().subtitle)
    }

    func testRoadConditionSubtitlePriority() {
        XCTAssertEqual(Fixtures.roadCondition(road: "M17", text: "Info").subtitle, "Info")
        XCTAssertEqual(Fixtures.roadCondition(road: "M17", text: nil).subtitle, "M17")
        XCTAssertEqual(Fixtures.roadCondition(roadTypeName: "Highway", road: nil, text: nil).subtitle, "Highway")
        XCTAssertNil(Fixtures.roadCondition(roadTypeName: nil, road: nil, text: nil).subtitle)
    }

    func testRadarsWithSameValuesAreEqual() {
        XCTAssertEqual(Fixtures.radar(), Fixtures.radar())
        XCTAssertNotEqual(Fixtures.radar(), Fixtures.radar(title: "Other"))
    }
}

final class InactiveOutcomeAndStatusTests: XCTestCase {

    func testFetchStatusEquality() {
        XCTAssertEqual(FetchStatus.failed(.remote("a")), .failed(.remote("a")))
        XCTAssertNotEqual(FetchStatus.failed(.remote("a")), .failed(.remote("b")))
        XCTAssertNotEqual(FetchStatus.updated, .offline)
    }

    func testInactiveOutcomeEquality() {
        XCTAssertEqual(InactiveReportOutcome.updated(numberOfDeletions: 2), .updated(numberOfDeletions: 2))
        XCTAssertNotEqual(InactiveReportOutcome.updated(numberOfDeletions: 2), .deleted)
    }
}
