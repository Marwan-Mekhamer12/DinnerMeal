//
//  FavoriteFood.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 05/12/2026.
//

import UIKit
import Foundation
import CoreData

final class FavoriteFoods {
    
    static let shared = FavoriteFoods(context: (UIApplication.shared.delegate as! AppDelegate)
        .persistentContainer.viewContext)
    
    let context: NSManagedObjectContext
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func saveContext() {
        if context.hasChanges {try? context.save()}
    }
    
    func fetchAll() -> [FavoriveItems] {
        let request = FavoriteFood.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        let result = (try? context.fetch(request)) ?? []
        return result.map {
            FavoriveItems(id: Int64($0.id), title: $0.title ?? "", image: $0.image ?? "", des: $0.des ?? "")
        }
    }
    
    func isFavorite(_ id: Int) -> Bool {
        let request = FavoriteFood.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(id))
        request.fetchLimit = 1
        return ((try? context.count(for: request)) ?? 0) > 0
    }
    
    func addFavorite(_ id: Int,_ title: String,_ image: String) {
        guard !isFavorite(id) else {return}
        let fav = FavoriteFood(context: context)
        fav.id = Int64(id)
        fav.title = title
        fav.image = image
        
        
        saveContext()
    }
    
    func remove(_ id: Int) {
        let request = FavoriteFood.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(id))
        (try? context.fetch(request))?.forEach {
            context.delete($0)
        }
        saveContext()
    }
    
}


struct FavoriveItems {
    let id: Int64
    let title: String
    let image: String
    let des: String
    
    var asFood: Meal{
        Meal(idMeal: "\(id)", strMeal: title, strMealThumb: image)
    }
}
