import UIKit

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        configureTabBarAppearance()

        let home = makeNavigation(
            root: ProductListViewController(mode: .home),
            title: "Home",
            imageName: "house",
            selectedImageName: "house.fill"
        )
        let shop = makeNavigation(
            root: ShopViewController(),
            title: "Shop",
            imageName: "magnifyingglass",
            selectedImageName: "magnifyingglass"
        )
        let favorites = makeNavigation(
            root: FavoritesViewController(),
            title: "Favorites",
            imageName: "heart",
            selectedImageName: "heart.fill"
        )

        // По требованию преподавателя остаются только три вкладки.
        viewControllers = [home, shop, favorites]
    }

    private func configureTabBarAppearance() {
        tabBar.tintColor = .black
        tabBar.unselectedItemTintColor = .gray
        tabBar.backgroundColor = .white
        tabBar.isTranslucent = false

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = UIColor(white: 0.82, alpha: 1)
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance

        // iOS 26+ по умолчанию сворачивает tab bar. Публичный API оставляет его на месте.
        if #available(iOS 26.0, *) {
            tabBarMinimizeBehavior = .never
        }
    }

    private func makeNavigation(
        root: UIViewController,
        title: String,
        imageName: String,
        selectedImageName: String
    ) -> UINavigationController {
        let navigation = UINavigationController(rootViewController: root)
        navigation.tabBarItem = UITabBarItem(
            title: title,
            image: UIImage(systemName: imageName),
            selectedImage: UIImage(systemName: selectedImageName)
        )

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = UIColor(white: 0.9, alpha: 1)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.black]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.black]
        navigation.navigationBar.standardAppearance = appearance
        navigation.navigationBar.scrollEdgeAppearance = appearance
        navigation.navigationBar.compactAppearance = appearance
        navigation.navigationBar.tintColor = .black
        navigation.navigationBar.prefersLargeTitles = true
        return navigation
    }
}
