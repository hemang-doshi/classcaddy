//
//  MiniCalendarView.swift
//  ClassCaddy
//
//  Created by Hemang Doshi on 25/11/25.
//

import UIKit

final class MiniCalendarView: UIView {
    var onTap: (() -> Void)?

    private let monthLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        l.translatesAutoresizingMaskIntoConstraints = false
        l.textAlignment = .center
        return l
    }()

    // horizontal scroll container
    private let weekScroll = UIScrollView()
    private let weekStack: UIStackView = {
        let s = UIStackView()
        s.axis = .horizontal
        s.distribution = .fill
        s.spacing = 8
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private let container = CardView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        common()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        common()
    }

    private func common() {
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 12
        backgroundColor = .clear

        addSubview(container)
        container.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: topAnchor),
            container.leadingAnchor.constraint(equalTo: leadingAnchor),
            container.trailingAnchor.constraint(equalTo: trailingAnchor),
            container.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        container.addSubview(monthLabel)
        container.addSubview(weekScroll)

        weekScroll.translatesAutoresizingMaskIntoConstraints = false
        weekScroll.showsHorizontalScrollIndicator = false
        weekScroll.addSubview(weekStack)

        NSLayoutConstraint.activate([
            monthLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            monthLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),

            weekScroll.topAnchor.constraint(equalTo: monthLabel.bottomAnchor, constant: 8),
            weekScroll.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            weekScroll.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
            weekScroll.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),
            weekScroll.heightAnchor.constraint(equalToConstant: 54),

            weekStack.topAnchor.constraint(equalTo: weekScroll.topAnchor),
            weekStack.leadingAnchor.constraint(equalTo: weekScroll.leadingAnchor),
            weekStack.trailingAnchor.constraint(equalTo: weekScroll.trailingAnchor),
            weekStack.bottomAnchor.constraint(equalTo: weekScroll.bottomAnchor),
            weekStack.heightAnchor.constraint(equalTo: weekScroll.heightAnchor)
        ])

        setupWeekButtons()
        let tap = UITapGestureRecognizer(target: self, action: #selector(tapped))
        addGestureRecognizer(tap)
        updateMonth()
    }

    private func setupWeekButtons() {
        weekStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let calendar = Calendar.current
        let today = Date()

        // compute start of the currently visible week (we'll show 3 weeks: previous, current, next)
        guard let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start else { return }

        // show previous week, current week, next week => 21 days total
        for w in -1...1 {
            let base = calendar.date(byAdding: .weekOfYear, value: w, to: startOfWeek) ?? startOfWeek
            for i in 0..<7 {
                let day = calendar.date(byAdding: .day, value: i, to: base) ?? base
                let btn = makeDayView(day: day, isToday: calendar.isDate(day, inSameDayAs: today))
                weekStack.addArrangedSubview(btn)
            }
        }
        // ensure content size allows scrolling: set layout if needed
        layoutIfNeeded()
    }

    private func makeDayView(day: Date, isToday: Bool) -> UIView {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.widthAnchor.constraint(equalToConstant: 56).isActive = true

        let lblDay = UILabel()
        lblDay.text = "\(Calendar.current.component(.day, from: day))"
        lblDay.font = UIFont.systemFont(ofSize: 14, weight: isToday ? .semibold : .regular)
        lblDay.textAlignment = .center
        lblDay.translatesAutoresizingMaskIntoConstraints = false

        let lblWeekday = UILabel()
        let weekdayIndex = Calendar.current.component(.weekday, from: day) - 1
        lblWeekday.text = Calendar.current.veryShortWeekdaySymbols[weekdayIndex]
        lblWeekday.font = UIFont.systemFont(ofSize: 10)
        lblWeekday.textAlignment = .center
        lblWeekday.translatesAutoresizingMaskIntoConstraints = false
        lblWeekday.textColor = Theme.mutedText

        v.addSubview(lblDay)
        v.addSubview(lblWeekday)

        NSLayoutConstraint.activate([
            lblDay.centerXAnchor.constraint(equalTo: v.centerXAnchor),
            lblDay.topAnchor.constraint(equalTo: v.topAnchor, constant: 6),
            lblWeekday.centerXAnchor.constraint(equalTo: v.centerXAnchor),
            lblWeekday.topAnchor.constraint(equalTo: lblDay.bottomAnchor, constant: 2),
            lblWeekday.bottomAnchor.constraint(equalTo: v.bottomAnchor, constant: -6)
        ])

        if isToday {
            v.backgroundColor = Theme.accent.withAlphaComponent(0.08)
            v.layer.cornerRadius = 8
        }

        return v
    }

    private func updateMonth() {
        let df = DateFormatter()
        df.dateFormat = "LLLL yyyy"
        monthLabel.text = df.string(from: Date())
    }

    @objc private func tapped() {
        onTap?()
    }
}
