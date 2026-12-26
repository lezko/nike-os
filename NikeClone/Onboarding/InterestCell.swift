import UIKit

final class InterestCell: UITableViewCell {
    static let reuseIdentifier = "InterestCell"

    private let photoView = UIImageView()
    private let titleLabel = UILabel()
    private let checkView = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    func configure(with interest: Interest, isSelected: Bool) {
        photoView.image = UIImage(named: interest.imageName)
        titleLabel.text = interest.title
        checkView.backgroundColor = isSelected ? .white : .clear
        checkView.layer.borderColor = UIColor.white.cgColor
        titleLabel.textColor = isSelected ? .white : UIColor.white.withAlphaComponent(0.7)
    }

    private func setup() {
        backgroundColor = .clear
        selectionStyle = .none
        contentView.backgroundColor = .clear

        photoView.translatesAutoresizingMaskIntoConstraints = false
        photoView.contentMode = .scaleAspectFill
        photoView.clipsToBounds = true
        photoView.layer.cornerRadius = 28
        contentView.addSubview(photoView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 20, weight: .medium)
        contentView.addSubview(titleLabel)

        checkView.translatesAutoresizingMaskIntoConstraints = false
        checkView.layer.cornerRadius = 12
        checkView.layer.borderWidth = 1
        contentView.addSubview(checkView)

        NSLayoutConstraint.activate([
            photoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            photoView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            photoView.widthAnchor.constraint(equalToConstant: 56),
            photoView.heightAnchor.constraint(equalToConstant: 56),

            titleLabel.leadingAnchor.constraint(equalTo: photoView.trailingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: checkView.leadingAnchor, constant: -12),

            checkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            checkView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkView.widthAnchor.constraint(equalToConstant: 24),
            checkView.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
}
