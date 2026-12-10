//
//  FoodDetailsViewModel.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 06/12/2026.
//

import Foundation
import Combine

protocol FoodDetailsViewModelProtocol {
    func loadData(_ mealId: String) async
}

@MainActor
final class FoodDetailsViewModel: ObservableObject, FoodDetailsViewModelProtocol {
    
    @Published private(set) var arrData: MealDetail?
    @Published private(set) var isLoad = false
    @Published private(set) var message: String?
    
    let manager: ApiManagerProtocol
    init(manager: ApiManagerProtocol = ApiManager()) {
        self.manager = manager
    }
    
    func loadData(_ mealId: String) async {
        isLoad = true; defer{isLoad = false}
        message = nil
        do {
            let response: MealDetailResponse = try await manager.fetchApi(.mealDetails(id: mealId))
            guard let first = response.meals?.first else {
                message = "Meal not found in Food Details View Model"
                return
            }
            arrData = first
        } catch is CancellationError{
            return
        } catch {
            message = "Error in Food Details View Model."
        }
        
    }
}
