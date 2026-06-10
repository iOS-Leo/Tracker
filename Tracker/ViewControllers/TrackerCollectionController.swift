//
//  TrackerCollectionController.swift
//  Tracker
//
//  Created by Leo Gabuev on 09.06.2026.
//

import UIKit

final class TrackerCollectionController: NSObject, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    private var selectedEmojiIndexPath: IndexPath?
    private var selectedColorIndexPath: IndexPath?
    
    
    var onSelectEmoji: ((String) -> Void)?
    var onSelectColor: ((UIColor) -> Void)?
    
    func registerCells(for collectionView: UICollectionView) {
        collectionView.register(SelectionCell.self, forCellWithReuseIdentifier: SelectionCell.identifier)
        collectionView.register(HeaderView.self,forSupplementaryViewOfKind:UICollectionView.elementKindSectionHeader,withReuseIdentifier: HeaderView.identifier)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        
        guard let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: HeaderView.identifier,
            for: indexPath
        ) as? HeaderView else { return UICollectionReusableView() }
        
        header.configure(with: indexPath.section == 0 ? "Emoji" : "Цвет")
        return header
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 8, left: 16, bottom: 24, right: 16)
    }
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 50)
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int { 2 }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        section == 0 ? TrackerCreationConstants.emojis.count : TrackerCreationConstants.colors.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: SelectionCell.identifier, for: indexPath) as? SelectionCell else {
            return UICollectionViewCell()
        }
        
        if indexPath.section == 0 {
            let emoji = TrackerCreationConstants.emojis[indexPath.row]
            let isSelected = (selectedEmojiIndexPath == indexPath)
            cell.configureEmoji(emoji, isSelected: isSelected)
        } else {
            let color = TrackerCreationConstants.colors[indexPath.row]
            let isSelected = (selectedColorIndexPath == indexPath)
            cell.configureColor(color, isSelected: isSelected)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 52, height: 52)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.section == 0 {

            let oldIndexPath = selectedEmojiIndexPath
            selectedEmojiIndexPath = indexPath
            
            var indexPathsToReload = [indexPath]
            if let old = oldIndexPath { indexPathsToReload.append(old) }
            
            collectionView.reloadItems(at: indexPathsToReload)
            
            onSelectEmoji?(TrackerCreationConstants.emojis[indexPath.row])
        } else {
            let oldIndexPath = selectedColorIndexPath
            selectedColorIndexPath = indexPath
            
            var indexPathsToReload = [indexPath]
            if let old = oldIndexPath { indexPathsToReload.append(old) }
            
            collectionView.reloadItems(at: indexPathsToReload)
            
            onSelectColor?(TrackerCreationConstants.colors[indexPath.row])
        }
    }
}
