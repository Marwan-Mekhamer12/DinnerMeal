//
//  NSCache.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 26/11/2026.
//

import Foundation
import UIKit

struct imageCache {
    
    static let shared = imageCache()
    let cache = NSCache<NSString, UIImage>()
    
    func objectImage(_ key: String) -> UIImage? {
        cache.object(forKey: key as NSString)
    }
    
    func setObjectImage(_ image: UIImage,for key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}
