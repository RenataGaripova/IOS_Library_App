//
//  StringGutenberg.swift
//  BooksApp
//
//  Created by Рената Гарипова on 15.12.2026.
//

import Foundation

extension String {
    var gutenbergBody: String {
        // Windows line endings "\r\n" -> "\n"
        var body = replacingOccurrences(of: "\r\n", with: "\n")
        // Remove Project Gutenberg header
        if let start = body.range(of: "*** START OF"),
            let lineEnd = body[start.upperBound...].firstIndex(where: { $0.isNewline }) {
            body = String(body[body.index(after: lineEnd)...])
        }
        // Remove license at the end
        if let end = body.range(of: "*** END OF") {
            body = String(body[..<end.lowerBound])
        }
        // Join hard line breaks inside paragraphs
        let paragraphs = body
            .components(separatedBy: "\n\n")
            .map { paragraph in
                paragraph
                    .replacingOccurrences(of: "\n", with: " ")
                    .trimmingCharacters(in: .whitespaces)
            }
            .filter { !$0.isEmpty }
        return paragraphs.joined(separator: "\n\n")
    }
}
