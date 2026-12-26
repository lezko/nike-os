import UIKit

enum ProductListMode {
    case home
    case favorites
    case catalog(title: String, collection: ProductCollection?, category: ProductCategory?, gender: ShopGender?)
    case search(gender: ShopGender?)
}

class ProductListViewController: UIViewController,
    UICollectionViewDataSource,
    UICollectionViewDelegateFlowLayout,
    ProductCellDelegate,
    FilterBarViewDelegate,
    UISearchBarDelegate {

    private let mode: ProductListMode
    private let filterBar = FilterBarView()
    private let searchBar = UISearchBar()
    private let bannerLabel = UILabel()
    private let emptyLabel = UILabel()
    private let loadingSpinner = UIActivityIndicatorView(style: .large)
    private var collectionView: UICollectionView!
    private var visibleProducts: [Product] = []
    private var selectedFilter: ProductFilter = .all
    private var searchQuery = ""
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

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !ProductManager.shared.products.isEmpty {
            applyCurrentFilter()
            updateFallbackBanner()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if showsSearch {
            searchBar.becomeFirstResponder()
        }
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
        case .search:
            title = "Search"
            navigationItem.largeTitleDisplayMode = .never
        }
    }

    private var showsFilters: Bool {
        if case .home = mode { return true }
        return false
    }

    private var showsSearch: Bool {
        if case .search = mode { return true }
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

        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 18
        layout.sectionInset = UIEdgeInsets(top: 0, left: 4, bottom: 24, right: 4)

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

        let hiddenBannerHeight = bannerLabel.heightAnchor.constraint(equalToConstant: 0)
        bannerHeight = hiddenBannerHeight

        var collectionTop = bannerLabel.bottomAnchor
        if showsFilters {
            filterBar.translatesAutoresizingMaskIntoConstraints = false
            filterBar.delegate = self
            view.addSubview(filterBar)
            NSLayoutConstraint.activate([
                filterBar.topAnchor.constraint(equalTo: bannerLabel.bottomAnchor),
                filterBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                filterBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                filterBar.heightAnchor.constraint(equalToConstant: 48)
            ])
            collectionTop = filterBar.bottomAnchor
        } else if showsSearch {
            searchBar.translatesAutoresizingMaskIntoConstraints = false
            searchBar.placeholder = "Search products"
            searchBar.delegate = self
            searchBar.autocapitalizationType = .none
            view.addSubview(searchBar)
            NSLayoutConstraint.activate([
                searchBar.topAnchor.constraint(equalTo: bannerLabel.bottomAnchor),
                searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
            ])
            collectionTop = searchBar.bottomAnchor
        }

        NSLayoutConstraint.activate([
            bannerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            bannerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bannerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hiddenBannerHeight,

            collectionView.topAnchor.constraint(equalTo: collectionTop),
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
            visibleProducts = ProductManager.shared.products(
                collection: collection,
                category: category,
                gender: gender
            )
        case .search(let gender):
            visibleProducts = ProductManager.shared.products(
                gender: gender,
                query: searchQuery
            )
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
            emptyLabel.text = selectedFilter == .socks
                ? "No socks available right now."
                : "No products in this filter."
        case .catalog:
            emptyLabel.text = "No products in this category."
        case .search:
            emptyLabel.text = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "No products available right now."
                : "No products match your search."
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

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchQuery = searchText
        applyCurrentFilter()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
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
        let width = (collectionView.bounds.width - 16) / 2
        return CGSize(width: width, height: width + 140)
    }

    func productCellDidTapFavorite(_ cell: ProductCell) {
        guard let productID = cell.productID else { return }
        FavoritesStore.shared.toggle(productID)
    }
}
