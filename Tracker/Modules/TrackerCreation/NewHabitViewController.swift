//
//  NewHabitViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 02.06.2026.
//

import UIKit

final class NewHabitViewController: BaseTrackerViewController, ScheduleViewControllerDelegate {
    
    // MARK: - Properties
    weak var delegate: CreateTrackerDelegate?
    private let collectionController = TrackerCollectionController()
    
    override init(service: TrackerService) {
        super.init(service: service)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView(dataSource: self, delegate: self)
        setupCollectionController(collectionController: collectionController)
        
        // ✅ 1. Всегда добавляем лейбл во view (чтобы не было краша при активации констрейнтов)
        if daysCountLabel.superview == nil {
            view.addSubview(daysCountLabel)
        }
        
        if let tracker = trackerToEdit {
            titleLabel.text = "Редактирование привычки"
            nameTextField.text = tracker.title
            selectedEmoji = tracker.emoji
            selectedColor = tracker.color
            selectedDays = tracker.schedule
            
            updateDaysCountLabel()
            updateScheduleCell(selectedDays: selectedDays)
        } else {
            titleLabel.text = "Новая привычка"
        }
        
        // ✅ 2. Управляем видимостью
        daysCountLabel.isHidden = (trackerToEdit == nil)
        
        // ✅ 3. Выбираем правильный якорь для привязки поля ввода
        let topAnchor: NSLayoutYAxisAnchor = (trackerToEdit != nil)
            ? daysCountLabel.bottomAnchor
            : titleLabel.bottomAnchor
        
        NSLayoutConstraint.activate([
            daysCountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            daysCountLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            // Привязываем inputStackView к правильному элементу
            inputStackView.topAnchor.constraint(equalTo: topAnchor, constant: 38),
            
            tableView.topAnchor.constraint(equalTo: inputStackView.bottomAnchor, constant: 24),
        ])
        
        validateForm()
    }
    
    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        setupTableView(dataSource: self, delegate: self)
//        setupCollectionController(collectionController: collectionController)
//        
//        setupDaysCountLabel()
//        
//        if let tracker = trackerToEdit {
//            titleLabel.text = "Редактирование привычки"
//            nameTextField.text = tracker.title
//            selectedEmoji = tracker.emoji
//            selectedColor = tracker.color
//            selectedDays = tracker.schedule
//            
//            updateDaysCountLabel() // ✅ Заполняем счетчик
//            updateScheduleCell(selectedDays: selectedDays)
//        } else {
//            titleLabel.text = "Новая привычка"
//        }
//        
//        NSLayoutConstraint.activate([
//            daysCountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
//            daysCountLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            
//            inputStackView.topAnchor.constraint(equalTo: daysCountLabel.bottomAnchor, constant: 38),
//            
//            tableView.topAnchor.constraint(equalTo: inputStackView.bottomAnchor, constant: 24),
//        ])
//        
//        validateForm()
//    }
    
    override func additionalValidation() -> Bool {
        !selectedDays.isEmpty
    }
    
    // MARK: - Actions
    @objc override func createButtonTapped() {
        let name = nameTextField.text ?? ""
        guard !name.isEmpty else { return }
        guard let emoji = selectedEmoji else { return }
        guard let color = selectedColor else { return }
        let categoryName = categoryViewModel.categoryName
        
        if let tracker = trackerToEdit {
            delegate?.didUpdateTracker(
                tracker: tracker,
                name: name,
                schedule: selectedDays,
                emoji: emoji,
                color: color,
                category: categoryName
            )
        } else {
            delegate?.didCreateTracker(
                name: name,
                schedule: selectedDays,
                emoji: emoji,
                color: color,
                category: categoryName,
                isHabit: true
            )
        }
        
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
        let dayMapping = [1: "Вс", 2: "Пн", 3: "Вт", 4: "Ср", 5: "Чт", 6: "Пт", 7: "Сб"]
        let indexPath = IndexPath(row: 1, section: 0)
        
        guard let cell = tableView.cellForRow(at: indexPath) else { return }
        
        if selectedDays.count == 7 {
            cell.detailTextLabel?.text = "Каждый день"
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
        cell.backgroundColor = UIColor(named: "Background [day]")
        cell.accessoryType = .disclosureIndicator
        
        if indexPath.row == tableView.numberOfRows(inSection: indexPath.section) - 1 {
            cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
        }
        
        if indexPath.row == 0 {
            cell.textLabel?.text = "Категория"
            cell.detailTextLabel?.text = categoryViewModel.categoryName
            cell.detailTextLabel?.textColor = .gray
        } else {
            cell.textLabel?.text = "Расписание"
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
