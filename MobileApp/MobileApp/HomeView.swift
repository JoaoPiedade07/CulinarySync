//
//  HomeView.swift
//  MobileApp
//
//  Created by Joao Luis Lopes Piedade on 14/07/2026.
//

import SwiftUI

struct HomeView: View {
    
    @State private var ingredientsText: String = ""
    @State private var recipes: [Recipe] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack {
            TextField("Ingredients", text: $ingredientsText)
                .textFieldStyle(.roundedBorder)
                .padding()
            
            Button("Procurar receitas") {
                Task { await search() }
            }
                .disabled(isLoading)
                .padding(.bottom)
            
            if isLoading {
                ProgressView()
            }

            if let errorMessage {
                Text(errorMessage).foregroundColor(.red)
            }

            List(recipes, id: \.id) { recipe in
                RecipeCardView(recipe: recipe)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
            }
                .listStyle(.plain)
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
