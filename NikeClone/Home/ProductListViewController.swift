import UIKit

enum ProductListMode {
    case home
    case favorites
    case catalog(title: String, collection: String?, category: String?, gender: ShopGender?)
}

class ProductListViewController: UIViewController,
    UICollectionViewDataSource,
    UICollectionViewDelegateFlowLayout,
    ProductCellDelegate,
    FilterBarViewDelegate {

    private let mode: ProductListMode
    private let filterBar = FilterBarView()
    private let bannerLabel = UILabel()
    private let emptyLabel = UILabel()
    private let loadingSpinner = UIActivityIndicatorView(style: .large)
    private var collectionView: UICollectionView!
    private var visibleProducts: [Product] = []
    private var selectedFilter: ProductFilter = .all
    private var filterBarHeight: NSLayoutConstraint?
    private var bannerHeight: NSLayoutConstraint?

    init(mode: ProductListMode) {
        self.mode = mode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        configureTitle()
        setupViews()
        observeFavorites()
        loadProductsIfNeeded()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func configureTitle() {
        switch mode {
        case .home:
            title = "Home"
            navigationItem.largeTitleDisplayMode = .never
        case .favorites:
            title = "Favorites"
        case .catalog(let title, _, _, _):
            self.title = title
        }
    }

    private var showsFilters: Bool {
        if case .home = mode { return true }
        return false
    }

    private func setupViews() {
        bannerLabel.translatesAutoresizingMaskIntoConstraints = false
        bannerLabel.font = .systemFont(ofSize: 13, weight: .medium)
        bannerLabel.textColor = .white
        bannerLabel.backgroundColor = UIColor(red: 0.75, green: 0.22, blue: 0.17, alpha: 1)
        bannerLabel.textAlignment = .center
        bannerLabel.numberOfLines = 0
        bannerLabel.isHidden = true
        bannerLabel.setContentHuggingPriority(.required, for: .vertical)
        bannerLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        view.addSubview(bannerLabel)

        filterBar.translatesAutoresizingMaskIntoConstraints = false
        filterBar.delegate = self
        filterBar.isHidden = !showsFilters
        view.addSubview(filterBar)

        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 8, left: 8, bottom: 16, right: 8)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .white
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(ProductCell.self, forCellWithReuseIdentifier: ProductCell.reuseIdentifier)
        view.addSubview(collectionView)

        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.textColor = .darkGray
        emptyLabel.font = .systemFont(ofSize: 16)
        emptyLabel.isHidden = true
        view.addSubview(emptyLabel)

        loadingSpinner.translatesAutoresizingMaskIntoConstraints = false
        loadingSpinner.hidesWhenStopped = true
        view.addSubview(loadingSpinner)

        let filterHeight = filterBar.heightAnchor.constraint(equalToConstant: showsFilters ? 48 : 0)
        let hiddenBannerHeight = bannerLabel.heightAnchor.constraint(equalToConstant: 0)
        filterBarHeight = filterHeight
        bannerHeight = hiddenBannerHeight

        NSLayoutConstraint.activate([
            bannerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            bannerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bannerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hiddenBannerHeight,

            filterBar.topAnchor.constraint(equalTo: bannerLabel.bottomAnchor),
            filterBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filterBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            filterHeight,

            collectionView.topAnchor.constraint(equalTo: filterBar.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            loadingSpinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingSpinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func observeFavorites() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(favoritesChanged),
            name: .favoritesDidChange,
            object: nil
        )
    }

    private func loadProductsIfNeeded() {
        if ProductManager.shared.products.isEmpty {
            loadingSpinner.startAnimating()
            ProductManager.shared.loadProducts { [weak self] result in
                guard let self else { return }
                self.loadingSpinner.stopAnimating()
                switch result {
                case .success:
                    self.applyCurrentFilter()
                    self.updateFallbackBanner()
                case .failure(let error):
                    self.emptyLabel.isHidden = false
                    self.emptyLabel.text = error.localizedDescription
                }
            }
        } else {
            applyCurrentFilter()
            updateFallbackBanner()
        }
    }

    private func applyCurrentFilter() {
        switch mode {
        case .home:
            visibleProducts = ProductManager.shared.products(filter: selectedFilter)
        case .favorites:
            visibleProducts = ProductManager.shared.products(favoritesOnly: true)
        case .catalog(_, let collection, let category, let gender):
            visibleProducts = ProductManager.shared.products(collection: collection, gender: gender)
            if let category {
                visibleProducts = visibleProducts.filter { $0.category == category }
            }
        }

        collectionView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        emptyLabel.isHidden = !visibleProducts.isEmpty
        switch mode {
        case .favorites:
            emptyLabel.text = "No favorites yet. Tap the heart on a product to save it here."
        case .home:
            emptyLabel.text = "No products in this filter."
        case .catalog:
            emptyLabel.text = "No products in this category."
        }
    }

    private func updateFallbackBanner() {
        let isFallback = ProductManager.shared.source == .fallback
        bannerLabel.isHidden = !isFallback
        bannerLabel.text = isFallback ? "  \(ProductManager.shared.lastErrorMessage ?? "")  " : nil
        // Нулевая высота прячет баннер. Когда fallback включён, высоту задаёт сам текст.
        bannerHeight?.isActive = !isFallback
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView?.collectionViewLayout.invalidateLayout()
    }

    @objc private func favoritesChanged() {
        if case .favorites = mode {
            applyCurrentFilter()
        } else {
            collectionView.visibleCells.forEach { cell in
                (cell as? ProductCell)?.updateFavoriteAppearance()
            }
        }
    }

    func filterBarView(_ filterBarView: FilterBarView, didSelect filter: ProductFilter) {
        selectedFilter = filter
        applyCurrentFilter()
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleProducts.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ProductCell.reuseIdentifier,
            for: indexPath
        ) as? ProductCell else {
            return UICollectionViewCell()
        }
        cell.delegate = self
        cell.configure(with: visibleProducts[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let product = visibleProducts[indexPath.item]
        let detail = ProductDetailViewController(product: product)
        navigationController?.pushViewController(detail, animated: true)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = (collectionView.bounds.width - 24) / 2
        return CGSize(width: width, height: width + 118)
    }

    func productCellDidTapFavorite(_ cell: ProductCell) {
        guard let productID = cell.productID else { return }
        FavoritesStore.shared.toggle(productID)
    }
}
