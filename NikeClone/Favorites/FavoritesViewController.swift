import UIKit

/// Отдельный тип вкладки Favorites. Список строится тем же ProductListViewController.
final class FavoritesViewController: ProductListViewController {
    init() {
        super.init(mode: .favorites)
    }

    required init?(coder: NSCoder) {
        return nil
    }
}
