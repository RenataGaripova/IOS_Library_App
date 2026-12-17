import UIKit

class ShelfBookCell: UICollectionViewCell {
    
    @IBOutlet private weak var coverImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var authorLabel: UILabel!
    
    @IBOutlet private weak var progressStackView: UIStackView!
    @IBOutlet private weak var progressView: UIProgressView!
    @IBOutlet private weak var percentLabel: UILabel!
    
    private var coverTask: Task<Void, Never>?
    
    override func prepareForReuse() {
        super.prepareForReuse()
        coverImageView.cancelCover(coverTask)
        coverTask = nil
    }
    
    func configure (with book: GutendexBook, progress: Double, service: BookServiceProtocol) {
        titleLabel.text = book.title
        authorLabel.text = book.authorName
        
        progressView.progress = Float(progress)
        percentLabel.text = "\(Int(progress * 100))%"
        
        coverTask = coverImageView.setCover(for: book, service: service)
    }
}
