//
//  GalleryViewController.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import UIKit

final class GalleryViewController: UIViewController {
    
    private let viewModel = GalleryViewModel()
    private var collectionView: UICollectionView!
    var user: UserProfile?
    // Add refresh control
    private lazy var refreshControl: UIRefreshControl = {
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        return refresh
    }()
    
    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "No Images/Wallpapers available"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor(red: 0.45, green: 0.45, blue: 0.45, alpha: 1.0)
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0)
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.color = .systemBlue
        
        setupNavigation()
        setupCollectionView()
        setupConstraints()
        bindViewModel()
        
        let isConnected = Reachability.shared.isConnected
        viewModel.loadFirstPage(online: isConnected)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if viewModel.photos.isEmpty && Reachability.shared.isConnected {
            loadData()
        }
        
    }
    
    private func loadData() {
        let isConnected = Reachability.shared.isConnected
        if isConnected {
            viewModel.refreshData()
        } else {
            viewModel.loadFirstPage(online: false)
        }
    }
    
    @objc private func handleRefresh() {
        viewModel.refreshData()
    }
    
    private func setupNavigation() {
        title = "Gallery"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.largeTitleTextAttributes = [
            .foregroundColor: UIColor(red: 0.15, green: 0.15, blue: 0.15, alpha: 1.0),
            .font: UIFont.systemFont(ofSize: 32, weight: .bold)
        ]
        
        let profileButton = UIBarButtonItem(
            image: UIImage(systemName: "person.circle.fill"),
            style: .plain,
            target: self,
            action: #selector(openProfile)
        )
        profileButton.tintColor = UIColor(red: 0.3, green: 0.5, blue: 0.8, alpha: 1.0)
        navigationItem.rightBarButtonItem = profileButton
    }
    
    @objc private func openProfile() {
        let profileVC = ProfileViewController()
        if let user = user {
            profileVC.configure(with: user)
        }
        navigationController?.pushViewController(profileVC, animated: true)
    }
    
    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        
        let itemWidth = (view.bounds.width - 44) / 2
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth * 1.3)
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(PhotoCell.self, forCellWithReuseIdentifier: PhotoCell.identifier)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.showsVerticalScrollIndicator = false
    }
    
    private func setupConstraints() {
        [collectionView, emptyLabel, loadingIndicator].forEach {
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func bindViewModel() {
        viewModel.onLoading = { [weak self] isLoading in
            DispatchQueue.main.async {
                isLoading ? self?.loadingIndicator.startAnimating() : self?.loadingIndicator.stopAnimating()
            }
        }
        
        viewModel.onPhotosUpdated = { [weak self] in
            DispatchQueue.main.async {
                self?.emptyLabel.isHidden = true
                self?.collectionView.reloadData()
            }
        }
        
        viewModel.onEmpty = { [weak self] in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if Reachability.shared.isConnected {
                    // If online but empty, try to fetch immediately
                    self.viewModel.refreshData()
                } else {
                    self.emptyLabel.isHidden = false
                }
                self.refreshControl.endRefreshing()
            }
        }
        
        
        viewModel.onError = { [weak self] error in
            DispatchQueue.main.async {
                let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self?.present(alert, animated: true)
            }
        }
    }
    
    private func showNoInternetMessage() {
        let alert = UIAlertController(
            title: "No Internet Connection",
            message: "Please check your internet connection and try again.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.loadData()
        })
        present(alert, animated: true)
    }
    
}

extension GalleryViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.photos.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PhotoCell.identifier, for: indexPath) as? PhotoCell else {
            return UICollectionViewCell()
        }
        let photoEntity = viewModel.photos[indexPath.item]
        cell.configure(entity: photoEntity)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let photoEntity = viewModel.photos[indexPath.item]
        let detailVC = PhotoDetailViewController(photoEntity: photoEntity)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight = scrollView.frame.size.height
        if offsetY > contentHeight - frameHeight * 2 {
            viewModel.loadNextPage()
        }
    }
}
