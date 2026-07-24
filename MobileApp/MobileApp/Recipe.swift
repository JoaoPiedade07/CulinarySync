import Foundation

struct Recipe: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let minutes: Int?
    let description: String?
    let nIngredients: Int?
    let nSteps: Int?
    let matches: Int
    let coverage: Double
    let score: Double?
    let ingredientsList: [String]
    let matchedIngredients: [String]
    let missingIngredients: [String]
    let steps: [String]
    let imageUrl: String?

    enum CodingKeys: String, CodingKey {
        case id, name, minutes, description, matches, coverage, score
        case nIngredients = "n_ingredients"
        case nSteps = "n_steps"
        case ingredientsList = "ingredients_list"
        case matchedIngredients = "matched_ingredients"
        case missingIngredients = "missing_ingredients"
        case steps = "steps_list"
        case imageUrl = "image_url"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        minutes = try container.decodeIfPresent(Int.self, forKey: .minutes)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        nIngredients = try container.decodeIfPresent(Int.self, forKey: .nIngredients)
        nSteps = try container.decodeIfPresent(Int.self, forKey: .nSteps)
        matches = try container.decode(Int.self, forKey: .matches)
        coverage = try container.decode(Double.self, forKey: .coverage)
        score = try container.decodeIfPresent(Double.self, forKey: .score)
        ingredientsList = try container.decodeIfPresent([String].self, forKey: .ingredientsList) ?? []
        matchedIngredients = try container.decodeIfPresent([String].self, forKey: .matchedIngredients) ?? []
        missingIngredients = try container.decodeIfPresent([String].self, forKey: .missingIngredients) ?? []
        steps = try container.decodeIfPresent([String].self, forKey: .steps) ?? []
        imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
    }

    init(
        id: Int,
        name: String,
        minutes: Int?,
        description: String?,
        nIngredients: Int?,
        nSteps: Int?,
        matches: Int,
        coverage: Double,
        score: Double?,
        ingredientsList: [String],
        matchedIngredients: [String],
        missingIngredients: [String],
        steps: [String],
        imageUrl: String?
    ) {
        self.id = id
        self.name = name
        self.minutes = minutes
        self.description = description
        self.nIngredients = nIngredients
        self.nSteps = nSteps
        self.matches = matches
        self.coverage = coverage
        self.score = score
        self.ingredientsList = ingredientsList
        self.matchedIngredients = matchedIngredients
        self.missingIngredients = missingIngredients
        self.steps = steps
        self.imageUrl = imageUrl
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Recipe, rhs: Recipe) -> Bool {
        lhs.id == rhs.id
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
