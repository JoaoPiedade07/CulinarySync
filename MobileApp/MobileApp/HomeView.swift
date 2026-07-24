import SwiftUI

struct HomeView: View {

    @State private var ingredientsText: String = ""
    @State private var recipes: [Recipe] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
            ZStack {
                Color.culinaryBackground.ignoresSafeArea()

                VStack(spacing: 20) {
                    searchField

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
            .navigationTitle("O que vais cozinhar?").foregroundColor(.culinaryTextSecondary)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }

    // MARK: - Campo de pesquisa
    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf")
                .foregroundColor(.culinarySecondaryAccent)

            TextField("", text: $ingredientsText, prompt: Text("ex: cebola, alho, limão").foregroundColor(.culinaryTextSecondary))
                .font(.subheadline)
                .foregroundColor(.culinaryTextPrimary)
                .submitLabel(.search)
                .onSubmit { Task { await search() } }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.culinaryCard)
        .clipShape(Capsule())
        .padding(.horizontal)
    }

    // MARK: - Botão de pesquisa
    private var searchButton: some View {
        Button {
            Task { await search() }
        } label: {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Procurar receitas")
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

    // MARK: - Estado vazio (antes da primeira pesquisa)
    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "fork.knife")
                .font(.system(size: 40, weight: .light))
                .foregroundColor(.culinarySecondaryAccent)
            Text("Escreve os ingredientes que tens\ne descobre o que podes cozinhar")
                .font(.subheadline)
                .foregroundColor(.culinaryTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    // MARK: - Lista de receitas
    private var recipeList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(recipes, id: \.id) { recipe in
                    RecipeCardView(recipe: recipe)
                        .padding(.horizontal)
                }
            }
            .padding(.top, 4)
        }
    }

    @MainActor
    func search() async {
        let ingredients = ingredientsText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard !ingredients.isEmpty else { return }

        isLoading = true
        errorMessage = nil

        do {
            recipes = try await fetchRecommendations(ingredients: ingredients)
        } catch {
            errorMessage = "Não foi possível ligar à API. Verifica se o backend está a correr."
        }

        isLoading = false
    }
}

#Preview {
    HomeView()
}
