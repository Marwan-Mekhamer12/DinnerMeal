//
//  LunchEndPoint.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 23/11/2026.
//

import Foundation

enum LunchEndPoint {
    case categories
    case meals(category: String)
    case mealDetails(id: String)

    var path: String {
        switch self {
        case .categories:
            return "/categories.php"
        case .meals:
            return "/filter.php"
        case .mealDetails:
            return "/lookup.php"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .categories:
            return []
        case .meals(let category):
            return [URLQueryItem(name: "c", value: category)]
        case .mealDetails(let id):
            return [URLQueryItem(name: "i", value: id)]
        }
    }
}
