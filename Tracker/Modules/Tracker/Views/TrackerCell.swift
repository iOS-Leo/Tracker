//
//  TrackerCell.swift
//  Tracker
//
//  Created by Leo Gabuev on 04.06.2026.
//

import UIKit

final class TrackerCell: UICollectionViewCell {
    
    // MARK: - UI Elements
    let cardView : UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let emojiContainerView : UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let emojiLabel : UILabel = {
        let label = UILabel()
        label.clipsToBounds = true
        label.layer.cornerRadius = 16
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let titleLabel : UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = AppColors.trackerCellContent
        label.numberOfLines = 2
        label.lineBreakMode = .byWordWrapping
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let daysLabel : UILabel = {
        let label = UILabel()
        label.textColor = AppColors.trackerCellSubtext
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let checkButton : UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(resource: .plus), for: .normal)
        button.tintColor = AppColors.trackerCellContent
        button.layer.cornerRadius = 16
        button.clipsToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let pinImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .pin)
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    // MARK: - Properties
    weak var delegate: TrackerCellDelegate?
    
    // MARK: - Lifecycle
    override func prepareForReuse() {
        super.prepareForReuse()
        
        titleLabel.text = nil
        emojiLabel.text = nil
        daysLabel.text = nil
        checkButton.setImage(nil, for: .normal)
        cardView.backgroundColor = .clear
        checkButton.backgroundColor = .clear
        pinImageView.isHidden = true
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        
        contentView.addSubview(cardView)
        contentView.addSubview(daysLabel)
        contentView.addSubview(checkButton)
        
        cardView.addSubview(emojiContainerView)
        cardView.addSubview(titleLabel)
        cardView.addSubview(pinImageView)
        emojiContainerView.addSubview(emojiLabel)
        
        NSLayoutConstraint.activate([
            
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.heightAnchor.constraint(equalToConstant: 90),
            
            emojiContainerView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            emojiContainerView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            emojiContainerView.widthAnchor.constraint(equalToConstant: 24),
            emojiContainerView.heightAnchor.constraint(equalToConstant: 24),
            
            emojiLabel.centerXAnchor.constraint(equalTo: emojiContainerView.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: emojiContainerView.centerYAnchor),
            
            pinImageView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 18),
            pinImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            pinImageView.widthAnchor.constraint(equalToConstant: 12),
            pinImageView.heightAnchor.constraint(equalToConstant: 12),
            
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),
            
            daysLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            daysLabel.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: 16),
            
            checkButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            checkButton.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: 8),
            checkButton.widthAnchor.constraint(equalToConstant: 34),
            checkButton.heightAnchor.constraint(equalToConstant: 34)
        ])
        
        checkButton.addTarget(self, action: #selector(checkButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Actions
    @objc private func checkButtonTapped() {
        delegate?.didTapCheckButton(cell: self)
    }
    
    // MARK: - Public Methods
    func configure(with model: TrackerCellModel) {
        
        titleLabel.text = model.title
        emojiLabel.text = model.emoji
        daysLabel.text = String.localizedStringWithFormat(
            NSLocalizedString("StringKey", comment: "Pluralization for days"),
            model.completedDays)
        
        cardView.backgroundColor = model.color
        checkButton.backgroundColor = model.color
        
        let imageName = model.isCompleted ? Constants.Icons.checkmark : Constants.Icons.plus
        checkButton.setImage(UIImage(systemName: imageName), for: .normal)
        
        checkButton.alpha = model.isCompleted ? 0.6 : 1.0
        checkButton.isEnabled = model.isEnabled
        
        pinImageView.isHidden = !model.isPinned
    }
}

