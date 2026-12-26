import UIKit

final class ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSString, UIImage>()
    private let session = URLSession(configuration: .default)

    private init() {
        cache.countLimit = 80
    }

    /// Возвращает задачу, чтобы ячейка могла отменить устаревший запрос при reuse.
    @discardableResult
    func loadImage(from path: String, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask? {
        if let cached = cache.object(forKey: path as NSString) {
            DispatchQueue.main.async {
                completion(cached)
            }
            return nil
        }

        if ProductManager.shared.source == .fallback, let localImage = localImage(for: path) {
            cache.setObject(localImage, forKey: path as NSString)
            DispatchQueue.main.async {
                completion(localImage)
            }
            return nil
        }

        guard let url = AppConfig.resolvedRemoteURL(from: path) else {
            DispatchQueue.main.async {
                completion(self.localImage(for: path))
            }
            return nil
        }

        let task = session.dataTask(with: url) { [weak self] data, response, error in
            guard let self else { return }

            if let error = error as NSError?,
               error.domain == NSURLErrorDomain,
               error.code == NSURLErrorCancelled {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            let isSuccess = error == nil && (200...299).contains(statusCode)
            let image: UIImage?
            if isSuccess, let data {
                image = UIImage(data: data)
            } else {
                image = self.localImage(for: path)
            }

            if let image {
                self.cache.setObject(image, forKey: path as NSString)
            }

            let applyImage = {
                completion(image)
            }

            if AppConfig.shouldSimulateSlowNetwork {
                DispatchQueue.main.asyncAfter(deadline: .now() + AppConfig.debugNetworkDelay, execute: applyImage)
            } else {
                DispatchQueue.main.async(execute: applyImage)
            }
        }
        task.resume()
        return task
    }

    private func localImage(for path: String) -> UIImage? {
        let fileName = (path as NSString).lastPathComponent
        let name = (fileName as NSString).deletingPathExtension
        if let bundled = UIImage(named: name) {
            return bundled
        }
        if let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "FallbackImages") {
            return UIImage(contentsOfFile: url.path)
        }
        if let url = Bundle.main.url(forResource: name, withExtension: "png") {
            return UIImage(contentsOfFile: url.path)
        }
        return nil
    }
}
