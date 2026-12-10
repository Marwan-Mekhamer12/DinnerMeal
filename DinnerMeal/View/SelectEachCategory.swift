//
//  SelectEachCategory.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 01/12/2026.
//

import UIKit
import Combine

@MainActor
class SelectEachCategory: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    private var arrData = [Meal]()
    private let viewModel = MealViewModel()
    private let searchController = UISearchController(searchResultsController: nil)
    private var hasLoad = false
    private var cancelLabel = Set<AnyCancellable>()
    private var currentTask: Task<Void, Never>?
    
    var categoryName: Category?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        started()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        guard !hasLoad else {return}
        hasLoad = true
        currentTask = Task { [weak self] in
            guard let self, let categoryTitle = self.categoryName?.strCategory else {return}
            await self.viewModel.loadData(category: categoryTitle)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        currentTask?.cancel()
    }
    
    private func started() {
        collectionView.delegate = self
        collectionView.dataSource = self
        binding()
        querySearch()
    }
    
    private func binding() {
        viewModel.$filterData
            .receive(on: DispatchQueue.main)
            .sink {[weak self] data in
                self?.arrData = data
                self?.collectionView.reloadData()
            }
            .store(in: &cancelLabel)
        
        // Show Alert
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink{ [weak self] error in
                if let error = error{
                    self?.showAlert(error)
                }
                return
            }
            .store(in: &cancelLabel)
    }
    
    
    private func showAlert(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        present(alert, animated: true)
    }
}

extension SelectEachCategory: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let items = viewModel.indexPath(at: indexPath.row)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "selecteachcategorycell", for: indexPath) as! SelectEachCategoryCell
        cell.setUp(items: items)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let items = viewModel.indexPath(at: indexPath.row)
        if let vc = storyboard?.instantiateViewController(withIdentifier: "foodselected") as? FoodSelectedVC {
            vc.meal = items
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        return CGSize(width: self.view.frame.width * 0.44, height: self.view.frame.width * 0.44)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 1
    }
}

extension SelectEachCategory: UISearchResultsUpdating {
    
    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text ?? ""
        viewModel.queryFilter(with: query)
    }
    
    private func querySearch() {
        navigationItem.searchController = searchController
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Meal..."
        definesPresentationContext = false
    }
    
    
}
