//
//  CalendarViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//


import UIKit

final class CalendarViewController: UIViewController {

    private enum Section { case main }

    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, Date>!

    private var calendar = Calendar.current
    private var currentMonthStart: Date = Date()
    var selectedDate: Date? {
        didSet {
            if isViewLoaded {
                highlightSelectedDate()
                refreshListForSelectedOrMonth()
            }
        }
    }

    // small list under calendar
    private let listTable = UITableView(frame: .zero, style: .insetGrouped)
    private var listData: [Reminder] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.bgPrimary
        title = "Calendar"
        calendar.locale = Locale.current
        currentMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: Date())) ?? Date()
        configureCollectionView()
        configureListTable()
        configureDataSource()
        reloadData()
        configureToolbar()
    }

    private func configureToolbar() {
        let prev = UIBarButtonItem(image: UIImage(systemName: "chevron.left"), style: .plain, target: self, action: #selector(prevMonth))
        let next = UIBarButtonItem(image: UIImage(systemName: "chevron.right"), style: .plain, target: self, action: #selector(nextMonth))
        navigationItem.rightBarButtonItems = [next, prev]
    }

    @objc private func prevMonth() {
        guard let prev = calendar.date(byAdding: .month, value: -1, to: currentMonthStart) else { return }
        currentMonthStart = prev
        reloadData(animated: true)
    }
    @objc private func nextMonth() {
        guard let next = calendar.date(byAdding: .month, value: 1, to: currentMonthStart) else { return }
        currentMonthStart = next
        reloadData(animated: true)
    }

    private func configureCollectionView() {
        let layout = createLayout()
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            collectionView.heightAnchor.constraint(equalToConstant: 260)
        ])
        collectionView.register(CalendarDayCell.self, forCellWithReuseIdentifier: CalendarDayCell.reuseID)
        collectionView.register(WeekdayHeaderView.self,
                                forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                                withReuseIdentifier: WeekdayHeaderView.reuseID)
        collectionView.delegate = self
    }

    private func createLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0 / 7.0), heightDimension: .absolute(48))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        item.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4)

        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(56))
        let subitems: [NSCollectionLayoutItem] = Array(repeating: item, count: 7)
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: subitems)
        group.interItemSpacing = .fixed(4)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 6
        section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 6, bottom: 8, trailing: 6)

        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(28))
        let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
        section.boundarySupplementaryItems = [header]

        let config = UICollectionViewCompositionalLayoutConfiguration()
        config.interSectionSpacing = 12
        return UICollectionViewCompositionalLayout(section: section, configuration: config)
    }

    private func configureListTable() {
        listTable.translatesAutoresizingMaskIntoConstraints = false
        listTable.delegate = self
        listTable.dataSource = self
        listTable.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        listTable.rowHeight = UITableView.automaticDimension
        listTable.estimatedRowHeight = 60
        listTable.tableFooterView = UIView()
        listTable.backgroundColor = .clear
        view.addSubview(listTable)
        NSLayoutConstraint.activate([
            listTable.topAnchor.constraint(equalTo: collectionView.bottomAnchor, constant: 12),
            listTable.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            listTable.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            listTable.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -12)
        ])
    }

    private func configureDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Section, Date>(collectionView: collectionView, cellProvider: { (cv, idxPath, date) -> UICollectionViewCell? in
            guard let cell = cv.dequeueReusableCell(withReuseIdentifier: CalendarDayCell.reuseID, for: idxPath) as? CalendarDayCell else { return nil }
            let isInCurrentMonth = self.calendar.isDate(date, equalTo: self.currentMonthStart, toGranularity: .month)
            let hasReminder = ReminderManager.shared.reminders.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: date) })
            cell.configure(with: date, isInCurrentMonth: isInCurrentMonth, hasReminder: hasReminder)
            if let selected = self.selectedDate, Calendar.current.isDate(selected, inSameDayAs: date) {
                cell.setSelected(true, animated: false)
            } else {
                cell.setSelected(false, animated: false)
            }
            return cell
        })

        dataSource.supplementaryViewProvider = { [weak self] (collectionView, kind, indexPath) in
            guard kind == UICollectionView.elementKindSectionHeader else { return nil }
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: WeekdayHeaderView.reuseID, for: indexPath) as! WeekdayHeaderView
            header.configureSymbols(using: self?.calendar ?? Calendar.current)
            return header
        }
    }

    private func reloadData(animated: Bool = false) {
        var vals: [Date] = []
        guard let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonthStart)) else { return }
        let weekdayOfFirst = calendar.component(.weekday, from: firstOfMonth)
        let firstWeekdayIndex = (weekdayOfFirst - calendar.firstWeekday + 7) % 7
        let leading = firstWeekdayIndex
        let gridStart = calendar.date(byAdding: .day, value: -leading, to: firstOfMonth)!
        let totalCells = 6 * 7
        for i in 0..<totalCells {
            if let d = calendar.date(byAdding: .day, value: i, to: gridStart) {
                vals.append(d)
            }
        }
        var snap = NSDiffableDataSourceSnapshot<Section, Date>()
        snap.appendSections([.main])
        snap.appendItems(vals, toSection: .main)
        dataSource.apply(snap, animatingDifferences: animated)

        highlightSelectedDate()
        refreshListForSelectedOrMonth()
    }

    private func highlightSelectedDate() {
        guard let sel = selectedDate else {
            collectionView.indexPathsForSelectedItems?.forEach { collectionView.deselectItem(at: $0, animated: true) }
            return
        }
        if let idx = dataSource.indexPath(for: sel) {
            collectionView.selectItem(at: idx, animated: true, scrollPosition: .centeredVertically)
            if let cell = collectionView.cellForItem(at: idx) as? CalendarDayCell {
                cell.bounceSelection()
            }
        }
    }

    private func refreshListForSelectedOrMonth() {
        if let sel = selectedDate {
            listData = ReminderManager.shared.reminders.filter { calendar.isDate($0.date, inSameDayAs: sel) }
        } else {
            let comps = calendar.dateComponents([.year, .month], from: currentMonthStart)
            guard let monthStart = calendar.date(from: comps) else {
                listData = []
                listTable.reloadData()
                return
            }
            var compsEnd = comps
            compsEnd.month = (compsEnd.month ?? 0) + 1
            let monthEnd = calendar.date(from: compsEnd) ?? calendar.date(byAdding: .month, value: 1, to: monthStart)!
            listData = ReminderManager.shared.reminders.filter { $0.date >= monthStart && $0.date < monthEnd }
        }
        listData.sort { $0.date < $1.date }
        listTable.reloadData()
    }
}

