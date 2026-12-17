import UIKit

class ShelfViewController: UIViewController {

    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageLabel: UILabel!
    
    private let service: BookServiceProtocol = BookService.shared
    private let shelf = ShelfStorage.shared
    
    private var status: ShelfStatus = .current
    private var books: [GutendexBook] = []
    private var loadedBooks: [Int: GutendexBook] = [:]
    private var requestedIDs: Set<Int> = []
    private var continueBook: GutendexBook? {
        guard status == .current, let id = shelf.lastOpenedBook else { return nil }
        return loadedBooks[id]
    }
    
    private enum Constants {
        static let columns: CGFloat = 3
        static let sideInset: CGFloat = 16
        static let cellSpacing: CGFloat = 12
        static let textHeight: CGFloat = 90
        static let headerHeightWithCard: CGFloat = 270
        static let headerHeightWithoutCard: CGFloat = 110
    }
    
    private enum Segue {
        static let showBookDetails = "showBookDetails"
        static let showReader = "showReader"
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.dataSource = self
        collectionView.delegate = self
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(refreshPulled), for: .valueChanged)
        collectionView.refreshControl = refreshControl
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadShelf()
    }
    
    @objc private func refreshPulled() {
        loadedBooks.removeAll()
        requestedIDs.removeAll()
        loadShelf()
    }
    
    private func loadShelf() {
        showBooks()
        var neededIDs = shelf.bookIDs(with: status)
        if let lastID = shelf.lastOpenedBook {
            neededIDs.append(lastID)
        }
        let missingIDs = Array(Set(neededIDs).subtracting(requestedIDs))
        guard !missingIDs.isEmpty else { return }
        requestedIDs.formUnion(missingIDs)
        if books.isEmpty {
            activityIndicator.startAnimating()
            messageLabel.isHidden = true
        }
        print("shelf ids:", neededIDs, "missing:", missingIDs)
        Task {
            do {
                let response = try await service.getBooks(.ids(missingIDs))
                for book in response.results {
                    loadedBooks[book.id] = book
                }
                stopLoadingIndicators()
                showBooks()
            } catch {
                print("shelf error:", error)
                requestedIDs.subtract(missingIDs)
                stopLoadingIndicators()
                if books.isEmpty {
                    showMessage("Couldn't load your shelf.\nPull down to try again.")
                }
            }
        }
    }
    
    private func stopLoadingIndicators() {
        activityIndicator.stopAnimating()
        collectionView.refreshControl?.endRefreshing()
    }
    
    private static func emptyText(for status: ShelfStatus) -> String {
        switch status {
        case .current: return "You're not reading anything yet.\nOpen a book from the Catalog."
        case .wishlist: return "Your Favorites are empty.\nTap ♡ or + on a book to save it."
        case .done: return "No finished books yet."
        }
    }
    
    private func showBooks() {
        books = shelf.bookIDs(with: status).compactMap { loadedBooks[$0] }
        collectionView.reloadData()

        guard !activityIndicator.isAnimating || !books.isEmpty else { return }
        stopLoadingIndicators()

        if books.isEmpty {
            showMessage(Self.emptyText(for: status))
        } else {
            messageLabel.isHidden = true
        }
    }

    private func showMessage(_ text: String) {
        messageLabel.text = text
        messageLabel.isHidden = false
    }
    
    @IBAction private func themeTapped(_ sender: UIBarButtonItem) {
        guard let window = view.window else { return }
        let isDark = window.traitCollection.userInterfaceStyle == .dark
        window.overrideUserInterfaceStyle = isDark ? .light : .dark
    }
    
    @IBAction private func addTapped(_ sender: UIBarButtonItem) {
        tabBarController?.selectedIndex = 1
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard let book = sender as? GutendexBook else { return }
        switch segue.identifier {
        case Segue.showBookDetails:
            (segue.destination as? BookDetailsViewController)?.book = book
        case Segue.showReader:
            (segue.destination as? ReaderViewController)?.book = book
        default:
            break
        }
    }
}


//

extension ShelfViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        books.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ShelfBookCell", for: indexPath) as! ShelfBookCell
        let book = books[indexPath.item]
        cell.configure(with: book, progress: shelf.progress(for: book.id), service: service)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier:  "ShelfHeaderView", for: indexPath) as! ShelfHeaderView
        let book = continueBook
        header.configure(status: status,
                         bookCount: books.count,
                         continueBook: book,
                         continueProgress: book.map { shelf.progress(for: $0.id) } ?? 0,
                         service: service)
        header.delegate = self
        return header
    }
}

//
extension ShelfViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        performSegue(withIdentifier: Segue.showBookDetails, sender: books[indexPath.item])
    }
}

//

extension ShelfViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,  sizeForItemAt indexPath: IndexPath) -> CGSize {
        let totalSpacing = Constants.sideInset * 2 + Constants.cellSpacing * (Constants.columns - 1)
        let width = floor((collectionView.bounds.width - totalSpacing) / Constants.columns) - 1
        return CGSize(width: width, height: width * 1.5 + Constants.textHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        let height = continueBook == nil ? Constants.headerHeightWithoutCard : Constants.headerHeightWithCard
        return CGSize(width: collectionView.bounds.width, height: height)
    }
}

//

extension ShelfViewController: ShelfHeaderViewDelegate {
    func shelfHeaderView(_ header: ShelfHeaderView, didSelect status: ShelfStatus) {
        self.status = status
        loadShelf()
    }

    func shelfHeaderViewDidTapContinueReading(_ header: ShelfHeaderView) {
        guard let book = continueBook else { return }
        performSegue(withIdentifier: Segue.showReader, sender: book)
    }
}
