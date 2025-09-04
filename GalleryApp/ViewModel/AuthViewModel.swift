//
//  AuthViewModel.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import Foundation
import UIKit

final class AuthViewModel {
    private let authService: AuthServiceType
    
    // Callbacks to the ViewController
    var onSignInSuccess: ((UserProfile) -> Void)?
    var onLoading: ((Bool) -> Void)?
    var onError: ((Error) -> Void)?
    
    init(authService: AuthServiceType = AuthService()) {
        self.authService = authService
    }
    
    func signIn(presenting vc: UIViewController) {
        onLoading?(true)
        Task {
            do {
                let user = try await authService.signIn(presenting: vc)
                onLoading?(false)
                onSignInSuccess?(user)
            } catch {
                print("❌ Sign-in failed: \(error.localizedDescription)")
                onLoading?(false)
                onError?(error)
            }
        }
    }
    
    func tryRestoreSignIn() {
        onLoading?(true)
        Task {
            do {
                let user = try await authService.restorePreviousSignIn()
                onLoading?(false)
                onSignInSuccess?(user)
            } catch {
                print("⚠️ Could not restore sign-in: \(error.localizedDescription)")
                onLoading?(false)
                onError?(error)
            }
        }
    }
    
    
    func signOut() {
        authService.signOut()
        print("👋 User signed out")
    }
}
