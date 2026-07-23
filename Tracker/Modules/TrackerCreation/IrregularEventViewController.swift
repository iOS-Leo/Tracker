//
//  IrregularEventViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.06.2026.
//

import UIKit

final class IrregularEventViewController: BaseTrackerViewController {
    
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
        tableView.heightAnchor.constraint(equalToConstant: 75).isActive = true
        setupCollectionController(collectionController: collectionController)
        tableView.tableFooterView = UIView(frame: .zero)
        
        setupTitleAndData()
        setupDaysCountLabel()
        setupConstraints()
        
        validateForm()
    }
    
    // MARK: - Actions
    override func getSchedule() -> [Int] {
        return [1, 2, 3, 4, 5, 6, 7]
    }
    
    override func isHabit() -> Bool {
        return false
    }
    
    // MARK: - Private Methods
    
    private func setupTitleAndData() {
        titleLabel.text = trackerToEdit != nil ? Constants.Text.Titles.editEvent : Constants.Text.Titles.newEvent
        
        if let tracker = trackerToEdit {
            nameTextField.text = tracker.title
            selectedEmoji = tracker.emoji
            selectedColor = tracker.color
            updateDaysCountLabel()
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
}

// MARK: - UITableViewDataSource
extension IrregularEventViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        cell.textLabel?.text = Constants.Text.Titles.category
        cell.detailTextLabel?.text = categoryViewModel.categoryName
        cell.detailTextLabel?.textColor = .gray
        cell.accessoryType = .disclosureIndicator
        cell.backgroundColor = UIColor(resource: .backgroundDay)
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
