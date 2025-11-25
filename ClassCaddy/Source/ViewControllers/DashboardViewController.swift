//
//  DashboardViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import UIKit

final class DashboardViewController: UIViewController {

    // MARK: - UI

    private let scroll = UIScrollView()
    private let contentStack = UIStackView()

    // compact logo badge instead of plain text
    private let headerBadge: UIView = {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false

        let bg = UIView()
        bg.backgroundColor = Theme.accent
        bg.layer.cornerRadius = 18
        bg.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(bg)

        let label = UILabel()
        label.text = "ClassCaddy"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        bg.addSubview(label)

        NSLayoutConstraint.activate([
            bg.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            bg.topAnchor.constraint(equalTo: container.topAnchor),
            bg.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            bg.heightAnchor.constraint(equalToConstant: 36),

            label.leadingAnchor.constraint(equalTo: bg.leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: bg.trailingAnchor, constant: -12),
            label.centerYAnchor.constraint(equalTo: bg.centerYAnchor)
        ])

        return container
    }()

    private let miniCalendar = MiniCalendarView()

    private let upcomingHeaderLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        l.text = "Upcoming"
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    private let upcomingPlaceholder: UILabel = {
        let l = UILabel()
        l.text = "No upcoming reminders"
        l.font = UIFont.systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let upcomingTable = UITableView(frame: .zero, style: .plain)
    private var upcomingDataSource: UITableViewDiffableDataSource<Int, Reminder>!

    private let pastDueHeaderCard: CardView = {
        let c = CardView()
        c.translatesAutoresizingMaskIntoConstraints = false
        return c
    }()
    private let pastDueHeaderLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        l.text = "Past Due"
        l.textColor = .systemRed
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    private let pastDuePlaceholder: UILabel = {
        let l = UILabel()
        l.text = "No past due reminders"
        l.font = UIFont.systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let pastDueTable = UITableView(frame: .zero, style: .plain)
    private var pastDueDataSource: UITableViewDiffableDataSource<Int, Reminder>!

    private let quickAddButton: UIButton = {
        var cfg = UIButton.Configuration.filled()
        cfg.title = "＋"
        cfg.baseBackgroundColor = Theme.primary
        cfg.baseForegroundColor = .white
        cfg.cornerStyle = .capsule
        cfg.buttonSize = .large
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 20, bottom: 14, trailing: 20)
        let b = UIButton(configuration: cfg, primaryAction: nil)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary

        // Defensive: remove any leftover top-right add button from storyboard or legacy code
        navigationItem.rightBarButtonItem = nil

        // Make nav compact & remove hairline
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController?.navigationBar.shadowImage = UIImage()

        setupUI()
        setupTables()
        setupDataSources()
        registerNotifications()
        reloadLists()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup UI

    private func setupUI() {
        scroll.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 12
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scroll)
        scroll.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 8),
            contentStack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 12),
            contentStack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -12),
            // tighten bottom spacing so UI doesn't float
            contentStack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -8),
            contentStack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -24)
        ])

        // Header badge
        contentStack.addArrangedSubview(headerBadge)

        // Mini calendar
        miniCalendar.heightAnchor.constraint(equalToConstant: 110).isActive = true
        contentStack.addArrangedSubview(miniCalendar)

        // Upcoming header card
        let upcomingCard = CardView()
        upcomingCard.translatesAutoresizingMaskIntoConstraints = false
        upcomingCard.heightAnchor.constraint(equalToConstant: 48).isActive = true
        upcomingCard.addSubview(upcomingHeaderLabel)
        NSLayoutConstraint.activate([
            upcomingHeaderLabel.leadingAnchor.constraint(equalTo: upcomingCard.leadingAnchor, constant: 12),
            upcomingHeaderLabel.centerYAnchor.constraint(equalTo: upcomingCard.centerYAnchor)
        ])
        contentStack.addArrangedSubview(upcomingCard)

        // Upcoming table (auto-sized)
        upcomingTable.translatesAutoresizingMaskIntoConstraints = false
        upcomingTable.isScrollEnabled = false
        upcomingTable.tableFooterView = UIView()
        contentStack.addArrangedSubview(upcomingTable)
        upcomingTable.heightAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true

        // Past Due header card
        pastDueHeaderCard.addSubview(pastDueHeaderLabel)
        NSLayoutConstraint.activate([
            pastDueHeaderLabel.leadingAnchor.constraint(equalTo: pastDueHeaderCard.leadingAnchor, constant: 12),
            pastDueHeaderLabel.centerYAnchor.constraint(equalTo: pastDueHeaderCard.centerYAnchor)
        ])
        pastDueHeaderCard.heightAnchor.constraint(equalToConstant: 48).isActive = true
        contentStack.addArrangedSubview(pastDueHeaderCard)

        // Past due table
        pastDueTable.translatesAutoresizingMaskIntoConstraints = false
        pastDueTable.isScrollEnabled = false
        pastDueTable.tableFooterView = UIView()
        contentStack.addArrangedSubview(pastDueTable)
        pastDueTable.heightAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true

        // FAB
        view.addSubview(quickAddButton)
        NSLayoutConstraint.activate([
            quickAddButton.widthAnchor.constraint(equalToConstant: 64),
            quickAddButton.heightAnchor.constraint(equalToConstant: 64),
            quickAddButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            quickAddButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
        quickAddButton.layer.cornerRadius = 32
        quickAddButton.addTarget(self, action: #selector(didTapQuickAdd), for: .touchUpInside)

        // mini calendar tap -> full calendar
        miniCalendar.onTap = { [weak self] in
            guard let self = self else { return }
            let calendarVC = CalendarViewController()
            let nav = UINavigationController(rootViewController: calendarVC)
            nav.modalPresentationStyle = .pageSheet
            self.present(nav, animated: true)
        }
    }

    // MARK: - Tables & DataSource

    private func setupTables() {
        upcomingTable.register(ReminderCell.self, forCellReuseIdentifier: ReminderCell.reuseID)
        upcomingTable.delegate = self
        upcomingTable.separatorStyle = .none
        upcomingTable.backgroundColor = .clear

        pastDueTable.register(ReminderCell.self, forCellReuseIdentifier: ReminderCell.reuseID)
        pastDueTable.delegate = self
        pastDueTable.separatorStyle = .none
        pastDueTable.backgroundColor = .clear
    }

    private func setupDataSources() {
        upcomingDataSource = UITableViewDiffableDataSource(tableView: upcomingTable) { table, indexPath, reminder in
            let cell = table.dequeueReusableCell(withIdentifier: ReminderCell.reuseID, for: indexPath) as! ReminderCell
            cell.configure(with: reminder)
            cell.accessoryType = .detailButton
            return cell
        }

        pastDueDataSource = UITableViewDiffableDataSource(tableView: pastDueTable) { table, indexPath, reminder in
            let cell = table.dequeueReusableCell(withIdentifier: ReminderCell.reuseID, for: indexPath) as! ReminderCell
            cell.configure(with: reminder)
            cell.accessoryType = .detailButton
            return cell
        }
    }

    // MARK: - Data / Reload

    private func registerNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(reloadLists), name: .remindersUpdated, object: nil)
    }

    @objc private func reloadLists() {
        let now = Date()
        let all = ReminderManager.shared.reminders.sorted { $0.date < $1.date }

        // Upcoming: reminders in future (>= now) and not completed
        let upcoming = all.filter { $0.date >= now && !$0.isCompleted }

        // Past due: reminders in past (< now) and not completed
        let pastDue = all.filter { $0.date < now && !$0.isCompleted }

        // Apply upcoming snapshot (limit to 10)
        var uSnap = NSDiffableDataSourceSnapshot<Int, Reminder>()
        uSnap.appendSections([0])
        uSnap.appendItems(Array(upcoming.prefix(10)), toSection: 0)
        upcomingDataSource.apply(uSnap, animatingDifferences: true)

        // Apply past due snapshot
        var pSnap = NSDiffableDataSourceSnapshot<Int, Reminder>()
        pSnap.appendSections([0])
        pSnap.appendItems(pastDue, toSection: 0)
        pastDueDataSource.apply(pSnap, animatingDifferences: true)

        // Placeholders handling
        if upcoming.isEmpty {
            if upcomingPlaceholder.superview == nil {
                if let idx = contentStack.arrangedSubviews.firstIndex(of: upcomingTable) {
                    contentStack.insertArrangedSubview(upcomingPlaceholder, at: idx + 1)
                } else {
                    contentStack.addArrangedSubview(upcomingPlaceholder)
                }
            }
        } else {
            upcomingPlaceholder.removeFromSuperview()
        }

        if pastDue.isEmpty {
            if pastDuePlaceholder.superview == nil {
                if let idx = contentStack.arrangedSubviews.firstIndex(of: pastDueTable) {
                    contentStack.insertArrangedSubview(pastDuePlaceholder, at: idx + 1)
                } else {
                    contentStack.addArrangedSubview(pastDuePlaceholder)
                }
            }
        } else {
            pastDuePlaceholder.removeFromSuperview()
        }

        // Resize tables to fit content so outer scroll works
        upcomingTable.layoutIfNeeded()
        let upcomingHeight = upcomingTable.contentSize.height
        upcomingTable.constraints.filter { $0.firstAttribute == .height && $0.relation == .equal }.forEach { $0.isActive = false }
        upcomingTable.heightAnchor.constraint(equalToConstant: max(80, upcomingHeight)).isActive = true

        pastDueTable.layoutIfNeeded()
        let pastDueHeight = pastDueTable.contentSize.height
        pastDueTable.constraints.filter { $0.firstAttribute == .height && $0.relation == .equal }.forEach { $0.isActive = false }
        pastDueTable.heightAnchor.constraint(equalToConstant: max(80, pastDueHeight)).isActive = true
    }

    // MARK: - Actions

    @objc private func didTapQuickAdd() {
        // prefer storyboard nav if present
        let sb = UIStoryboard(name: "Main", bundle: nil)
        if let addNav = sb.instantiateViewController(withIdentifier: StoryboardID.addReminderNav) as? UINavigationController {
            addNav.modalPresentationStyle = .pageSheet
            present(addNav, animated: true)
            return
        }
        let add = AddReminderViewController()
        let nav = UINavigationController(rootViewController: add)
        nav.modalPresentationStyle = .pageSheet
        present(nav, animated: true)
    }
}

