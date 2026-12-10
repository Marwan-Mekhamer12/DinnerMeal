//
//  ViewController.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 23/11/2026.
//

import UIKit
import Combine

@MainActor
class Home: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    private let searchController = UISearchController(searchResultsController: nil)
    
    private var arrData = [Category]()
    private let viewModel = CategoriesViewModel()
    private var hasLoad = false
    private var currentTask: Task<Void, Never>?
    private var cancelLabel = Set<AnyCancellable>()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        startUP()
        
    }
    
    // loadData from ViewModel
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        guard !hasLoad else {return}
        hasLoad = true
        currentTask = Task { [weak self] in
            await self?.viewModel.loadData()
        }
        return
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        currentTask?.cancel()
    }
    
    private func startUP() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.layer.cornerRadius = 30
        bindingData()
        querySearch()
    }
    
    private func bindingData() {
        viewModel.$filterData
            .receive(on: DispatchQueue.main)
            .sink { [weak self] data in
                self?.arrData = data
                // loading Collection
                self?.collectionView.reloadData()
            }
            .store(in: &cancelLabel)
        
        // alert show
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.alertShow(error)
                }
            }
            .store(in: &cancelLabel)
    }
    
    private func alertShow(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "DisMiss", style: .cancel))
        present(alert, animated: true)
    }
    
}

// CollectionView

extension Home: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let items = viewModel.indexPath(at: indexPath.row)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "home", for: indexPath) as! HomeCollectionCell
        cell.setUp(items: items)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let items = viewModel.indexPath(at: indexPath.row)
        if let vc = storyboard?.instantiateViewController(identifier: "selecteachcategory") as? SelectEachCategory {
            vc.categoryName = items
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

// Search Controller
extension Home: UISearchResultsUpdating {
    
    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text ?? ""
        viewModel.filterQuery(with: query)
    }
    
    private func querySearch() {
        navigationItem.searchController = searchController
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Category..."
        definesPresentationContext = false
    }
    
    
    
}
