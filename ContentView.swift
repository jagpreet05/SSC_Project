import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DiscoveryView()
                .tabItem {
                    Label("Discovery", systemImage: "map.fill")
                }
            
            SafetyView()
                .tabItem {
                    Label("Safety", systemImage: "shield.lefthalf.filled")
                }
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
    }
}