// MARK: - Table Delegate for both tables

extension DashboardViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, accessoryButtonTappedForRowWith indexPath: IndexPath) {
        guard let reminder = (tableView == upcomingTable ? upcomingDataSource?.itemIdentifier(for: indexPath) : pastDueDataSource?.itemIdentifier(for: indexPath)) else { return }
        let detail = ReminderDetailViewController()
        detail.reminder = reminder
        navigationController?.pushViewController(detail, animated: true)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let reminder = (tableView == upcomingTable ? upcomingDataSource?.itemIdentifier(for: indexPath) : pastDueDataSource?.itemIdentifier(for: indexPath)) else { return }
        let detail = ReminderDetailViewController()
        detail.reminder = reminder
        navigationController?.pushViewController(detail, animated: true)
    }

    // trailing swipe: Delete & Edit for both tables
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let dataSource = (tableView == upcomingTable) ? upcomingDataSource : pastDueDataSource
        guard let ds = dataSource, let reminder = ds.itemIdentifier(for: indexPath) else { return nil }

        let delete = UIContextualAction(style: .destructive, title: "Delete") { _, _, completion in
            ReminderManager.shared.delete(id: reminder.id)
            NotificationService.shared.cancelNotification(for: reminder.id)
            NotificationCenter.default.post(name: .remindersUpdated, object: nil)
            completion(true)
        }

        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            guard let self = self else { completion(true); return }
            let editVC = EditReminderViewController()
            editVC.reminder = reminder
            self.navigationController?.pushViewController(editVC, animated: true)
            completion(true)
        }
        edit.backgroundColor = Theme.primary

        return UISwipeActionsConfiguration(actions: [delete, edit])
    }

    // leading swipe: for upcoming -> toggle complete; for pastDue -> Mark as done
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let isUpcoming = (tableView == upcomingTable)
        let dataSource = isUpcoming ? upcomingDataSource : pastDueDataSource

        guard let ds = dataSource, var reminder = ds.itemIdentifier(for: indexPath) else { return nil }

        if isUpcoming {
            let title = reminder.isCompleted ? "Undo" : "Done"
            let toggle = UIContextualAction(style: .normal, title: title) { _, _, completion in
                reminder.isCompleted.toggle()
                ReminderManager.shared.update(reminder)
                NotificationCenter.default.post(name: .remindersUpdated, object: nil)
                completion(true)
            }
            toggle.backgroundColor = .systemGreen
            return UISwipeActionsConfiguration(actions: [toggle])
        } else {
            let mark = UIContextualAction(style: .normal, title: "Mark as done") { _, _, completion in
                reminder.isCompleted = true
                ReminderManager.shared.update(reminder)
                NotificationService.shared.cancelNotification(for: reminder.id)
                NotificationCenter.default.post(name: .remindersUpdated, object: nil)
                completion(true)
            }
            mark.backgroundColor = .systemGreen
            return UISwipeActionsConfiguration(actions: [mark])
        }
    }
}
