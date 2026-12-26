import Foundation

enum ProductSource {
    case remote
    case fallback
}

final class ProductManager {
    static let shared = ProductManager()

    private(set) var products: [Product] = []
    private(set) var source: ProductSource = .fallback
    private(set) var lastErrorMessage: String?

    private var isLoading = false
    private var pendingCompletions: [(Result<[Product], Error>) -> Void] = []

    private init() {}

    func loadProducts(completion: @escaping (Result<[Product], Error>) -> Void) {
        let start = { [weak self] in
            guard let self else { return }

            if !self.products.isEmpty {
                completion(.success(self.products))
                return
            }

            self.pendingCompletions.append(completion)
            guard !self.isLoading else { return }
            self.isLoading = true

            let startLoad: () -> Void = { [weak self] in
                guard let self else { return }
                self.loadFromNetworkOrFallback()
            }

            if AppConfig.shouldSimulateSlowNetwork {
                DispatchQueue.global().asyncAfter(
                    deadline: .now() + AppConfig.debugNetworkDelay,
                    execute: startLoad
                )
            } else {
                startLoad()
            }
        }

        if Thread.isMainThread {
            start()
        } else {
            DispatchQueue.main.async(execute: start)
        }
    }

    private func loadFromNetworkOrFallback() {
        guard !AppConfig.isPlaceholderRemoteURL, let url = AppConfig.productsJSONURL else {
            loadFallback(reason: "Удалённый адрес ещё не задан. Показан локальный резервный каталог.")
            return
        }

        APIManager.shared.loadData(from: url) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let data):
                do {
                    let decoded = try JSONDecoder().decode([Product].self, from: data)
                    self.finish(
                        products: decoded,
                        source: .remote,
                        errorMessage: nil,
                        result: .success(decoded)
                    )
                } catch {
                    self.loadFallback(reason: "JSON не удалось разобрать. Показан локальный резервный каталог.")
                }
            case .failure(let error):
                self.loadFallback(
                    reason: "Сеть недоступна: \(error.localizedDescription). Показан локальный резервный каталог."
                )
            }
        }
    }

    private func loadFallback(reason: String) {
        guard let url = localProductsURL() else {
            finish(products: [], source: .fallback, errorMessage: reason, result: .failure(APIError.invalidURL))
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([Product].self, from: data)
            finish(
                products: decoded,
                source: .fallback,
                errorMessage: reason,
                result: .success(decoded)
            )
        } catch {
            finish(products: [], source: .fallback, errorMessage: reason, result: .failure(error))
        }
    }

    private func localProductsURL() -> URL? {
        if let url = Bundle.main.url(forResource: "products", withExtension: "json") {
            return url
        }
        return Bundle.main.url(forResource: "products", withExtension: "json", subdirectory: "Resources")
    }

    private func finish(
        products: [Product],
        source: ProductSource,
        errorMessage: String?,
        result: Result<[Product], Error>
    ) {
        // Состояние каталога и UIKit обновляем только на главном потоке.
        DispatchQueue.main.async {
            self.products = products
            self.source = source
            self.lastErrorMessage = errorMessage
            self.isLoading = false
            let completions = self.pendingCompletions
            self.pendingCompletions = []
            completions.forEach { $0(result) }
        }
    }

    func products(
        filter: ProductFilter = .all,
        collection: ProductCollection? = nil,
        category: ProductCategory? = nil,
        gender: ShopGender? = nil,
        favoritesOnly: Bool = false,
        query: String? = nil
    ) -> [Product] {
        var result = products

        if favoritesOnly {
            result = FavoritesStore.shared.favoriteProducts(from: result)
        }

        if let filterCategory = filter.category {
            result = result.filter { $0.normalizedCategory == filterCategory.rawValue }
        }

        if let category {
            result = result.filter { $0.normalizedCategory == category.rawValue }
        }

        if let collection {
            result = result.filter { $0.normalizedCollection == collection.rawValue }
        }

        if let gender {
            result = result.filter { gender.matches(productGenderRawValue: $0.normalizedGender) }
        }

        if let query {
            let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !needle.isEmpty {
                result = result.filter { product in
                    product.displayName.lowercased().contains(needle)
                        || product.subtitle.lowercased().contains(needle)
                        || product.normalizedCategory.contains(needle)
                        || product.normalizedCollection.lowercased().contains(needle)
                }
            }
        }

        return result
    }
}
