//
//  AuthService.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import Foundation
import UIKit
import GoogleSignIn
import CoreData

// Simple model returned to ViewModel
struct UserProfile {
    let id: String?
    let name: String?
    let email: String?
    let imageURL: URL?
    let idToken: String?
}

enum AuthError: Error {
    case cancelled
    case unknown
}

protocol AuthServiceType {
    func signIn(presenting viewController: UIViewController) async throws -> UserProfile
    func restorePreviousSignIn() async throws -> UserProfile
    func signOut()
}

final class AuthService: AuthServiceType {
    func signIn(presenting viewController: UIViewController) async throws -> UserProfile {
        return try await withCheckedThrowingContinuation { continuation in
            GIDSignIn.sharedInstance.signIn(withPresenting: viewController) { signInResult, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let result = signInResult else {
                    continuation.resume(throwing: AuthError.unknown)
                    return
                }
                
                let gidUser = result.user
                let profile = gidUser.profile
                let imageURL = profile?.imageURL(withDimension: 200)
                let idToken: String? = gidUser.idToken?.tokenString
                
                let user = UserProfile(
                    id: gidUser.userID,
                    name: profile?.name,
                    email: profile?.email,
                    imageURL: imageURL,
                    idToken: idToken
                )
                
                UserDefaults.standard.synchronize()
                
                continuation.resume(returning: user)
            }
        }
    }
    
    func restorePreviousSignIn() async throws -> UserProfile {
        let gidUser = try await GIDSignIn.sharedInstance.restorePreviousSignIn()
        let profile = gidUser.profile
        let imageURL = profile?.imageURL(withDimension: 200)
        
        return UserProfile(
            id: gidUser.userID,
            name: profile?.name,
            email: profile?.email,
            imageURL: imageURL,
            idToken: gidUser.idToken?.tokenString
        )
    }
    
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        
        let context = CoreDataStack.shared.context
        let fetch = NSFetchRequest<NSFetchRequestResult>(entityName: "PhotoEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetch)
        do {
            try context.execute(deleteRequest)
            try context.save()
        } catch {
            print("⚠️ Error clearing Core Data: \(error)")
        }
        
    }
}
