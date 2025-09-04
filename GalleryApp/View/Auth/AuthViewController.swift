import UIKit
import GoogleSignIn

final class AuthViewController: UIViewController {
    private let viewModel = AuthViewModel()
    
    // UI Elements
    private let containerView = UIView()
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let welcomeLabel = UILabel()
    private let signInButton = GIDSignInButton()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0)
        
        // Container with subtle shadow
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 20
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        containerView.layer.shadowRadius = 12
        containerView.layer.shadowOpacity = 0.1
        
        // App Icon
        iconImageView.image = UIImage(named: "appLogo")
        iconImageView.tintColor = UIColor(red: 0.3, green: 0.5, blue: 0.8, alpha: 1.0)
        iconImageView.contentMode = .scaleAspectFit
        
        // Title
        titleLabel.text = "GalleryApp"
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = UIColor(red: 0.15, green: 0.15, blue: 0.15, alpha: 1.0)
        titleLabel.textAlignment = .center
        
        // Welcome message
        welcomeLabel.text = "Discover Beautiful Wallpapers\n& High Quality Images"
        welcomeLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        welcomeLabel.textColor = UIColor(red: 0.45, green: 0.45, blue: 0.45, alpha: 1.0)
        welcomeLabel.textAlignment = .center
        welcomeLabel.numberOfLines = 0
        
        
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.color = .systemBlue
        
        // Layout
        [containerView, iconImageView, titleLabel, welcomeLabel, signInButton, activityIndicator].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            containerView.heightAnchor.constraint(equalToConstant: 320),
            
            iconImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            iconImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 20),
            iconImageView.widthAnchor.constraint(equalToConstant: 100),
            iconImageView.heightAnchor.constraint(equalToConstant: 100),
            
            titleLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 20),
            
            welcomeLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            welcomeLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
            welcomeLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            welcomeLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            signInButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            signInButton.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 30),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.topAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        signInButton.addTarget(self, action: #selector(handleSignInTapped), for: .touchUpInside)
    }
    
    private func bindViewModel() {
        viewModel.onLoading = { [weak self] loading in
            DispatchQueue.main.async {
                loading ? self?.activityIndicator.startAnimating() : self?.activityIndicator.stopAnimating()
            }
        }
        
        viewModel.onSignInSuccess = { [weak self] profile in
            DispatchQueue.main.async {
                let galleryVC = GalleryViewController()
                galleryVC.user = profile
                self?.navigationController?.setViewControllers([galleryVC], animated: true)
            }
        }
        
        viewModel.onError = { [weak self] error in
            DispatchQueue.main.async {
                print("⚠️ Sign-in error: \(error.localizedDescription)")
                
                // Show error alert to user
                let alert = UIAlertController(
                    title: "Sign In Failed",
                    message: error.localizedDescription,
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self?.present(alert, animated: true)
            }
        }
    }
    
    @objc private func handleSignInTapped() {
        viewModel.signIn(presenting: self)
    }
}
