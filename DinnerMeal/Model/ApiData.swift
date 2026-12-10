//
//  ApiData.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 23/11/2026.
//

import Foundation

// MARK: - Categories
struct CategoriesResponse: Codable {
    let categories: [Category]
}

struct Category: Codable, Identifiable {
    let idCategory: String
    let strCategory: String            // title
    let strCategoryThumb: String       // image
    let strCategoryDescription: String // description
    var id: String { idCategory }
}

// MARK: - Meals list (filter.php)
struct MealsResponse: Codable {
    let meals: [Meal]?   // API returns null when nothing matches
    
    enum CodingKeys: String, CodingKey { case meals }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            meals = try? container.decode([Meal].self, forKey: .meals)
        }
}

struct Meal: Codable, Identifiable {
    // returned by both filter.php and lookup.php
    let idMeal: String
    let strMeal: String
    let strMealThumb: String
    
    var id: String { idMeal }
}


// MARK: - Meal detail (lookup.php)
struct MealDetailResponse: Codable {
    let meals: [MealDetail]?
}

struct MealDetail: Codable, Identifiable {
    let idMeal: String
    let strMeal: String
    let strMealThumb: String
    let strCategory: String?
    let strArea: String?
    let strInstructions: String?
    let strYoutube: String?
    let ingredients: [Ingredient]

    var id: String { idMeal }

    struct Ingredient: Codable, Hashable {
        let name: String
        let measure: String
    }

    private struct DynamicKey: CodingKey {
        var stringValue: String
        var intValue: Int? { nil }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { return nil }
    }

    private enum CodingKeys: String, CodingKey {
        case idMeal, strMeal, strMealThumb, strCategory, strArea, strInstructions, strYoutube
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        idMeal = try c.decode(String.self, forKey: .idMeal)
        strMeal = try c.decode(String.self, forKey: .strMeal)
        strMealThumb = try c.decode(String.self, forKey: .strMealThumb)
        strCategory = try c.decodeIfPresent(String.self, forKey: .strCategory)
        strArea = try c.decodeIfPresent(String.self, forKey: .strArea)
        strInstructions = try c.decodeIfPresent(String.self, forKey: .strInstructions)
        strYoutube = try c.decodeIfPresent(String.self, forKey: .strYoutube)

        // المكونات: strIngredient1...20 و strMeasure1...20
        let d = try decoder.container(keyedBy: DynamicKey.self)
        var list = [Ingredient]()
        for i in 1...20 {
            guard
                let ingKey = DynamicKey(stringValue: "strIngredient\(i)"),
                let name = try d.decodeIfPresent(String.self, forKey: ingKey)?
                    .trimmingCharacters(in: .whitespaces),
                !name.isEmpty
            else { continue }

            let measure = DynamicKey(stringValue: "strMeasure\(i)")
                .flatMap { try? d.decodeIfPresent(String.self, forKey: $0) }?
                .trimmingCharacters(in: .whitespaces) ?? ""
            list.append(Ingredient(name: name, measure: measure))
        }
        ingredients = list
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(idMeal, forKey: .idMeal)
        try c.encode(strMeal, forKey: .strMeal)
        try c.encode(strMealThumb, forKey: .strMealThumb)
        try c.encodeIfPresent(strCategory, forKey: .strCategory)
        try c.encodeIfPresent(strArea, forKey: .strArea)
        try c.encodeIfPresent(strInstructions, forKey: .strInstructions)
        try c.encodeIfPresent(strYoutube, forKey: .strYoutube)
    }
}
