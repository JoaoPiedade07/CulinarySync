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
                    Label("Scan", systemImage: "camera.viewfinder")
                }
        }
        .tint(.culinaryAccent)
        .toolbarBackground(Color.culinaryCard, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

#Preview {
    ContentView()
}
