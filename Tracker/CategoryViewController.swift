//
//  CategoryViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 07.07.2026.
//


import UIKit

final class CategoryViewController: UIViewController {
    
    private let viewModel: CategoryViewModel
    private var tableViewHeightConstraint: NSLayoutConstraint?
    private var categoryToEdit: TrackerCategoryCoreData?
    var onCategoryEdited: ((TrackerCategoryCoreData, String) -> Void)?
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Категория"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let tableView: UITableView = {
        let table = UITableView()
        table.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)
        table.isScrollEnabled = true
        table.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        table.layer.cornerRadius = 16
        table.clipsToBounds = true
        table.backgroundColor = UIColor(named: "Background [day]")
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    private let emptyImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "stub")
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "Привычки и события можно\nобъединить по смыслу"
        label.font = .systemFont(ofSize: 17)
        label.textColor = .gray
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var addButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Добавить категорию", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .black
        button.layer.cornerRadius = 16
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    var onCategorySelected: ((TrackerCategoryCoreData) -> Void)?
    
    init(viewModel: CategoryViewModel = CategoryViewModel(store: TrackerCategoryStore())) {
        print("DEBUG: Создан новый CategoryViewController и новый Store")
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        viewModel.onCategoriesChanged = { [weak self] in
            DispatchQueue.main.async {
                self?.updateUI()
            }
        }
        updateUI()
    }
    
    private func setupUI() {
        [titleLabel, tableView, emptyImageView, emptyLabel, addButton].forEach {view.addSubview($0)}
        tableViewHeightConstraint = tableView.heightAnchor.constraint(equalToConstant: 0)
            tableViewHeightConstraint?.isActive = true
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            emptyImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),
            
            emptyLabel.topAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 16),
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            addButton.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    @objc private func addButtonTapped() {
        showCreateCategoryScreen()
    }
    
    private func updateUI() {
        let hasCategories = !viewModel.categories.isEmpty
        
        emptyImageView.isHidden = hasCategories
        emptyLabel.isHidden = hasCategories
        tableView.isHidden = !hasCategories
        
        if hasCategories {
            tableViewHeightConstraint?.constant = CGFloat(viewModel.categories.count) * 75
        }
        tableView.reloadData()
    }
    
    private func showCreateCategoryScreen() {
        let createVC = CreateCategoryViewController()
        createVC.modalPresentationStyle = .pageSheet
        
        createVC.onCategoryCreated = { [weak self] name in
            self?.viewModel.createCategory(name: name)
        }
        present(createVC, animated: true)
    }
    
    private func editCategory(_ category: TrackerCategoryCoreData) {
        let vc = CreateCategoryViewController(categoryToEdit: category)
        vc.onCategoryEdited = { [weak self] editedCategory, newName in
            self?.viewModel.editCategory(editedCategory, newTitle: newName)
        }
        present(vc, animated: true)
    }
    
    private func showDeleteAlert(for category: TrackerCategoryCoreData) {
        let alert = UIAlertController(title: "Уверены, что хотите удалить категорию?",
                                      message: "Все привычки из этой категории удалятся",
                                      preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Удалить", style: .destructive) { [weak self] _ in
            self?.viewModel.deleteCategory(category)
        })
        
        alert.addAction(UIAlertAction(title: "Отменить", style: .cancel))
        
        present(alert, animated: true)
    }
}

extension CategoryViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.categories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryCell.reuseIdentifier,
            for: indexPath
        ) as? CategoryCell else {
            return UITableViewCell()
        }
        
        let category = viewModel.categories[indexPath.row]
        cell.configure(with: category)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let category = viewModel.categories[indexPath.row]
        onCategorySelected?(category)
        dismiss(animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let category = viewModel.categories[indexPath.row]
        
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            let editAction = UIAction(title: "Редактировать") { [weak self] _ in
                self?.editCategory(category)
            }
            
            let deleteAction = UIAction(title: "Удалить", attributes: .destructive) { [weak self] _ in
                self?.showDeleteAlert(for: category)
            }
            
            return UIMenu(title: "", children: [editAction, deleteAction])
        }
    }
}
