//
//  ReminderTypeSelectionViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//


import UIKit

final class ReminderTypeSelectionViewController: UIViewController {

    // If storyboard provides it, we'll use it. If not, create a programmatic table.
    @IBOutlet weak var tableView: UITableView?

    var onTypeSelected: ((ReminderType) -> Void)?

    private let allTypes: [ReminderType] = [
        .exam,
        .quiz,
        .event,
        .birthday,
        .deadline,
        .custom,
        .classReminder
    ]

    // Keep a reference to the programmatic table if created
    private var programmaticTableView: UITableView?

    // Ensure we only attempt to reparent once
    private var enforcedFullScreen = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Select Type"

        // If there is no outlet (nil), create programmatic table now
        if tableView == nil {
            createProgrammaticTable()
        }

        // Basic configuration if table exists now
        configureTable()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Enforce full-screen table after layout so frames/constraints are stable
        enforceFullScreenTableIfNeeded()
    }

    // MARK: - Creation & configuration

    private func createProgrammaticTable() {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.translatesAutoresizingMaskIntoConstraints = false
        programmaticTableView = tv
        tableView = tv
        view.addSubview(tv)
        NSLayoutConstraint.activate([
            tv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tv.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        // Debug
        print("[ReminderTypeSelectionVC] created programmatic table")
    }

    private func configureTable() {
        guard let tv = tableView else { return }
        tv.dataSource = self
        tv.delegate = self
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "TypeCell")
        tv.tableFooterView = UIView()
        tv.alwaysBounceVertical = false
        tv.separatorStyle = .singleLine
        tv.backgroundColor = .systemBackground
        // don't call reloadData here in case layout isn't ready; we'll do that in viewDidLayoutSubviews
    }

    // If storyboard provided a table but it sits inside some container/stack and appears small,
    // reparent it into self.view and pin to safe area so it fills the controller.
    private func enforceFullScreenTableIfNeeded() {
        // run only once
        guard !enforcedFullScreen else { return }
        enforcedFullScreen = true

        guard let tv = tableView else {
            print("[ReminderTypeSelectionVC] tableView is nil in enforceFullScreenTableIfNeeded()")
            return
        }

        // Debug info to help you see what's going on at runtime
        print("[ReminderTypeSelectionVC] tableView.superview:", String(describing: tv.superview))
        print("[ReminderTypeSelectionVC] tableView.frame (before):", tv.frame, "view.bounds:", view.bounds)

        // If the table's superview is not the controller's main view (or its frame is suspiciously small),
        // remove it and re-add to self.view, fully constrained.
        let frameLooksSmall = tv.frame.height > 0 && tv.frame.height < view.bounds.height * 0.5
        if tv.superview !== view || frameLooksSmall {
            // remove any existing constraints attached to the table so we can re-add fresh constraints
            tv.removeFromSuperview()
            tv.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(tv)
            NSLayoutConstraint.activate([
                tv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
                tv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                tv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                tv.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
            print("[ReminderTypeSelectionVC] reparented tableView into controller.view and pinned to safeArea")
        } else {
            print("[ReminderTypeSelectionVC] tableView already in place and large enough — no reparent needed")
        }

        // Finally, refresh data and layout
        tv.reloadData()
        tv.layoutIfNeeded()
        print("[ReminderTypeSelectionVC] tableView.frame (after):", tv.frame)
    }
}

// MARK: - UITableViewDataSource
extension ReminderTypeSelectionViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int { 1 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return allTypes.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let type = allTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "TypeCell", for: indexPath)

        var cfg = cell.defaultContentConfiguration()
        cfg.text = type.rawValue.capitalized
        cell.contentConfiguration = cfg

        return cell
    }
}

// MARK: - UITableViewDelegate
extension ReminderTypeSelectionViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let type = allTypes[indexPath.row]
        onTypeSelected?(type)

        // FIX: only dismiss the modal nav if this controller is the root of that nav.
        // If the selection VC was pushed onto the same nav, we should pop instead of dismissing the whole nav.
        if let nav = navigationController, nav.presentingViewController != nil, nav.viewControllers.first == self {
            // This controller is the root of a nav that was presented modally -> dismiss the entire nav.
            nav.dismiss(animated: true)
            return
        }

        // Otherwise (pushed or not root), simply pop
        navigationController?.popViewController(animated: true)
    }
}
