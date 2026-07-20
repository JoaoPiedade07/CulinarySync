import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe

    private var coveragePercent: Int {
        Int((recipe.coverage * 100).rounded())
    }

    private var coverageColor: Color {
        switch recipe.coverage {
        case 0.8...: return .green
        case 0.5..<0.8: return .orange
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
                        Rectangle()
                            .fill(Color(.tertiarySystemFill))
                            .overlay(Image(systemName: "photo").foregroundColor(.secondary))
                    case .empty:
                        Rectangle()
                            .fill(Color(.tertiarySystemFill))
                            .overlay(ProgressView())
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 140)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            HStack(alignment: .top) {
                Text(recipe.name.capitalized)
                    .font(.headline)
                    .lineLimit(2)

                Spacer()

                Text("\(coveragePercent)%")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(coverageColor)
                    .clipShape(Capsule())
            }

            ProgressView(value: recipe.coverage)
                .tint(coverageColor)

            HStack(spacing: 4) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.secondary)
                    .font(.caption)
                Text("\(recipe.matches) ingrediente(s) que já tens")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if !recipe.ingredientsList.isEmpty {
                Text(recipe.ingredientsList.joined(separator: ", "))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
    
