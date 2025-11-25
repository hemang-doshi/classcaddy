//
//  AddReminderViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//


import UIKit

/// Protocol used by other controllers (Calendar) to prefill AddReminderViewController.
protocol PrefillableAddReminder {
    func prefill(date: Date)
}

class AddReminderViewController: UIViewController, PrefillableAddReminder {

    // MARK: - UI

    private let titleField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Title"
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.returnKeyType = .done
        tf.autocapitalizationType = .sentences
        return tf
    }()

    private let dateButton: UIButton = {
        var cfg = UIButton.Configuration.plain()
        cfg.title = "Choose date & time"
        cfg.baseForegroundColor = .systemBlue
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
        let b = UIButton(configuration: cfg, primaryAction: nil)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.accessibilityIdentifier = "add_date_button"
        return b
    }()

    private let typeChipButton: UIButton = {
        var cfg = UIButton.Configuration.plain()
        cfg.title = "Type: Custom"
        cfg.baseForegroundColor = .label
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 10, bottom: 8, trailing: 10)
        let b = UIButton(configuration: cfg, primaryAction: nil)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.layer.cornerRadius = 12
        b.clipsToBounds = true
        b.accessibilityIdentifier = "add_type_button"
        return b
    }()

    private let notesField: UITextView = {
        let tv = UITextView()
        tv.layer.cornerRadius = 8
        tv.layer.borderWidth = 0.5
        tv.layer.borderColor = UIColor.systemGray4.cgColor
        tv.font = UIFont.systemFont(ofSize: 14)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.textContainerInset = UIEdgeInsets(top: 8, left: 6, bottom: 8, right: 6)
        return tv
    }()

    // MARK: - State

    /// Prefillable date (CalendarVC sets this).
    var selectedDate: Date? {
        didSet {
            if isViewLoaded, let d = selectedDate { applySelectedDateToButton(d) }
        }
    }

    private(set) var selectedType: ReminderType = .custom {
        didSet { updateTypeChip() }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary
        title = "Add Reminder"

        setupNav()
        setupUI()
        updateTypeChip()
        if let d = selectedDate { applySelectedDateToButton(d) }

        titleField.delegate = self

        // Observe the fallback notification in case the date picker posts instead of using the closure.
        NotificationCenter.default.addObserver(self, selector: #selector(handleDatePickerNotification(_:)), name: .DatePickerDidSelect, object: nil)

        print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] viewDidLoad")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] deinit")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if titleField.text?.isEmpty ?? true {
            titleField.becomeFirstResponder()
        }
        print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] viewDidAppear")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let d = selectedDate {
            applySelectedDateToButton(d)
        }
    }

    // MARK: - Prefill API

    func prefill(date: Date) {
        selectedDate = date
        if isViewLoaded { applySelectedDateToButton(date) }
    }

    // MARK: - Setup

    private func setupNav() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel,
                                                           target: self,
                                                           action: #selector(didTapCancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .save,
                                                            target: self,
                                                            action: #selector(didTapSave))
    }

    private func setupUI() {
        view.addSubview(titleField)
        view.addSubview(dateButton)
        view.addSubview(typeChipButton)
        view.addSubview(notesField)

        NSLayoutConstraint.activate([
            titleField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 18),
            titleField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            dateButton.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 12),
            dateButton.leadingAnchor.constraint(equalTo: titleField.leadingAnchor),

            typeChipButton.topAnchor.constraint(equalTo: dateButton.bottomAnchor, constant: 12),
            typeChipButton.leadingAnchor.constraint(equalTo: titleField.leadingAnchor),

            notesField.topAnchor.constraint(equalTo: typeChipButton.bottomAnchor, constant: 14),
            notesField.leadingAnchor.constraint(equalTo: titleField.leadingAnchor),
            notesField.trailingAnchor.constraint(equalTo: titleField.trailingAnchor),
            notesField.heightAnchor.constraint(equalToConstant: 120)
        ])

        dateButton.addTarget(self, action: #selector(didTapDate), for: .touchUpInside)
        typeChipButton.addTarget(self, action: #selector(didTapType), for: .touchUpInside)
    }

    // MARK: - Helpers

    /// Applies the given date to the button. Uses both UIButton.Configuration and setTitle fallback.
    private func applySelectedDateToButton(_ date: Date) {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        let title = formatter.string(from: date)

        if var cfg = dateButton.configuration {
            cfg.title = title
            dateButton.configuration = cfg
        } else {
            dateButton.setTitle(title, for: .normal)
        }

        DispatchQueue.main.async {
            self.dateButton.setNeedsLayout()
            self.dateButton.layoutIfNeeded()
            self.view.setNeedsLayout()
            self.view.layoutIfNeeded()
        }

        print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] applySelectedDateToButton -> \(title)")
    }

    private func updateTypeChip() {
        let title = "Type: \(selectedType.rawValue.capitalized)"
        var cfg = typeChipButton.configuration ?? UIButton.Configuration.plain()
        cfg.title = title

        switch selectedType {
        case .exam:
            cfg.baseBackgroundColor = UIColor.systemRed.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemRed
        case .quiz:
            cfg.baseBackgroundColor = UIColor.systemOrange.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemOrange
        case .event:
            cfg.baseBackgroundColor = UIColor.systemGreen.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemGreen
        case .birthday:
            cfg.baseBackgroundColor = UIColor.systemPink.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemPink
        case .deadline:
            cfg.baseBackgroundColor = UIColor.systemYellow.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemYellow
        case .custom:
            cfg.baseBackgroundColor = UIColor.systemGray6
            cfg.baseForegroundColor = .label
        case .classReminder:
            cfg.baseBackgroundColor = UIColor.systemPurple.withAlphaComponent(0.12)
            cfg.baseForegroundColor = UIColor.systemPurple
        @unknown default:
            cfg.baseBackgroundColor = UIColor.systemGray6
            cfg.baseForegroundColor = .label
        }

        typeChipButton.configuration = cfg
        typeChipButton.layer.cornerRadius = 12
    }

    // MARK: - Actions

    @objc private func didTapCancel() {
        if presentingViewController != nil {
            dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    @objc private func didTapSave() {
        guard let titleText = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !titleText.isEmpty else {
            let alert = UIAlertController(title: "Missing title", message: "Please enter a title for the reminder.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        let reminder = Reminder(
            id: UUID().uuidString,
            title: titleText,
            date: selectedDate ?? Date(),
            type: selectedType,
            notes: notesField.text,
            isCompleted: false
        )

        ReminderManager.shared.add(reminder: reminder)
        NotificationService.shared.scheduleNotification(for: reminder)

        NotificationCenter.default.post(name: .remindersUpdated, object: nil)

        if presentingViewController != nil {
            dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    /// Date selection handler invoked when the "Select" button in DatePickerViewController is tapped.
    /// Primary path: closure. Notification is fallback.
    @objc private func handleDateSelected(_ date: Date) {
        print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] handleDateSelected called with:", date)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.selectedDate = date
            self.applySelectedDateToButton(date)

            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            let title = formatter.string(from: date)
            self.dateButton.setTitle(title, for: .normal)
            self.dateButton.setNeedsLayout()
            self.dateButton.layoutIfNeeded()
            self.view.setNeedsLayout()
            self.view.layoutIfNeeded()
            print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] UI updated with date:", title)
        }
    }

    // Notification fallback handler
    @objc private func handleDatePickerNotification(_ note: Notification) {
        if let date = note.userInfo?["date"] as? Date {
            print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] received date via userInfo:", date)
            handleDateSelected(date)
            return
        }
        if let date = note.object as? Date {
            print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] received date via object:", date)
            handleDateSelected(date)
            return
        }
        print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] DatePicker notification received but no date found. note:", note)
    }

    @objc private func didTapDate() {
        let sb = UIStoryboard(name: "Main", bundle: nil)

        // Try to instantiate storyboard DatePicker. May return a UINavigationController or a DatePickerViewController directly.
        if let instantiated = tryInstantiateSafely(from: sb, identifier: StoryboardID.datePicker) {
            print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] instantiated ->", type(of: instantiated), instantiated)

            // If storyboard returned a nav controller whose root is DatePicker
            if let nav = instantiated as? UINavigationController,
               let root = nav.viewControllers.first as? DatePickerViewController {

                // If self is already embedded in a navigationController, push the root onto our navigation stack.
                if let existingNav = self.navigationController {
                    print("[AddReminderVC] pushing storyboard DatePicker root onto existing navigationController")
                    root.onDateSelected = { [weak self] date in
                        guard let self = self else { return }
                        self.handleDateSelected(date)
                    }
                    if let d = selectedDate { root.initialDate = d }
                    existingNav.pushViewController(root, animated: true)
                    return
                }

                // Otherwise, self is not inside a nav: present the nav modally (this is the fallback).
                print("[AddReminderVC] presenting storyboard UINavigationController modally")
                root.onDateSelected = { [weak self] date in
                    guard let self = self else { return }
                    self.handleDateSelected(date)
                }
                if let d = selectedDate { root.initialDate = d }
                nav.modalPresentationStyle = .pageSheet
                present(nav, animated: true)
                return
            }

            // If storyboard returned a DatePickerViewController directly
            if let dateVC = instantiated as? DatePickerViewController {
                print("[AddReminderVC \(Unmanaged.passUnretained(self).toOpaque())] presenting DatePickerViewController ->", dateVC)

                dateVC.onDateSelected = { [weak self] date in
                    guard let self = self else { return }
                    self.handleDateSelected(date)
                }
                if let d = selectedDate { dateVC.initialDate = d }

                // If we have a navigationController (we should, because AddReminder is presented as a nav root), push.
                if let existingNav = navigationController {
                    existingNav.pushViewController(dateVC, animated: true)
                } else {
                    // fallback: present modally
                    let nav = UINavigationController(rootViewController: dateVC)
                    nav.modalPresentationStyle = .pageSheet
                    present(nav, animated: true)
                }
                return
            }

            // If storyboard returned some other VC, push if possible, otherwise present.
            if let existingNav = navigationController {
                existingNav.pushViewController(instantiated, animated: true)
            } else {
                let nav = UINavigationController(rootViewController: instantiated)
                nav.modalPresentationStyle = .pageSheet
                present(nav, animated: true)
            }
            return
        }

        // Fallback: programmatic DatePickerViewController
        let dateVC = DatePickerViewController()
        dateVC.onDateSelected = { [weak self] date in
            guard let self = self else { return }
            self.handleDateSelected(date)
        }
        if let d = selectedDate { dateVC.initialDate = d }

        if let existingNav = navigationController {
            existingNav.pushViewController(dateVC, animated: true)
        } else {
            let nav = UINavigationController(rootViewController: dateVC)
            nav.modalPresentationStyle = .pageSheet
            present(nav, animated: true)
        }
    }

    @objc private func didTapType() {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        if let instantiated = tryInstantiateSafely(from: sb, identifier: StoryboardID.typeSelection) {
            if let nav = instantiated as? UINavigationController,
               let root = nav.viewControllers.first as? ReminderTypeSelectionViewController {
                root.onTypeSelected = { [weak self] type in self?.selectedType = type }
                // Present modally if we don't have an existing nav; otherwise push the root onto the existing nav.
                if let existingNav = self.navigationController {
                    existingNav.pushViewController(root, animated: true)
                } else {
                    nav.modalPresentationStyle = .pageSheet
                    present(nav, animated: true)
                }
                return
            }
            if let typeVC = instantiated as? ReminderTypeSelectionViewController {
                typeVC.onTypeSelected = { [weak self] type in self?.selectedType = type }
                if let existingNav = self.navigationController {
                    existingNav.pushViewController(typeVC, animated: true)
                } else {
                    let nav = UINavigationController(rootViewController: typeVC)
                    nav.modalPresentationStyle = .pageSheet
                    present(nav, animated: true)
                }
                return
            }
            if let existingNav = self.navigationController {
                existingNav.pushViewController(instantiated, animated: true)
            } else {
                let nav = UINavigationController(rootViewController: instantiated)
                nav.modalPresentationStyle = .pageSheet
                present(nav, animated: true)
            }
            return
        }
        presentTypeActionSheet()
    }

    // Present resilient action-sheet for selecting types
    private func presentTypeActionSheet() {
        let sheet = UIAlertController(title: "Select type", message: nil, preferredStyle: .actionSheet)
        let allTypes: [ReminderType] = [.exam, .quiz, .event, .birthday, .deadline, .custom, .classReminder]
        for t in allTypes {
            sheet.addAction(UIAlertAction(title: t.rawValue.capitalized, style: .default, handler: { [weak self] _ in
                self?.selectedType = t
            }))
        }
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let pop = sheet.popoverPresentationController {
            pop.sourceView = typeChipButton
            pop.sourceRect = typeChipButton.bounds
        }
        present(sheet, animated: true)
    }

    // Safe instantiate helper
    private func tryInstantiateSafely(from storyboard: UIStoryboard, identifier: String) -> UIViewController? {
        return storyboard.instantiateViewController(withIdentifier: identifier)
    }
}

// MARK: - UITextFieldDelegate
extension AddReminderViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
