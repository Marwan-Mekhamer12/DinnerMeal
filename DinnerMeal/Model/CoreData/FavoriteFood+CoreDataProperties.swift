//
//  FavoriteFood+CoreDataProperties.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 05/12/2026.
//
//

import Foundation
import CoreData


extension FavoriteFood {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FavoriteFood> {
        return NSFetchRequest<FavoriteFood>(entityName: "FavoriteFood")
    }

    @NSManaged public var des: String?
    @NSManaged public var id: Int64
    @NSManaged public var image: String?
    @NSManaged public var title: String?
    @NSManaged public var date: Date?

}

extension FavoriteFood : Identifiable {

}
