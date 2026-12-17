import UIKit

final class ReaderViewController: UIViewController {

    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var textView: UITextView!
    @IBOutlet private weak var progressLabel: UILabel!
    @IBOutlet private weak var progressView: UIProgressView!
    @IBOutlet private weak var pageLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorLabel: UILabel!
    
    var book: GutendexBook?
    
    private let service = BookService.shared
    private let shelf = ShelfStorage.shared
    private let downnloads = DownloadStorage.shared
    
    private var theme = ReaderTheme.saved
    private var currentProgress: Double = 0
    private var isTextLoaded = false
    private var didRestoreProgress = false
    
    private enum Constants {
        static let finishedProgress = 0.98
    }
    
    private enum Segue {
        static let showReaderTheme = "showReaderTheme"
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        textView.delegate = self
        titleLabel.text = book?.title
        applyTheme()
        updateFavoriteButton()
        loadText()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if isTextLoaded && !didRestoreProgress {
            restoreProgress()
        }
    }

    private func loadText() {
        guard let book else { return }
        if let savedText = downnloads.loadText(for: book.id) {
            show(savedText)
            return
        }
        
        activityIndicator.startAnimating()
        errorLabel.isHidden = true
        
        Task {
            do {
                let text = try await service.getText(for: book)
                show(text)
            } catch {
                errorLabel.text = error.localizedDescription
                errorLabel.isHidden = false
            }
            activityIndicator.stopAnimating()
        }
    }
    
    private func show(_ text: String) {
        textView.text = text.gutenbergBody
        isTextLoaded = true
        view.setNeedsLayout()
    }
    
    private func restoreProgress() {
        guard let book else { return }
        didRestoreProgress = true
        textView.layoutIfNeeded()
        
        let maxOffset = max(textView.contentSize.height - textView.bounds.height, 0)
        let offset = maxOffset * shelf.progress(for: book.id)
        textView.setContentOffset(CGPoint(x: 0, y: offset), animated: false)
        updateProgress()
    }
    
    private func updateProgress() {
        let pageHeight = textView.bounds.height
        let maxOffset = textView.contentSize.height - pageHeight
        guard pageHeight > 0, maxOffset > 0 else { return }
        
        let offset = textView.contentOffset.y
        currentProgress = min(max(offset / maxOffset, 0), 1)
        
        let totalPages = Int(ceil(textView.contentSize.height / pageHeight))
        let currentPage = min(Int(offset / pageHeight) + 1, totalPages)
        
        progressView.progress = Float(currentProgress)
        progressLabel.text = "\(Int(currentProgress * 100))%"
        pageLabel.text = "Page \(currentPage) of \(totalPages)"
    }
    
    private func saveProgress() {
        guard let book, isTextLoaded else { return }
        shelf.setProgress(currentProgress, for: book.id)
        let status: ShelfStatus = currentProgress >= Constants.finishedProgress ? .done : .current
        shelf.setReadingStatus(status, for: book.id)
    }
    
    private func applyTheme() {
        overrideUserInterfaceStyle = theme.interfaceStyle
        view.backgroundColor = theme.backgroundColor
        textView.backgroundColor = theme.backgroundColor
        textView.textColor = theme.textColor
        titleLabel.textColor = theme.textColor
        progressLabel.textColor = theme.secondaryTextColor
        pageLabel.textColor = theme.secondaryTextColor
    }
    
    private func updateFavoriteButton() {
        guard let book else { return }
        let iconName = shelf.isWishlist(book.id) ? "heart.fill" : "heart"
        favoriteButton.setImage(UIImage(systemName: iconName), for: .normal)
    }
    
    @IBAction private func closeTapped(_ sender: UIButton) {
        saveProgress()
        dismiss(animated: true)
    }
    
    @IBAction private func favoriteTapped(_ sender: UIButton) {
            guard let book else { return }
            shelf.toggleWishlist(for: book.id)
            updateFavoriteButton()
        }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == Segue.showReaderTheme,
              let themeVC = segue.destination as? ReaderThemeViewController else { return }
        
        themeVC.selectedTheme = theme
        themeVC.delegate = self
        
        themeVC.sheetPresentationController?.detents = [.medium()]
        themeVC.sheetPresentationController?.prefersGrabberVisible = true
        
    }
}


extension ReaderViewController: UITextViewDelegate{
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateProgress()
    }
}

extension ReaderViewController: ReaderThemeViewControllerDelegate {
    func readerThemeViewControllerDelegate(_ controller: ReaderThemeViewController, didselect theme: ReaderTheme) {
        self.theme = theme
        ReaderTheme.saved = theme
        applyTheme()
    }
}
