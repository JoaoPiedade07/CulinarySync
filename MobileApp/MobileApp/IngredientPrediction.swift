import Foundation

struct IngredientPrediction: Codable, Identifiable {
    let ingredient: String
    let confidence: Double

    var id: String { ingredient }
}

struct IdentifyResponse: Codable {
    let predictions: [IngredientPrediction]
}
