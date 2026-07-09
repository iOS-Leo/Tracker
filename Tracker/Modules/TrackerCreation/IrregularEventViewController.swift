//
//  IrregularEventViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.06.2026.
//

import UIKit

final class IrregularEventViewController: BaseTrackerViewController {
    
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if trackerToEdit != nil {
            titleLabel.text = "Редактирование события"
        } else {
            titleLabel.text = "Новое нерегулярное событие"
        }
        
        setupTableView(dataSource: self, delegate: self)
        tableView.heightAnchor.constraint(equalToConstant: 75).isActive = true
        setupCollectionController(collectionController: collectionController)
        tableView.tableFooterView = UIView(frame: .zero)
        
        if let tracker = trackerToEdit {
            nameTextField.text = tracker.title
            selectedEmoji = tracker.emoji
            selectedColor = tracker.color
            updateDaysCountLabel()
        }
        
        // ✅ Всегда добавляем лейбл во view
        if daysCountLabel.superview == nil {
            view.addSubview(daysCountLabel)
        }
        
        // ✅ Управляем видимостью
        daysCountLabel.isHidden = (trackerToEdit == nil)
        
        // ✅ Динамическая привязка поля ввода
        let topAnchor: NSLayoutYAxisAnchor = (trackerToEdit != nil)
            ? daysCountLabel.bottomAnchor
            : titleLabel.bottomAnchor
            
        NSLayoutConstraint.activate([
            daysCountLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            daysCountLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            // Привязываем либо к лейблу (редактирование), либо к заголовку (создание)
            inputStackView.topAnchor.constraint(equalTo: topAnchor, constant: 38),
            
            tableView.topAnchor.constraint(equalTo: inputStackView.bottomAnchor, constant: 24),
        ])
        
        validateForm()
    }
    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        if trackerToEdit != nil {
//            titleLabel.text = "Редактирование события"
//        } else {
//            titleLabel.text = "Новое нерегулярное событие"
//        }
//        
//        setupTableView(dataSource: self, delegate: self)
//        tableView.heightAnchor.constraint(equalToConstant: 75).isActive = true
//        setupCollectionController(collectionController: collectionController)
//        tableView.tableFooterView = UIView(frame: .zero)
//        
//        if let tracker = trackerToEdit {
//            nameTextField.text = tracker.title
//            selectedEmoji = tracker.emoji
//            selectedColor = tracker.color
//            updateDaysCountLabel()
//        }
//        
//        // ✅ 1. ВСЕГДА добавляем лейбл во view ПЕРЕД констрейнтами
//        if daysCountLabel.superview == nil {
//            view.addSubview(daysCountLabel)
//        }
//        
//        // ✅ 2. Управляем видимостью (скрываем при создании)
//        daysCountLabel.isHidden = (trackerToEdit == nil)
//        
//        // ✅ 3. Теперь безопасно активируем констрейнты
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
    
    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        if trackerToEdit != nil {
//            titleLabel.text = "Редактирование события"
//        } else {
//            titleLabel.text = "Новое нерегулярное событие"
//        }
//        
//        setupTableView(dataSource: self, delegate: self)
//        tableView.heightAnchor.constraint(equalToConstant: 75).isActive = true
//        setupCollectionController(collectionController: collectionController)
//        tableView.tableFooterView = UIView(frame: .zero)
//        
//        if let tracker = trackerToEdit {
//            nameTextField.text = tracker.title
//            selectedEmoji = tracker.emoji
//            selectedColor = tracker.color
//        }
//        
//        if let tracker = trackerToEdit {
//            nameTextField.text = tracker.title
//            selectedEmoji = tracker.emoji
//            selectedColor = tracker.color
//            
//            setupDaysCountLabel()
//            updateDaysCountLabel()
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
//        
//        validateForm()
//    }
//    
    // MARK: - Actions
    @objc override func createButtonTapped() {
        let name = nameTextField.text ?? ""
        guard !name.isEmpty else { return }
        guard let emoji = selectedEmoji else { return }
        guard let color = selectedColor else { return }
        let categoryName = categoryViewModel.categoryName
        
        let allDays = [1, 2, 3, 4, 5, 6, 7]
        
        if let tracker = trackerToEdit {
            delegate?.didUpdateTracker(
                tracker: tracker,
                name: name,
                schedule: allDays,
                emoji: emoji,
                color: color,
                category: categoryName
            )
        } else {
            delegate?.didCreateTracker(
                name: name,
                schedule: allDays,
                emoji: emoji,
                color: color,
                category: categoryName,
                isHabit: false
            )
        }
        
        view.window?.rootViewController?.dismiss(animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource
extension IrregularEventViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        cell.textLabel?.text = "Категория"
        cell.detailTextLabel?.text = categoryViewModel.categoryName
        cell.detailTextLabel?.textColor = .gray
        cell.accessoryType = .disclosureIndicator
        cell.backgroundColor = UIColor(named: "Background [day]")
        cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
        return cell
    }
}

extension IrregularEventViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showCategorySelection()
    }
}
