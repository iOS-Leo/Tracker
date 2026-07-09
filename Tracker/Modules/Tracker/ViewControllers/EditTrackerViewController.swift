////
////  EditTrackerViewController.swift
////  Tracker
////
////  Created by Leo Gabuev on 08.07.2026.
////
//
//import UIKit
//
//final class EditTrackerViewController: UIViewController {
//    
//    private let tracker: Tracker
//    private var selectedEmoji: String
//    private var selectedColor: UIColor
//    private var selectedDays: [Int]
//    private var selectedCategory: String
//    
//    var onSave: ((String, [Int], String, UIColor, String) -> Void)?
//    
//    init(tracker: Tracker) {
//        self.tracker = tracker
//        self.selectedEmoji = tracker.emoji
//        self.selectedColor = tracker.color
//        self.selectedDays = tracker.schedule
//        self.selectedCategory = ""
//        
//        super.init(nibName: nil, bundle: nil)
//    }
//    
//    required init?(coder: NSCoder) {
//        fatalError("init(coder:) has not been implemented")
//    }
//    
//    private let nameTextField: UITextField = {
//        let textField = UITextField()
//        textField.placeholder = "Название трекера"
//        textField.translatesAutoresizingMaskIntoConstraints = false
//        return textField
//    }()
//    
//    private let saveButton: UIButton = {
//        let button = UIButton(type: .system)
//        button.setTitle("Сохранить", for: .normal)
//        button.translatesAutoresizingMaskIntoConstraints = false
//        return button
//    }()
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .white
//        title = "Редактирование"
//        
//        nameTextField.text = tracker.title
//        
//        view.addSubview(nameTextField)
//        view.addSubview(saveButton)
//        
//        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
//        
//        NSLayoutConstraint.activate([
//            nameTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
//            nameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            nameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            
//            saveButton.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 20),
//            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
//        ])
//    }
//    
//    @objc private func saveTapped() {
//        guard let name = nameTextField.text, !name.isEmpty else { return }
//        
//        onSave?(name, selectedDays, selectedEmoji, selectedColor, selectedCategory)
//        dismiss(animated: true)
//    }
//}
