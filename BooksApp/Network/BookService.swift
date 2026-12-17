import Foundation


protocol BookServiceProtocol {
    
    func getBooks(_ query: BookQuery) async throws -> GutendexResponse
    func getNextPage(_ url: URL) async throws -> GutendexResponse
    func getCoverURL(for book: GutendexBook) async -> URL?
    func getText(for book: GutendexBook) async throws -> String
}

struct BookService: BookServiceProtocol {
    static let shared: BookService = BookService()

    private let session: URLSession
    private let decoder: JSONDecoder = JSONDecoder()
    private let coversCache: CoverURLCache = CoverURLCache()
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func getBooks(_ query: BookQuery) async throws -> GutendexResponse {
        var components = URLComponents(string: "http://127.0.0.1:8000/books/")
        components?.queryItems = query.queryItems
        guard let url = components?.url else {
            throw APIError.invalidURL
        }
        let data = try await load(url)
        return try JSONDecoder().decode(GutendexResponse.self, from: data)
    }
    
    func getNextPage(_ url: URL) async throws -> GutendexResponse {
        let data = try await load(url)
        return try JSONDecoder().decode(GutendexResponse.self, from: data)
    }
    
    private func load(_ url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.badResponse
        }
        return data
    }
    
    func getCoverURL(for book: GutendexBook) async -> URL? {
        var components = URLComponents(string: "https://openlibrary.org/search.json")
        components?.queryItems = [
            URLQueryItem(name: "title", value: book.title),
            URLQueryItem(name: "author", value: book.authorName),
            URLQueryItem(name: "fields", value: "cover_1"),
            URLQueryItem(name: "limit", value: "5"),
        ]
        guard let url = components?.url,
              let data = try? await load(url),
              let response = try? JSONDecoder().decode(OpenLibrarySearchResponse.self, from: data)
        else {
            return book.gutenbergCoverURL
        }
        return response.coverURL ?? book.gutenbergCoverURL
    }
    
    func getText(for book: GutendexBook) async throws -> String {
        guard let url = book.textURL else { throw APIError.noTextAvailable }
        let data = try await load(url)
        return String(decoding: data, as: UTF8.self )
    }
}

final class CoverURLCache {
    private let storage: NSCache<NSNumber, NSURL> = NSCache<NSNumber, NSURL>()
    
    func url(for bookID: Int) -> URL? {
        storage.object(forKey: NSNumber(value: bookID)) as URL?
    }
    
    func insert(_ url: URL, for bookID: Int) {
        storage.setObject(url as NSURL, forKey: NSNumber(value: bookID))
    }
}
