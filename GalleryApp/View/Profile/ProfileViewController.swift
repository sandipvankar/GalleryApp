//
//  ProfileViewController.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import UIKit

final class ProfileViewController: UIViewController {
    
    private let viewModel = ProfileViewModel()
    
    // MARK: - UI Components
    private lazy var headerView = createHeaderView()
    private lazy var profileImageView = createProfileImageView()
    private lazy var infoCard = createInfoCard()
    private lazy var nameLabel = createLabel(size: 24, weight: .semibold)
    private lazy var emailLabel = createLabel(size: 16, color: .secondaryLabel)
    private lazy var logoutButton = createLogoutButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Profile"
        setupUI()
        bindViewModel()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        addGradientToHeader()
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .white
        
        [headerView, profileImageView, infoCard, logoutButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        [nameLabel, emailLabel].forEach { infoCard.addSubview($0) }
        
        setupConstraints()
        logoutButton.addTarget(self, action: #selector(handleLogout), for: .touchUpInside)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Header
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 200),
            
            // Profile Image
            profileImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            profileImageView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -60),
            profileImageView.widthAnchor.constraint(equalToConstant: 120),
            profileImageView.heightAnchor.constraint(equalToConstant: 120),
            
            // Info Card
            infoCard.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 30),
            infoCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            infoCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            infoCard.heightAnchor.constraint(equalToConstant: 100),
            
            // Labels
            nameLabel.topAnchor.constraint(equalTo: infoCard.topAnchor, constant: 20),
            nameLabel.centerXAnchor.constraint(equalTo: infoCard.centerXAnchor),
            emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            emailLabel.centerXAnchor.constraint(equalTo: infoCard.centerXAnchor),
            
            // Logout Button
            logoutButton.topAnchor.constraint(equalTo: infoCard.bottomAnchor, constant: 40),
            logoutButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoutButton.widthAnchor.constraint(equalToConstant: 200),
            logoutButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func bindViewModel() {
        viewModel.onUserLoaded = { [weak self] user in
            guard let self = self, let user = user else { return }
            DispatchQueue.main.async { self.updateUI(with: user) }
        }
        
        viewModel.onLogout = { [weak self] in
            DispatchQueue.main.async {
                let authVC = AuthViewController()
                self?.navigationController?.setViewControllers([authVC], animated: true)
            }
        }
    }
    
    func configure(with user: UserProfile) {
        viewModel.loadUser(user)
        updateUI(with: user)
    }
    
    private func updateUI(with user: UserProfile) {
        nameLabel.text = user.name ?? "Unknown User"
        emailLabel.text = user.email ?? "No Email"
        
        if let imageURL = user.imageURL {
            loadProfileImage(from: imageURL)
        }
    }
    
    @objc private func handleLogout() {
        let alert = UIAlertController(title: "Logout", message: "Are you sure?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { _ in
            self.viewModel.logout()
        })
        present(alert, animated: true)
    }
    
    private func loadProfileImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async { self?.profileImageView.image = image }
        }.resume()
    }
}

// MARK: - Factory Methods
private extension ProfileViewController {
    
    func createHeaderView() -> UIView {
        let view = UIView()
        return view
    }
    
    func createProfileImageView() -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 60
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        imageView.layer.borderWidth = 4
        imageView.layer.borderColor = UIColor.white.cgColor
        imageView.image = UIImage(systemName: "person.circle.fill")
        imageView.tintColor = .systemGray3
        return imageView
    }
    
    func createInfoCard() -> UIView {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowOpacity = 0.1
        view.layer.shadowRadius = 8
        return view
    }
    
    func createLabel(size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = .label) -> UILabel {
        let label = UILabel()
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = color
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    func createLogoutButton() -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("Logout", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 25
        return button
    }
    
    func addGradientToHeader() {
        guard headerView.layer.sublayers?.first as? CAGradientLayer == nil else { return }
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [UIColor.systemGreen.cgColor, UIColor.systemPurple.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = headerView.bounds
        headerView.layer.insertSublayer(gradientLayer, at: 0)
    }
}
