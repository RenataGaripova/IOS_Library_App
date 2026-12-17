import UIKit

protocol BookListCellDelegate: AnyObject {
    func bookListCellDidTapAction(_ cell: BookListCell)
}

class BookListCell: UITableViewCell {
    
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var actionButton: UIButton!
    @IBOutlet weak var coverImage: UIImageView!
    
    weak var delegate: BookListCellDelegate?
    private var coverTask: Task<Void, Never>?
    
    override func prepareForReuse() {
        super.prepareForReuse()
        coverImage.cancelCover(coverTask)
        coverTask = nil
        delegate = nil
    }
    
    func configure(with book: GutendexBook, isOnShelf: Bool, service: BookServiceProtocol) {
        titleLabel.text = book.title
        authorLabel.text = book.authorName
        genreLabel.text = book.genre
        
        var config = actionButton.configuration ?? .filled()
        config.image = UIImage(systemName: isOnShelf ? "heart.fill" : "heart")
        config.baseBackgroundColor = isOnShelf ? .systemRed : .systemBlue
        actionButton.configuration = config
        
        coverTask = coverImage.setCover(for: book, service: service)
    }
    
    @IBAction private func actionButtonTapped(_ sender: UIButton) {
        print("1. cell tap, delegate is nil:", delegate == nil)
        delegate?.bookListCellDidTapAction(self)
    }
}
