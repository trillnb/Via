import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            MapView()
                .tabItem { Label("Карта", systemImage: "map") }
                .tag(0)

            FeedView()
                .tabItem { Label("Лента", systemImage: "square.stack") }
                .tag(1)

            TrackingView()
                .tabItem { Label("Трекинг", systemImage: "location.circle.fill") }
                .tag(2)

            ExploreView()
                .tabItem { Label("Explore", systemImage: "magnifyingglass") }
                .tag(3)

            ProfileView()
                .tabItem { Label("Профиль", systemImage: "person") }
                .tag(4)
        }
        .tint(.viaPrimary)
        .preferredColorScheme(.dark)
    }
}
