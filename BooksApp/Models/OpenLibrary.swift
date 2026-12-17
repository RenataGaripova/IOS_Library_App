import Foundation

struct OpenLibrarySearchResponse: Codable {
    let docs: [Doc]
    
    struct Doc: Codable {
        let coverID: Int?
        
        enum CodingKeys: String, CodingKey {
            case coverID = "cover_1"
        }
    }
}

extension OpenLibrarySearchResponse {
    var coverURL: URL? {
        guard let id = docs.first(where: { $0.coverID != nil })?.coverID else {
            return nil
        }
        return URL(string: "https://covers.openlibrary.org/b/id/\(id)-M.jpg")
    }
}

