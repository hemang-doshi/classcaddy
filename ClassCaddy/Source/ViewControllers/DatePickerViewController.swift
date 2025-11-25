//
//  DatePickerViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//


import UIKit

final class DatePickerViewController: UIViewController {

    /// Callback set by the presenting VC (AddReminderViewController etc.)
    var onDateSelected: ((Date) -> Void)?

    /// Optional initial date
    var initialDate: Date?

    // MARK: UI

    private let picker: UIDatePicker = {
        let p = UIDatePicker()
        p.translatesAutoresizingMaskIntoConstraints = false
        p.datePickerMode = .dateAndTime
        p.minuteInterval = 5
        p.locale = Locale.current
        if #available(iOS 13.4, *) {
            p.preferredDatePickerStyle = .wheels
        }
        return p
    }()

    private lazy var selectButton: UIBarButtonItem = {
        UIBarButtonItem(title: "Select", style: .done, target: self, action: #selector(didTapSelect))
    }()

    private lazy var cancelButton: UIBarButtonItem = {
        UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(didTapCancel))
    }()

    private let helpLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = UIFont.systemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.text = "Tap Select to confirm the chosen date & time."
        return l
    }()

    // MARK: Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary
        title = "Choose date"

        // Prevent accidental interactive dismissal when presented modally
        if presentingViewController != nil || (navigationController?.presentingViewController != nil) {
            isModalInPresentation = true
        }

        setupNavItems()
        setupLayout()

        if let d = initialDate {
            picker.date = d
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isModalInPresentation = false
    }

    // MARK: UI Setup

    private func setupNavItems() {
        navigationItem.rightBarButtonItem = selectButton
        navigationItem.leftBarButtonItem = cancelButton
    }

    private func setupLayout() {
        view.addSubview(picker)
        view.addSubview(helpLabel)

        NSLayoutConstraint.activate([
            picker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            picker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            picker.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -10),

            helpLabel.topAnchor.constraint(equalTo: picker.bottomAnchor, constant: 12),
            helpLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            helpLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    // MARK: Actions

    @objc private func didTapCancel() {
        // If this VC is inside a nav controller that was presented modally and this VC is the nav root,
        // dismiss the nav. Otherwise, if we're pushed, pop. If presented directly, dismiss.
        if let nav = navigationController, nav.presentingViewController != nil {
            if nav.viewControllers.first == self {
                nav.dismiss(animated: true, completion: nil)
            } else {
                // We're not the root of the presented nav -> we were pushed. Pop back.
                navigationController?.popViewController(animated: true)
            }
            return
        }

        if presentingViewController != nil {
            dismiss(animated: true, completion: nil)
            return
        }

        navigationController?.popViewController(animated: true)
    }

    @objc private func didTapSelect() {
        let chosen = picker.date
        print("[DatePickerVC] didTapSelect chosen =", chosen)

        // If we're in a navigation controller that was presented modally...
        if let nav = navigationController, nav.presentingViewController != nil {
            if nav.viewControllers.first == self {
                // This nav was presented modally and this VC is the root -> dismiss the entire nav,
                // then invoke callbacks in completion (rare for your flow).
                nav.dismiss(animated: true) { [weak self] in
                    guard let self = self else { return }
                    print("[DatePickerVC] dismissed nav (root), invoking callbacks")
                    self.invokeDateCallbacks(chosen)
                }
            } else {
                // We're *inside* a presented nav but we were pushed (i.e. previous VC is AddReminder).
                // Pop to reveal the previous VC, then invoke callbacks after the pop animation finishes.
                navigationController?.popViewController(animated: true)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) { [weak self] in
                    guard let self = self else { return }
                    print("[DatePickerVC] popped inside presented nav, invoking callbacks")
                    self.invokeDateCallbacks(chosen)
                }
            }
            return
        }

        // If this VC was presented modally directly (not inside a nav)
        if presentingViewController != nil {
            dismiss(animated: true) { [weak self] in
                guard let self = self else { return }
                print("[DatePickerVC] dismissed modal (direct), invoking callbacks")
                self.invokeDateCallbacks(chosen)
            }
            return
        }

        // Otherwise, we're on a normal navigation stack (pushed) -> pop then invoke
        navigationController?.popViewController(animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) { [weak self] in
            guard let self = self else { return }
            print("[DatePickerVC] popped (normal stack), invoking callbacks")
            self.invokeDateCallbacks(chosen)
        }
    }

    // helper to centralize callbacks (closure + notification)
    private func invokeDateCallbacks(_ date: Date) {
        if let cb = onDateSelected {
            print("[DatePickerVC] invoking onDateSelected closure")
            cb(date)
        } else {
            print("[DatePickerVC] onDateSelected is nil")
        }

        NotificationCenter.default.post(name: .DatePickerDidSelect, object: nil, userInfo: ["date": date])
        print("[DatePickerVC] posted .DatePickerDidSelect (userInfo)")
    }
}
