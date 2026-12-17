//
//  UICoverImage.swift
//  BooksApp
//
//  Created by Рената Гарипова on 12.12.2026.
//
import UIKit
import Kingfisher


extension UIImageView {
    private static let coverPlaceholder = UIImage(systemName: "book.closed")
    
    private static var coverURLCache: [Int: URL] = [:]

    
    func setCover(for book: GutendexBook, service: BookServiceProtocol) -> Task<Void, Never>? {
        tag = book.id
        
        if let cachedURL = Self.coverURLCache[book.id] {
            kf.setImage(with: cachedURL, placeholder: Self.coverPlaceholder)
            return nil
        }

        image = Self.coverPlaceholder
        
        return Task {
            let url = await service.getCoverURL(for: book)
            if let url {
                Self.coverURLCache[book.id] = url
            }
            guard !Task.isCancelled, tag == book.id else { return }
            kf.setImage(with: url, placeholder: Self.coverPlaceholder)
        }
    }
    
    func cancelCover(_ task: Task<Void, Never>?) {
        task?.cancel()
        kf.cancelDownloadTask()
        tag = 0
        image = Self.coverPlaceholder
    }
}
