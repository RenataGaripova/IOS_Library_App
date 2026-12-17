import Foundation

enum APIConfig {
    static let gutendexScheme = "https"
    static let gutendexHost = "gutenberg.com"
    static let gutendexPort: Int? = nil // 8000 for local hosting
    
    static let openLibraryScheme = "https"
    static let openLibraryHost = "openlibrary.org"
    static let coversHost = "covers.openlibrary.org"
    
    static let userAgent = "BooksApp/1.0 (IOS study project)"
}

enum APIError: LocalizedError {
    case invalidURL
    case noConnection
    case badResponse
    case decoding(Error)
    case noTextAvailable
    case transport(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid request."
        case .noConnection:
            return "No internet connection."
        case .badResponse:
            return "The server responded with an error. Try again later."
        case .decoding:
            return "Couldn't read the server response."
        case .noTextAvailable:
            return "This book has no plain text version."
        case .transport:
            return "Something went wrong while loading. Try again."
        }
    }
}

enum BookQuery {
    case popular
    case search(String)
    case topic(String)
    case ids([Int])
    
    var queryItems: [URLQueryItem] {
        switch self {
        case .popular:
            return [URLQueryItem(name: "sort", value: "popular")]
        case .search(let text):
            return [URLQueryItem(name: "search", value: text)]
        case .topic(let text):
            return [URLQueryItem(name: "topic", value: text)]
        case .ids(let numbers):
            let list = numbers.map(String.init).joined(separator: ",")
            return [URLQueryItem(name: "ids", value: list)]
        }
    }
    var displayText: String {
        switch self {
        case .popular: return "Popular"
        case .search(let text): return text
        case .topic(let topic): return topic
        case .ids: return "My books"
        }
    }
}
