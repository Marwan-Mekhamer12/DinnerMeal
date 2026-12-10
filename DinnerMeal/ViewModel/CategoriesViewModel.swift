//
//  CategoriesViewModel.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 23/11/2026.
//

import Foundation
import Combine

protocol CategoriesViewModelProtocol {
    func loadData() async
}

@MainActor
final class CategoriesViewModel: ObservableObject, CategoriesViewModelProtocol {
    
    @Published private(set) var arrData = [Category]()
    @Published private(set) var filterData = [Category]()
    @Published private(set) var isLoad = false
    @Published private(set) var errorMessage: String?
    private var isSearching = false
    
    let manager: ApiManagerProtocol
    init(manager: ApiManagerProtocol = ApiManager()) {
        self.manager = manager
    }
    
    func loadData() async {
        isLoad = true; defer{isLoad = false}
        errorMessage = nil
        do {
            let response: CategoriesResponse = try await manager.fetchApi(.categories)
            self.arrData.append(contentsOf: response.categories)
            self.filterData = arrData
        } catch is CancellationError {
            return
        } catch {
            errorMessage = "Error in Category ViewModel: \(error)"
        }
    }
    
    func indexPath(at index: Int) -> Category {
        return filterData[index]
    }
    
    func filterQuery(with query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        isSearching = !trimmed.isEmpty
        filterData = isSearching ? arrData.filter {
            $0.strCategory.localizedStandardContains(trimmed)} : arrData
    }
    
}
