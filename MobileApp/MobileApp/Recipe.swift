import Foundation

struct Recipe: Codable, Identifiable {
    let id: Int
    let name: String
    let matches: Int
    let coverage: Double
    let score: Double?
    let ingredientsList: [String]
    let imageUrl: String?

    enum CodingKeys: String, CodingKey {
        case id, name, matches, coverage, score
        case ingredientsList = "ingredients_list"
        case imageUrl = "image_url"
    }
}

struct RecommendRequest: Codable {
    let ingredients: [String]
    let topN: Int

    enum CodingKeys: String, CodingKey {
        case ingredients
        case topN = "top_n"
    }
}
