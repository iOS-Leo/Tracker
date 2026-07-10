//
//  TrackersView.swift
//  Tracker
//
//  Created by Leo Gabuev on 27.05.2026.
//

import UIKit

final class TrackerView: UIViewController {
    
    // MARK: - Properties
    private let viewModel: TrackerViewModel
    private let trackerService: TrackerService
    
    // MARK: - UI Elements
    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.translatesAutoresizingMaskIntoConstraints = false
        return picker
    }()
    
    private lazy var addButton: UIBarButtonItem = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "plus"), for: .normal)
        button.tintColor = .black
        button.addTarget(self, action: #selector(addTapped), for: .touchUpInside)
        return UIBarButtonItem(customView: button)
    }()
    
    private lazy var searchController: UISearchController = {
        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchBar.placeholder = "Поиск"
        searchController.obscuresBackgroundDuringPresentation = false
        return searchController
    }()
    
    private lazy var emptyStateView: UIView = {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()
    
    private lazy var emptyStateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .stub)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "Что будем отслеживать?"
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .gray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .white
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    // MARK: - Init
    init(service: TrackerService) {
        self.trackerService = service
        self.viewModel = TrackerViewModel(service: service)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupCollectionView()
        setupNavigationBar()
        setupView()
        setupConstraints()
        
        viewModel.onStateChanged = { [weak self] state in
            self?.updateEmptyState(with: state)
        }
        
        viewModel.loadTrackers()
    }

    // MARK: - Actions
    @objc private func addTapped() {
        let createTrackerVC = CreateTrackerViewController(service: trackerService)
        createTrackerVC.delegate = self
        createTrackerVC.modalPresentationStyle = .pageSheet
        present(createTrackerVC, animated: true)
    }
    
    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        viewModel.updateVisibleCategories(date: datePicker.date, searchText: searchController.searchBar.text ?? "")
    }
    
    // MARK: - Setup Methods
    private func setupView() {
        view.addSubview(collectionView)
        view.addSubview(emptyStateView)
        
        emptyStateView.addSubview(emptyStateImageView)
        emptyStateView.addSubview(emptyStateLabel)
    }
    
    private func setupNavigationBar() {
        title = "Трекеры"
        
        navigationController?.navigationBar.prefersLargeTitles = true
        
        navigationItem.leftBarButtonItem = addButton
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
        navigationItem.searchController = searchController
        
        datePicker.addTarget(self, action: #selector(datePickerValueChanged(_:)), for: .valueChanged)
        searchController.searchResultsUpdater = self
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyStateImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: 80),
            
            emptyStateLabel.topAnchor.constraint(equalTo: emptyStateImageView.bottomAnchor, constant: 8),
            emptyStateLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            emptyStateLabel.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
            
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            datePicker.widthAnchor.constraint(equalToConstant: 110)
        ])
    }
    
    private func showEditTrackerScreen(at indexPath: IndexPath) {
        let tracker = viewModel.tracker(at: indexPath)
        let completedDays = viewModel.completedDaysCount(for: tracker)
        
        let editVC: BaseTrackerViewController = tracker.isHabit
            ? NewHabitViewController(service: trackerService)
            : IrregularEventViewController(service: trackerService)
        
        editVC.trackerToEdit = tracker
        editVC.completedDaysCount = completedDays
        editVC.delegate = self
        editVC.modalPresentationStyle = .pageSheet
        present(editVC, animated: true)
    }
    
    private func updateEmptyState(with state: State) {
        switch state {
        case .empty:
            emptyStateView.isHidden = false
            
            let isSearching = searchController.isActive &&
                             !(searchController.searchBar.text?.isEmpty ?? true)
            
            if isSearching {
                emptyStateImageView.image = UIImage(resource: .errorStub)
                emptyStateLabel.text = "Ничего не найдено"
            } else {
                emptyStateImageView.image = UIImage(resource: .stub)
                emptyStateLabel.text = "Что будем отслеживать?"
            }
            
        case .content:
            emptyStateView.isHidden = true
        }
        
        collectionView.reloadData()
    }
    
    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(HeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: HeaderView.identifier)
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: "TrackerCell")
    }
    
    private func showDeleteTrackerAlert(at indexPath: IndexPath) {
        let alertVC = DeleteConfirmationViewController(message: "Уверены, что хотите удалить трекер?")
        alertVC.modalPresentationStyle = .overCurrentContext
        
        alertVC.onDelete = { [weak self] in
            self?.viewModel.deleteTracker(at: indexPath)
        }
        
        present(alertVC, animated: true)
    }
}

// MARK: - UICollectionViewDataSource
extension TrackerView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.numberOfItems(in: section)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "TrackerCell",
            for: indexPath
        ) as? TrackerCell else {
            return UICollectionViewCell()
        }
        
        let model = viewModel.cellModel(at: indexPath, date: datePicker.date)
        cell.configure(with: model)
        cell.delegate = self
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        viewModel.numberOfSections()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension TrackerView: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: 167, height: 148)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        CGSize(width: collectionView.frame.width, height: 44)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 0, left: 16, bottom: 12, right: 16)
    }
}

// MARK: - UICollectionViewDelegate
extension TrackerView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }
        
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: HeaderView.identifier,
            for: indexPath
        ) as! HeaderView
        
        let title = viewModel.categoryTitle(for: indexPath.section)
        header.configure(with: title)
        
        return header
    }
    
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let tracker = viewModel.tracker(at: indexPath)
        
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            let pinTitle = tracker.isPinned ? "Открепить" : "Закрепить"
            
            let pinAction = UIAction(title: pinTitle) { [weak self] _ in
                self?.viewModel.togglePin(at: indexPath)
            }
            
            let editAction = UIAction(title: "Редактировать") { [weak self] _ in
                self?.showEditTrackerScreen(at: indexPath)
            }
            
            let deleteAction = UIAction(title: "Удалить", attributes: .destructive) { [weak self] _ in
                self?.showDeleteTrackerAlert(at: indexPath)
            }
            
            return UIMenu(title: "", children: [pinAction, editAction, deleteAction])
        }
    }
}

// MARK: - TrackerCellDelegate
extension TrackerView: TrackerCellDelegate {
    func didTapCheckButton(cell: TrackerCell) {
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        viewModel.toggleTracker(at: indexPath, date: datePicker.date)
    }
}

// MARK: - CreateTrackerDelegate
extension TrackerView: CreateTrackerDelegate {
    func didCreateTracker(name: String, schedule: [Int], emoji: String, color: UIColor, category: String,isHabit: Bool) {
        viewModel.createTracker(
            name: name,
            schedule: schedule,
            emoji: emoji,
            color: color,
            categoryTitle: category,
            isHabit: isHabit
        )
    }
    
    func didUpdateTracker(tracker: Tracker, name: String, schedule: [Int], emoji: String, color: UIColor, category: String) {
        viewModel.updateTracker(
            trackerID: tracker.id,
            name: name,
            schedule: schedule,
            emoji: emoji,
            color: color,
            categoryTitle: category
        )
    }
}

// MARK: - UISearchResultsUpdating
extension TrackerView: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.updateVisibleCategories(date: datePicker.date, searchText: searchController.searchBar.text ?? "")
    }
}
