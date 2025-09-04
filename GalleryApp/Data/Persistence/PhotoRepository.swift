//
//  PhotoRepository.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import CoreData

protocol PhotoRepositoryType {
    func savePhotos(_ photos: [Photo])
    func fetchAllPhotos() -> [PhotoEntity]
    func updatePhoto(id: Int, localPath: String)
}

final class PhotoRepository: PhotoRepositoryType {
    private let context = CoreDataStack.shared.context
    
    func savePhotos(_ photos: [Photo]) {
        context.perform {
            for photo in photos {
                let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
                request.predicate = NSPredicate(format: "id == %d", photo.id)
                
                if let existing = try? self.context.fetch(request).first {
                    existing.previewURL = photo.previewURL
                    existing.webformatURL = photo.webformatURL
                    existing.largeImageURL = photo.largeImageURL
                    existing.user = photo.user
                    existing.tags = photo.tags
                } else {
                    let entity = PhotoEntity(context: self.context)
                    entity.id = Int64(photo.id)
                    entity.previewURL = photo.previewURL
                    entity.webformatURL = photo.webformatURL
                    entity.largeImageURL = photo.largeImageURL
                    entity.user = photo.user
                    entity.tags = photo.tags
                }
            }
            CoreDataStack.shared.saveContext()
        }
    }
    
    func fetchAllPhotos() -> [PhotoEntity] {
        let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
        return (try? context.fetch(request)) ?? []
    }
    
    func updatePhoto(id: Int, localPath: String) {
        context.perform {
            let request: NSFetchRequest<PhotoEntity> = PhotoEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d", id)
            
            if let entity = try? self.context.fetch(request).first {
                entity.localPath = localPath
                CoreDataStack.shared.saveContext()
            }
        }
    }
    
}

