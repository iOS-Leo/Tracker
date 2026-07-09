//
//  BaseTrackerViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 06.06.2026.
//

import UIKit

class BaseTrackerViewController: UIViewController {
    
    var selectedDays: [Int] = []
    var selectedEmoji: String?
    var selectedColor: UIColor?
    let categoryViewModel = CategorySelectionViewModel()
    
    private let trackerService: TrackerService
    
    init(service: TrackerService) {
        self.trackerService = service
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Новая привычка"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        return label
    }()
    
    let nameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Введите название трекера"
        textField.font = .systemFont(ofSize: 17)
        textField.textColor = .black
        textField.backgroundColor = UIColor(named: "Background [day]")
        textField.layer.cornerRadius = 16
        textField.layer.masksToBounds = true
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.clearButtonMode = .whileEditing
        
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        
        return textField
    }()
    
    let inputStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        return stack
    }()
    
    lazy var createButton = makeButton(
        title: "Создать",
        bgColor: .gray,
        textColor: .white,
        action: #selector(createButtonTapped)
    )
    
    lazy var cancelButton = makeButton(
        title: "Отменить",
        bgColor: .white,
        textColor: .red,
        borderColor: .red,
        action: #selector(cancelButtonTapped)
    )
    
    let tableView: UITableView = {
        let table = UITableView()
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        table.clipsToBounds = true
        table.layer.cornerRadius = 16
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        table.isScrollEnabled = false
        return table
    }()
    
    let buttonsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        return stack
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
    
    private func setupBaseUI() {
        
        inputStackView.axis = .vertical
        inputStackView.spacing = 8
        
        buttonsStackView.axis = .horizontal
        buttonsStackView.spacing = 8
        buttonsStackView.distribution = .fillEqually
        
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
            
            inputStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            inputStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            inputStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            nameTextField.heightAnchor.constraint(equalToConstant: 75),
            
            tableView.topAnchor.constraint(equalTo: inputStackView.bottomAnchor, constant: 24),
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
    
    @objc func cancelButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc func createButtonTapped() {
        
    }
    
    func showCategorySelection() {
        let categoryVM = trackerService.makeCategoryViewModel()
        let categoryVC = CategoryViewController(viewModel: categoryVM)
        categoryVC.modalPresentationStyle = .pageSheet
        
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
    
    private func makeButton(title: String,
                            bgColor: UIColor,
                            textColor: UIColor,
                            borderColor: UIColor? = nil,
                            action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 16
        button.setTitleColor(textColor, for: .normal)
        button.backgroundColor = bgColor
        
        if let borderColor {
            button.layer.borderWidth = 1
            button.layer.borderColor = borderColor.cgColor
        }
        
        button.addTarget(self, action: action, for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
}

extension BaseTrackerViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
        let limit = 38
        warningLabel.isHidden = newText.count < limit
        
        return newText.count <= limit
    }
}
