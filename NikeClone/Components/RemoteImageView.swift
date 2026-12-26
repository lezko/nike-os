import UIKit

final class RemoteImageView: UIView {
    private let imageView = UIImageView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private var currentPath: String?
    private var currentTask: URLSessionDataTask?
    private var requestID = UUID()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    func setImage(path: String?) {
        currentTask?.cancel()
        currentTask = nil
        requestID = UUID()
        currentPath = path
        imageView.image = nil

        guard let path, !path.isEmpty else {
            spinner.stopAnimating()
            return
        }

        spinner.startAnimating()
        let expectedID = requestID
        currentTask = ImageLoader.shared.loadImage(from: path) { [weak self] image in
            guard let self else { return }
            // Если ячейка уже показывает другой товар, старый ответ игнорируется.
            guard self.requestID == expectedID, self.currentPath == path else { return }
            self.spinner.stopAnimating()
            self.imageView.image = image
        }
    }

    func prepareForReuse() {
        currentTask?.cancel()
        currentTask = nil
        requestID = UUID()
        currentPath = nil
        imageView.image = nil
        spinner.stopAnimating()
    }

    private func setup() {
        backgroundColor = UIColor(white: 0.96, alpha: 1)
        clipsToBounds = true

        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        addSubview(imageView)

        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        addSubview(spinner)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor),

            spinner.centerXAnchor.constraint(equalTo: centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}
