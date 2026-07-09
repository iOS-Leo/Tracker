//
//  IrregularEventViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 05.06.2026.
//

import UIKit

final class IrregularEventViewController: BaseTrackerViewController  {
    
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
        titleLabel.text = "Новое нерегулярное событие"
        setupTableView(dataSource: self, delegate: self)
        tableView.heightAnchor.constraint(equalToConstant: 75).isActive = true
        setupCollectionController(collectionController: collectionController)
        tableView.tableFooterView = UIView(frame: .zero)
    }
    
    // MARK: - Actions
    override func createButtonTapped() {
        let name = nameTextField.text ?? ""
        guard !name.isEmpty else { return }
        guard let emoji = selectedEmoji else { return }
        guard let color = selectedColor else { return }
        let categoryName = categoryViewModel.categoryName
        
        let allDays = [1, 2, 3, 4, 5, 6, 7]
        
        delegate?.didCreateTracker(
            name: name,
            schedule: allDays,
            emoji: emoji,
            color: color,
            category: categoryName
        )
        view.window?.rootViewController?.dismiss(animated: true, completion: nil)
    }
}
// MARK: - UITableViewDataSource, UITableViewDelegate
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
