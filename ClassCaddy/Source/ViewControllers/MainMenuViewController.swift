//
//  MainMenuViewController.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 24/11/25.
//

import UIKit

final class MainMenuViewController: UIViewController {
    // optional container view in storyboard
    @IBOutlet weak var contentContainerView: UIView?

    // current displayed child
    private var currentChild: UIViewController?

    // TopTabBar instance (icons-only, evenly spaced)
    private lazy var topTabBar: TopTabBar = {
        // now pass three icons: Dashboard, Calendar, Settings
        let tabs = [
            TopTabBar.Tab(imageSystemName: "house.fill"),
            TopTabBar.Tab(imageSystemName: "calendar"),
            TopTabBar.Tab(imageSystemName: "gearshape.fill")
        ]
        let t = TopTabBar(tabs: tabs)
        t.translatesAutoresizingMaskIntoConstraints = false
        t.onSelect = { [weak self] idx in
            guard let self = self else { return }
            switch idx {
            case 0:
                self.showNavController(withIdentifier: StoryboardID.dashboardNav)
            case 1:
                self.showNavController(withIdentifier: StoryboardID.calendarNav)
            case 2:
                self.showNavController(withIdentifier: StoryboardID.settingsNav)
            default:
                break
            }
        }
        return t
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        setupTopTabBar()
        fixContentContainerConstraints()

        // Show dashboard initially and mark selected icon.
        showNavController(withIdentifier: StoryboardID.dashboardNav)
        topTabBar.setSelectedIndex(0, animated: false)
    }

    private func setupTopTabBar() {
        view.addSubview(topTabBar)

        // Slightly reduced top margin to tighten spacing
        NSLayoutConstraint.activate([
            topTabBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            topTabBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            topTabBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            topTabBar.heightAnchor.constraint(equalToConstant: 56)
        ])

        // subtle background behind tab bar
        let bg = UIView()
        bg.translatesAutoresizingMaskIntoConstraints = false
        bg.backgroundColor = UIColor.systemGray6.withAlphaComponent(0.9)
        bg.layer.cornerRadius = 14
        view.insertSubview(bg, belowSubview: topTabBar)
        NSLayoutConstraint.activate([
            bg.topAnchor.constraint(equalTo: topTabBar.topAnchor, constant: -6),
            bg.leadingAnchor.constraint(equalTo: topTabBar.leadingAnchor, constant: -6),
            bg.trailingAnchor.constraint(equalTo: topTabBar.trailingAnchor, constant: 6),
            bg.bottomAnchor.constraint(equalTo: topTabBar.bottomAnchor, constant: 0)
        ])
        bg.layer.shadowColor = UIColor.black.cgColor
        bg.layer.shadowOpacity = 0.03
        bg.layer.shadowOffset = CGSize(width: 0, height: 6)
        bg.layer.shadowRadius = 10
    }

    // MARK: - Container constraint adjustments

    private func fixContentContainerConstraints() {
        if let container = contentContainerView {
            // remove existing top constraints that might pin to top of view
            let allConstraints = (view.constraints + container.constraints)
            for c in allConstraints {
                if (c.firstItem as? UIView) == container && c.firstAttribute == .top { c.isActive = false }
                if (c.secondItem as? UIView) == container && c.secondAttribute == .top { c.isActive = false }
            }
            container.translatesAutoresizingMaskIntoConstraints = false

            // Make the container sit directly under the TopTabBar with zero gap (tight)
            NSLayoutConstraint.activate([
                container.topAnchor.constraint(equalTo: topTabBar.bottomAnchor, constant: 0),
                container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                container.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
            return
        }
        // fallback handled in showNavController
    }

    // MARK: - Child nav swapping

    func showNavController(withIdentifier id: String) {
        // remove existing child
        if let child = currentChild {
            child.willMove(toParent: nil)
            child.view.removeFromSuperview()
            child.removeFromParent()
            currentChild = nil
        }

        let sb = UIStoryboard(name: "Main", bundle: nil)
        guard let nav = sb.instantiateViewController(withIdentifier: id) as? UINavigationController else {
            assertionFailure("Unable to instantiate nav with id: \(id)")
            return
        }

        addChild(nav)
        nav.view.translatesAutoresizingMaskIntoConstraints = false

        if let container = contentContainerView {
            container.addSubview(nav.view)
            NSLayoutConstraint.activate([
                nav.view.topAnchor.constraint(equalTo: container.topAnchor),
                nav.view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                nav.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                nav.view.trailingAnchor.constraint(equalTo: container.trailingAnchor)
            ])
        } else {
            view.insertSubview(nav.view, belowSubview: topTabBar)
            NSLayoutConstraint.activate([
                nav.view.topAnchor.constraint(equalTo: topTabBar.bottomAnchor, constant: 0),
                nav.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                nav.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                nav.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }

        nav.didMove(toParent: self)
        currentChild = nav
    }
}
