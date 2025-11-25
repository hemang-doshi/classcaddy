//
//  TagView.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//

import UIKit

class TagView: UIView {

    private let label = UILabel()

    init(text: String, bg: UIColor, fg: UIColor) {
        super.init(frame: .zero)
        label.text = text
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = fg
        label.translatesAutoresizingMaskIntoConstraints = false

        backgroundColor = bg.withAlphaComponent(0.15)
        layer.cornerRadius = 12
        translatesAutoresizingMaskIntoConstraints = false

        addSubview(label)

        // Center text perfectly and give padding
        NSLayoutConstraint.activate([
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.centerXAnchor.constraint(equalTo: centerXAnchor),

            // padding
            heightAnchor.constraint(equalToConstant: 24),
            widthAnchor.constraint(greaterThanOrEqualTo: label.widthAnchor, constant: 16)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
