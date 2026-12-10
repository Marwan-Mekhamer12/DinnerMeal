//
//  SelectEachCategoryCell.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 01/12/2026.
//

import UIKit


class SelectEachCategoryCell: UICollectionViewCell {
    
    @IBOutlet weak var cellShape: UIView?
    @IBOutlet weak var imgURL: UIImageView?
    @IBOutlet weak var title: UILabel!
    
    
    private var currentTask: Task<Void, Never>?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        cellShape?.layer.cornerRadius = 30
        cellShape?.layer.shadowColor = UIColor.black.cgColor
        cellShape?.layer.shadowOpacity = 0.15
        cellShape?.layer.shadowOffset = CGSize(width: 0, height: 3)
        cellShape?.layer.shadowRadius = 6
        cellShape?.layer.masksToBounds = false
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        cellShape?.layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: 30).cgPath
    }
    
    func setUp(items: Meal?) {
        imgURL?.image = nil
        title.text = items?.strMeal
        
        imgURL?.layer.cornerRadius = 30
        imgURL?.layer.shadowColor = .some(CGColor(red: 0.2, green: 0.3, blue: 0.2, alpha: 0.1))
        currentTask?.cancel()
        
        let image = items?.strMealThumb
        
        currentTask = Task { [weak self] in
            await self?.loadImage(image ?? "")
        }
        
    }
    
    func loadImage(_ urlString: String) async {
        if Task.isCancelled {return}
        
        if let cache = imageCache.shared.objectImage(urlString) {
            await MainActor.run { [weak self] in
                self?.imgURL?.image = cache
            }
            return
        }
        
        guard let url = URL(string: urlString) else {return}
        do {
            print("URL:", url)
            let (data, _) = try await URLSession.shared.data(from: url)
            print("RAW:", String(data: data, encoding: .utf8) ?? "nil")
            if Task.isCancelled {return}
            if let image = UIImage(data: data) {
                imageCache.shared.setObjectImage(image, for: urlString)
                await MainActor.run { [weak self] in
                    self?.imgURL?.image = image
                }
                return
            }
            
        } catch {
            print("Error in Collection Home Cell")
            return
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        currentTask?.cancel()
        currentTask = nil
        imgURL?.image = nil
        
    }
    
    
}
