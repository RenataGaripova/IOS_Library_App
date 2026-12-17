import UIKit

protocol ShelfHeaderViewDelegate: AnyObject {
    func shelfHeaderView(_ header: ShelfHeaderView, didSelect status: ShelfStatus)
    func shelfHeaderViewDidTapContinueReading(_ header: ShelfHeaderView)
}

final class ShelfHeaderView: UICollectionReusableView {
    
    @IBOutlet private weak var segmentedControl: UISegmentedControl!
    @IBOutlet private weak var continueCardView: UIView!
    @IBOutlet private weak var continueCoverImageView: UIImageView!
    @IBOutlet private weak var continueTitleLabel: UILabel!
    @IBOutlet private weak var continueAuthorLabel: UILabel!
    @IBOutlet private weak var continueProgressView: UIProgressView!
    @IBOutlet private weak var continuePercentLabel: UILabel!
    @IBOutlet private weak var sectionTitleLabel: UILabel!
    @IBOutlet private weak var countLabel: UILabel!
    
    weak var delegate: ShelfHeaderViewDelegate?
    private var coverTask: Task<Void, Never>?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        let tap = UITapGestureRecognizer(target: self, action: #selector(continueReadingTapped))
        continueCardView.addGestureRecognizer(tap)
        continueCardView.isUserInteractionEnabled = true
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        continueCoverImageView.cancelCover(coverTask)
        coverTask = nil
    }
    
    func configure(status: ShelfStatus,
                   bookCount: Int,
                   continueBook: GutendexBook?,
                   continueProgress: Double,
                   service: BookServiceProtocol) {
        segmentedControl.selectedSegmentIndex = ShelfStatus.allCases.firstIndex(of: status) ?? 0
        sectionTitleLabel.text = Self.title(for: status)
        countLabel.text = bookCount == 1 ? "1 book" : "\(bookCount) books"
        
        guard let continueBook else {
            continueCardView.isHidden = true
            return
        }
        continueCardView.isHidden = false
        continueTitleLabel.text = continueBook.title
        continueAuthorLabel.text = continueBook.authorName
        continueProgressView.progress = Float(continueProgress)
        continuePercentLabel.text = "\(Int(continueProgress * 100))%"
        coverTask = continueCoverImageView.setCover(for: continueBook, service: service)
    }
    
    private static func title(for status: ShelfStatus) -> String {
        switch status {
        case .current: return "Reading now"
        case .wishlist: return "Favorite books"
        case .done: return "Finished"
        }
    }
    
    @IBAction private func segmentChanged(_ sender: UISegmentedControl) {
        let status = ShelfStatus.allCases[sender.selectedSegmentIndex]
        delegate?.shelfHeaderView(self, didSelect: status)
    }

    @objc private func continueReadingTapped() {
        delegate?.shelfHeaderViewDidTapContinueReading(self)
    }
}
