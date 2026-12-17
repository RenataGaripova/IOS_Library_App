//
//  ReaderTheme.swift
//  BooksApp
//
//  Created by Рената Гарипова on 15.12.2026.
//
import UIKit

enum ReaderTheme: Int, CaseIterable {

    case light = 0
    case sepia = 1
    case dark = 2
    
    var backgroundColor: UIColor {
        switch self {
        case .light:
            return .white
        case .dark:
            return .black
        case .sepia:
            return UIColor(red: 0.96, green: 0.93, blue: 0.85, alpha: 1)
        }
    }
    
    var textColor: UIColor {
        switch self {
        case .light: return .black
        case .sepia: return UIColor(red: 0.36, green: 0.27, blue: 0.21, alpha: 1)
        case .dark: return UIColor(white: 0.9, alpha: 1)
        }
    }
    
    var secondaryTextColor: UIColor {
        textColor.withAlphaComponent(0.6)
    }
    
    var interfaceStyle: UIUserInterfaceStyle {
        self == .dark ? .dark : .light
    }
    
    private static let storageKey = "readerTheme"
    
    static var saved: ReaderTheme {
        get { ReaderTheme(rawValue: UserDefaults.standard.integer(forKey: storageKey)) ?? .light }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: storageKey) }
    }
}
