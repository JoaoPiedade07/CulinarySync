import Foundation
import Observation

@Observable
final class IngredientStore {
    var ingredients: [String] = []
    var shouldSearchOnAppear = false

    var ingredientsText: String {
        ingredients.joined(separator: ", ")
    }

    func addIngredient(_ name: String) {
        let normalized = name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard !normalized.isEmpty, !ingredients.contains(normalized) else { return }
        ingredients.append(normalized)
    }

    func removeIngredient(_ name: String) {
        ingredients.removeAll { $0 == name }
    }

    func setIngredients(from text: String) {
        ingredients = text
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
    }

    func requestRecipeSearch() {
        shouldSearchOnAppear = true
    }
}
