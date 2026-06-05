//
//  NewHabitViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 02.06.2026.
//

import UIKit

class NewHabitViewController: UIViewController, ScheduleViewControllerDelegate  {
    
    // MARK: - UI Elements
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Новая привычка"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        return label
    }()
    
    private let nameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Введите название трекера"
        textField.font = .systemFont(ofSize: 17)
        textField.textColor = .black
        textField.backgroundColor = .systemGray6
        textField.layer.cornerRadius = 16
        textField.layer.masksToBounds = true
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.clearButtonMode = .whileEditing
        
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        
        return textField
    }()
    
    private let inputStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        return stack
    }()
    
    private lazy var createButton = makeButton(
        title: "Создать",
        bgColor: .gray,
        textColor: .white,
        action: #selector(createButtonTapped)
    )
    
    private lazy var cancelButton = makeButton(
        title: "Отменить",
        bgColor: .white,
        textColor: .red,
        borderColor: .red,
        action: #selector(cancelButtonTapped)
    )
    
    private let tableView: UITableView = {
        let table = UITableView()
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        table.layer.cornerRadius = 16
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        table.layer.cornerRadius = 16
        table.isScrollEnabled = false
        return table
    }()
    
    private let buttonsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        return stack
    }()
    
    private let warningLabel: UILabel = {
        let label = UILabel()
        label.text = "Ограничение 38 символов"
        label.textColor = .red
        label.font = .systemFont(ofSize: 17, weight: .light)
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Properties
    weak var delegate: CreateTrackerDelegate?
    private var selectedDays: [Int] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupUI()
        tableView.dataSource = self
        tableView.delegate = self
        nameTextField.delegate = self
        nameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }
    
    // MARK: - Actions
    @objc private func cancelButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func createButtonTapped() {
        let name = nameTextField.text ?? ""
        
        guard !name.isEmpty else { return }
        
        delegate?.didCreateTracker(name: name, schedule: selectedDays)
        
        self.view.window?.rootViewController?.dismiss(animated: true, completion: nil)
    }
    
    @objc private func textFieldDidChange() {
        validateForm()
    }
    
    // MARK: - ScheduleViewControllerDelegate
    func didUpdateSchedule(selectedDays: [Int]) {
        self.selectedDays = selectedDays
        updateScheduleCell(selectedDays: selectedDays)
        validateForm()
    }
    
    // MARK: - Private Methods
    func updateScheduleCell(selectedDays: [Int]) {

        let dayMapping = [
            1: "Вс", 2: "Пн", 3: "Вт", 4: "Ср", 5: "Чт", 6: "Пт", 7: "Сб"
        ]
        
        let indexPath = IndexPath(row: 1, section: 0)
        
        if let cell = tableView.cellForRow(at: indexPath) {
            if selectedDays.count == 7 {
                cell.detailTextLabel?.text = "Каждый день"
            } else if !selectedDays.isEmpty {
                let sortedDays = selectedDays.sorted { (d1, d2) -> Bool in
                    let order = [2, 3, 4, 5, 6, 7, 1]
                    return order.firstIndex(of: d1)! < order.firstIndex(of: d2)!
                }
                
                let dayStrings = sortedDays.compactMap { dayMapping[$0] }
                cell.detailTextLabel?.text = dayStrings.joined(separator: ", ")
            } else {
                cell.detailTextLabel?.text = ""
            }
        }
    }
    
    private func validateForm() {
        let isNameFilled = !(nameTextField.text?.isEmpty ?? true)
        let isScheduleSelected = !selectedDays.isEmpty
        
        let isEnabled = isNameFilled && isScheduleSelected
        
        createButton.isEnabled = isEnabled
        createButton.backgroundColor = isEnabled ? .black : .gray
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
        
        if let borderColor = borderColor {
            button.layer.borderWidth = 1
            button.layer.borderColor = borderColor.cgColor
        }
        
        button.addTarget(self, action: action, for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    private func setupUI() {
        inputStackView.addArrangedSubview(nameTextField)
        inputStackView.addArrangedSubview(warningLabel)
        
        buttonsStackView.addArrangedSubview(cancelButton)
        buttonsStackView.addArrangedSubview(createButton)
        
        [titleLabel, inputStackView, tableView, buttonsStackView].forEach {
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
            
            buttonsStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            buttonsStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonsStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buttonsStackView.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
}

// MARK: - UITableViewDataSource
extension NewHabitViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        cell.backgroundColor = .secondarySystemBackground
        cell.accessoryType = .disclosureIndicator
        
        let titles = ["Категория", "Расписание"]
        cell.textLabel?.text = titles[indexPath.row]
        
        return cell
    }
}

// MARK: - UITableViewDelegate
extension NewHabitViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 75
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 1 {
            let scheduleVC = ScheduleViewController()
            scheduleVC.delegate = self
            present(scheduleVC, animated: true)
        }
    }
}

// MARK: - UITextFieldDelegate
extension NewHabitViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
        let limit = 38
        warningLabel.isHidden = newText.count < limit
        
        return newText.count <= limit
    }
}
