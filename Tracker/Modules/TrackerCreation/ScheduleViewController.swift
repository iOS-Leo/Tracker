//
//  ScheduleViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 03.06.2026.
//

import UIKit

final class ScheduleViewController: UIViewController {
    
    // MARK: - Types
    
    private struct DayItem {
        let name: String
        let iosWeekday: Int
    }
    
    // MARK: - Properties
    
    weak var delegate: ScheduleViewControllerDelegate?
    private var selectedDays: [Int: Bool] = [:]
    
    private lazy var days: [DayItem] = [
        DayItem(name: Constants.Text.Days.monday, iosWeekday: 2),
        DayItem(name: Constants.Text.Days.tuesday, iosWeekday: 3),
        DayItem(name: Constants.Text.Days.wednesday, iosWeekday: 4),
        DayItem(name: Constants.Text.Days.thursday, iosWeekday: 5),
        DayItem(name: Constants.Text.Days.friday, iosWeekday: 6),
        DayItem(name: Constants.Text.Days.saturday, iosWeekday: 7),
        DayItem(name: Constants.Text.Days.sunday, iosWeekday: 1)
    ]
    
    // MARK: - UI Elements
    
    private let titleLabel = UIFactory.makeTitleLabel(text: Constants.Text.Labels.schedule)
    
    private let tableView: UITableView = {
        let table = UITableView()
        table.register(UITableViewCell.self, forCellReuseIdentifier: "dayCell")
        table.isScrollEnabled = false
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        table.layer.cornerRadius = 16
        table.clipsToBounds = true
        table.backgroundColor = UIColor(resource: .backgroundDay)
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    private lazy var doneButton = UIFactory.makePrimaryButton(title: Constants.Text.Buttons.done)
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
    }
    
    // MARK: - Private Methods
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    private func setupUI() {
        doneButton.addTarget(self, action: #selector(doneButtonTapped), for: .touchUpInside)
        
        view.addSubview(titleLabel)
        view.addSubview(tableView)
        view.addSubview(doneButton)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.heightAnchor.constraint(equalToConstant: 7 * 75),
            
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    @objc private func doneButtonTapped() {
        let activeDays = selectedDays
            .filter { $0.value }
            .map { days[$0.key].iosWeekday }
            .sorted()
        
        delegate?.didUpdateSchedule(selectedDays: activeDays)
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return days.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "dayCell", for: indexPath)
        
        cell.textLabel?.text = days[indexPath.row].name
        
        cell.backgroundColor = UIColor(resource: .backgroundDay)
        cell.selectionStyle = .none
        
        let switcher = UISwitch()
        switcher.tag = indexPath.row
        switcher.addTarget(self, action: #selector(switchChanged), for: .valueChanged)
        switcher.onTintColor = .blue
        cell.accessoryView = switcher
        switcher.isOn = selectedDays[indexPath.row] ?? false
        
        return cell
    }
    
    @objc private func switchChanged(_ sender: UISwitch) {
        selectedDays[sender.tag] = sender.isOn
    }
}

// MARK: - UITableViewDelegate

extension ScheduleViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 75
    }
}
