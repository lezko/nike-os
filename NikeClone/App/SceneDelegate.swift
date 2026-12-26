import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        if AppConfig.shouldResetOnboarding {
            OnboardingStore.reset()
        }

        let window = UIWindow(windowScene: windowScene)
        window.tintColor = .black
        self.window = window
        showInitialScreen()
        window.makeKeyAndVisible()
    }

    func showInitialScreen() {
        if OnboardingStore.isCompleted {
            showMainApp()
        } else {
            showOnboarding()
        }
    }

    func showOnboarding() {
        let welcome = WelcomeViewController()
        let navigation = UINavigationController(rootViewController: welcome)
        navigation.setNavigationBarHidden(true, animated: false)
        window?.rootViewController = navigation
    }

    func showMainApp() {
        window?.rootViewController = MainTabBarController()
    }
}

extension UIViewController {
    var sceneDelegate: SceneDelegate? {
        view.window?.windowScene?.delegate as? SceneDelegate
            ?? UIApplication.shared.connectedScenes
                .compactMap { $0.delegate as? SceneDelegate }
                .first
    }
}
