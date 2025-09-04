//
//  AppConfig.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import Foundation

struct AppConfig {
    static var apiKey: String {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "PXAPI_KEY") as? String, !key.isEmpty else {
            fatalError("API_KEY missing in Info.plist")
        }
        return key
    }
}
