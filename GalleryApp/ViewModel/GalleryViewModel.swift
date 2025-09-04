//
//  GalleryViewModel.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//
import Foundation

final class GalleryViewModel {
    private let api = PhotosAPI()
    private let repository = PhotoRepository()
    
    private(set) var photos: [PhotoEntity] = []
    private var currentPage = 1
    private let limit = 30
    private var isLoading = false
    
    var onLoading: ((Bool) -> Void)?
    var onPhotosUpdated: (() -> Void)?
    var onError: ((Error) -> Void)?
    var onEmpty: (() -> Void)?
    
    func loadFirstPage(online: Bool) {
        currentPage = 1
        photos.removeAll()
        
        if online {
            fetchPhotos()
        } else {
            // Load from local storage
            photos = repository.fetchAllPhotos()
            DispatchQueue.main.async { [weak self] in
                if self?.photos.isEmpty == true && Reachability.shared.isConnected {
                    // If offline but now online, fetch from network
                    self?.fetchPhotos()
                } else if self?.photos.isEmpty == true {
                    self?.onEmpty?()
                } else {
                    self?.onPhotosUpdated?()
                }
            }
        }
    }
    
    func loadNextPage() {
        guard !isLoading else { return }
        guard Reachability.shared.isConnected else { return }
        currentPage += 1
        fetchPhotos()
    }
    
    private func fetchPhotos() {
        isLoading = true
        DispatchQueue.main.async { [weak self] in
            self?.onLoading?(true)
        }
        
        Task {
            do {
                let newPhotos = try await api.fetchPhotos(page: currentPage, limit: limit)
                
                // Save to repository
                repository.savePhotos(newPhotos)
                
                // Update photos array from repository to ensure consistency
                self.photos = repository.fetchAllPhotos()
                
                DispatchQueue.main.async { [weak self] in
                    self?.isLoading = false
                    self?.onLoading?(false)
                    
                    if self?.photos.isEmpty == true {
                        self?.onEmpty?()
                    } else {
                        self?.onPhotosUpdated?()
                    }
                }
            } catch {
                DispatchQueue.main.async { [weak self] in
                    self?.isLoading = false
                    self?.onLoading?(false)
                    
                    if self?.currentPage == 1 {
                        self?.photos = self?.repository.fetchAllPhotos() ?? []
                        if self?.photos.isEmpty == true {
                            self?.onError?(error)
                        } else {
                            self?.onPhotosUpdated?()
                        }
                    } else {
                        self?.onError?(error)
                    }
                }
            }
        }
    }
    
    func refreshData() {
        currentPage = 1
        photos.removeAll()
        if Reachability.shared.isConnected {
            fetchPhotos()
        } else {
            loadFirstPage(online: false)
        }
    }
}
