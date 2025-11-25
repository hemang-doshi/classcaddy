//
//  RemindersListViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import UIKit

class RemindersListViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var dataSource: UITableViewDiffableDataSource<Int, Reminder>!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary
        title = "Reminders"
        setupTable()
        setupDataSource()
        NotificationCenter.default.addObserver(self, selector: #selector(reload), name: .remindersUpdated, object: nil)
        reload()
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        tableView.register(ReminderCell.self, forCellReuseIdentifier: ReminderCell.reuseID)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 88
        tableView.separatorStyle = .none

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        tableView.delegate = self
    }

    private func setupDataSource() {
        dataSource = UITableViewDiffableDataSource(tableView: tableView) { tableView, indexPath, reminder in
            let cell = tableView.dequeueReusableCell(withIdentifier: ReminderCell.reuseID, for: indexPath) as! ReminderCell
            cell.configure(with: reminder)
            cell.accessoryType = .detailButton
            return cell
        }
    }

    @objc private func reload() {
        var snap = NSDiffableDataSourceSnapshot<Int, Reminder>()
        snap.appendSections([0])
        snap.appendItems(ReminderManager.shared.reminders.sorted { $0.date < $1.date }, toSection: 0)
        dataSource.apply(snap, animatingDifferences: true)
    }
}

extension RemindersListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, accessoryButtonTappedForRowWith indexPath: IndexPath) {
        guard let reminder = dataSource.itemIdentifier(for: indexPath) else { return }
        openEdit(for: reminder)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let reminder = dataSource.itemIdentifier(for: indexPath) else { return }
        openDetail(for: reminder)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard let reminder = dataSource.itemIdentifier(for: indexPath) else { return nil }

        let delete = UIContextualAction(style: .destructive, title: "Delete") { _, _, completion in
            ReminderManager.shared.delete(id: reminder.id)
            NotificationService.shared.cancelNotification(for: reminder.id)
            NotificationCenter.default.post(name: .remindersUpdated, object: nil)
            completion(true)
        }

        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            self?.openEdit(for: reminder)
            completion(true)
        }
        edit.backgroundColor = Theme.primary

        return UISwipeActionsConfiguration(actions: [delete, edit])
    }

    private func openDetail(for reminder: Reminder) {
        let detailVC = ReminderDetailViewController()
        detailVC.reminder = reminder
        navigationController?.pushViewController(detailVC, animated: true)
    }

    private func openEdit(for reminder: Reminder) {
        let editVC = EditReminderViewController()
        editVC.reminder = reminder
        navigationController?.pushViewController(editVC, animated: true)
    }
}
