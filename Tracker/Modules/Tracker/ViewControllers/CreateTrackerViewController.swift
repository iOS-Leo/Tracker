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
    private let trackerService: TrackerServiceProtocol
    
    // MARK: - UI Elements
    private let titleLabel = UIFactory.makeTitleLabel(text: Constants.Text.Titles.createTracker)
    
    private lazy var habitButton = UIFactory.makePrimaryButton(title: Constants.Text.Buttons.habit)
    private lazy var irregularEventButton = UIFactory.makePrimaryButton(title: Constants.Text.Buttons.irregularEvent)
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [habitButton, irregularEventButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    // MARK: - Init
    init(service: TrackerServiceProtocol) {
        self.trackerService = service
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.primaryBackground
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
