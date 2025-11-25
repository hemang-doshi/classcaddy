//
//  Theme.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//

import UIKit

enum Theme {
    // Colors tuned for youthful, modern look
    static let primary = UIColor(red: 0/255, green: 122/255, blue: 255/255, alpha: 1) // sharp blue
    static let accent  = UIColor(red: 88/255, green: 101/255, blue: 242/255, alpha: 1) // violet-blue

    // Tab specific
    static let tabActiveText = UIColor.white
    static let tabActiveBackground = Theme.accent
    static let tabInactiveText = UIColor.label
    static let tabInactiveBackground = UIColor.clear

    static let bgPrimary = UIColor.systemBackground
    static let card = UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(white: 0.08, alpha: 1) : UIColor.white
    }
    static let mutedText = UIColor.secondaryLabel
    static let chipBG = UIColor.systemGray6

    // soft shadow
    static func softShadow(_ view: UIView) {
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.08
        view.layer.shadowRadius = 10
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.layer.cornerRadius = 14
    }

    // fonts (scaleable)
    static func headlineFont(_ size: CGFloat = 20) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .semibold)
    }

    static func bodyFont(_ size: CGFloat = 15) -> UIFont {
        return UIFont.preferredFont(forTextStyle: .body)
    }

    static func chipFont(_ size: CGFloat = 13) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .medium)
    }

    // small helpers
    static func rounded(_ view: UIView, radius: CGFloat = 12) {
        view.layer.cornerRadius = radius
        view.clipsToBounds = true
    }

    // pill-style tab helper
    static func styleTabButtonAsActive(_ button: UIButton) {
        button.backgroundColor = Theme.tabActiveBackground
        button.setTitleColor(Theme.tabActiveText, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        button.layer.cornerRadius = 14
        button.layer.masksToBounds = true
    }

    static func styleTabButtonAsInactive(_ button: UIButton) {
        button.backgroundColor = Theme.tabInactiveBackground
        button.setTitleColor(Theme.tabInactiveText, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        button.layer.cornerRadius = 14
        button.layer.masksToBounds = true
    }
}
