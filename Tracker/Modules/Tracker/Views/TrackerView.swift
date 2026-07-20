//
//  TrackerView.swift
//  Tracker
//
//  Created by Leo Gabuev on 27.05.2026.
//

import UIKit

final class TrackerView: UIViewController {
    
    // MARK: - Properties
    private let viewModel: TrackerViewModel
    private let trackerService: TrackerServiceProtocol
    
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
        button.setImage(UIImage(resource: .plus), for: .normal)
        button.tintColor = AppColors.primaryText
        button.addTarget(self, action: #selector(addTapped), for: .touchUpInside)
        return UIBarButtonItem(customView: button)
    }()
    
    private lazy var searchController: UISearchController = {
        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchBar.placeholder = Constants.Text.Placeholders.search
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
        label.text = Constants.Text.Labels.whatToTrack
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .gray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = AppColors.primaryBackground
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    private lazy var filterButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(Constants.Text.Buttons.filters, for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 22
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(filterTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Init
    init(service: TrackerServiceProtocol) {
        self.trackerService = service
        self.viewModel = TrackerViewModel(service: service)
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupCollectionView()
        setupNavigationBar()
        setupView()
        setupConstraints()
        
        viewModel.onStateChanged = { [weak self] state in
            guard let self else { return }
            
            switch state {
            case .noData(let date), .noResults(let date):
                self.datePicker.date = date
                self.updateEmptyState(with: state)
                self.collectionView.reloadData()
                
            case .content(_, let date):
                self.datePicker.date = date
                self.updateEmptyState(with: state)
            }
        }
        viewModel.loadTrackers()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsService.shared.logOpenClose(event: "open")
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        AnalyticsService.shared.logOpenClose(event: "close")
    }
    
    // MARK: - Actions
    @objc private func addTapped() {
        AnalyticsService.shared.logClick(item: "add_track")
        
        let createTrackerVC = CreateTrackerViewController(service: trackerService)
        createTrackerVC.delegate = self
        createTrackerVC.modalPresentationStyle = .pageSheet
        present(createTrackerVC, animated: true)
    }
    
    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        viewModel.updateVisibleCategories(date: datePicker.date, searchText: searchController.searchBar.text ?? "")
    }
    
    @objc private func filterTapped() {
        AnalyticsService.shared.logClick(item: "filter")
        
        let currentFilter = viewModel.getCurrentFilter()
        
        let filterVC = FilterViewController(currentFilter: currentFilter)
        filterVC.delegate = self
        filterVC.modalPresentationStyle = .pageSheet
        
        present(filterVC, animated: true)
    }
    
    // MARK: - Setup Methods
    private func setupView() {
        view.addSubview(collectionView)
        view.addSubview(emptyStateView)
        
        emptyStateView.addSubview(emptyStateImageView)
        emptyStateView.addSubview(emptyStateLabel)
        
        view.addSubview(filterButton)
    }
    
    private func setupNavigationBar() {
        title = Constants.Text.Titles.trackers
        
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
            
            datePicker.widthAnchor.constraint(equalToConstant: 110),
            
            filterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            filterButton.widthAnchor.constraint(equalToConstant: 140),
            filterButton.heightAnchor.constraint(equalToConstant: 44),
            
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
        case .noData:
            emptyStateView.isHidden = false
            filterButton.isHidden = true
            
            emptyStateImageView.image = UIImage(resource: .stub)
            emptyStateLabel.text = Constants.Text.Labels.whatToTrack
            
        case .noResults:
            emptyStateView.isHidden = false
            filterButton.isHidden = false
            
            emptyStateImageView.image = UIImage(resource: .errorStub)
            emptyStateLabel.text = Constants.Text.Labels.nothingFound
            
        case .content:
            emptyStateView.isHidden = true
            filterButton.isHidden = false
        }
    }
    
    private func setupCollectionView() {
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(HeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: HeaderView.identifier)
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: "TrackerCell")
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 80, right: 0)
        collectionView.scrollIndicatorInsets = collectionView.contentInset
    }
    
    private func showDeleteTrackerAlert(at indexPath: IndexPath) {
        let alertVC = DeleteConfirmationViewController(message: Constants.Text.Alerts.deleteTrackerConfirm)
        alertVC.modalPresentationStyle = .overCurrentContext
        
        alertVC.onDelete = { [weak self] in
            self?.viewModel.deleteTracker(at: indexPath)
        }
        
        present(alertVC, animated: true)
    }
    
    private func updateFilterButtonAppearance() {
        let isActive = viewModel.isFilterActive()
        filterButton.setTitleColor(isActive ? .red : .white, for: .normal)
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
            let pinTitle = tracker.isPinned ? Constants.Text.ContextMenu.unpin : Constants.Text.ContextMenu.pin
            
            let pinAction = UIAction(title: pinTitle) { [weak self] _ in
                self?.viewModel.togglePin(at: indexPath)
            }
            
            let editAction = UIAction(title: Constants.Text.ContextMenu.edit) { [weak self] _ in
                AnalyticsService.shared.logClick(item: "edit")
                self?.showEditTrackerScreen(at: indexPath)
            }
            
            let deleteAction = UIAction(title: Constants.Text.ContextMenu.delete, attributes: .destructive) { [weak self] _ in
                AnalyticsService.shared.logClick(item: "delete")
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
        
        AnalyticsService.shared.logClick(item: "track")
        
        viewModel.toggleTracker(at: indexPath, date: datePicker.date)
        
        collectionView.reconfigureItems(at: [indexPath])
    }
}

// MARK: - CreateTrackerDelegate
extension TrackerView: CreateTrackerDelegate {
    func didCreateTracker(name: String, schedule: [Int], emoji: String, color: UIColor, category: String, isHabit: Bool) {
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

extension TrackerView: FilterViewControllerDelegate {
    func didSelectFilter(_ filter: TrackerFilterType) {
        viewModel.applyFilter(filter)
        updateFilterButtonAppearance()
    }
}
