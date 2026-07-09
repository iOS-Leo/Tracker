//
//  CreateCategoryViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 07.07.2026.
//

import UIKit

final class CreateCategoryViewController: UIViewController {
    
    // MARK: - Properties
    var onCategoryCreated: ((String) -> Void)?
    var onCategoryEdited: ((TrackerCategory, String) -> Void)?
    private var categoryToEdit: TrackerCategory?
    
    init(categoryToEdit: TrackerCategory? = nil) {
        self.categoryToEdit = categoryToEdit
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    // MARK: - UI Elements
    private let titleLabel = UIFactory.makeTitleLabel(text: "Новая категория")
    
    private let nameTextField = UIFactory.makeTextField(placeholder: "Введите название категории")
    
    private lazy var doneButton = UIFactory.makePrimaryButton(title: "Готово")
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        setupUI()
        setupActions()
    }
    
    // MARK: - Private Methods
    private func setupUI() {
        [titleLabel, nameTextField, doneButton].forEach { view.addSubview($0) }
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            nameTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            nameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 75),
            
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func setupActions() {
        nameTextField.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
    }
    
    @objc private func textFieldChanged() {
        let text = nameTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        let isValid = !text.isEmpty
        
        doneButton.isEnabled = isValid
        doneButton.backgroundColor = isValid ? .black : .gray
    }
    
    @objc private func doneTapped() {
        guard let categoryName = nameTextField.text?.trimmingCharacters(in: .whitespaces), !categoryName.isEmpty else { return }
        
        if let category = categoryToEdit {
            onCategoryEdited?(category, categoryName)
        } else {
            onCategoryCreated?(categoryName)
        }
        dismiss(animated: true)
    }
}
