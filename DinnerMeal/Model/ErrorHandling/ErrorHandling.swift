//
//  ErrorHandling.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 23/11/2026.
//

import Foundation


enum ApiErrorHandling: LocalizedError {
    
    case invalidURL(String)
    case badResponse(Int)
    case invalidDecoded(String)
    case disConnect(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL(let url):
            return "invalid url: \(url)"
        case .badResponse(let code):
            return "invalid Response: \(code)"
        case .invalidDecoded(let decode):
            return "invalid Decoded: \(decode)"
        case .disConnect(let message):
            return "No Internet: \(message)"
        }
    }
}
