//
//  SettingsViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import UIKit

class SettingsViewController: UIViewController {
    private let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary
        title = "Settings"
        setupUI()
    }

    private func setupUI() {
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        // Notifications
        let notifRow = settingRow(title: "Notifications", control: makeSwitch(isOn: true, action: #selector(toggleNotifications(_:))))
        stack.addArrangedSubview(notifRow)

        // Theme (system/dark)
        let themeRow = settingRow(title: "Use system appearance", control: makeSwitch(isOn: true, action: #selector(toggleTheme(_:))))
        stack.addArrangedSubview(themeRow)
    }

    private func settingRow(title: String, control: UIControl) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        let label = UILabel()
        label.text = title
        label.font = Theme.bodyFont()
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)
        container.addSubview(control)
        control.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            control.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            control.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            label.trailingAnchor.constraint(lessThanOrEqualTo: control.leadingAnchor, constant: -12),
            container.heightAnchor.constraint(equalToConstant: 48)
        ])
        return container
    }

    private func makeSwitch(isOn: Bool, action: Selector) -> UISwitch {
        let s = UISwitch()
        s.isOn = isOn
        s.addTarget(self, action: action, for: .valueChanged)
        return s
    }

    @objc private func toggleNotifications(_ s: UISwitch) {
        if s.isOn {
            NotificationService.shared.requestAuthorization { granted in
                DispatchQueue.main.async {
                    let a = UIAlertController(title: "Notifications", message: granted ? "Notifications enabled" : "Permission denied", preferredStyle: .alert)
                    a.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(a, animated: true)
                }
            }
        } else {
            // user turned off in-app toggle (we can't revoke system permission — just cancel scheduled)
            ReminderManager.shared.reminders.forEach { NotificationService.shared.cancelNotification(for: $0.id) }
        }
    }

    @objc private func toggleTheme(_ s: UISwitch) {
        // basic sample: let system decide (no persistent toggling here)
        let scene = UIApplication.shared.connectedScenes.first
        if let sd = scene as? UIWindowScene, let win = sd.keyWindow {
            win.overrideUserInterfaceStyle = s.isOn ? .unspecified : .dark
        }
    }
}
