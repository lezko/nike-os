import Foundation

/// Модель товара. Codable нужен, чтобы JSONDecoder собрал объект из JSON.
struct Product: Codable, Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let price: Double?
    let category: String
    let gender: String
    let collection: String
    let status: String
    let colorsCount: Int?
    let imageURL: String
    let additionalImageURLs: [String]

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        // На двух нижних карточках 11.pdf имя обрезано, выдумывать его нельзя.
        return trimmed.isEmpty ? "Name unavailable" : trimmed
    }

    var normalizedCategory: String {
        category.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    var normalizedCollection: String {
        collection.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var normalizedGender: String {
        gender.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    var formattedPrice: String? {
        guard let price else { return nil }
        if price.rounded() == price {
            return String(format: "US$%.0f", price)
        }
        return String(format: "US$%.2f", price)
    }

    var formattedColors: String? {
        guard let colorsCount, colorsCount > 0 else { return nil }
        return colorsCount == 1 ? "1 Colour" : "\(colorsCount) Colours"
    }

    var statusTitle: String? {
        switch status {
        case "bestseller":
            return "Bestseller"
        case "soldOut":
            return "Sold Out"
        case "unavailable":
            return "Unavailable"
        default:
            return nil
        }
    }

    var allImagePaths: [String] {
        [imageURL] + additionalImageURLs
    }
}
