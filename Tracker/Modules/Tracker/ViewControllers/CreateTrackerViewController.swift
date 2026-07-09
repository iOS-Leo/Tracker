//
//  CreateTrackerViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 02.06.2026.
//

import UIKit

final class CreateTrackerViewController: UIViewController {
    
    // MARK: - Properties
    weak var delegate: CreateTrackerDelegate?
    private let trackerService: TrackerService
    
    // MARK: - UI Elements
    private let titleLabel = UIFactory.makeTitleLabel(text: "Создание трекера")
    
    private lazy var habitButton = UIFactory.makePrimaryButton(title: "Привычка")
    private lazy var irregularEventButton = UIFactory.makePrimaryButton(title: "Нерегулярное событие")
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [habitButton, irregularEventButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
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
        setupUI()
    }
    
    // MARK: - Actions
    @objc private func didTapHabit() {
        let nextVC = NewHabitViewController(service: trackerService)
        nextVC.delegate = self.delegate
        nextVC.modalPresentationStyle = .pageSheet
        present(nextVC, animated: true)
    }
    
    @objc private func didTapIrregular() {
        let irregularVC = IrregularEventViewController(service: trackerService)
        irregularVC.delegate = self.delegate
        irregularVC.modalPresentationStyle = .pageSheet
        present(irregularVC, animated: true)
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        habitButton.addTarget(self, action: #selector(didTapHabit), for: .touchUpInside)
        irregularEventButton.addTarget(self, action: #selector(didTapIrregular), for: .touchUpInside)
        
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
