//
//  PhotosAPI.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import Foundation

enum APIError: Error {
    case invalidURL
    case requestFailed
    case decodingFailed
}

final class PhotosAPI {
    let apiKey = AppConfig.apiKey
    private let baseURL = "https://pixabay.com/api/"
    
    func fetchPhotos(page: Int, limit: Int) async throws -> [Photo] {
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)&image_type=photo&page=\(page)&per_page=\(limit)") else {
            throw APIError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            print("API request failed")
            throw APIError.requestFailed
        }
        
        do {
            let decoded = try JSONDecoder().decode(PixabayResponseModel.self, from: data)
            return decoded.hits
        } catch {
            print("Decoding failed: \(error.localizedDescription)")
            throw APIError.decodingFailed
        }
    }
}

