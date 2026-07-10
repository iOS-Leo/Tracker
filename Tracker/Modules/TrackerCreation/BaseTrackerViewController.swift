//
//  BaseTrackerViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 06.06.2026.
//

import UIKit

class BaseTrackerViewController: UIViewController {
    
    // MARK: - Properties
    
    var selectedDays: [Int] = []
    var selectedEmoji: String?
    var selectedColor: UIColor?
    
    weak var delegate: CreateTrackerDelegate?
    
    var trackerToEdit: Tracker?
    var completedDaysCount: Int = 0
    
    let categoryViewModel = CategorySelectionViewModel()
    
    private let trackerService: TrackerService
    
    // MARK: - UI Elements
    
    let titleLabel = UIFactory.makeTitleLabel(text: "Новая привычка")
    
    let nameTextField = UIFactory.makeTextField(placeholder: "Введите название трекера")
    
    let inputStackView = UIFactory.makeVerticalStackView(spacing: 8)
    
    lazy var createButton = UIFactory.makePrimaryButton(title: "Создать")
    
    lazy var cancelButton = UIFactory.makeSecondaryButton(title: "Отменить")
    
    let buttonsStackView = UIFactory.makeHorizontalStackView(spacing: 8, distribution: .fillEqually)
    
    let tableView: UITableView = {
        let table = UITableView()
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        table.clipsToBounds = true
        table.layer.cornerRadius = 16
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        table.isScrollEnabled = false
        return table
    }()
    
    let warningLabel: UILabel = {
        let label = UILabel()
        label.text = "Ограничение 38 символов"
        label.textColor = .red
        label.font = .systemFont(ofSize: 17, weight: .light)
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 5
        layout.minimumLineSpacing = 5
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .white
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    let daysCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Init
    
    init(service: TrackerService) {
        self.trackerService = service
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupBaseUI()
        validateForm()
        nameTextField.delegate = self
        nameTextField.addTarget(self, action: #selector(validateForm), for: .editingChanged)
        
        categoryViewModel.onCategoryChanged = { [weak self] in
            self?.updateCategoryCell()
        }
    }
    
    // MARK: - Public Methods
    
    func additionalValidation() -> Bool {
        true
    }
    
    @objc func validateForm() {
        let isNameFilled = !(nameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isEmojiSelected = selectedEmoji != nil
        let isColorSelected = selectedColor != nil
        
        let isFormValid =
        isNameFilled &&
        isEmojiSelected &&
        isColorSelected &&
        additionalValidation()
        
        createButton.isEnabled = isFormValid
        createButton.backgroundColor = isFormValid ? .black : .gray
    }
    
    func setupCollectionController(
        collectionController: TrackerCollectionController
    ) {
        collectionView.dataSource = collectionController
        collectionView.delegate = collectionController
        
        collectionController.registerCells(for: collectionView)
        
        collectionController.onSelectEmoji = { [weak self] emoji in
            self?.selectedEmoji = emoji
            self?.validateForm()
        }
        
        collectionController.onSelectColor = { [weak self] color in
            self?.selectedColor = color
            self?.validateForm()
        }
    }
    
    @objc func cancelButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc func createButtonTapped() {
        let name = nameTextField.text ?? ""
        guard !name.isEmpty else { return }
        guard let emoji = selectedEmoji else { return }
        guard let color = selectedColor else { return }
        let categoryName = categoryViewModel.categoryName
        
        if let tracker = trackerToEdit {
            delegate?.didUpdateTracker(
                tracker: tracker,
                name: name,
                schedule: getSchedule(),
                emoji: emoji,
                color: color,
                category: categoryName
            )
        } else {
            delegate?.didCreateTracker(
                name: name,
                schedule: getSchedule(),
                emoji: emoji,
                color: color,
                category: categoryName,
                isHabit: isHabit()
            )
        }
        
        view.window?.rootViewController?.dismiss(animated: true, completion: nil)
    }
    
    // MARK: - Override Methods (переопределяются в наследниках)
    
    func getSchedule() -> [Int] {
        return []
    }
    
    func isHabit() -> Bool {
        return false
    }
    
    func showCategorySelection() {
        let categoryVM = trackerService.makeCategoryViewModel()
        let categoryVC = CategoryViewController(viewModel: categoryVM)
        categoryVC.modalPresentationStyle = .pageSheet
        categoryVC.selectedCategory = categoryViewModel.selectedCategory
        
        categoryVC.onCategorySelected = { [weak self] category in
            self?.categoryViewModel.select(category)
        }
        
        present(categoryVC, animated: true)
    }
    
    func updateCategoryCell() {
        let indexPath = IndexPath(row: 0, section: 0)
        if let cell = tableView.cellForRow(at: indexPath) {
            cell.detailTextLabel?.text = categoryViewModel.categoryName
            cell.detailTextLabel?.textColor = .gray
        }
    }
    
    func setupTableView(dataSource: UITableViewDataSource, delegate: UITableViewDelegate) {
        tableView.dataSource = dataSource
        tableView.delegate = delegate
    }
    
    func setupDaysCountLabel() {
        
        if daysCountLabel.superview == nil {
            view.addSubview(daysCountLabel)
        }
        daysCountLabel.isHidden = (trackerToEdit == nil)
    }
    
    func updateDaysCountLabel() {
        guard let tracker = trackerToEdit else { return }
        daysCountLabel.text = "\(completedDaysCount) \(pluralizeDays(completedDaysCount))"
    }
    
    // MARK: - Private Methods
    
    private func setupBaseUI() {
        
        createButton.addTarget(self, action: #selector(createButtonTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        
        
        inputStackView.addArrangedSubview(nameTextField)
        inputStackView.addArrangedSubview(warningLabel)
        
        buttonsStackView.addArrangedSubview(cancelButton)
        buttonsStackView.addArrangedSubview(createButton)
        
        [titleLabel, inputStackView, tableView, collectionView, buttonsStackView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            inputStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            inputStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            nameTextField.heightAnchor.constraint(equalToConstant: 75),
            
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.heightAnchor.constraint(equalToConstant: 150),
            
            collectionView.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: buttonsStackView.topAnchor, constant: -16),
            
            
            buttonsStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            buttonsStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonsStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buttonsStackView.heightAnchor.constraint(equalToConstant: 60)])
    }
    
    private func findCategory(for tracker: Tracker) -> TrackerCategory? {
        let categories = trackerService.loadTrackers()
        return categories.first { category in
            category.trackers.contains { $0.id == tracker.id }
        }
    }
    
    private func pluralizeDays(_ days: Int) -> String {
        if days % 10 == 1 && days % 100 != 11 {
            return "день"
        } else if (2...4).contains(days % 10) && !(12...14).contains(days % 100) {
            return "дня"
        } else {
            return "дней"
        }
    }
}

// MARK: - UITextFieldDelegate

extension BaseTrackerViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
        let limit = 38
        warningLabel.isHidden = newText.count < limit
        
        return newText.count <= limit
    }
}
