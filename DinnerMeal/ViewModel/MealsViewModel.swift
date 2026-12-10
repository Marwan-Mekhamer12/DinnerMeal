//
//  MealsViewModel.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 01/12/2026.
//

import Foundation
import Combine

protocol MealsViewModelProtocols {
    func loadData(category: String) async
}

@MainActor
final class MealViewModel: ObservableObject, MealsViewModelProtocols {
    
    @Published private(set) var arrData = [Meal]()
    @Published private(set) var filterData = [Meal]()
    @Published private(set) var isLoad = false
    @Published private(set) var errorMessage: String?
    private var isSearching = false
    
    let manager: ApiManagerProtocol
    init(manager: ApiManagerProtocol = ApiManager()) {
        self.manager = manager
    }
    
    func loadData(category: String) async {
        isLoad = true; defer{isLoad = false}
        errorMessage = nil
        do {
            let response: MealsResponse = try await manager.fetchApi(.meals(category: category))
            self.arrData = response.meals ?? []
            self.filterData = arrData
        } catch is CancellationError {
            return
        } catch {
            errorMessage = "Error in Meals View Controller \(error)"
        }
    }
    
    func indexPath(at index: Int) -> Meal {
        return filterData[index]
    }
    
    func queryFilter(with query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        isSearching = !trimmed.isEmpty
        filterData = isSearching ?
        arrData.filter {$0.strMeal.localizedStandardContains(trimmed)} : arrData
    }
}
