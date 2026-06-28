//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 27.05.2026.
//


import UIKit

final class TrackerViewController: UIViewController {
    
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
    
    // MARK: - Data Models
    private let store = TrackerStore()
    private var categories: [TrackerCategory] = []
    private var completedTrackers: Set<TrackerRecord> = []
    private var visibleCategories: [TrackerCategory] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        loadTrackersFromStore()
        store.delegate = self
        collectionView.dataSource = self
        collectionView.delegate = self
        
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: "TrackerCell")
        
        setupNavigationBar()
        setupView()
        setupConstraints()
        reloadPlaceholder()
    }
    
    // MARK: - Actions
    @objc private func addTapped() {
        let createTrackerVC = CreateTrackerViewController()
        createTrackerVC.delegate = self
        createTrackerVC.modalPresentationStyle = .pageSheet
        present(createTrackerVC, animated: true, completion: nil)
    }
    
    @objc private func datePickerValueChanged(_ sender: UIDatePicker) {
        updateVisibleCategories()
        reloadPlaceholder()
    }
    
    
    // MARK: - Setup Methods
    
    private func updateVisibleCategories() {
        let calendar = Calendar.current
        let selectedWeekday = calendar.component(.weekday, from: datePicker.date)
        let searchText = searchController.searchBar.text?.lowercased() ?? ""
        
        visibleCategories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                let matchesDay = tracker.schedule.contains(selectedWeekday)
                let matchesSearch = searchText.isEmpty || tracker.title.lowercased().contains(searchText)
                return matchesDay && matchesSearch
            }
            
            if trackers.isEmpty { return nil }
            return TrackerCategory(title: category.title, trackers: trackers)
        }
        
        emptyStateView.isHidden = !visibleCategories.isEmpty
        collectionView.reloadData()
    }
    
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
        
        datePicker.addTarget(self,action: #selector(datePickerValueChanged(_:)),for: .valueChanged)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
        
        navigationItem.searchController = searchController
        searchController.searchResultsUpdater = self
    }
    
    private func isTrackerCompleted(_ tracker: Tracker) -> Bool {
        return completedTrackers.contains { record in
            record.trackerId == tracker.id && Calendar.current.isDate(record.date, inSameDayAs: datePicker.date)
        }
    }
    
    private func reloadPlaceholder() {
        let hasVisibleTrackers = categories.contains { category in
            !getVisibleTrackers(for: category).isEmpty
        }
        emptyStateView.isHidden = hasVisibleTrackers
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
    
    private func getVisibleTrackers(for category: TrackerCategory) -> [Tracker] {
        let calendar = Calendar.current
        let selectedDate = datePicker.date
        let selectedWeekday = calendar.component(.weekday, from: selectedDate)
        
        return category.trackers.filter { tracker in
            tracker.schedule.contains(selectedWeekday)
        }
    }
    
    private func loadTrackersFromStore() {
        let categoryStore = TrackerCategoryStore()
        var defaultCategory = categoryStore.categories.first(where: { $0.title == "Без категории" })
        
        if defaultCategory == nil {
            do {
                defaultCategory = try categoryStore.createCategory(title: "Без категории")
                print("Создана дефолтная категория 'Без категории'")
            } catch {
                print(" Не удалось создать категорию: \(error)")
                return
            }
        }
        
        let coreDataTrackers = store.trackers
        var trackersWithoutCategory: [Tracker] = []
        
        for cdTracker in coreDataTrackers {
            let tracker = Tracker(
                id: cdTracker.id ?? UUID(),
                title: cdTracker.title ?? "",
                emoji: cdTracker.emoji ?? "",
                color: (cdTracker.color as? UIColor) ?? .systemBlue,
                schedule: cdTracker.schedule?.components(separatedBy: ",").compactMap { Int($0) } ?? [],
                isHabit: cdTracker.isHabit
            )
            trackersWithoutCategory.append(tracker)
        }
        
        if !trackersWithoutCategory.isEmpty {
            categories = [TrackerCategory(title: "Без категории", trackers: trackersWithoutCategory)]
        } else {
            categories = []
        }
        updateVisibleCategories()
        reloadPlaceholder()
    }
}

extension TrackerViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return visibleCategories[section].trackers.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TrackerCell", for: indexPath) as? TrackerCell else {
            return UICollectionViewCell()
        }
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        let isFutureDate = datePicker.date > Date()
        cell.checkButton.isEnabled = !isFutureDate
        cell.checkButton.alpha = isFutureDate ? 0.5 : 1.0
        
        
        let isCompleted = isTrackerCompleted(tracker)
        let completedDays = completedTrackers.filter { $0.trackerId == tracker.id }.count
        
        cell.titleLabel.text = tracker.title
        cell.backgroundColor = .clear
        cell.cardView.backgroundColor = tracker.color
        cell.emojiLabel.text = tracker.emoji
        cell.delegate = self
        
        cell.configure(with: tracker, isCompleted: isCompleted, completedDays: completedDays)
        
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return visibleCategories.count
    }
}

extension TrackerViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 167, height: 148)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 54, left: 16, bottom: 12, right: 16)
    }
}

// MARK: - TrackerCellDelegate
extension TrackerViewController: TrackerCellDelegate {
    func didTapCheckButton(cell: TrackerCell) {
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        
        let today = Calendar.current.startOfDay(for: datePicker.date)
        let record = TrackerRecord(trackerId: tracker.id, date: today)
        
        if !completedTrackers.insert(record).inserted {
            completedTrackers.remove(record)
        }
        collectionView.reloadItems(at: [indexPath])
    }
}
extension TrackerViewController: CreateTrackerDelegate {
    func didCreateTracker(name: String, schedule: [Int], emoji: String, color: UIColor) {
        let categoryStore = TrackerCategoryStore()
        
        guard let defaultCategory = categoryStore.categories.first(where: { $0.title == "Без категории" }) else {
            print("Категория не найдена! Создаем новую...")
            
            do {
                let newCategory = try categoryStore.createCategory(title: "Без категории")
                saveTracker(with: newCategory, name: name, schedule: schedule, emoji: emoji, color: color)
            } catch {
                print(" Не удалось создать категорию и трекер: \(error)")
            }
            return
        }
        saveTracker(with: defaultCategory, name: name, schedule: schedule, emoji: emoji, color: color)
    }
    
    private func saveTracker(with category: TrackerCategoryCoreData,
                             name: String,
                             schedule: [Int],
                             emoji: String,
                             color: UIColor) {
        do {
            try store.createTracker(
                title: name,
                emoji: emoji,
                color: color,
                schedule: schedule,
                isHabit: true,
                categoryTitle: category.title ?? "Без категории" 
            )
            print("Трекер '\(name)' успешно сохранен!")
            
        } catch {
            print("Не удалось сохранить трекер: \(error)")
        }
    }
}

extension TrackerViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        updateVisibleCategories()
    }
}

extension TrackerViewController: TrackerStoreDelegate {
    func trackerStoreDidUpdate() {
        loadTrackersFromStore()
    }
}
