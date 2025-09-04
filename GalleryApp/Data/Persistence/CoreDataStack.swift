//
//  CoreDataStack.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import Foundation
import CoreData

final class CoreDataStack {
    static let shared = CoreDataStack()
    private init() {}
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "GalleryApp")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("❌ Core Data load error: \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext { persistentContainer.viewContext }
    
    func saveContext() {
        context.perform { [weak self] in
            guard let self = self else { return }
            if self.context.hasChanges {
                do {
                    try self.context.save()
                } catch {
                    print("Core Data save error: \(error)")
                }
            }
        }
    }
    
}
