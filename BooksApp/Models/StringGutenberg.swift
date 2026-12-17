//
//  StringGutenberg.swift
//  BooksApp
//
//  Created by Рената Гарипова on 15.12.2026.
//

import Foundation

extension String {
    var gutenbergBody: String {
        var body = self
        if let start = body.range(of: "*** START OF"),
           let lineEnd = body[start.upperBound...].firstIndex(where: { $0.isNewline }) {
                body = String(body[body.index(after: lineEnd)...])
            }
        
        if let end = body.range(of: "*** END OF") {
            body = String(body[..<end.lowerBound])
        }
        return body.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    func cleanedGutenbergText() -> String {
        var text = replacingOccurrences(of: "\r\n", with: "\n")
        // Cut everything before "*** START OF THE PROJECT GUTENBERG EBOOK ... ***"
        if let start = text.range(of: "*** START OF", options: .caseInsensitive),
            let lineEnd = text.range(of: "\n", range: start.upperBound..<text.endIndex) {
            text = String(text[lineEnd.upperBound...])
        }
        // Cut everything after "*** END OF THE PROJECT GUTENBERG EBOOK ... ***"
        if let end = text.range(of: "*** END OF", options: .caseInsensitive) {
            text = String(text[..<end.lowerBound])
        }
        // Paragraphs are separated by an empty line.
        // Inside a paragraph lines are cut at ~70 characters, so join them with spaces.
        let paragraphs = text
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
