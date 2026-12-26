import Foundation

enum ProductFilter: String, CaseIterable {
    case all = "All"
    case shoes = "Shoes"
    case tops = "Tops & T-Shirts"
    case hoodies = "Hoodies & Pullovers"
    case pants = "Pants"
    case socks = "Socks"
    case accessories = "Accessories & Equipment"

    var categoryValue: String? {
        switch self {
        case .all:
            return nil
        case .shoes:
            return "shoes"
        case .tops:
            return "tops"
        case .hoodies:
            return "hoodies"
        case .pants:
            return "pants"
        case .socks:
            return "socks"
        case .accessories:
            return "accessories"
        }
    }
}

enum ShopGender: String, CaseIterable {
    case men = "Men"
    case women = "Women"
    case kids = "Kids"

    var value: String {
        rawValue.lowercased()
    }
}
