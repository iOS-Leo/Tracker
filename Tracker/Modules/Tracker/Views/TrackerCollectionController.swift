//
//  TrackerCollectionController.swift
//  Tracker
//
//  Created by Leo Gabuev on 07.07.2026.
//

import UIKit

final class TrackerCollectionController: NSObject {
    
    // MARK: - Data
    
    private let emojis = TrackerCreationConstants.emojis
    private let colors = TrackerCreationConstants.colors
    
    private var selectedEmojiIndexPath: IndexPath?
    private var selectedColorIndexPath: IndexPath?
    
    // MARK: - Output
    
    var onSelectEmoji: ((String) -> Void)?
    var onSelectColor: ((UIColor) -> Void)?
}

// MARK: - UICollectionViewDataSource

extension TrackerCollectionController: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        2
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        
        switch section {
        case 0: return emojis.count
        default: return colors.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: SelectionCell.identifier,
            for: indexPath
        ) as? SelectionCell else {
            return UICollectionViewCell()
        }
        
        configureCell(cell, at: indexPath)
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension TrackerCollectionController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        
        switch indexPath.section {
        case 0:
            handleEmojiSelection(collectionView, indexPath: indexPath)
            
        case 1:
            handleColorSelection(collectionView, indexPath: indexPath)
            
        default:
            break
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackerCollectionController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: 52, height: 52)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 8, left: 16, bottom: 24, right: 16)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        5
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        0
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        referenceSizeForHeaderInSection section: Int) -> CGSize {
        CGSize(width: collectionView.frame.width, height: 50)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        
        guard let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: HeaderView.identifier,
            for: indexPath
        ) as? HeaderView else {
            return UICollectionReusableView()
        }
        
        // Исправлено: перенаправили пути на новую структуру Constants.Text.Labels
        let title = (indexPath.section == 0) ? Constants.Text.Labels.emoji : Constants.Text.Labels.color
        header.configure(with: title)
        
        return header
    }
}

// MARK: - Public setup

extension TrackerCollectionController {
    
    func registerCells(for collectionView: UICollectionView) {
        collectionView.register(
            SelectionCell.self,
            forCellWithReuseIdentifier: SelectionCell.identifier
        )
        
        collectionView.register(
            HeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: HeaderView.identifier
        )
    }
}

// MARK: - Private logic

private extension TrackerCollectionController {
    
    func configureCell(_ cell: SelectionCell, at indexPath: IndexPath) {
        
        if indexPath.section == 0 {
            let emoji = emojis[indexPath.row]
            let isSelected = (selectedEmojiIndexPath == indexPath)
            cell.configureEmoji(emoji, isSelected: isSelected)
            
        } else {
            let color = colors[indexPath.row]
            let isSelected = (selectedColorIndexPath == indexPath)
            cell.configureColor(color, isSelected: isSelected)
        }
    }
    
    func handleEmojiSelection(_ collectionView: UICollectionView,
                              indexPath: IndexPath) {
        
        let previous = selectedEmojiIndexPath
        selectedEmojiIndexPath = indexPath
        
        reload(collectionView, new: indexPath, old: previous)
        
        let emoji = emojis[indexPath.row]
        onSelectEmoji?(emoji)
    }
    
    func handleColorSelection(_ collectionView: UICollectionView,
                              indexPath: IndexPath) {
        
        let previous = selectedColorIndexPath
        selectedColorIndexPath = indexPath
        
        reload(collectionView, new: indexPath, old: previous)
        
        let color = colors[indexPath.row]
        onSelectColor?(color)
    }
    
    func reload(_ collectionView: UICollectionView,
                new: IndexPath,
                old: IndexPath?) {
        
        var indexPaths = [new]
        if let old { indexPaths.append(old) }
        
        collectionView.reloadItems(at: indexPaths)
    }
}
