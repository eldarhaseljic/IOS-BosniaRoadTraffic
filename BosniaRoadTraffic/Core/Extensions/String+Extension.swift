//
//  String+Extension.swift
//  Bosnia Road Traffic
//
//  Created by Eldar Haseljic on 2/5/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//

import Foundation

extension String {

    var withoutHtmlTags: String {
        replacingOccurrences(of: "<br />", with: "\n")
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&[^;]+;", with: "", options: .regularExpression)
            .replacingOccurrences(of: "\n\r\n", with: "\n\n")
            .replacingOccurrences(of: "\r\n", with: "\n\n")
    }

    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// `nil` when the string is empty after trimming whitespace.
    var nilIfBlank: String? {
        let value = trimmed
        return value.isEmpty ? nil : value
    }
}

extension Optional where Wrapped == String {

    var isNilOrEmpty: Bool {
        self?.isEmpty ?? true
    }

    var isNotNilNotEmpty: Bool {
        !isNilOrEmpty
    }
}
