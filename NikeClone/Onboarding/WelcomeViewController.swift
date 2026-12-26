import UIKit

final class WelcomeViewController: UIViewController {
    private let photoView = UIImageView()
    private let dimView = UIView()
    private let bottomGradient = GradientView()
    private let logoView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let joinButton = UIButton(type: .system)
    private let signInButton = UIButton(type: .system)

    private var logoCenterX: NSLayoutConstraint?
    private var logoCenterY: NSLayoutConstraint?
    private var logoWidth: NSLayoutConstraint?
    private var logoLeading: NSLayoutConstraint?
    private var logoTop: NSLayoutConstraint?
    private var didStartSplashAnimation = false

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupViews()
        setupSplashConstraints()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didStartSplashAnimation else { return }
        didStartSplashAnimation = true
        startSplashTransition()
    }

    private func setupViews() {
        photoView.translatesAutoresizingMaskIntoConstraints = false
        photoView.image = UIImage(named: "welcome_athlete")
        photoView.contentMode = .scaleAspectFill
        photoView.clipsToBounds = true
        photoView.alpha = 0
        view.addSubview(photoView)

        dimView.translatesAutoresizingMaskIntoConstraints = false
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        dimView.alpha = 0
        view.addSubview(dimView)

        bottomGradient.translatesAutoresizingMaskIntoConstraints = false
        bottomGradient.configure(
            colors: [UIColor.black.withAlphaComponent(0), UIColor.black.withAlphaComponent(0.85)],
            startPoint: CGPoint(x: 0.5, y: 0),
            endPoint: CGPoint(x: 0.5, y: 1)
        )
        bottomGradient.alpha = 0
        view.addSubview(bottomGradient)

        logoView.translatesAutoresizingMaskIntoConstraints = false
        logoView.image = UIImage(named: "logo_nike_white")
        logoView.contentMode = .scaleAspectFit
        view.addSubview(logoView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Nike App"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.alpha = 0
        view.addSubview(titleLabel)

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Bringing Nike Members the best products, inspiration and stories in sport."
        subtitleLabel.font = .systemFont(ofSize: 24, weight: .semibold)
        subtitleLabel.textColor = .white
        subtitleLabel.numberOfLines = 0
        subtitleLabel.alpha = 0
        view.addSubview(subtitleLabel)

        joinButton.translatesAutoresizingMaskIntoConstraints = false
        joinButton.setTitle("Join Us", for: .normal)
        joinButton.setTitleColor(.black, for: .normal)
        joinButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        joinButton.backgroundColor = .white
        joinButton.layer.cornerRadius = 24
        joinButton.alpha = 0
        joinButton.addTarget(self, action: #selector(joinTapped), for: .touchUpInside)
        view.addSubview(joinButton)

        signInButton.translatesAutoresizingMaskIntoConstraints = false
        signInButton.setTitle("Sign In", for: .normal)
        signInButton.setTitleColor(.white, for: .normal)
        signInButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        signInButton.layer.cornerRadius = 24
        signInButton.layer.borderWidth = 1
        signInButton.layer.borderColor = UIColor.white.cgColor
        signInButton.alpha = 0
        signInButton.addTarget(self, action: #selector(signInTapped), for: .touchUpInside)
        view.addSubview(signInButton)

        NSLayoutConstraint.activate([
            photoView.topAnchor.constraint(equalTo: view.topAnchor),
            photoView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            photoView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            photoView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            bottomGradient.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomGradient.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomGradient.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bottomGradient.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.55),

            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            joinButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 28),
            joinButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            joinButton.heightAnchor.constraint(equalToConstant: 48),
            joinButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),

            signInButton.centerYAnchor.constraint(equalTo: joinButton.centerYAnchor),
            signInButton.leadingAnchor.constraint(equalTo: joinButton.trailingAnchor, constant: 12),
            signInButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            signInButton.heightAnchor.constraint(equalTo: joinButton.heightAnchor),
            signInButton.widthAnchor.constraint(equalTo: joinButton.widthAnchor)
        ])
    }

    private func setupSplashConstraints() {
        logoCenterX = logoView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        logoCenterY = logoView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        logoWidth = logoView.widthAnchor.constraint(equalToConstant: 120)
        if let logoCenterX, let logoCenterY, let logoWidth {
            NSLayoutConstraint.activate([
                logoCenterX,
                logoCenterY,
                logoWidth,
                logoView.heightAnchor.constraint(equalTo: logoView.widthAnchor, multiplier: 0.36)
            ])
        }
    }

    private func startSplashTransition() {
        // Короткая пауза оставляет splash на экране, затем логотип переезжает на Welcome.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
            self?.animateToWelcome()
        }
    }

    private func animateToWelcome() {
        logoCenterX?.isActive = false
        logoCenterY?.isActive = false
        logoWidth?.isActive = false

        // На Welcome логотип стоит слева над заголовком, как на макете 2.pdf.
        logoLeading = logoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20)
        logoTop = logoView.bottomAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -16)
        logoWidth = logoView.widthAnchor.constraint(equalToConstant: 72)
        if let logoLeading, let logoTop, let logoWidth {
            NSLayoutConstraint.activate([logoLeading, logoTop, logoWidth])
        }

        UIView.animate(withDuration: 0.85, delay: 0, options: [.curveEaseInOut]) {
            self.photoView.alpha = 1
            self.dimView.alpha = 1
            self.bottomGradient.alpha = 1
            self.titleLabel.alpha = 1
            self.subtitleLabel.alpha = 1
            self.joinButton.alpha = 1
            self.signInButton.alpha = 1
            // layoutIfNeeded анимирует изменение constraints логотипа.
            self.view.layoutIfNeeded()
        }
    }

    @objc private func joinTapped() {
        let registration = RegistrationViewController()
        if let sheet = registration.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = false
        }
        present(registration, animated: true)
    }

    @objc private func signInTapped() {
        let collage = CollageViewController()
        navigationController?.pushViewController(collage, animated: true)
    }
}
