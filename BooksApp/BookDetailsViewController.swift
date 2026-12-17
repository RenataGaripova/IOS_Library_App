import UIKit

class BookDetailsViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet private weak var coverImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var authorLabel: UILabel!
    @IBOutlet private weak var languageLabel: UILabel!
    @IBOutlet private weak var formatLabel: UILabel!
    @IBOutlet private weak var downloadsLabel: UILabel!
    @IBOutlet private weak var downloadButton: UIButton!
    @IBOutlet private weak var summaryLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIBarButtonItem!
    @IBOutlet private weak var readButton: UIButton!
    // MARK: - Properties
    var book: GutendexBook?
    private let service = BookService.shared
    private let shelf = ShelfStorage.shared
    private let downloads = DownloadStorage.shared
    private var coverTask: Task<Void, Never>?
    
    private enum Segue {
        static let showReader = "showReader"
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }
    
    private func configure() {
        guard let book else { return }
        
        titleLabel.text = book.title
        authorLabel.text = book.authorName
        languageLabel.text = book.languageCode
        formatLabel.text = book.formatName
        downloadsLabel.text = book.downloadCount.formatted()
        summaryLabel.text = book.summary
        readButton.isEnabled = book.textURL != nil

        coverTask = coverImageView.setCover(for: book, service: service)
    }
    
    private func updateFavoriteButton() {
        guard let book else { return }
        let isWishlist = shelf.isWishlist(book.id)
        favoriteButton.image = UIImage(systemName: isWishlist ? "heart.fill" : "heart")
    }
    
    private func updateDownloadButton() {
        guard let book else { return }
        let isDownloaded = downloads.isDownloaded(book.id)
        downloadButton.setTitle(isDownloaded ? "Downloaded" : "Download", for: .normal)
        downloadButton.isEnabled = !isDownloaded && book.textURL != nil
    }
    
    override func viewWillAppear(_ animate: Bool) {
        super.viewWillAppear(animate)
        updateFavoriteButton()
        updateDownloadButton()
    }
    
    private func downloadText(for book: GutendexBook) {
        downloadButton.isEnabled = false
        
        Task {
            do {
                let text = try await service.getText(for: book)
                try downloads.save(text, for: book.id)
            } catch {
                showError(error.localizedDescription)
                print(error)
            }
            updateDownloadButton()
        }
    }
    
    private func showError(_ mssg: String) {
        let alert = UIAlertController(title: "Download failed.", message: mssg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present (alert, animated: true)
    }
    
    @IBAction private func favoriteTapped(_ sender: UIBarButtonItem) {
        guard let book else { return }
        shelf.toggleWishlist(for: book.id)
        updateFavoriteButton()
    }
    
    @IBAction private func shareTapped(_ sender: UIBarButtonItem) {
        guard let book else { return }
        var items: [Any] = ["\(book.title) - \(book.authorName)"]
        if let url = book.gutenbergPageURL {
            items.append(url)
        }
        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        activityVC.popoverPresentationController?.barButtonItem = sender
        present(activityVC, animated: true)
    }
    
    @IBAction private func downloadTapped (_ sender: UIButton ) {
        guard let book else { return }
        downloadText(for: book)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == Segue.showReader, let readerVC = segue.destination as? ReaderViewController else { return }
        readerVC.book = book
    }
    
}
