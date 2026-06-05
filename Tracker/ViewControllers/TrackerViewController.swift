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
    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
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
        collectionView.reloadData()
        reloadPlaceholder()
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
        
        datePicker.addTarget(self,action: #selector(datePickerValueChanged(_:)),for: .valueChanged)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
        
        navigationItem.searchController = searchController
    }
    
    private func isTrackerCompleted(_ tracker: Tracker) -> Bool {
        return completedTrackers.contains { record in
            record.trackerId == tracker.id && Calendar.current.isDate(record.date, inSameDayAs: datePicker.date)
        }
    }
    
    private func reloadPlaceholder() {
        let isHidden = !categories.isEmpty && !categories[0].trackers.isEmpty
        emptyStateView.isHidden = isHidden
        
        var hasVisibleTrackers = false
        for section in 0..<categories.count {
            if !getVisibleTrackers(for: section).isEmpty {
                hasVisibleTrackers = true
                break
            }
        }
        
        // Если видимых трекеров нет — показываем заглушку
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
    
    private func getVisibleTrackers(for section: Int) -> [Tracker] {
        let calendar = Calendar.current
        let selectedDate = datePicker.date
        let selectedWeekday = calendar.component(.weekday, from: selectedDate)
        
        return categories[section].trackers.filter { tracker in
            return tracker.schedule.contains(selectedWeekday)
        }
    }
}

extension TrackerViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guard !categories.isEmpty else { return 0 }
        
        return getVisibleTrackers(for: section).count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TrackerCell", for: indexPath) as? TrackerCell else {
            return UICollectionViewCell()
        }
        
        let isFutureDate = datePicker.date > Date()
        cell.checkButton.isEnabled = !isFutureDate
        cell.checkButton.alpha = isFutureDate ? 0.5 : 1.0
        
        let tracker = getVisibleTrackers(for: indexPath.section)[indexPath.row]
        
        let isCompleted = isTrackerCompleted(tracker)
        
        cell.titleLabel.text = tracker.title
        cell.backgroundColor = .clear
        cell.cardView.backgroundColor = tracker.color
        cell.emojiLabel.text = tracker.emoji
        cell.delegate = self
        
        cell.setCompleted(isCompleted: isCompleted)
        
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return categories.isEmpty ? 0 : categories.count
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
        let tracker = getVisibleTrackers(for: indexPath.section)[indexPath.row]
        let isCompleted = isTrackerCompleted(tracker)
        
        if isCompleted {
            completedTrackers.removeAll {
                $0.trackerId == tracker.id && Calendar.current.isDate($0.date, inSameDayAs: datePicker.date)
            }
        } else {
            let record = TrackerRecord(trackerId: tracker.id, date: datePicker.date)
            completedTrackers.append(record)
        }
        collectionView.reloadItems(at: [indexPath])
    }
}



extension TrackerViewController: CreateTrackerDelegate {
    
    func didCreateTracker(name: String, schedule: [Int]) {
        let newTracker = Tracker(
            id: UUID(),
            title: name,
            emoji: "😪",
            color: .green,
            schedule: schedule,
            isHabit: true
        )
        if categories.isEmpty {
            let newCategory = TrackerCategory(title: "Без категории", trackers: [newTracker])
            categories.append(newCategory)
        } else {
            var trackers = categories[0].trackers
            trackers.append(newTracker)
            categories[0] = TrackerCategory(title: categories[0].title, trackers: trackers)
        }
        
        collectionView.reloadData()
        reloadPlaceholder()
    }
}

