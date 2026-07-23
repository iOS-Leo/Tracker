//
//  UIFactory.swift
//  Tracker
//
//  Created by Leo Gabuev on 09.07.2026.
//

import UIKit

enum UIFactory {
    
    // MARK: - Labels
    
    static func makeTitleLabel(text: String, fontSize: CGFloat = 16, weight: UIFont.Weight = .medium) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: fontSize, weight: weight)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    static func makeBodyLabel(text: String? = nil, fontSize: CGFloat = 17, textColor: UIColor = .black) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: fontSize)
        label.textColor = textColor
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    // MARK: - Buttons
    
    static func makePrimaryButton(title: String, fontSize: CGFloat = 16, action: Selector? = nil, target: Any? = nil) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(AppColors.secondaryBackground, for: .normal)
        button.backgroundColor = AppColors.primaryText
        button.layer.cornerRadius = 16
        button.titleLabel?.font = .systemFont(ofSize: fontSize, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        if let action, let target {
            button.addTarget(target, action: action, for: .touchUpInside)
        }
        
        return button
    }
    
    static func makeSecondaryButton(title: String, textColor: UIColor = .red, borderColor: UIColor = .red, action: Selector? = nil, target: Any? = nil) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(textColor, for: .normal)
        button.backgroundColor = AppColors.secondaryBackground
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = borderColor.cgColor
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        if let action = action, let target = target {
            button.addTarget(target, action: action, for: .touchUpInside)
        }
        
        return button
    }
    
    // MARK: - TextFields
    
    static func makeTextField(placeholder: String, fontSize: CGFloat = 17) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.font = .systemFont(ofSize: fontSize)
        textField.textColor = AppColors.primaryText
        textField.backgroundColor = UIColor(resource: .backgroundDay)
        textField.layer.cornerRadius = 16
        textField.layer.masksToBounds = true
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.clearButtonMode = .whileEditing
        
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        
        return textField
    }
    
    // MARK: - StackViews
    
    static func makeVerticalStackView(spacing: CGFloat = 8) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = spacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }
    
    static func makeHorizontalStackView(spacing: CGFloat = 8, distribution: UIStackView.Distribution = .fill) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = spacing
        stack.distribution = distribution
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }
    
    // MARK: - CollectionView
    
    static func makeCollectionView(backgroundColor: UIColor = AppColors.secondaryBackground) -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = backgroundColor
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }
    
    // MARK: - TableView
    
    static func makeTableView(cornerRadius: CGFloat = 16, isScrollEnabled: Bool = true) -> UITableView {
        let table = UITableView()
        table.clipsToBounds = true
        table.layer.cornerRadius = cornerRadius
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        table.isScrollEnabled = isScrollEnabled
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }
}
