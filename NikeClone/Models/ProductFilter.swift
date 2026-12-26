import Foundation

enum ProductCategory: String, CaseIterable {
    case shoes
    case tops
    case hoodies
    case pants
    case socks
    case accessories
}

enum ProductCollection: String, CaseIterable {
    case bestSellers
    case newFeatured
    case nikeAir
    case styleMatching
}

enum ProductGender: String {
    case men
    case women
    case kids
    case unisex
}

enum ProductFilter: String, CaseIterable {
    case all = "All"
    case shoes = "Shoes"
    case tops = "Tops & T-Shirts"
    case hoodies = "Hoodies & Pullovers"
    case pants = "Pants"
    case socks = "Socks"
    case accessories = "Accessories & Equipment"

    var category: ProductCategory? {
        switch self {
        case .all:
            return nil
        case .shoes:
            return .shoes
        case .tops:
            return .tops
        case .hoodies:
            return .hoodies
        case .pants:
            return .pants
        case .socks:
            return .socks
        case .accessories:
            return .accessories
        }
    }
}

enum ShopGender: String, CaseIterable {
    case men = "Men"
    case women = "Women"
    case kids = "Kids"

    var productGender: ProductGender {
        switch self {
        case .men:
            return .men
        case .women:
            return .women
        case .kids:
            return .kids
        }
    }

    /// Kids показывает только товары с gender = kids. Взрослые unisex-карточки сюда не попадают.
    func matches(productGenderRawValue: String) -> Bool {
        let normalized = productGenderRawValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch self {
        case .kids:
            return normalized == ProductGender.kids.rawValue
        case .men, .women:
            return normalized == productGender.rawValue || normalized == ProductGender.unisex.rawValue
        }
    }
}
