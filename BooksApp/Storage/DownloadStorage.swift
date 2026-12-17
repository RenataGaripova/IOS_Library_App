//
//  DownloadStorage.swift
//  BooksApp
//
//  Created by Рената Гарипова on 14.12.2026.
//
import Foundation
struct DownloadStorage {
    static let shared = DownloadStorage()
    
    private let fileManager = FileManager.default
    
    func isDownloaded(_ bookID: Int) -> Bool {
        guard let url = fileUrl(for: bookID) else { return false }
        return fileManager.fileExists(atPath: url.path)
    }
    
    func save (_ text: String, for bookID: Int) throws {
        guard let url = fileUrl(for: bookID) else { return }
        try text.write(to: url, atomically: true, encoding: .utf8)
    }
    
    func loadText(for bookID: Int) -> String? {
        guard let url = fileUrl(for: bookID) else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }
    
    private func fileUrl(for bookID: Int) -> URL? {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent("\(bookID).txt")
    }
}
