import UIKit

protocol ProductCellDelegate: AnyObject {
    func productCellDidTapFavorite(_ cell: ProductCell)
}

final class ProductCell: UICollectionViewCell {
    static let reuseIdentifier = "ProductCell"

    weak var delegate: ProductCellDelegate?
    private(set) var productID: String?

    private let photoView = RemoteImageView()
    private let favoriteButton = UIButton(type: .system)
    private let statusLabel = UILabel()
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let colorsLabel = UILabel()
    private let priceLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoView.prepareForReuse()
        productID = nil
        statusLabel.text = nil
        nameLabel.text = nil
        subtitleLabel.text = nil
        colorsLabel.text = nil
        priceLabel.text = nil
    }

    func configure(with product: Product) {
        productID = product.id
        photoView.setImage(path: product.imageURL)
        statusLabel.text = product.statusTitle
        statusLabel.isHidden = product.statusTitle == nil
        nameLabel.text = product.displayName
        nameLabel.isHidden = product.displayName.isEmpty
        subtitleLabel.text = product.subtitle
        subtitleLabel.isHidden = product.subtitle.isEmpty
        colorsLabel.text = product.formattedColors
        colorsLabel.isHidden = product.formattedColors == nil
        priceLabel.text = product.formattedPrice
        priceLabel.isHidden = product.formattedPrice == nil
        updateFavoriteAppearance()
    }

    func updateFavoriteAppearance() {
        guard let productID else { return }
        let isFavorite = FavoritesStore.shared.isFavorite(productID)
        let imageName = isFavorite ? "heart.fill" : "heart"
        favoriteButton.setImage(UIImage(systemName: imageName), for: .normal)
        favoriteButton.tintColor = isFavorite ? .systemRed : .black
    }

    private func setup() {
        contentView.backgroundColor = .white

        photoView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(photoView)

        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        favoriteButton.layer.cornerRadius = 16
        favoriteButton.addTarget(self, action: #selector(favoriteTapped), for: .touchUpInside)
        contentView.addSubview(favoriteButton)

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = .systemFont(ofSize: 13, weight: .medium)
        statusLabel.textColor = UIColor(red: 0.82, green: 0.38, blue: 0.22, alpha: 1)
        contentView.addSubview(statusLabel)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        nameLabel.textColor = .black
        nameLabel.numberOfLines = 2
        contentView.addSubview(nameLabel)

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = .darkGray
        subtitleLabel.numberOfLines = 2
        contentView.addSubview(subtitleLabel)

        colorsLabel.translatesAutoresizingMaskIntoConstraints = false
        colorsLabel.font = .systemFont(ofSize: 14)
        colorsLabel.textColor = .darkGray
        contentView.addSubview(colorsLabel)

        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        priceLabel.textColor = .black
        contentView.addSubview(priceLabel)

        NSLayoutConstraint.activate([
            photoView.topAnchor.constraint(equalTo: contentView.topAnchor),
            photoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            photoView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            photoView.heightAnchor.constraint(equalTo: photoView.widthAnchor),

            favoriteButton.topAnchor.constraint(equalTo: photoView.topAnchor, constant: 8),
            favoriteButton.trailingAnchor.constraint(equalTo: photoView.trailingAnchor, constant: -8),
            favoriteButton.widthAnchor.constraint(equalToConstant: 32),
            favoriteButton.heightAnchor.constraint(equalToConstant: 32),

            statusLabel.topAnchor.constraint(equalTo: photoView.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            statusLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),

            nameLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 2),
            nameLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            subtitleLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor),

            colorsLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 2),
            colorsLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            colorsLabel.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor),

            priceLabel.topAnchor.constraint(equalTo: colorsLabel.bottomAnchor, constant: 4),
            priceLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: statusLabel.trailingAnchor),
            priceLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    @objc private func favoriteTapped() {
        delegate?.productCellDidTapFavorite(self)
    }
}
