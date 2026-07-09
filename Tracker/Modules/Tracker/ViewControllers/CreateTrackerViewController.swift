//
//  CreateTrackerViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 02.06.2026.
//

import UIKit

final class CreateTrackerViewController: UIViewController {
    
    // MARK: - UI Elements
    private lazy var habitButton = makeButton(title: "Привычка", action: #selector(didTapHabit))
    private lazy var irregularEventButton = makeButton(title: "Нерегулярное событие", action: #selector(didTapIrregular))
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Создание трекера"
        label.textColor = .black
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private func makeButton(title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black
        button.layer.cornerRadius = 16
        button.addTarget(self, action: action, for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [habitButton, irregularEventButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    // MARK: - Properties
    weak var delegate: CreateTrackerDelegate?
    private let trackerService: TrackerService
    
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
        setupUI()
    }
    
    // MARK: - Actions
    @objc private func didTapHabit() {
        let nextVC = NewHabitViewController(service: trackerService)  // ✅ Передаем сервис
        nextVC.delegate = self.delegate
        nextVC.modalPresentationStyle = .pageSheet
        present(nextVC, animated: true)
    }
    
    @objc private func didTapIrregular() {
        let irregularVC = IrregularEventViewController(service: trackerService)  // ✅ Передаем сервис
        irregularVC.delegate = self.delegate
        irregularVC.modalPresentationStyle = .pageSheet
        
        present(irregularVC, animated: true, completion: nil)
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        
        view.addSubview(titleLabel)
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 30),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            habitButton.heightAnchor.constraint(equalToConstant: 60),
            irregularEventButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
}