// MARK: - UICollectionViewDelegate
extension CalendarViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let date = dataSource.itemIdentifier(for: indexPath) else { return }
        selectedDate = date

        // If reminders exist on that date, attempt to push the reminders list controller defined in storyboard.
        let has = ReminderManager.shared.reminders.contains(where: { calendar.isDate($0.date, inSameDayAs: date) })
        if has {
            if let listVC = tryInstantiateRemindersList() {
                navigationController?.pushViewController(listVC, animated: true)
            } else {
                // fallback: just show the list in the lower table (already updated).
            }
        } else {
            // Present add flow prefilled
            let sb = UIStoryboard(name: "Main", bundle: nil)
            if let addNav = sb.instantiateViewController(withIdentifier: StoryboardID.addReminderNav) as? UINavigationController,
               let addVC = addNav.viewControllers.first as? AddReminderViewController {
                addVC.selectedDate = date
                addNav.modalPresentationStyle = .pageSheet
                present(addNav, animated: true)
                return
            }
            let add = AddReminderViewController()
            add.selectedDate = date
            let nav = UINavigationController(rootViewController: add)
            nav.modalPresentationStyle = .pageSheet
            present(nav, animated: true)
        }
    }

    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) as? CalendarDayCell {
            cell.setSelected(false, animated: true)
        }
    }
}

// MARK: - Try instantiate helper
private extension CalendarViewController {
    func tryInstantiateRemindersList() -> UIViewController? {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        if let vc = tryInstantiateIfExists(from: sb, identifier: StoryboardID.remindersList) {
            return vc
        }
        return nil
    }

    // Safe instantiate wrapper: returns the instantiated VC only if storyboard contains the identifier.
    func tryInstantiateIfExists(from storyboard: UIStoryboard, identifier: String) -> UIViewController? {
        let vc = storyboard.instantiateViewController(withIdentifier: identifier)
        if let typed = vc as? RemindersListViewController {
            return typed
        }
        return vc
    }
}

