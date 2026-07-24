import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe

    private var coveragePercent: Int {
        Int((recipe.coverage * 100).rounded())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                heroImage
                headerSection

                if let description = recipe.description, !description.isEmpty {
                    detailSection(title: "recipe.detail.about") {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.culinaryTextPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                detailSection(title: "recipe.detail.ingredients") {
                    ingredientsSection
                }

                if !recipe.steps.isEmpty {
                    detailSection(title: "recipe.detail.steps") {
                        stepsSection
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .background(Color.culinaryBackground)
        .navigationTitle(recipe.name.capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.light, for: .navigationBar)
    }

    private var heroImage: some View {
        Group {
            if let imageUrl = recipe.imageUrl, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure, .empty:
                        placeholderImage
                            .overlay {
                                if case .empty = phase {
                                    ProgressView()
                                }
                            }
                    @unknown default:
                        placeholderImage
                    }
                }
            } else {
                placeholderImage
            }
        }
        .frame(height: 220)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                if let minutes = recipe.minutes, minutes > 0 {
                    statBadge(
                        icon: "clock",
                        text: String(format: String(localized: "recipe.detail.minutes"), minutes)
                    )
                }

                statBadge(
                    icon: "checkmark.circle",
                    text: String(format: String(localized: "recipe.matches"), recipe.matches)
                )

                statBadge(
                    icon: "chart.bar",
                    text: String(format: String(localized: "recipe.coverage"), coveragePercent)
                )
            }

            if let nSteps = recipe.nSteps, nSteps > 0 {
                Text(String(format: String(localized: "recipe.detail.step_count"), nSteps))
                    .font(.caption)
                    .foregroundColor(.culinaryTextSecondary)
            }
        }
        .padding(.horizontal)
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !recipe.matchedIngredients.isEmpty {
                ingredientGroup(
                    title: "recipe.detail.you_have",
                    ingredients: recipe.matchedIngredients,
                    style: .matched
                )
            }

            if !recipe.missingIngredients.isEmpty {
                ingredientGroup(
                    title: "recipe.detail.you_need",
                    ingredients: recipe.missingIngredients,
                    style: .missing
                )
            }

            if recipe.matchedIngredients.isEmpty && recipe.missingIngredients.isEmpty {
                ForEach(recipe.ingredientsList, id: \.self) { ingredient in
                    ingredientRow(ingredient, style: .neutral)
                }
            }
        }
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(Color.culinaryAccent)
                        .clipShape(Circle())

                    Text(step)
                        .font(.subheadline)
                        .foregroundColor(.culinaryTextPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func detailSection<Content: View>(
        title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.culinaryTextPrimary)

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.culinaryCard)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.horizontal)
    }

    private func ingredientGroup(
        title: LocalizedStringKey,
        ingredients: [String],
        style: IngredientStyle
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(.culinaryTextSecondary)

            ForEach(ingredients, id: \.self) { ingredient in
                ingredientRow(ingredient, style: style)
            }
        }
    }

    private func ingredientRow(_ ingredient: String, style: IngredientStyle) -> some View {
        HStack(spacing: 10) {
            Image(systemName: style.iconName)
                .font(.caption)
                .foregroundColor(style.color)
                .frame(width: 16)

            Text(ingredient.capitalized)
                .font(.subheadline)
                .foregroundColor(.culinaryTextPrimary)
        }
    }

    private func statBadge(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            Text(text)
                .font(.caption.weight(.medium))
        }
        .foregroundColor(.culinaryTextPrimary)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Color.culinaryBackground)
        .clipShape(Capsule())
    }

    private var placeholderImage: some View {
        Rectangle()
            .fill(Color.culinaryCard)
            .overlay {
                Image(systemName: "fork.knife")
                    .font(.system(size: 36, weight: .light))
                    .foregroundColor(.culinaryTextSecondary)
            }
    }

    private enum IngredientStyle {
        case matched
        case missing
        case neutral

        var iconName: String {
            switch self {
            case .matched: return "checkmark.circle.fill"
            case .missing: return "cart"
            case .neutral: return "circle.fill"
            }
        }

        var color: Color {
            switch self {
            case .matched: return .culinarySecondaryAccent
            case .missing: return .culinaryAccent
            case .neutral: return .culinaryTextSecondary
            }
        }
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: .preview)
    }
}

#if DEBUG
extension Recipe {
    static let preview = Recipe(
        id: 1,
        name: "garlic tomato pasta",
        minutes: 25,
        description: "A quick weeknight pasta with fresh garlic and tomato.",
        nIngredients: 6,
        nSteps: 3,
        matches: 2,
        coverage: 0.67,
        score: 0.8,
        ingredientsList: ["pasta", "garlic", "tomato", "olive oil"],
        matchedIngredients: ["garlic", "tomato"],
        missingIngredients: ["pasta", "olive oil"],
        steps: [
            "Boil the pasta in salted water until al dente.",
            "Saute garlic and tomato in olive oil.",
            "Combine and serve warm."
        ],
        imageUrl: nil
    )
}
#endif
