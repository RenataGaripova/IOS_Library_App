//
//  ShelfStorage.swift
//  BooksApp
//
//  Created by Рената Гарипова on 14.12.2026.
//
import Foundation

enum ShelfStatus: String, CaseIterable {
    case current
    case wishlist
    case done
}


final class ShelfStorage {
    static let shared = ShelfStorage()
    
    private let defaults = UserDefaults.standard
    
    private enum Keys {
        static let readingStatuses = "readingStatuses"
        static let wishlist = "favorite"
        static let progress = "readingProgress"
        static let lastOpenedBook = "lastOpenedBook"
    }
    
    var lastOpenedBook: Int? {
        let id = defaults.integer(forKey: Keys.lastOpenedBook)
        return id == 0 ? nil : id
    }

    private init() {}
    
    private func wishlistIDs() -> [Int] {
        defaults.array(forKey: Keys.wishlist) as? [Int] ?? []
    }
    
    func bookIDs(with status: ShelfStatus) -> [Int] {
        switch status {
        case .wishlist:
            return wishlistIDs()
        case .current, .done:
            return readingStatuses()
            .filter {$0.value == status.rawValue}
            .compactMap { Int($0.key) }
            .sorted()
        }
    }
    
    func isWishlist(_ bookID: Int) -> Bool {
        wishlistIDs().contains(bookID)
    }
    
    func toggleWishlist(for bookID: Int) {
        var ids = wishlistIDs()
        if let index = ids.firstIndex(of: bookID) {
            ids.remove (at: index)
        } else {
            ids.append(bookID)
        }
        defaults.set(ids, forKey: Keys.wishlist)
    }
    
    func readingStatus(for bookID: Int) -> ShelfStatus? {
        guard let rawValue = readingStatuses()[String(bookID)] else { return nil }
        return ShelfStatus(rawValue: rawValue)
    }
    
    func setReadingStatus(_ status: ShelfStatus, for bookID: Int) {
        var statuses = readingStatuses()
        statuses[String(bookID)] = status.rawValue
        defaults.set(statuses, forKey: Keys.readingStatuses)
    }
    
    func progress(for bookID: Int) -> Double {
        let all = defaults.dictionary(forKey: Keys.progress) as? [String: Double] ?? [:]
        return all[String(bookID)] ?? 0
    }
    
    func setProgress(_ progress: Double, for bookID: Int) {
        var all = defaults.dictionary(forKey: Keys.progress) as? [String: Double] ?? [:]
        all[String(bookID)] = progress
        defaults.set(all, forKey: Keys.progress)
        defaults.set(bookID, forKey: Keys.lastOpenedBook)
    }

    private func readingStatuses()-> [String: String] {
        defaults.dictionary(forKey: Keys.readingStatuses) as? [String: String] ?? [:]
    }
}
