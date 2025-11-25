//
//  EditReminderViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import UIKit

final class EditReminderViewController: UIViewController {

    // MARK: - Model
    // required for other controllers to set before pushing
    var reminder: Reminder!

    // MARK: - UI
    private let scroll = UIScrollView()
    private let stack = UIStackView()

    private let titleField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Title"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let typeChipButton: UIButton = {
        var cfg = UIButton.Configuration.plain()
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
        let b = UIButton(configuration: cfg, primaryAction: nil)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.heightAnchor.constraint(equalToConstant: 42).isActive = true
        return b
    }()

    private let dateButton: UIButton = {
        let b = UIButton(type: .system)
        b.contentHorizontalAlignment = .left
        b.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        b.backgroundColor = Theme.card
        b.layer.cornerRadius = 10
        b.translatesAutoresizingMaskIntoConstraints = false
        b.heightAnchor.constraint(equalToConstant: 48).isActive = true
        return b
    }()

    private var selectedType: ReminderType = .custom
    private var selectedDate: Date = Date()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary
        title = "Edit Reminder"
        setupNav()
        setupUI()
        populate()
    }

    private func setupNav() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .done, target: self, action: #selector(saveTapped))
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelTapped))
    }

    private func setupUI() {
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scroll)
        scroll.addSubview(stack)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -16),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -32)
        ])

        // add fields
        stack.addArrangedSubview(titleField)

        // type chip
        configureChipButton(typeChipButton)
        stack.addArrangedSubview(typeChipButton)

        // date
        stack.addArrangedSubview(dateButton)

        // actions
        typeChipButton.addTarget(self, action: #selector(typeTapped), for: .touchUpInside)
        dateButton.addTarget(self, action: #selector(dateTapped), for: .touchUpInside)
    }

    private func configureChipButton(_ b: UIButton) {
        var cfg = b.configuration ?? UIButton.Configuration.plain()
        cfg.title = ""
        cfg.baseForegroundColor = .label
        cfg.background.cornerRadius = 10
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
        b.configuration = cfg
    }

    private func populate() {
        // defensive unwrap
        guard let r = reminder else { return }

        titleField.text = r.title
        selectedType = r.type
        selectedDate = r.date
        updateTypeChipUI()
        updateDateUI()
    }

    private func updateTypeChipUI() {
        let title = selectedType.rawValue.capitalized
        var cfg = typeChipButton.configuration ?? UIButton.Configuration.plain()

        switch selectedType {
        case .exam:
            cfg.title = title
            cfg.background.backgroundColor = UIColor.systemRed.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemRed
        case .quiz:
            cfg.title = title
            cfg.background.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemOrange
        case .event:
            cfg.title = title
            cfg.background.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemGreen
        case .birthday:
            cfg.title = title
            cfg.background.backgroundColor = UIColor.systemPink.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemPink
        case .deadline:
            cfg.title = title
            cfg.background.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemYellow
        case .custom:
            cfg.title = title
            cfg.background.backgroundColor = Theme.chipBG
            cfg.baseForegroundColor = .label
        case .classReminder:
            cfg.title = "Class"
            cfg.background.backgroundColor = UIColor.systemPurple.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemPurple
        }

        typeChipButton.configuration = cfg
    }

    private func updateDateUI() {
        let t = DateFormatter.localizedString(from: selectedDate, dateStyle: .medium, timeStyle: .short)
        dateButton.setTitle("Date: \(t)", for: .normal)
    }

    // MARK: - Actions
    @objc private func typeTapped() {
        // programmatic selection VC with callback to update type
        let typeVC = ReminderTypeSelectionViewController()
        typeVC.onTypeSelected = { [weak self] type in
            guard let self = self else { return }
            self.selectedType = type
            self.updateTypeChipUI()
        }
        navigationController?.pushViewController(typeVC, animated: true)
    }

    @objc private func dateTapped() {
        let dp = DatePickerViewController()
        dp.onDateSelected = { [weak self] date in
            guard let self = self else { return }
            self.selectedDate = date
            self.updateDateUI()
        }
        navigationController?.pushViewController(dp, animated: true)
    }

    @objc private func cancelTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func saveTapped() {
        // validate
        guard var r = reminder else { return }
        guard let newTitle = titleField.text, !newTitle.trimmingCharacters(in: .whitespaces).isEmpty else {
            let a = UIAlertController(title: "Missing title", message: "Please add a title.", preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "OK", style: .default))
            present(a, animated: true)
            return
        }

        // apply changes
        r.title = newTitle
        r.type = selectedType
        r.date = selectedDate

        // persist
        ReminderManager.shared.update(r)

        // reschedule notification safely
        NotificationService.shared.cancelNotification(for: r.id)
        NotificationService.shared.scheduleNotification(for: r)

        NotificationCenter.default.post(name: .remindersUpdated, object: nil)

        navigationController?.popViewController(animated: true)
    }
}
