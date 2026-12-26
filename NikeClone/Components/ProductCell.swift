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
    private let textStack = UIStackView()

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
        nameLabel.isHidden = false
        subtitleLabel.text = product.subtitle
        subtitleLabel.isHidden = product.subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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
        favoriteButton.backgroundColor = .clear
        favoriteButton.layer.cornerRadius = 16
        favoriteButton.clipsToBounds = true
        favoriteButton.addTarget(self, action: #selector(favoriteTapped), for: .touchUpInside)
        contentView.addSubview(favoriteButton)

        statusLabel.font = .systemFont(ofSize: 13, weight: .medium)
        statusLabel.textColor = UIColor(red: 0.82, green: 0.38, blue: 0.22, alpha: 1)

        nameLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        nameLabel.textColor = .black
        nameLabel.numberOfLines = 2

        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = .darkGray
        subtitleLabel.numberOfLines = 2

        colorsLabel.font = .systemFont(ofSize: 14)
        colorsLabel.textColor = .darkGray

        priceLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        priceLabel.textColor = .black

        textStack.translatesAutoresizingMaskIntoConstraints = false
        textStack.axis = .vertical
        textStack.alignment = .fill
        textStack.spacing = 2
        [statusLabel, nameLabel, subtitleLabel, colorsLabel, priceLabel].forEach {
            textStack.addArrangedSubview($0)
        }
        contentView.addSubview(textStack)

        NSLayoutConstraint.activate([
            photoView.topAnchor.constraint(equalTo: contentView.topAnchor),
            photoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            photoView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            photoView.heightAnchor.constraint(equalTo: photoView.widthAnchor),

            favoriteButton.topAnchor.constraint(equalTo: photoView.topAnchor, constant: 8),
            favoriteButton.trailingAnchor.constraint(equalTo: photoView.trailingAnchor, constant: -8),
            favoriteButton.widthAnchor.constraint(equalToConstant: 32),
            favoriteButton.heightAnchor.constraint(equalToConstant: 32),

            textStack.topAnchor.constraint(equalTo: photoView.bottomAnchor, constant: 8),
            textStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            textStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            textStack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    @objc private func favoriteTapped() {
        delegate?.productCellDidTapFavorite(self)
    }
}
