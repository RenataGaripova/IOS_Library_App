import UIKit

class GenreCell: UICollectionViewCell {
    
    
    @IBOutlet weak var iconUIView: UIView!
    @IBOutlet weak var genreTitle: UILabel!
    @IBOutlet weak var badgeImageView: UIImageView!
    
    func configure(with genre: Genre) {
        self.genreTitle.text = genre.title
        self.iconUIView.backgroundColor = genre.color
        self.badgeImageView.image = UIImage(systemName: genre.iconName)
    }
}
