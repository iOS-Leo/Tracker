//
//  DeleteConfirmationViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 10.07.2026.
//

import UIKit

final class DeleteConfirmationViewController: UIViewController {
    
    var onDelete: (() -> Void)?
    private let message: String
    
    init(message: String) {
        self.message = message
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = AppColors.primaryText
        label.textAlignment = .center
        label.numberOfLines = 0
        label.backgroundColor = AppColors.secondaryBackground.withAlphaComponent(0.8)
        return label
    }()
    
    private lazy var deleteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.Text.Buttons.delete, for: .normal)
        button.setTitleColor(.red, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        button.backgroundColor = AppColors.secondaryBackground.withAlphaComponent(0.8)
        button.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.Text.Buttons.cancel, for: .normal)
        button.setTitleColor(.systemBlue, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .semibold)
        button.backgroundColor = AppColors.secondaryBackground
        button.layer.cornerRadius = 16
        button.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        messageLabel.text = message
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        setupLayout()
    }
    
    private func setupLayout() {
        let topStack = UIStackView(arrangedSubviews: [messageLabel, deleteButton])
        topStack.axis = .vertical
        topStack.spacing = 0.5
        topStack.layer.cornerRadius = 16
        topStack.clipsToBounds = true
        
        let mainStack = UIStackView(arrangedSubviews: [topStack, cancelButton])
        mainStack.axis = .vertical
        mainStack.spacing = 8
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            mainStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            
            messageLabel.heightAnchor.constraint(equalToConstant: 50),
            deleteButton.heightAnchor.constraint(equalToConstant: 60),
            cancelButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    @objc private func deleteTapped() {
        onDelete?()
        dismiss(animated: true)
    }
    
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
}
