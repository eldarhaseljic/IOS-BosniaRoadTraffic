//
//  ExtensionsTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class ExtensionsTests: XCTestCase {

    // MARK: - String

    func testWithoutHtmlTagsRemovesTags() {
        XCTAssertEqual("<p>Hello <b>world</b></p>".withoutHtmlTags, "Hello world")
    }

    func testWithoutHtmlTagsConvertsLineBreaks() {
        XCTAssertEqual("a<br />b".withoutHtmlTags, "a\nb")
    }

    func testWithoutHtmlTagsRemovesEntities() {
        XCTAssertEqual("Tom &amp; Jerry".withoutHtmlTags, "Tom  Jerry")
    }

    func testWithoutHtmlTagsNormalizesWindowsLineEndings() {
        XCTAssertEqual("a\r\nb".withoutHtmlTags, "a\n\nb")
    }

    func testTrimmedRemovesWhitespaceAndNewlines() {
        XCTAssertEqual("  \n text \t".trimmed, "text")
    }

    func testNilIfBlank() {
        XCTAssertNil("".nilIfBlank)
        XCTAssertNil("  \n ".nilIfBlank)
        XCTAssertEqual("  value ".nilIfBlank, "value")
    }

    // MARK: - Optional<String>

    func testOptionalStringEmptiness() {
        let nilValue: String? = nil
        XCTAssertTrue(nilValue.isNilOrEmpty)
        XCTAssertTrue(Optional("").isNilOrEmpty)
        XCTAssertFalse(Optional("a").isNilOrEmpty)
        XCTAssertFalse(nilValue.isNotNilNotEmpty)
        XCTAssertTrue(Optional("a").isNotNilNotEmpty)
    }

    // MARK: - Array

    func testSafeIndex() {
        let values = [1, 2, 3]
        XCTAssertEqual(values[safeIndex: 0], 1)
        XCTAssertEqual(values[safeIndex: 2], 3)
        XCTAssertNil(values[safeIndex: 3])
        XCTAssertNil(values[safeIndex: -1])
        XCTAssertNil([Int]()[safeIndex: 0])
    }

    // MARK: - Date

    func testDateByAddingDays() {
        let date = Date(timeIntervalSince1970: 1_000_000)
        XCTAssertEqual(date.dateByAddingDays(2).timeIntervalSince(date), 2 * 24 * 60 * 60, accuracy: 0.001)
        XCTAssertEqual(date.dateByAddingDays(0), date)
    }

    func testBackendStringFormat() {
        let value = Date(timeIntervalSince1970: 1_700_000_000).backendString
        XCTAssertNotNil(value.range(of: #"^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$"#, options: .regularExpression))
    }
}
