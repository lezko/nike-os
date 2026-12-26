import Foundation

enum OnboardingStore {
    private static let completedKey = "nikeclone.onboarding.completed"

    static var isCompleted: Bool {
        UserDefaults.standard.bool(forKey: completedKey)
    }

    static func markCompleted() {
        // UserDefaults хранит простой флаг между запусками приложения.
        UserDefaults.standard.set(true, forKey: completedKey)
    }

    static func reset() {
        UserDefaults.standard.set(false, forKey: completedKey)
    }
}
