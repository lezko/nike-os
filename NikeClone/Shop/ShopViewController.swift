import UIKit

private struct ShopCategory {
    let title: String
    let imageName: String
    let collection: ProductCollection?
    let category: ProductCategory?
}

final class ShopViewController: UIViewController,
    UICollectionViewDataSource,
    UICollectionViewDelegateFlowLayout,
    UITableViewDataSource,
    UITableViewDelegate {

    private let genderButtons: [UIButton] = ShopGender.allCases.map { gender in
        let button = UIButton(type: .system)
        button.setTitle(gender.rawValue, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        return button
    }
    private let genderIndicator = UIView()
    private var indicatorLeading: NSLayoutConstraint?
    private var indicatorWidth: NSLayoutConstraint?
    private var selectedGender: ShopGender = .men

    private let sectionTitle = UILabel()
    private var horizontalCollection: UICollectionView!
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let emptyLabel = UILabel()
    private let loadingSpinner = UIActivityIndicatorView(style: .large)

    private var horizontalCategories: [ShopCategory] {
        [
            ShopCategory(
                title: "Best Sellers",
                imageName: promotionalImage(men: "shop_best_sellers", women: "collage_woman_yellow_top", kids: "shop_kids_best_sellers"),
                collection: .bestSellers,
                category: nil
            ),
            ShopCategory(
                title: "Featured in Nike Air",
                imageName: promotionalImage(men: "shop_featured_nike_air", women: "collage_shoe_ledge", kids: "shop_kids_nike_air"),
                collection: .nikeAir,
                category: nil
            )
        ]
    }

    private var verticalCategories: [ShopCategory] {
        [
            ShopCategory(
                title: "New & Featured",
                imageName: promotionalImage(men: "shop_new_featured", women: "welcome_athlete", kids: "shop_kids_new_featured"),
                collection: .newFeatured,
                category: nil
            ),
            ShopCategory(
                title: "Shoes",
                imageName: promotionalImage(men: "shop_shoes", women: "collage_pastel_sneakers", kids: "shop_kids_shoes"),
                collection: nil,
                category: .shoes
            )
        ]
    }

    private func promotionalImage(men: String, women: String, kids: String) -> String {
        switch selectedGender {
        case .men:
            return men
        case .women:
            return women
        case .kids:
            return kids
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Shop"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .always
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "magnifyingglass"),
            style: .plain,
            target: self,
            action: #selector(searchTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = .black
        view.backgroundColor = .white
        setupGenderSwitcher()
        setupContent()
        updateGenderAppearance(animated: false)
        loadProductsIfNeeded()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !ProductManager.shared.products.isEmpty {
            reloadShopContent()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        moveGenderIndicator(animated: false)
    }

    private func setupGenderSwitcher() {
        let stack = UIStackView(arrangedSubviews: genderButtons)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = 20
        view.addSubview(stack)

        genderIndicator.translatesAutoresizingMaskIntoConstraints = false
        genderIndicator.backgroundColor = .black
        view.addSubview(genderIndicator)

        for (index, button) in genderButtons.enumerated() {
            button.tag = index
            button.addTarget(self, action: #selector(genderTapped(_:)), for: .touchUpInside)
        }

        let leading = genderIndicator.leadingAnchor.constraint(equalTo: view.leadingAnchor)
        let width = genderIndicator.widthAnchor.constraint(equalToConstant: 32)
        indicatorLeading = leading
        indicatorWidth = width

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            genderIndicator.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 6),
            genderIndicator.heightAnchor.constraint(equalToConstant: 2),
            leading,
            width
        ])
    }

    private func setupContent() {
        sectionTitle.translatesAutoresizingMaskIntoConstraints = false
        sectionTitle.text = "Must-Haves, Best Sellers & More"
        sectionTitle.font = .systemFont(ofSize: 22, weight: .bold)
        view.addSubview(sectionTitle)

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        horizontalCollection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        horizontalCollection.translatesAutoresizingMaskIntoConstraints = false
        horizontalCollection.backgroundColor = .white
        horizontalCollection.showsHorizontalScrollIndicator = false
        horizontalCollection.dataSource = self
        horizontalCollection.delegate = self
        horizontalCollection.register(
            ShopHorizontalCell.self,
            forCellWithReuseIdentifier: ShopHorizontalCell.reuseIdentifier
        )
        view.addSubview(horizontalCollection)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.rowHeight = 116
        tableView.register(ShopBannerCell.self, forCellReuseIdentifier: ShopBannerCell.reuseIdentifier)
        view.addSubview(tableView)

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

        NSLayoutConstraint.activate([
            sectionTitle.topAnchor.constraint(equalTo: genderIndicator.bottomAnchor, constant: 28),
            sectionTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            sectionTitle.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            horizontalCollection.topAnchor.constraint(equalTo: sectionTitle.bottomAnchor, constant: 16),
            horizontalCollection.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            horizontalCollection.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            horizontalCollection.heightAnchor.constraint(equalToConstant: 256),

            tableView.topAnchor.constraint(equalTo: horizontalCollection.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.topAnchor.constraint(equalTo: genderIndicator.bottomAnchor, constant: 48),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            loadingSpinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingSpinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func loadProductsIfNeeded() {
        if ProductManager.shared.products.isEmpty {
            loadingSpinner.startAnimating()
            ProductManager.shared.loadProducts { [weak self] _ in
                self?.loadingSpinner.stopAnimating()
                self?.reloadShopContent()
            }
        } else {
            reloadShopContent()
        }
    }

    @objc private func searchTapped() {
        let controller = ProductListViewController(mode: .search(gender: selectedGender))
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func genderTapped(_ sender: UIButton) {
        selectedGender = ShopGender.allCases[sender.tag]
        updateGenderAppearance(animated: true)
        reloadShopContent()
    }

    private func updateGenderAppearance(animated: Bool) {
        for (index, button) in genderButtons.enumerated() {
            let gender = ShopGender.allCases[index]
            button.setTitleColor(gender == selectedGender ? .black : .gray, for: .normal)
        }
        view.layoutIfNeeded()
        moveGenderIndicator(animated: animated)
    }

    private func moveGenderIndicator(animated: Bool) {
        guard let index = ShopGender.allCases.firstIndex(of: selectedGender) else { return }
        let button = genderButtons[index]
        let frame = button.convert(button.bounds, to: view)
        indicatorLeading?.constant = frame.minX
        indicatorWidth?.constant = frame.width
        let animations = { self.view.layoutIfNeeded() }
        if animated {
            UIView.animate(withDuration: 0.25, animations: animations)
        } else {
            animations()
        }
    }

    private func reloadShopContent() {
        let genderProducts = ProductManager.shared.products(gender: selectedGender)
        let hasProducts = !genderProducts.isEmpty
        sectionTitle.isHidden = !hasProducts
        horizontalCollection.isHidden = !hasProducts
        tableView.isHidden = !hasProducts
        emptyLabel.isHidden = hasProducts
        emptyLabel.text = "No products available right now."
        sectionTitle.text = "Must-Haves, Best Sellers & More"
        horizontalCollection.reloadData()
        tableView.reloadData()
    }

    private func openCategory(_ category: ShopCategory) {
        let controller = ProductListViewController(
            mode: .catalog(
                title: category.title,
                collection: category.collection,
                category: category.category,
                gender: selectedGender
            )
        )
        navigationController?.pushViewController(controller, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        horizontalCategories.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ShopHorizontalCell.reuseIdentifier,
            for: indexPath
        ) as? ShopHorizontalCell else {
            return UICollectionViewCell()
        }
        let category = horizontalCategories[indexPath.item]
        cell.configure(title: category.title, imageName: category.imageName)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        openCategory(horizontalCategories[indexPath.item])
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: 220, height: 252)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        verticalCategories.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ShopBannerCell.reuseIdentifier,
            for: indexPath
        ) as? ShopBannerCell else {
            return UITableViewCell()
        }
        let category = verticalCategories[indexPath.row]
        cell.configure(title: category.title, imageName: category.imageName)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        openCategory(verticalCategories[indexPath.row])
    }
}
