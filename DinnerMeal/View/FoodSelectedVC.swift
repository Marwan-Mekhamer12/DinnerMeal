//
//  FoodSelectedVC.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 05/12/2026.
//

import UIKit
import Combine

@MainActor
class FoodSelectedVC: UIViewController {
    
    @IBOutlet weak var imgURL: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var desctiptionLable: UILabel!
    @IBOutlet weak var btnSeeMore: UIButton!
    
    var detail: MealDetail?
    var meal: Meal?
    
    private var likeButton: UIBarButtonItem!
    
    private let viewModel = FoodDetailsViewModel()
    private var currentTask: Task<Void, Never>?
    private var cancelLabel = Set<AnyCancellable>()
    private var hasLoad = false
    private var btnSeeMoreToggle = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        started()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        guard !hasLoad, let id = meal?.idMeal else {return}
        hasLoad = true
        currentTask = Task { [weak self] in
            await self?.viewModel.loadData(id)
            
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        currentTask?.cancel()
    }
    
    private func started() {
        
        titleLabel.text = meal?.strMeal
        desctiptionLable.text = detail?.strInstructions  // return nil
        desctiptionLable.numberOfLines = 2
        print(detail?.strInstructions ?? "No Introduction")
        print(detail?.id.count ?? 0)
        favoriteButtonItems()
        bindingData()
        currentTask = Task { [weak self] in
            await self?.loadingDetails()
        }
    }
    
    private func bindingData() {
        viewModel.$arrData
            .compactMap{$0}  // بيحل مشكله الاليرت اللي بتظهر في الاول، ، كمان مشكله ال نيل اللي كانت بتمسح الداتا
            .receive(on: DispatchQueue.main)
            .sink { [weak self] details in
                self?.detail = details
                self?.desctiptionLable.text = details.strInstructions
            }
            .store(in: &cancelLabel)
        
        // Show Message Error
        viewModel.$message
            .compactMap{$0}
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                self?.showAlertError(message)
            }
            .store(in: &cancelLabel)
    }
    
    private func loadingDetails() async  {
        
        if Task.isCancelled {return}
        guard let imageURL = meal?.strMealThumb, let url = URL(string: imageURL) else {return}
        
        if let cache = imageCache.shared.objectImage(url.absoluteString){
            imgURL.image = cache
            return
        }
        
        do {
            let (data,_) = try await URLSession.shared.data(from: url)
            if Task.isCancelled {return}
            if let image = UIImage(data: data){
                imageCache.shared.setObjectImage(image, for: url.absoluteString)
                self.imgURL.image = image
            }
        } catch {
            return
        }
        
    }
    
    private func favoriteButtonItems() {
        likeButton = UIBarButtonItem(image: UIImage(systemName: "heart"), style: .done, target: self, action: #selector(favoriteButton))
        likeButton.tintColor = .red
        navigationItem.rightBarButtonItem = likeButton
        updateHeartIcon()
    }
    
    @objc
    func favoriteButton() {
        
        guard let meal, let id = Int(meal.idMeal) else { return }
        if FavoriteFoods.shared.isFavorite(id) {
            FavoriteFoods.shared.remove(id)
        } else {
            FavoriteFoods.shared.addFavorite(id, meal.strMeal, meal.strMealThumb)
        }
        updateHeartIcon()
        
    }
    
    private func updateHeartIcon() {
        guard let id = Int(meal?.idMeal ?? "") else { return }
        likeButton.image = UIImage(systemName: FavoriteFoods.shared.isFavorite(id) ? "heart.fill" : "heart")
    }
    
    // Show Alert
    private func showAlertError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        present(alert, animated: true)
    }
    
    
    
    @IBAction func seeMoreAction(_ sender: UIButton) {
        btnSeeMoreToggle.toggle()
        desctiptionLable.numberOfLines = btnSeeMoreToggle ? 2 : 0
        desctiptionLable.invalidateIntrinsicContentSize()
        let title = btnSeeMoreToggle ? "see more" : "hide"
        btnSeeMore.setTitle(title, for: .normal)
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }
    
}
