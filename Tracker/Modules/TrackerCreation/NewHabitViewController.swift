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
        updateScheduleCell(selectedDays: selectedDays)
        validateForm()
    }
    
    // MARK: - Private Methods
    
    private func setupTitleAndData() {
        if let tracker = trackerToEdit {
            titleLabel.text = Constants.UI.Titles.editHabit
            nameTextField.text = tracker.title
            selectedEmoji = tracker.emoji
            selectedColor = tracker.color
            selectedDays = tracker.schedule
            
            updateDaysCountLabel()
            updateScheduleCell(selectedDays: selectedDays)
        } else {
            titleLabel.text = Constants.UI.Titles.newHabit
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
    
    func updateScheduleCell(selectedDays: [Int]) {
        let dayMapping = [1: "Вс", 2: "Пн", 3: "Вт", 4: "Ср", 5: "Чт", 6: "Пт", 7: "Сб"]
        let indexPath = IndexPath(row: 1, section: 0)
        
        guard let cell = tableView.cellForRow(at: indexPath) else { return }
        
        if selectedDays.count == 7 {
            cell.detailTextLabel?.text = Constants.UI.Labels.everyDay
        } else if !selectedDays.isEmpty {
            let sortedDays = selectedDays.sorted { d1, d2 in
                let order = [2, 3, 4, 5, 6, 7, 1]
                let index1 = order.firstIndex(of: d1) ?? order.count
                let index2 = order.firstIndex(of: d2) ?? order.count
                return index1 < index2
            }
            let dayStrings = sortedDays.compactMap { dayMapping[$0] }
            cell.detailTextLabel?.text = dayStrings.joined(separator: ", ")
        } else {
            cell.detailTextLabel?.text = ""
        }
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
            cell.textLabel?.text = Constants.UI.Titles.category
            cell.detailTextLabel?.text = categoryViewModel.categoryName
            cell.detailTextLabel?.textColor = .gray
        } else {
            cell.textLabel?.text = Constants.UI.Titles.schedule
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
