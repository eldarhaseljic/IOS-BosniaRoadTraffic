//
//  AsyncHelpers.swift
//  BosniaRoadTrafficTests
//

import XCTest

/// Asserts that `operation` throws `expected`.
func XCTAssertThrowsAsync<E: Error & Equatable>(_ expected: E,
                                                file: StaticString = #filePath,
                                                line: UInt = #line,
                                                _ operation: () async throws -> Void) async {
    do {
        try await operation()
        XCTFail("Expected \(expected) to be thrown", file: file, line: line)
    } catch {
        XCTAssertEqual(error as? E, expected, file: file, line: line)
    }
}

/// Waits until `condition` becomes true. Used for work started in unstructured tasks.
@MainActor
func eventually(timeout: TimeInterval = 2,
                file: StaticString = #filePath,
                line: UInt = #line,
                _ condition: @MainActor () -> Bool) async {
    let deadline = Date().addingTimeInterval(timeout)
    while !condition() && Date() < deadline {
        try? await Task.sleep(for: .milliseconds(10))
    }
    XCTAssertTrue(condition(), "The condition was not met in time", file: file, line: line)
}

struct TestError: Error, Equatable {
    var message = "test error"
}
