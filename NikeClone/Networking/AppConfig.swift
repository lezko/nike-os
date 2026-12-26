import Foundation

enum AppConfig {
    /// Базовый адрес публичных данных. После публикации репозитория замените плейсхолдер
    /// на реальный raw-URL вида:
    /// https://raw.githubusercontent.com/<username>/<repo>/main/server-data
    static let remoteBaseURLString = "https://raw.githubusercontent.com/YOUR_GITHUB_USERNAME/YOUR_REPO/main/server-data"

    static var productsJSONURL: URL? {
        URL(string: remoteBaseURLString + "/products.json")
    }

    static var isPlaceholderRemoteURL: Bool {
        remoteBaseURLString.contains("YOUR_GITHUB_USERNAME")
    }

    static func resolvedRemoteURL(from path: String) -> URL? {
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            return URL(string: path)
        }
        let trimmed = path.hasPrefix("/") ? String(path.dropFirst()) : path
        return URL(string: remoteBaseURLString + "/" + trimmed)
    }

    static var shouldResetOnboarding: Bool {
        ProcessInfo.processInfo.arguments.contains("-ResetOnboarding")
    }

    static var shouldSimulateSlowNetwork: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-SimulateSlowNetwork")
        #else
        return false
        #endif
    }

    static let debugNetworkDelay: TimeInterval = 2.0
}
