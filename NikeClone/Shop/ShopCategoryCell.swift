import UIKit

final class ShopHorizontalCell: UICollectionViewCell {
    static let reuseIdentifier = "ShopHorizontalCell"

    private let imageView = UIImageView()
    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = UIColor(white: 0.96, alpha: 1)
        contentView.addSubview(imageView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .black
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(equalToConstant: 220),

            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        return nil
    }

    func configure(title: String, imageName: String) {
        titleLabel.text = title
        imageView.image = UIImage(named: imageName)
    }
}

final class ShopBannerCell: UITableViewCell {
    static let reuseIdentifier = "ShopBannerCell"

    private let bannerImageView = UIImageView()
    private let overlayView = GradientView()
    private let titleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        bannerImageView.translatesAutoresizingMaskIntoConstraints = false
        bannerImageView.contentMode = .scaleAspectFill
        bannerImageView.clipsToBounds = true
        bannerImageView.backgroundColor = UIColor(white: 0.2, alpha: 1)
        contentView.addSubview(bannerImageView)

        overlayView.translatesAutoresizingMaskIntoConstraints = false
        overlayView.configure(
            colors: [UIColor.black.withAlphaComponent(0), UIColor.black.withAlphaComponent(0.45)],
            startPoint: CGPoint(x: 0.5, y: 0.35),
            endPoint: CGPoint(x: 0.5, y: 1)
        )
        overlayView.isUserInteractionEnabled = false
        contentView.addSubview(overlayView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        titleLabel.textColor = .white
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            bannerImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 2),
            bannerImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            bannerImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            bannerImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -2),

            overlayView.topAnchor.constraint(equalTo: bannerImageView.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: bannerImageView.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: bannerImageView.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: bannerImageView.bottomAnchor),

            titleLabel.leadingAnchor.constraint(equalTo: bannerImageView.leadingAnchor, constant: 20),
            titleLabel.bottomAnchor.constraint(equalTo: bannerImageView.bottomAnchor, constant: -16)
        ])
    }

    required init?(coder: NSCoder) {
        return nil
    }

    func configure(title: String, imageName: String) {
        titleLabel.text = title
        bannerImageView.image = UIImage(named: imageName)
    }
}
