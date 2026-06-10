//
//  NewHabitViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 02.06.2026.
//

import UIKit

final class NewHabitViewController: BaseTrackerViewController, ScheduleViewControllerDelegate  {

    // MARK: - Properties
    weak var delegate: CreateTrackerDelegate?
    private let collectionController = TrackerCollectionController()
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        titleLabel.text = "Новая привычка"
        setupCollectionController(collectionController: collectionController)
    }
    
    override func additionalValidation() -> Bool {
        !selectedDays.isEmpty
    }
    
    // MARK: - Actions
    @objc override func createButtonTapped() {
        let name = nameTextField.text ?? ""
        
        guard !name.isEmpty,
                  let emoji = self.selectedEmoji,
                  let color = self.selectedColor else { return }
        delegate?.didCreateTracker(name: name, schedule: selectedDays, emoji: emoji, color: color)
        
        view.window?.rootViewController?.dismiss(animated: true, completion: nil)
    }
    
    // MARK: - ScheduleViewControllerDelegate
    func didUpdateSchedule(selectedDays: [Int]) {
        self.selectedDays = selectedDays
        updateScheduleCell(selectedDays: selectedDays)
        validateForm()
    }
    
    // MARK: - Private Methods
    func updateScheduleCell(selectedDays: [Int]) {
        
        let dayMapping = [
            1: "Вс", 2: "Пн", 3: "Вт", 4: "Ср", 5: "Чт", 6: "Пт", 7: "Сб"
        ]
        
        let indexPath = IndexPath(row: 1, section: 0)
        
        if let cell = tableView.cellForRow(at: indexPath) {
            if selectedDays.count == 7 {
                cell.detailTextLabel?.text = "Каждый день"
            } else if !selectedDays.isEmpty {
                let sortedDays = selectedDays.sorted { (d1, d2) -> Bool in
                    let order = [2, 3, 4, 5, 6, 7, 1]
                    return order.firstIndex(of: d1)! < order.firstIndex(of: d2)!
                }
                
                let dayStrings = sortedDays.compactMap { dayMapping[$0] }
                cell.detailTextLabel?.text = dayStrings.joined(separator: ", ")
            } else {
                cell.detailTextLabel?.text = ""
            }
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
        cell.backgroundColor = .secondarySystemBackground
        cell.accessoryType = .disclosureIndicator
        let titles = ["Категория", "Расписание"]
        cell.textLabel?.text = titles[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 1 {
            let scheduleVC = ScheduleViewController()
            scheduleVC.delegate = self
            present(scheduleVC, animated: true)
        }
    }
}
