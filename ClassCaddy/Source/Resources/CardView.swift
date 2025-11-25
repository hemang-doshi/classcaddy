//
//  CardView.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//

import UIKit

class CardView: UIView {
    override init(frame: CGRect) { super.init(frame: frame); common() }
    required init?(coder: NSCoder) { super.init(coder: coder); common() }

    private func common() {
        backgroundColor = Theme.card
        layer.cornerRadius = 14
        layer.masksToBounds = false
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.04
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 6)
    }
}
