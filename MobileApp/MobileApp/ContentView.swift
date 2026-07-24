import SwiftUI

struct ContentView: View {
    @State private var store = IngredientStore()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(store: store)
                .tabItem {
                    Label(String(localized: "tab.home"), systemImage: "house.fill")
                }
                .tag(0)

            IngredientScanView(store: store, selectedTab: $selectedTab)
                .tabItem {
                    Label(String(localized: "tab.scan"), systemImage: "camera.viewfinder")
                }
                .tag(1)
        }
        .tint(.culinaryAccent)
        .toolbarBackground(Color.culinaryCard, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

#Preview {
    ContentView()
}
