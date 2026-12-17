import UIKit

class PopularBookCell: UICollectionViewCell {
    @IBOutlet weak var coverImage: UIImageView!
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    
    private var coverTask: Task<Void, Never>?
    
    override func prepareForReuse() {
        super.prepareForReuse()
        coverImage.cancelCover(coverTask)
        coverTask = nil
    }
    
    func configure(with book: GutendexBook, service: BookServiceProtocol) {
        titleLabel.text = book.title
        authorLabel.text = book.authorName
        coverTask = coverImage.setCover(for: book, service: service)
    }
}
