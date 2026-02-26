import SwiftUI

struct ContentView: View {
    @AppStorage("selectedTab") private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Home",     systemImage: "house.fill") }
                .tag(0)

            DiscoverView()
                .tabItem { Label("Discover", systemImage: "sparkles") }
                .tag(1)

            SafetyView()
                .tabItem { Label("Safety",   systemImage: "shield.lefthalf.filled") }
                .tag(2)

            ProfileView()
                .tabItem { Label("Profile",  systemImage: "person.crop.circle.fill") }
                .tag(3)
        }
        .tint(Theme.primary)
    }
}
