//
//  ReminderCell.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//

import UIKit

class ReminderCell: UITableViewCell {

    static let reuseID = "ReminderCell"

    private let titleLabel = UILabel()
    private let dateLabel = UILabel()
    private var tagView: TagView?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        tagView?.removeFromSuperview()
        tagView = nil
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear

        let card = UIView()
        card.backgroundColor = UIColor.white
        card.layer.cornerRadius = 12
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.05
        card.layer.shadowOffset = CGSize(width: 0, height: 2)
        card.layer.shadowRadius = 6
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])

        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        dateLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        dateLabel.textColor = .secondaryLabel
        dateLabel.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(titleLabel)
        card.addSubview(dateLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -12),

            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            dateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            dateLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12)
        ])
    }

    func configure(with reminder: Reminder) {

        titleLabel.text = reminder.title

        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yy, h:mm a"
        dateLabel.text = formatter.string(from: reminder.date)

        // Remove old tag
        tagView?.removeFromSuperview()

        // Create new tag per type
        let tag: TagView
        switch reminder.type {
        case .exam:
            tag = TagView(text: "Exam", bg: .systemRed, fg: .systemRed)
        case .quiz:
            tag = TagView(text: "Quiz", bg: .systemOrange, fg: .systemOrange)
        case .event:
            tag = TagView(text: "Event", bg: .systemGreen, fg: .systemGreen)
        case .deadline:
            tag = TagView(text: "Deadline", bg: .systemBlue, fg: .systemBlue)
        case .birthday:
            tag = TagView(text: "Birthday", bg: .systemPink, fg: .systemPink)
        case .custom:
            tag = TagView(text: "Custom", bg: .gray, fg: .gray)
        case .classReminder:
            tag = TagView(text: "Class", bg: .systemPurple, fg: .systemPurple)
        }

        tagView = tag
        tag.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(tag)

        NSLayoutConstraint.activate([
            tag.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            tag.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -48)
        ])
    }
}
