import Foundation
import UIKit


struct GutendexResponse: Codable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [GutendexBook]
    
    var nextURL: URL? {
        guard let next else { return nil }
        return URL(string: next)
    }
}

struct GutendexBook: Codable, Hashable {
    let id: Int
    let title: String
    let authors: [Person]
    let summaries: [String]?
    let subjects: [String]
    let bookshelves: [String]
    let languages: [String]
    let copyright: Bool?
    let mediaType: String
    let formats: [String: String]
    let downloadCount: Int
    
    struct Person: Codable, Hashable {
        let name: String
        let birthYear: Int?
        let deathYear: Int?
        
        enum CodingKeys: String, CodingKey {
            case name
            case birthYear = "birth_year"
            case deathYear = "death_year"
        }
    }
    
    enum CodingKeys: String, CodingKey {
        case id, title, authors, summaries, subjects, bookshelves, languages, copyright, formats
        case mediaType = "media_type"
        case downloadCount = "download_count"
    }
}


extension GutendexBook {
    var textURL: URL? {
        let key = formats.keys.first { $0.hasPrefix("text/plain; charset=utf-8") } ?? formats.keys.first { $0.hasPrefix("text/plain") }
        guard let key, let link = formats[key] else { return nil }
        return URL(string: link)
    }
    
    var gutenbergCoverURL: URL? {
        guard let link = formats["image/jpeg"] else { return nil }
        return URL(string: link)
    }
    
    var authorName: String {
        authors.first?.name ?? "Unknown author"
    }
    
    var genre: String {
        bookshelves.first ?? subjects.first ?? "Unknown genre"
    }
    
    var summary: String {
        (summaries?.first ?? subjects.joined(separator: ", "))
    }
    
    var languageCode: String {
        languages.first?.uppercased() ?? "—"
    }
    
    var formatName: String {
        if formats.keys.contains(where: { $0.hasPrefix("application/epub") }) {
            return "EPUB"
        }
        return textURL == nil ? "—" : "TXT"
    }
    
    var gutenbergPageURL: URL? {
        URL(string: "https://www.gutenberg.org/ebooks/\(id)")
    }
    
    var searchTitle: String {
        let separators = CharacterSet(charactersIn: ":;")
        let short = title.components(separatedBy: separators).first ?? title
        return short.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension GutendexBook.Person {
    var displayName: String {
        let parts = name.components(separatedBy: ", ")
        guard parts.count == 2 else { return name }
        return "\(parts[1]) \(parts[0])"
    }
}

enum Genre: CaseIterable {
    case fiction
    case romance
    case adventure
    case mystery
    case fantasy
    case scienceFiction
    case horror
    case children
    case poetry
    case drama
    case history
    case philosophy
    
    var title: String {
        switch self {
        case .fiction: return "Fiction"
        case .romance: return "Romance"
        case .adventure: return "Adventure"
        case .mystery: return "Mystery"
        case .fantasy: return "Fantasy"
        case .scienceFiction: return "Sci-Fi"
        case .horror: return "Horror"
        case .children: return "Children"
        case .poetry: return "Poetry"
        case .drama: return "Drama"
        case .history: return "History"
        case .philosophy: return "Philosophy"
        }
    }
    
    var topic: String {
        switch self {
        case .scienceFiction: return "science fiction"
        case .mystery: return "mystery"
        default: return self.title.lowercased()
        }
    }
    
    var iconName: String {
        switch self {
        case .fiction: return "book.fill"
        case .romance: return "heart.fill"
        case .adventure: return "map.fill"
        case .mystery: return "eye.fill"
        case .fantasy: return "star.fill"
        case .scienceFiction: return "bolt.fill"
        case .horror: return "moon.fill"
        case .children: return "figure.child"
        case .poetry: return "text.quote"
        case .drama: return "theatermasks"
        case .history: return "building.columns"
        case .philosophy: return "brain"
        }
    }
    
    var color: UIColor {
        switch self {
        case .fiction, .drama: return .systemIndigo
        case .romance, .poetry: return .systemPink
        case .adventure: return .systemGreen
        case .mystery, .philosophy: return .systemBlue
        case .fantasy, .scienceFiction: return .systemPurple
        case .horror: return .systemGray
        case .children: return .systemOrange
        case .history: return .systemYellow
        }
    }
    
    var query: BookQuery {
        .topic(topic)
    }
}
