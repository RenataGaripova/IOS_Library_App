import UIKit

class BookListViewController: UIViewController {
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var errorMsgLabel: UILabel!
    @IBOutlet weak var retryButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    var query: BookQuery = .popular
    
    private let service: BookServiceProtocol = BookService.shared
    private var books: [GutendexBook] = []
    private var nextPageUrl: URL?
    private var isLoadingNextPage: Bool = false
    private var loadTask: Task<Void, Never>?
    
    private let shelf = ShelfStorage.shared
    
    private enum Constants {
        static let pagingThreshold = 5
    }
    
    private enum Segue {
        static let showBookDetails = "showBookDetails"
    }
    
    private enum ScreenState {
        case loading
        case loaded
        case empty
        case error(String)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        searchBar.text = query.displayText
        loadFirstPage()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
    
    private func showMessage(_ text: String?, retry: Bool) {
        errorMsgLabel.text = text
        errorMsgLabel.isHidden = text == nil
        retryButton.isHidden = !retry
    }

    private func render(_ state: ScreenState) {
        switch state {
        case .loading:
            activityIndicator.startAnimating()
            showMessage(nil, retry: false)
            tableView.isHidden = true
        case .loaded:
            activityIndicator.stopAnimating()
            showMessage(nil, retry: false)
            tableView.isHidden = false
        case .empty:
            activityIndicator.stopAnimating()
            showMessage("Nothing found for “\(query.displayText)”.", retry: false)
            tableView.isHidden = true
        case .error(let message):
            activityIndicator.stopAnimating()
            showMessage(message, retry: true)
            tableView.isHidden = true
        }
    }
    
    private func loadFirstPage() {
        loadTask?.cancel()
        render(.loading)
        
        loadTask = Task {
            do {
                let response = try await service.getBooks(query)
                books = response.results
                nextPageUrl = response.nextURL
                tableView.reloadData()
                render(books.isEmpty ? .empty: .loaded)
            } catch {
                guard !Task.isCancelled else { return }
                render(.error(error.localizedDescription))
                print(error)
            }
        }
    }
    
    private func loadNextPageIsNeeded(currentRow: Int) {
        guard currentRow >= books.count - Constants.pagingThreshold, let url = nextPageUrl, !isLoadingNextPage
        else { return }
        
        isLoadingNextPage = true
        
        Task {
            defer { isLoadingNextPage = false }
            guard let response = try? await service.getNextPage(url) else { return }
            
            let start = books.count
            books += response.results
            nextPageUrl = response.nextURL
            let indexPaths = (start..<books.count).map {IndexPath(row: $0, section: 0)}
            tableView.insertRows(at: indexPaths, with: .automatic)
            
        }
    }
    
    @IBAction private func retryTapped(_ sender: UIButton) {
        loadFirstPage()
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == Segue.showBookDetails,
              let detailsVC = segue.destination as? BookDetailsViewController,
              let cell = sender as? UITableViewCell,
              let indexPath = tableView.indexPath(for: cell) else { return }
        detailsVC.book = books[indexPath.row]
    }
}

extension BookListViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        let text = searchBar.text?.trimmingCharacters(in: .whitespaces) ?? ""
        guard !text.isEmpty else { return }
        searchBar.resignFirstResponder()
        query = .search(text)
        loadFirstPage()
    }
}
extension BookListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return books.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BookListCell", for: indexPath) as! BookListCell
        let book = books[indexPath.row]
        cell.configure(with: book, isOnShelf: shelf.isWishlist(book.id), service: service)
        cell.delegate = self
        return cell
    }
}

extension BookListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        loadNextPageIsNeeded(currentRow: indexPath.row)
    }
}

extension BookListViewController: BookListCellDelegate {
    func bookListCellDidTapAction(_ cell: BookListCell) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        let id = books[indexPath.row].id
        shelf.toggleWishlist(for: id)
        print("2. toggled", id, "in wishlist:", shelf.isWishlist(id))
        tableView.reloadRows(at: [indexPath], with: .none)
    }
}
