//
//  ContentView.swift
//  MobileApp
//
//  Created by Joao Luis Lopes Piedade on 14/07/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            IngredientScanView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
            
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
        }
    }

}

#Preview {
    ContentView()
}
