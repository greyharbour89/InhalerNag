import SwiftUI

@main
struct InhalerNagApp: App {
    @State private var showOnboarding: Bool

    init() {
        let hasSeenOnboarding = UserDefaults.standard.bool(forKey: InhalerConstants.hasSeenOnboardingKey)
        _showOnboarding = State(initialValue: !hasSeenOnboarding)
    }

    var body: some Scene {
        WindowGroup {
            if showOnboarding {
                OnboardingView(showOnboarding: $showOnboarding)
            } else {
                ContentView()
            }
        }
    }
}
