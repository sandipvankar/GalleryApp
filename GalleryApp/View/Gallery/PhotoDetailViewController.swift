//
//  PhotoDetailViewController.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import UIKit

final class PhotoDetailViewController: UIViewController {
    
    private let photoEntity: PhotoEntity
    private let imageView = UIImageView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    init(photoEntity: PhotoEntity) {
        self.photoEntity = photoEntity
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        displayImage()
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0)
        navigationController?.navigationBar.tintColor = UIColor(white: 0.15, alpha: 1.0) // #262626
        
        // Setup ImageView
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.layer.cornerRadius = 12
        imageView.clipsToBounds = true
        
        // Setup Loading Indicator
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.color = .systemBlue
        
        view.addSubview(imageView)
        view.addSubview(loadingIndicator)
        
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            imageView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
            imageView.topAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            imageView.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func displayImage() {
        loadingIndicator.startAnimating()
        
        if let localPath = photoEntity.localPath, !localPath.isEmpty,
           let image = UIImage(contentsOfFile: localPath) {
            showImage(image)
        } else if let urlString = photoEntity.previewURL,
                  let url = URL(string: urlString) {
            loadImage(from: url)
        } else {
            showImage(UIImage(named: "appLogo") ?? UIImage())
        }
    }
    
    private func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else {
                DispatchQueue.main.async {
                    self?.showImage(UIImage(named: "appLogo") ?? UIImage())
                }
                return
            }
            
            DispatchQueue.main.async {
                self?.showImage(image)
            }
        }.resume()
    }
    
    private func showImage(_ image: UIImage) {
        imageView.image = image
        loadingIndicator.stopAnimating()
    }
}
