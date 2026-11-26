//
//  TrafficDTOsTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class TrafficDTOsTests: XCTestCase {

    // MARK: - Radar

    func testRadarDTOMapsAllFields() throws {
        let dto = try XCTUnwrap(RadarDTO(data: Fixtures.radarDocument(type: 1, numberOfDeletions: 2)))

        XCTAssertEqual(dto.id, "radar-1")
        XCTAssertEqual(dto.title, "Radar")
        XCTAssertEqual(dto.coordinates, "43.8563,18.4131")
        XCTAssertEqual(dto.type, 1)
        XCTAssertEqual(dto.road, "M17")
        XCTAssertEqual(dto.text, "Text")
        XCTAssertEqual(dto.validFrom, "2024-01-01 10:00:00")
        XCTAssertEqual(dto.validTo, "2024-01-02 10:00:00")
        XCTAssertEqual(dto.policeDepartmentID, 47)
        XCTAssertEqual(dto.policeDepartmentName, "MUP Kantona Sarajevo")
        XCTAssertEqual(dto.numberOfDeletions, 2)
    }

    func testRadarDTORequiresAnID() {
        XCTAssertNil(RadarDTO(data: ["title": "No id"]))
        XCTAssertNil(RadarDTO(data: ["id": 5]))
    }

    func testRadarDTODefaultsAreApplied() throws {
        let dto = try XCTUnwrap(RadarDTO(data: ["id": "only-id"]))
        XCTAssertNil(dto.title)
        XCTAssertNil(dto.type)
        XCTAssertNil(dto.policeDepartmentID)
        XCTAssertEqual(dto.numberOfDeletions, 0)
    }

    func testRadarDTOIgnoresValuesOfTheWrongType() throws {
        let dto = try XCTUnwrap(RadarDTO(data: ["id": "a", "title": 5, "type": "one"]))
        XCTAssertNil(dto.title)
        XCTAssertNil(dto.type)
    }

    // MARK: - Road condition

    func testRoadConditionDTOMapsAllFieldsAndCapitalizesTheTitle() throws {
        let dto = try XCTUnwrap(RoadConditionDTO(data: Fixtures.roadConditionDocument(title: "main road")))

        XCTAssertEqual(dto.id, "condition-1")
        XCTAssertEqual(dto.title, "Main Road")
        XCTAssertEqual(dto.icon, "zagusenje.png")
        XCTAssertEqual(dto.categoryID, 40)
        XCTAssertEqual(dto.categoryName, "Highway")
        XCTAssertEqual(dto.coordinates, "43.8563,18.4131")
        XCTAssertEqual(dto.numberOfDeletions, 0)
    }

    func testRoadConditionDTORequiresAnID() {
        XCTAssertNil(RoadConditionDTO(data: ["icon": "x.png"]))
    }

    // MARK: - Road condition details

    func testDetailsDTOUsesTheStartAndEndDateKeys() throws {
        let dto = try XCTUnwrap(RoadConditionDetailsDTO(data: ["id": "d",
                                                               "title": "road information",
                                                               "startDate": "start",
                                                               "endDate": "end",
                                                               "category_id": 3,
                                                               "category_name": "Info"]))
        XCTAssertEqual(dto.title, "Road Information")
        XCTAssertEqual(dto.validFrom, "start")
        XCTAssertEqual(dto.validTo, "end")
        XCTAssertEqual(dto.categoryID, 3)
        XCTAssertEqual(dto.categoryName, "Info")
    }

    func testDetailsDTORequiresAnID() {
        XCTAssertNil(RoadConditionDetailsDTO(data: ["title": "x"]))
    }
}
