import UIKit

final class CollageViewController: UIViewController {
    private let topGradient = GradientView()
    private let bottomGradient = GradientView()
    private let titleLabel = UILabel()
    private let startButton = UIButton(type: .system)

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupCollage()
        setupOverlay()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Системная кнопка Back нужна, чтобы вернуться на Welcome.
        navigationController?.setNavigationBarHidden(false, animated: animated)
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
        navigationItem.backButtonDisplayMode = .minimal
    }

    private func setupCollage() {
        // Коллаж собирается из отдельных фотографий, а не из одного скриншота.
        let shoeLedge = makeTile("collage_shoe_ledge")
        let shoesTop = makeTile("collage_shoes_top")
        let womanBlack = makeTile("collage_woman_black_outfit")
        let whiteSneaker = makeTile("collage_white_sneaker_red")
        let yellowTop = makeTile("collage_woman_yellow_top")
        let manSuit = makeTile("collage_man_grey_suit")
        let food = makeTile("collage_food")
        let parking = makeTile("collage_woman_parking")
        let pastel = makeTile("collage_pastel_sneakers")

        NSLayoutConstraint.activate([
            shoeLedge.topAnchor.constraint(equalTo: view.topAnchor),
            shoeLedge.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            shoeLedge.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.38),
            shoeLedge.heightAnchor.constraint(equalToConstant: 210),

            shoesTop.topAnchor.constraint(equalTo: view.topAnchor),
            shoesTop.leadingAnchor.constraint(equalTo: shoeLedge.trailingAnchor, constant: 8),
            shoesTop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            shoesTop.heightAnchor.constraint(equalToConstant: 100),

            womanBlack.topAnchor.constraint(equalTo: shoeLedge.bottomAnchor, constant: 8),
            womanBlack.leadingAnchor.constraint(equalTo: shoeLedge.leadingAnchor),
            womanBlack.widthAnchor.constraint(equalTo: shoeLedge.widthAnchor),
            womanBlack.heightAnchor.constraint(equalToConstant: 180),

            whiteSneaker.topAnchor.constraint(equalTo: shoesTop.bottomAnchor, constant: 8),
            whiteSneaker.leadingAnchor.constraint(equalTo: shoesTop.leadingAnchor),
            whiteSneaker.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            whiteSneaker.bottomAnchor.constraint(equalTo: womanBlack.bottomAnchor),

            yellowTop.topAnchor.constraint(equalTo: womanBlack.bottomAnchor, constant: 8),
            yellowTop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            yellowTop.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.48),
            yellowTop.heightAnchor.constraint(equalToConstant: 300),

            manSuit.topAnchor.constraint(equalTo: yellowTop.topAnchor),
            manSuit.leadingAnchor.constraint(equalTo: yellowTop.trailingAnchor, constant: 8),
            manSuit.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.32),
            manSuit.heightAnchor.constraint(equalToConstant: 200),

            food.topAnchor.constraint(equalTo: manSuit.topAnchor),
            food.leadingAnchor.constraint(equalTo: manSuit.trailingAnchor, constant: 8),
            food.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            food.heightAnchor.constraint(equalTo: manSuit.heightAnchor),

            parking.topAnchor.constraint(equalTo: manSuit.bottomAnchor, constant: 8),
            parking.leadingAnchor.constraint(equalTo: manSuit.leadingAnchor),
            parking.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            parking.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            pastel.topAnchor.constraint(equalTo: yellowTop.bottomAnchor, constant: 8),
            pastel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pastel.trailingAnchor.constraint(equalTo: yellowTop.trailingAnchor),
            pastel.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupOverlay() {
        topGradient.translatesAutoresizingMaskIntoConstraints = false
        topGradient.configure(
            colors: [UIColor.black.withAlphaComponent(0.85), UIColor.black.withAlphaComponent(0)],
            startPoint: CGPoint(x: 0.5, y: 0),
            endPoint: CGPoint(x: 0.5, y: 1)
        )
        view.addSubview(topGradient)

        bottomGradient.translatesAutoresizingMaskIntoConstraints = false
        bottomGradient.configure(
            colors: [UIColor.black.withAlphaComponent(0), UIColor.black.withAlphaComponent(0.8)],
            startPoint: CGPoint(x: 0.5, y: 0),
            endPoint: CGPoint(x: 0.5, y: 1)
        )
        view.addSubview(bottomGradient)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "To personalize your experience and connect you to sport, we've got a few questions for you."
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        view.addSubview(titleLabel)

        startButton.translatesAutoresizingMaskIntoConstraints = false
        startButton.setTitle("Get Started", for: .normal)
        startButton.setTitleColor(.black, for: .normal)
        startButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        startButton.backgroundColor = .white
        startButton.layer.cornerRadius = 24
        startButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)
        view.addSubview(startButton)

        NSLayoutConstraint.activate([
            topGradient.topAnchor.constraint(equalTo: view.topAnchor),
            topGradient.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topGradient.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topGradient.heightAnchor.constraint(equalToConstant: 280),

            bottomGradient.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomGradient.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomGradient.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bottomGradient.heightAnchor.constraint(equalToConstant: 180),

            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            startButton.widthAnchor.constraint(equalToConstant: 180),
            startButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func makeTile(_ imageName: String) -> UIImageView {
        let imageView = UIImageView(image: UIImage(named: imageName))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        view.addSubview(imageView)
        return imageView
    }

    @objc private func startTapped() {
        navigationController?.pushViewController(InterestsViewController(), animated: true)
    }
}
