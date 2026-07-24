import SwiftUI

struct HomeView: View {
    @Bindable var store: IngredientStore

    @State private var ingredientsText: String = ""
    @State private var recipes: [Recipe] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.culinaryBackground.ignoresSafeArea()

                VStack(spacing: 20) {
                    searchField
                    ingredientChips
                    searchButton

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    if recipes.isEmpty && !isLoading {
                        emptyState
                    } else {
                        recipeList
                    }
                }
                .padding(.top, 12)
            }
            .navigationTitle(String(localized: "home.title"))
            .foregroundColor(.culinaryTextSecondary)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.light, for: .navigationBar)
            .onAppear {
                syncFromStore()
                if store.shouldSearchOnAppear {
                    store.shouldSearchOnAppear = false
                    Task { await search() }
                }
            }
            .onChange(of: store.ingredients) { _, _ in
                syncFromStore()
            }
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(recipe: recipe)
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf")
                .foregroundColor(.culinarySecondaryAccent)

            TextField(
                String(localized: "home.search_placeholder"),
                text: $ingredientsText,
                prompt: Text("home.search_placeholder")
                    .foregroundColor(.culinaryTextSecondary)
            )
            .font(.subheadline)
            .foregroundColor(.culinaryTextPrimary)
            .submitLabel(.search)
            .onSubmit { Task { await search() } }
            .onChange(of: ingredientsText) { _, newValue in
                store.setIngredients(from: newValue)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.culinaryCard)
        .clipShape(Capsule())
        .padding(.horizontal)
    }

    @ViewBuilder
    private var ingredientChips: some View {
        if !store.ingredients.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("home.ingredients_label")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.culinaryTextSecondary)
                    .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(store.ingredients, id: \.self) { ingredient in
                            IngredientChip(name: ingredient) {
                                store.removeIngredient(ingredient)
                                ingredientsText = store.ingredientsText
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    private var searchButton: some View {
        Button {
            Task { await search() }
        } label: {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("home.search_button")
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .background(Color.culinaryAccent)
        .foregroundColor(.white)
        .clipShape(Capsule())
        .disabled(isLoading)
        .padding(.horizontal)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "fork.knife")
                .font(.system(size: 40, weight: .light))
                .foregroundColor(.culinarySecondaryAccent)

            Text("home.empty_title")
                .font(.subheadline)
                .foregroundColor(.culinaryTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    private var recipeList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(recipes) { recipe in
                    NavigationLink(value: recipe) {
                        RecipeCardView(recipe: recipe)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 16)
        }
    }

    private func syncFromStore() {
        let storeText = store.ingredientsText
        if ingredientsText != storeText {
            ingredientsText = storeText
        }
    }

    @MainActor
    private func search() async {
        store.setIngredients(from: ingredientsText)

        guard !store.ingredients.isEmpty else { return }

        isLoading = true
        errorMessage = nil

        do {
            recipes = try await APIService.shared.fetchRecommendations(
                ingredients: store.ingredients
            )
        } catch {
            errorMessage = String(localized: "home.error.connection")
        }

        isLoading = false
    }
}

private struct IngredientChip: View {
    let name: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(name.capitalized)
                .font(.caption.weight(.medium))

            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
            }
        }
        .foregroundColor(.culinaryTextPrimary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.culinaryCard)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(Color.culinarySecondaryAccent.opacity(0.25), lineWidth: 1)
        )
    }
}

#Preview {
    HomeView(store: IngredientStore())
}
