//
//  ReminderDetailViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import UIKit

final class ReminderDetailViewController: UIViewController {

    var reminder: Reminder?

    private let container = CardView()
    private let titleLabel = UILabel()
    private let typeChip = UIButton(type: .system)
    private let dateLabel = UILabel()
    private let notesLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary
        setupNav()
        setupUI()
        bindModel()
    }

    private func setupNav() {
        title = "Reminder"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Edit", style: .plain, target: self, action: #selector(editTapped))
        let delete = UIBarButtonItem(barButtonSystemItem: .trash, target: self, action: #selector(deleteTapped))
        delete.tintColor = .systemRed
        navigationItem.leftBarButtonItem = delete
    }

    private func setupUI() {
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            container.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20)
        ])

        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        configureChipButton(typeChip)
        typeChip.isUserInteractionEnabled = false

        dateLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        dateLabel.textColor = Theme.mutedText
        dateLabel.translatesAutoresizingMaskIntoConstraints = false

        notesLabel.font = Theme.bodyFont()
        notesLabel.numberOfLines = 0
        notesLabel.translatesAutoresizingMaskIntoConstraints = false
        notesLabel.textColor = .label

        container.addSubview(titleLabel)
        container.addSubview(typeChip)
        container.addSubview(dateLabel)
        container.addSubview(notesLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: typeChip.leadingAnchor, constant: -8),

            typeChip.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            typeChip.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),

            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            dateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            dateLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),

            notesLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 12),
            notesLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            notesLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            notesLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])
    }

    private func configureChipButton(_ b: UIButton) {
        var cfg = UIButton.Configuration.plain()
        cfg.title = ""
        cfg.baseForegroundColor = .label
        cfg.background.cornerRadius = 10
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
        b.configuration = cfg
        b.translatesAutoresizingMaskIntoConstraints = false
        b.heightAnchor.constraint(equalToConstant: 36).isActive = true
        b.clipsToBounds = true
    }

    private func bindModel() {
        guard let r = reminder else {
            titleLabel.text = "—"
            setChip(title: "Unknown", color: Theme.chipBG, tint: .label)
            dateLabel.text = ""
            notesLabel.text = ""
            return
        }

        titleLabel.text = r.title
        dateLabel.text = DateFormatter.localizedString(from: r.date, dateStyle: .medium, timeStyle: .short)
        notesLabel.text = r.notes ?? "No additional notes."

        switch r.type {
        case .exam:
            setChip(title: "Exam", color: UIColor.systemRed.withAlphaComponent(0.12), tint: UIColor.systemRed)
        case .quiz:
            setChip(title: "Quiz", color: UIColor.systemOrange.withAlphaComponent(0.12), tint: UIColor.systemOrange)
        case .event:
            setChip(title: "Event", color: UIColor.systemGreen.withAlphaComponent(0.12), tint: UIColor.systemGreen)
        case .birthday:
            setChip(title: "Birthday", color: UIColor.systemPink.withAlphaComponent(0.12), tint: UIColor.systemPink)
        case .deadline:
            setChip(title: "Deadline", color: UIColor.systemYellow.withAlphaComponent(0.12), tint: UIColor.systemYellow)
        case .custom:
            setChip(title: "Custom", color: Theme.chipBG, tint: .label)
        case .classReminder:
            setChip(title: "Class", color: UIColor.systemPurple.withAlphaComponent(0.12), tint: UIColor.systemPurple)
        }
    }

    private func setChip(title: String, color: UIColor, tint: UIColor) {
        var cfg = typeChip.configuration ?? UIButton.Configuration.plain()
        cfg.title = title
        cfg.baseForegroundColor = tint
        cfg.background.backgroundColor = color
        typeChip.configuration = cfg
    }

    @objc private func editTapped() {
        guard let r = reminder else { return }
        let editVC = EditReminderViewController()
        editVC.reminder = r
        navigationController?.pushViewController(editVC, animated: true)
    }

    @objc private func deleteTapped() {
        guard let r = reminder else { return }
        let alert = UIAlertController(title: "Delete reminder?", message: "This will remove the reminder permanently.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: { _ in
            ReminderManager.shared.delete(id: r.id)
            NotificationService.shared.cancelNotification(for: r.id)
            NotificationCenter.default.post(name: .remindersUpdated, object: nil)
            if let nav = self.navigationController {
                nav.popViewController(animated: true)
            } else {
                self.dismiss(animated: true)
            }
        }))
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}
