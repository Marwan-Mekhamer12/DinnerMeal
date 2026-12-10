//
//  ApiManager.swift
//  DinnerMeal
//
//  Created by Marwan Mekhamer on 23/11/2026.
//

import Foundation

protocol ApiManagerProtocol {
    func fetchApi<T: Codable>(_ endPoint: LunchEndPoint) async throws -> T
}

final class ApiManager: ApiManagerProtocol {
    
    static let shared = ApiManager()
    private let base = "https://www.themealdb.com/api/json/v1/1"
    
    func fetchApi<T: Codable>(_ endPoint: LunchEndPoint) async throws -> T {
        
        guard var components = URLComponents(string: base + endPoint.path) else {
            throw ApiErrorHandling.invalidURL(base + endPoint.path)
        }
        components.queryItems = endPoint.queryItems.isEmpty ? nil : endPoint.queryItems
        guard let url = components.url else {
            throw ApiErrorHandling.invalidURL(base + endPoint.path)
            
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw ApiErrorHandling.badResponse(-1)}
            
            guard (200...299).contains(httpResponse.statusCode) else {
                throw ApiErrorHandling.badResponse(httpResponse.statusCode)
            }
            
            let decode = try JSONDecoder().decode(T.self, from: data)
            return decode
            
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch let error as URLError {
            throw ApiErrorHandling.disConnect(error.localizedDescription)
        }
    }
    
}
