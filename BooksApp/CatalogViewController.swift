import UIKit

class CatalogViewController: UIViewController {
    
    
    @IBOutlet weak var genresHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var genreCollectionView: UICollectionView!
    @IBOutlet weak var popularCollectionView: UICollectionView!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    private let service: BookServiceProtocol = BookService.shared
    private let genres = Genre.allCases
    private var popularBooks: [GutendexBook] = []
    
    private enum Constants {
        static let popularLimit = 10
        static let genreColumns: CGFloat = 2
        static let genreSpacing: CGFloat = 8
        static let genreHeight: CGFloat = 44
        static let popularItemSize = CGSize(width: 110, height: 220)
    }
    
    private enum Segue {
        static let showBookList = "showBookList"
        static let showBookDetails = "showBookDetails"
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        genreCollectionView.dataSource = self
        genreCollectionView.delegate = self
        popularCollectionView.dataSource = self
        popularCollectionView.delegate = self
        loadPopular()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let height = genreCollectionView.collectionViewLayout.collectionViewContentSize.height
        if genresHeightConstraint.constant != height {
            genresHeightConstraint.constant = height
        }
    }
    
    private func loadPopular() {
        activityIndicator.startAnimating()
        errorLabel.isHidden = true
        
        Task {
            do {
                let response = try await service.getBooks(.popular)
                popularBooks = Array(response.results.prefix(Constants.popularLimit))
                popularCollectionView.reloadData()
            } catch {
                errorLabel.text = error.localizedDescription
                errorLabel.isHidden = false
                print(error)
            }
            activityIndicator.stopAnimating()
        }
    }
    
    
    @IBAction private func seeAllTapped(_ sender: UIButton) {
        performSegue(withIdentifier: Segue.showBookList, sender: BookQuery.popular)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case Segue.showBookList:
            guard let listVC = segue.destination as? BookListViewController,
                  let query = sender as? BookQuery else { return }
            listVC.query = query
        case Segue.showBookDetails:
            guard let detailsVC = segue.destination as? BookDetailsViewController,
                  let book = sender as? GutendexBook else { return }
            detailsVC.book = book
        default:
            break
        }
    }
}

extension CatalogViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        let text = searchBar.text?.trimmingCharacters(in: .whitespaces) ?? ""
        guard !text.isEmpty else { return }
        searchBar.resignFirstResponder()
        performSegue(withIdentifier: Segue.showBookList, sender: BookQuery.search(text))
    }
}

extension CatalogViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        collectionView === popularCollectionView ? popularBooks.count : genres.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView === popularCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PopularBookCell", for: indexPath) as! PopularBookCell
            cell.configure(with: popularBooks[indexPath.item], service: service)
            return cell
        }
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GenreCell", for: indexPath) as! GenreCell
        cell.configure(with: genres[indexPath.item])
        return cell
    }
}

extension CatalogViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView === popularCollectionView {
            performSegue (withIdentifier: Segue.showBookDetails, sender: popularBooks[indexPath.item])
        } else {
            performSegue(withIdentifier: Segue.showBookList, sender: genres[indexPath.item].query)
        }
    }
}

extension CatalogViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        guard collectionView === genreCollectionView else {
            return Constants.popularItemSize
        }
        let insets = collectionView.adjustedContentInset
        let totalSpacing = Constants.genreSpacing * (Constants.genreColumns - 1)
        let availableWidth = collectionView.bounds.width - insets.left - insets.right - totalSpacing
        let width = floor(availableWidth / Constants.genreColumns) - 1
        return CGSize(width: width, height: Constants.genreHeight)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        guard collectionView === genreCollectionView else {
            return (collectionViewLayout as? UICollectionViewFlowLayout)?.minimumInteritemSpacing ?? 0
        }
        return Constants.genreSpacing
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        guard collectionView === genreCollectionView else {
            return (collectionViewLayout as? UICollectionViewFlowLayout)?.minimumLineSpacing ?? 0
        }
        return Constants.genreSpacing
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        guard collectionView === genreCollectionView else {
            return (collectionViewLayout as? UICollectionViewFlowLayout)?.sectionInset ?? .zero
        }
        return .zero
    }
}
