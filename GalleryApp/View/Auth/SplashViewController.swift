//
//  SplashViewController.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import UIKit

final class SplashViewController: UIViewController {
    
    private let viewModel = AuthViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        // Splash delay before checking login
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.checkLoginState()
        }
    }
    
    
    private func checkLoginState() {
        // Success -> Gallery
        viewModel.onSignInSuccess = { [weak self] profile in
            DispatchQueue.main.async {
                let galleryVC = GalleryViewController()
                galleryVC.user = profile
                self?.navigationController?.setViewControllers([galleryVC], animated: true)
            }
        }
        
        // Error -> Auth
        viewModel.onError = { [weak self] error in
            DispatchQueue.main.async {
                let authVC = AuthViewController()
                self?.navigationController?.setViewControllers([authVC], animated: true)
            }
        }
        
        // Start restore
        viewModel.tryRestoreSignIn()
    }
    
}
