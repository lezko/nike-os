import Foundation

struct Interest {
    let id: String
    let title: String
    let imageName: String
}

enum InterestCatalog {
    /// Список взят только из макета 35450911.pdf.
    static let all: [Interest] = [
        Interest(id: "airMax", title: "Air Max", imageName: "interest_air_max"),
        Interest(id: "baseball", title: "Baseball", imageName: "interest_baseball"),
        Interest(id: "bigTall", title: "Big & Tall", imageName: "interest_big_tall"),
        Interest(id: "crossTraining", title: "Cross-Training", imageName: "interest_cross_training"),
        Interest(id: "dance", title: "Dance", imageName: "interest_dance"),
        Interest(id: "lacrosse", title: "Lacrosse", imageName: "interest_lacrosse"),
        Interest(id: "maternity", title: "Maternity", imageName: "interest_maternity"),
        Interest(id: "n7", title: "N7", imageName: "interest_n7"),
        Interest(id: "nikeSportswear", title: "Nike Sportswear", imageName: "interest_nike_sportswear")
    ]
}
