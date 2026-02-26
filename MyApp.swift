import SwiftUI

@main
struct LocalLensApp: App {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @AppStorage("userRole")     private var userRole     = "tourist"

    var body: some Scene {
        WindowGroup {
            if hasOnboarded {
                if userRole == "guide" {
                    GuideDashboardView()
                } else {
                    ContentView()
                }
            } else {
                OnboardingView()
            }
        }
    }
}
