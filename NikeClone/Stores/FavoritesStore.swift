import Foundation

extension Notification.Name {
    static let favoritesDidChange = Notification.Name("nikeclone.favoritesDidChange")
}

final class FavoritesStore {
    static let shared = FavoritesStore()

    private let storageKey = "nikeclone.favorite.ids"
    private var favoriteIDs: Set<String>

    private init() {
        let saved = UserDefaults.standard.stringArray(forKey: storageKey) ?? []
        favoriteIDs = Set(saved)
    }

    func isFavorite(_ productID: String) -> Bool {
        favoriteIDs.contains(productID)
    }

    func toggle(_ productID: String) {
        if favoriteIDs.contains(productID) {
            favoriteIDs.remove(productID)
        } else {
            favoriteIDs.insert(productID)
        }
        persist()
        // Экраны каталога и избранного сразу обновляют сердечки и список.
        NotificationCenter.default.post(name: .favoritesDidChange, object: nil)
    }

    func favoriteProducts(from products: [Product]) -> [Product] {
        products.filter { favoriteIDs.contains($0.id) }
    }

    private func persist() {
        UserDefaults.standard.set(Array(favoriteIDs), forKey: storageKey)
    }
}
