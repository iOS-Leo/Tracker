//
//  NewHabitViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 02.06.2026.
//

import UIKit

final class NewHabitViewController: BaseTrackerViewController, ScheduleViewControllerDelegate {
    
    // MARK: - Properties
    private let collectionController = TrackerCollectionController()
    
    init(service: TrackerServiceProtocol) {
        super.init(service: service, categoryViewModel: CategorySelectionViewModel())
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTableView(dataSource: self, delegate: self)
        setupCollectionController(collectionController: collectionController)
        
        setupTitleAndData()
        setupDaysCountLabel()
        setupConstraints()
        
        validateForm()
    }
    
    override func additionalValidation() -> Bool {
        !selectedDays.isEmpty
    }
    
    // MARK: - Actions
    override func getSchedule() -> [Int] {
        return selectedDays
    }
    
    override func isHabit() -> Bool {
        return true
    }
    
    // MARK: - ScheduleViewControllerDelegate
    func didUpdateSchedule(selectedDays: [Int]) {
        self.selectedDays = selectedDays
        tableView.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .none)
        validateForm()
    }
    
    // MARK: - Private Methods
    
    private func setupTitleAndData() {
        if let tracker = trackerToEdit {
            titleLabel.text = Constants.Text.Titles.editHabit
            nameTextField.text = tracker.title
            selectedEmoji = tracker.emoji
            selectedColor = tracker.color
            selectedDays = tracker.schedule
            
            updateDaysCountLabel()
            tableView.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .none)
        } else {
            titleLabel.text = Constants.Text.Titles.newHabit
        }
    }
    
    private func setupConstraints() {
        let topAnchor: NSLayoutYAxisAnchor = (trackerToEdit != nil)
            ? daysCountLabel.bottomAnchor
            : titleLabel.bottomAnchor
        
        NSLayoutConstraint.activate([
            daysCountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            daysCountLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            inputStackView.topAnchor.constraint(equalTo: topAnchor, constant: 38),
            
            tableView.topAnchor.constraint(equalTo: inputStackView.bottomAnchor, constant: 24),
        ])
    }
    
    private var scheduleDisplayText: String {
        if selectedDays.count == 7 {
            return Constants.Text.Labels.everyDay
        }
        
        guard !selectedDays.isEmpty else { return "" }
        
        let dayOrder = [2, 3, 4, 5, 6, 7, 1]
        
        let dayMapping: [Int: String] = [
            1: Constants.Text.Days.sunShort,
            2: Constants.Text.Days.monShort,
            3: Constants.Text.Days.tueShort,
            4: Constants.Text.Days.wedShort,
            5: Constants.Text.Days.thuShort,
            6: Constants.Text.Days.friShort,
            7: Constants.Text.Days.satShort
        ]
        
        let sortedDays = selectedDays.sorted { d1, d2 in
            let i1 = dayOrder.firstIndex(of: d1) ?? dayOrder.count
            let i2 = dayOrder.firstIndex(of: d2) ?? dayOrder.count
            return i1 < i2
        }
        
        return sortedDays.compactMap { dayMapping[$0] }.joined(separator: ", ")
    }

}

// MARK: - UITableViewDataSource, UITableViewDelegate
extension NewHabitViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        cell.backgroundColor = UIColor(resource: .backgroundDay)
        cell.accessoryType = .disclosureIndicator
        
        if indexPath.row == tableView.numberOfRows(inSection: indexPath.section) - 1 {
            cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
        }
        
        if indexPath.row == 0 {
            cell.textLabel?.text = Constants.Text.Titles.category
            cell.detailTextLabel?.text = categoryViewModel.categoryName
            cell.detailTextLabel?.textColor = .gray
        } else {
            cell.textLabel?.text = Constants.Text.Labels.schedule
            cell.detailTextLabel?.text = scheduleDisplayText
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 0 {
            showCategorySelection()
        } else if indexPath.row == 1 {
            let scheduleVC = ScheduleViewController()
            scheduleVC.delegate = self
            present(scheduleVC, animated: true)
        }
    }
}
