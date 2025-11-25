//
//  TopTabBar.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//

import UIKit

/// Icons-only top tab bar with evenly spaced icons (fillEqually).
final class TopTabBar: UIView {

    struct Tab {
        let imageSystemName: String
        init(imageSystemName: String) {
            self.imageSystemName = imageSystemName
        }
    }

    // Public
    private(set) var tabs: [Tab]
    var onSelect: ((Int) -> Void)?

    private var buttons: [UIButton] = []
    private let stack = UIStackView()
    private let contentInset: CGFloat = 8

    // visual constants
    private let pillCornerRadius: CGFloat = 12
    private let iconPointSize: CGFloat = 20

    // state
    private(set) var selectedIndex: Int = 0

    // MARK: - Init

    init(tabs: [Tab]) {
        self.tabs = tabs
        super.init(frame: .zero)
        commonInit()
    }

    required init?(coder: NSCoder) {
        self.tabs = []
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .clear

        // stack for icons
        stack.axis = .horizontal
        stack.alignment = .center
        // evenly space icons across the entire width
        stack.distribution = .fillEqually
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: contentInset),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -contentInset),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: contentInset/2),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -contentInset/2)
        ])

        rebuildButtons()
    }

    // MARK: - Buttons

    private func rebuildButtons() {
        buttons.forEach { $0.removeFromSuperview() }
        buttons = []

        for (idx, tab) in tabs.enumerated() {
            let b = makeIconButton(systemImageName: tab.imageSystemName)
            b.tag = idx
            b.addTarget(self, action: #selector(didTapTab(_:)), for: .touchUpInside)
            buttons.append(b)
            stack.addArrangedSubview(b)
        }

        if buttons.count > 0 {
            setSelectedIndex(0, animated: false)
        }
    }

    private func makeIconButton(systemImageName: String) -> UIButton {
        let b = UIButton(type: .system)
        b.translatesAutoresizingMaskIntoConstraints = false

        // icon configuration (single image only)
        let symConf = UIImage.SymbolConfiguration(pointSize: iconPointSize, weight: .semibold)
        let img = UIImage(systemName: systemImageName, withConfiguration: symConf)
        b.setImage(img, for: .normal)
        b.tintColor = Theme.tabInactiveText // existing theme token; keep consistent with your app

        // content insets so pill background has breathing room
        b.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)

        // make a pill when active
        b.layer.cornerRadius = pillCornerRadius
        b.layer.masksToBounds = true

        // accessibility id
        b.accessibilityIdentifier = "topTab_icon_\(systemImageName)"

        return b
    }

    // MARK: - Actions

    @objc private func didTapTab(_ sender: UIButton) {
        setSelectedIndex(sender.tag, animated: true)
        onSelect?(sender.tag)
    }

    // MARK: - Selection styling

    func setSelectedIndex(_ index: Int, animated: Bool) {
        guard index >= 0 && index < buttons.count else { return }
        selectedIndex = index

        for (i, b) in buttons.enumerated() {
            if i == index {
                applyActiveStyle(to: b, animated: animated)
            } else {
                applyInactiveStyle(to: b, animated: animated)
            }
        }
    }

    private func applyActiveStyle(to button: UIButton, animated: Bool) {
        let changes = {
            button.backgroundColor = Theme.tabActiveBackground
            button.tintColor = Theme.tabActiveText
        }
        if animated {
            UIView.animate(withDuration: 0.16) { changes() }
        } else { changes() }
    }

    private func applyInactiveStyle(to button: UIButton, animated: Bool) {
        let changes = {
            button.backgroundColor = Theme.tabInactiveBackground
            button.tintColor = Theme.tabInactiveText
        }
        if animated {
            UIView.animate(withDuration: 0.16) { changes() }
        } else { changes() }
    }
}
