import UIKit

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        tabBar.tintColor = .black
        tabBar.unselectedItemTintColor = .gray
        tabBar.backgroundColor = .white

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
        navigation.navigationBar.tintColor = .black
        return navigation
    }
}
