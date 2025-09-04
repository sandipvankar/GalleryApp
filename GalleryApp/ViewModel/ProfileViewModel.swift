//
//  ProfileViewModel.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

final class ProfileViewModel {
    private let authService: AuthServiceType
    
    private(set) var user: UserProfile?
    
    var onUserLoaded: ((UserProfile?) -> Void)?
    var onLogout: (() -> Void)?
    
    init(authService: AuthServiceType = AuthService()) {
        self.authService = authService
    }
    
    func loadUser(_ user: UserProfile) {
        self.user = user
        onUserLoaded?(user)
    }
    
    func logout() {
        authService.signOut()
        user = nil
        onLogout?()
    }
}