// MARK: - Day Cell & Header (unchanged logic)
private class CalendarDayCell: UICollectionViewCell {
    static let reuseID = "CalendarDayCell"

    private let label = UILabel()
    private let dot = UIView()
    private let bgView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(bgView)
        bgView.translatesAutoresizingMaskIntoConstraints = false
        bgView.layer.cornerRadius = 8
        bgView.clipsToBounds = true

        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .center

        dot.translatesAutoresizingMaskIntoConstraints = false
        dot.layer.cornerRadius = 3
        dot.backgroundColor = Theme.accent
        dot.isHidden = true

        bgView.addSubview(label)
        bgView.addSubview(dot)

        NSLayoutConstraint.activate([
            bgView.topAnchor.constraint(equalTo: contentView.topAnchor),
            bgView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            bgView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            bgView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),

            label.centerXAnchor.constraint(equalTo: bgView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: bgView.centerYAnchor, constant: -6),

            dot.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 6),
            dot.widthAnchor.constraint(equalToConstant: 6),
            dot.heightAnchor.constraint(equalToConstant: 6),
            dot.centerXAnchor.constraint(equalTo: bgView.centerXAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with date: Date, isInCurrentMonth: Bool, hasReminder: Bool) {
        label.text = "\(Calendar.current.component(.day, from: date))"
        label.textColor = isInCurrentMonth ? .label : .secondaryLabel
        dot.isHidden = !hasReminder
        bgView.backgroundColor = isInCurrentMonth ? Theme.card : UIColor.clear
    }

    func setSelected(_ selected: Bool, animated: Bool) {
        let targetBG = selected ? Theme.accent.withAlphaComponent(0.14) : (traitCollection.userInterfaceStyle == .dark ? UIColor.systemGray6 : Theme.card)
        let targetText = selected ? UIColor.white : .label
        if animated {
            UIView.animate(withDuration: 0.22) {
                self.bgView.backgroundColor = targetBG
                self.label.textColor = targetText
                self.transform = selected ? CGAffineTransform(scaleX: 1.02, y: 1.02) : .identity
            }
        } else {
            bgView.backgroundColor = targetBG
            label.textColor = targetText
            transform = selected ? CGAffineTransform(scaleX: 1.02, y: 1.02) : .identity
        }
    }

    func bounceSelection() {
        UIView.animate(withDuration: 0.12,
                       animations: { self.transform = CGAffineTransform(scaleX: 1.06, y: 1.06) },
                       completion: { _ in
                           UIView.animate(withDuration: 0.12) { self.transform = .identity }
                       })
    }
}

private class WeekdayHeaderView: UICollectionReusableView {
    static let reuseID = "WeekdayHeaderView"
    private var stack: UIStackView!

    override init(frame: CGRect) {
        super.init(frame: frame)
        stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        configureSymbols(using: Calendar.current)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configureSymbols(using cal: Calendar) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let symbols = cal.veryShortWeekdaySymbols
        for s in symbols {
            let l = UILabel()
            l.text = s
            l.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
            l.textAlignment = .center
            l.textColor = .secondaryLabel
            stack.addArrangedSubview(l)
        }
    }
}

// MARK: - Table datasource/delegate for list below calendar
extension CalendarViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { listData.count }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { UITableView.automaticDimension }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let r = listData[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var cfg = cell.defaultContentConfiguration()
        cfg.text = r.title
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .short
        cfg.secondaryText = df.string(from: r.date)
        cell.contentConfiguration = cfg
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let reminder = listData[indexPath.row]
        if let detail = tryInstantiateReminderDetail(for: reminder) {
            navigationController?.pushViewController(detail, animated: true)
            return
        }
        let alert = UIAlertController(title: reminder.title, message: "At \(DateFormatter.localizedString(from: reminder.date, dateStyle: .short, timeStyle: .short))\nType: \(reminder.type.rawValue.capitalized)", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func tryInstantiateReminderDetail(for reminder: Reminder) -> UIViewController? {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        if let vc = tryInstantiateIfExists(from: sb, identifier: StoryboardID.reminderDetail) as? ReminderDetailViewController {
            vc.reminder = reminder
            return vc
        }
        return nil
    }
}
