import UIKit

protocol ReaderThemeViewControllerDelegate: AnyObject {
    func readerThemeViewControllerDelegate(_ controller: ReaderThemeViewController, didselect theme: ReaderTheme)
}

final class ReaderThemeViewController: UIViewController {
    @IBOutlet private var themeButtons: [UIButton]!
    
    weak var delegate: ReaderThemeViewControllerDelegate?
    
    var selectedTheme: ReaderTheme = .light
    
    override func viewDidLoad() {
        super.viewDidLoad()
        updateSelection()
    }
    
    private func updateSelection() {
        for button in themeButtons {
            let isSelected = button.tag == selectedTheme.rawValue
            button.layer.cornerRadius = button.bounds.height / 2
            button.layer.borderWidth = isSelected ? 3 : 0
            button.layer.borderColor = UIColor.systemBlue.cgColor
        }
    }
    
    @IBAction private func themeButtonTapped(_ sender: UIButton) {
        guard let theme = ReaderTheme(rawValue: sender.tag) else { return }
        selectedTheme = theme
        updateSelection()
    }
    
    @IBAction private func confirmTapped(_ sender: UIButton) {
        delegate?.readerThemeViewControllerDelegate(self, didselect: selectedTheme)
        dismiss(animated: true)
    }
    
    @IBAction private func closeTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
}
