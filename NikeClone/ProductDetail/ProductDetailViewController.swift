import UIKit

final class ProductDetailViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private let product: Product
    private let mainImageView = RemoteImageView()
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let statusLabel = UILabel()
    private let priceLabel = UILabel()
    private let favoriteButton = UIButton(type: .system)
    private var thumbnails: UICollectionView!
    private var imagePaths: [String] = []
    private var selectedIndex = 0

    init(product: Product) {
        self.product = product
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = product.displayName
        imagePaths = product.allImagePaths
        setupViews()
        showImage(at: 0)
        updateFavoriteAppearance()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateFavoriteAppearance),
            name: .favoritesDidChange,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        mainImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainImageView)

        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.addTarget(self, action: #selector(favoriteTapped), for: .touchUpInside)
        NSLayoutConstraint.activate([
            favoriteButton.widthAnchor.constraint(equalToConstant: 32),
            favoriteButton.heightAnchor.constraint(equalToConstant: 32)
        ])
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: favoriteButton)

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 8
        thumbnails = UICollectionView(frame: .zero, collectionViewLayout: layout)
        thumbnails.translatesAutoresizingMaskIntoConstraints = false
        thumbnails.backgroundColor = .white
        thumbnails.dataSource = self
        thumbnails.delegate = self
        thumbnails.register(DetailThumbnailCell.self, forCellWithReuseIdentifier: DetailThumbnailCell.reuseIdentifier)
        thumbnails.isHidden = imagePaths.count < 2
        view.addSubview(thumbnails)

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = .systemFont(ofSize: 14, weight: .medium)
        statusLabel.textColor = UIColor(red: 0.82, green: 0.38, blue: 0.22, alpha: 1)
        statusLabel.text = product.statusTitle
        view.addSubview(statusLabel)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = .systemFont(ofSize: 24, weight: .bold)
        nameLabel.numberOfLines = 0
        nameLabel.text = product.displayName
        view.addSubview(nameLabel)

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = .systemFont(ofSize: 16)
        subtitleLabel.textColor = .darkGray
        subtitleLabel.numberOfLines = 0
        subtitleLabel.text = product.subtitle
        subtitleLabel.isHidden = product.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        view.addSubview(subtitleLabel)

        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        priceLabel.text = product.formattedPrice
        priceLabel.isHidden = product.formattedPrice == nil
        view.addSubview(priceLabel)

        NSLayoutConstraint.activate([
            mainImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            mainImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mainImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mainImageView.heightAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.95),

            thumbnails.topAnchor.constraint(equalTo: mainImageView.bottomAnchor, constant: 12),
            thumbnails.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            thumbnails.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            thumbnails.heightAnchor.constraint(equalToConstant: imagePaths.count < 2 ? 0 : 88),

            statusLabel.topAnchor.constraint(equalTo: thumbnails.bottomAnchor, constant: 16),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            nameLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor),

            priceLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 8),
            priceLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor)
        ])
    }

    private func showImage(at index: Int) {
        selectedIndex = index
        mainImageView.setImage(path: imagePaths[index])
        thumbnails.reloadData()
    }

    @objc private func favoriteTapped() {
        FavoritesStore.shared.toggle(product.id)
    }

    @objc private func updateFavoriteAppearance() {
        let isFavorite = FavoritesStore.shared.isFavorite(product.id)
        let imageName = isFavorite ? "heart.fill" : "heart"
        favoriteButton.setImage(UIImage(systemName: imageName), for: .normal)
        favoriteButton.tintColor = isFavorite ? .systemRed : .black
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        imagePaths.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: DetailThumbnailCell.reuseIdentifier,
            for: indexPath
        ) as? DetailThumbnailCell else {
            return UICollectionViewCell()
        }
        cell.configure(path: imagePaths[indexPath.item], isSelected: indexPath.item == selectedIndex)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        showImage(at: indexPath.item)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: 88, height: 88)
    }
}

final class DetailThumbnailCell: UICollectionViewCell {
    static let reuseIdentifier = "DetailThumbnailCell"
    private let imageView = RemoteImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(imageView)
        contentView.layer.borderWidth = 1
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.prepareForReuse()
    }

    func configure(path: String, isSelected: Bool) {
        imageView.setImage(path: path)
        contentView.layer.borderColor = isSelected ? UIColor.black.cgColor : UIColor.clear.cgColor
    }
}
