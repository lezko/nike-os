import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case badStatusCode(Int)
    case emptyData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Некорректный адрес запроса."
        case .invalidResponse:
            return "Сервер вернул неожиданный ответ."
        case .badStatusCode(let code):
            return "Сервер ответил кодом \(code)."
        case .emptyData:
            return "Сервер вернул пустые данные."
        }
    }
}

final class APIManager {
    static let shared = APIManager()

    private let session: URLSession

    private init() {
        session = URLSession(configuration: .default)
    }

    /// escaping нужен, потому что ответ сети приходит позже, уже после выхода из метода.
    func loadData(from url: URL, completion: @escaping (Result<Data, Error>) -> Void) {
        let task = session.dataTask(with: url) { data, response, error in
            if let error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(APIError.invalidResponse))
                return
            }

            // Успешными считаем только коды 2xx.
            guard (200...299).contains(httpResponse.statusCode) else {
                completion(.failure(APIError.badStatusCode(httpResponse.statusCode)))
                return
            }

            guard let data, !data.isEmpty else {
                completion(.failure(APIError.emptyData))
                return
            }

            completion(.success(data))
        }
        task.resume()
    }
}
