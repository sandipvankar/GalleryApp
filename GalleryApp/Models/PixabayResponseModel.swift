//
//  PixabayResponseModel.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import Foundation

struct PixabayResponseModel: Codable {
    let total: Int
    let totalHits: Int
    let hits: [Photo]
}

struct Photo: Codable {
    let id: Int
    let previewURL: String
    let webformatURL: String
    let largeImageURL: String
    let user: String
    let tags: String
}
