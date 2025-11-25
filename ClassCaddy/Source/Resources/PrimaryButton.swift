//
//  PrimaryButton.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//

import UIKit

final class PrimaryButton: UIButton {
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    required init?(coder: NSCoder) { super.init(coder: coder); commonInit() }

    private func commonInit() {
        backgroundColor = Theme.primary
        setTitleColor(.white, for: .normal)
        titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        layer.cornerRadius = 12
        // Use layout constraints / content insets via titleEdgeInsets if you prefer
        // titleEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        addTarget(self, action: #selector(pressed), for: .touchUpInside)
    }

    @objc private func pressed() {
        // subtle press animation
        UIView.animate(withDuration: 0.12, animations: {
            self.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
        }, completion: { _ in
            UIView.animate(withDuration: 0.12) { self.transform = .identity }
        })
    }
}
