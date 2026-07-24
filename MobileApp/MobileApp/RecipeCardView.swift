import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe

    private var coveragePercent: Int {
        Int((recipe.coverage * 100).rounded())
    }

    private var coverageColor: Color {
        switch recipe.coverage {
        case 0.8...: return .culinarySecondaryAccent
        case 0.5..<0.8: return .culinaryAccent
        default: return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let imageUrl = recipe.imageUrl, let url = URL(string: imageUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        placeholderImage
                    case .empty:
                        placeholderImage
                            .overlay { ProgressView() }
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 140)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }

            HStack(alignment: .top) {
                Text(recipe.name.capitalized)
                    .font(.system(.headline, design: .rounded))
                    .foregroundColor(.culinaryTextPrimary)
                    .lineLimit(2)

                Spacer()

                Text("\(coveragePercent)%")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(coverageColor)
                    .clipShape(Capsule())
                    .accessibilityLabel(
                        String(
                            format: String(localized: "recipe.coverage"),
                            coveragePercent
                        )
                    )
            }

            ProgressView(value: recipe.coverage)
                .tint(coverageColor)

            HStack(spacing: 4) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.culinarySecondaryAccent)
                    .font(.caption)

                Text(
                    String(
                        format: String(localized: "recipe.matches"),
                        recipe.matches
                    )
                )
                .font(.caption)
                .foregroundColor(.culinaryTextSecondary)
            }

            if !recipe.ingredientsList.isEmpty {
                Text(recipe.ingredientsList.joined(separator: ", "))
                    .font(.caption2)
                    .foregroundColor(.culinaryTextSecondary)
                    .lineLimit(2)
            }

            HStack {
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.culinaryTextSecondary)
            }
        }
        .padding()
        .background(Color.culinaryCard)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var placeholderImage: some View {
        Rectangle()
            .fill(Color.culinaryBackground)
            .overlay {
                Image(systemName: "photo")
                    .foregroundColor(.culinaryTextSecondary)
            }
    }
}
