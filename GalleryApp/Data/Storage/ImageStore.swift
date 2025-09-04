//
//  ImageStore.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import UIKit

final class ImageStore {
    static let shared = ImageStore()
    private init() {}
    
    private var fileManager: FileManager { FileManager.default }
    
    private var baseURL: URL {
        let urls = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let appSupport = urls[0]
        if !fileManager.fileExists(atPath: appSupport.path) {
            try? fileManager.createDirectory(at: appSupport, withIntermediateDirectories: true)
        }
        return appSupport
    }
    
    func saveImage(data: Data, withName name: String) -> String? {
        let fileURL = baseURL.appendingPathComponent("\(name).jpg")
        do {
            try data.write(to: fileURL)
            return fileURL.path
        } catch {
            print("Failed to save image: \(error)")
            return nil
        }
    }
    
    func loadImage(localPath: String) -> UIImage? {
        return UIImage(contentsOfFile: localPath)
    }
    
    func downloadAndSave(url: URL, for id: Int, completion: @escaping (String?) -> Void) {
        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }
            let path = self.saveImage(data: data, withName: "\(id)")
            completion(path)
        }.resume()
    }
}

