//
//  SelectionCell.swift
//  Tracker
//
//  Created by Leo Gabuev on 10.06.2026.
//

import UIKit

final class SelectionCell: UICollectionViewCell {
    static let identifier = "SelectionCell"
    
    private let emojiLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 32)
        label.textAlignment = .center
        return label
    }()
    
    private let colorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(emojiLabel)
        contentView.addSubview(colorView)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        emojiLabel.frame = contentView.bounds
        colorView.frame = contentView.bounds.insetBy(dx: 6, dy: 6)
    }
    
    func configureEmoji(_ emoji: String, isSelected: Bool) {
        emojiLabel.text = emoji
        emojiLabel.isHidden = false
        colorView.isHidden = true
        
        backgroundColor = isSelected ? UIColor(named: "Light Gray Cell") : .clear
        layer.cornerRadius = 16
    }
    
    func configureColor(_ color: UIColor, isSelected: Bool) {
        emojiLabel.isHidden = true
            colorView.isHidden = false
            colorView.backgroundColor = color
            layer.cornerRadius = 8

            if isSelected {
                layer.borderWidth = 3
                layer.borderColor = color.withAlphaComponent(0.3).cgColor
            } else {
                layer.borderWidth = 0
                layer.borderColor = nil
            }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        backgroundColor = .clear
        layer.borderWidth = 0
        layer.borderColor = nil
        layer.cornerRadius = 0
        emojiLabel.text = nil
        colorView.backgroundColor = nil
    }
}
