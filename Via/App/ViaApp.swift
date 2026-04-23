import SwiftUI
import SwiftData

@main
struct ViaApp: App {
    @StateObject private var authVM = AuthViewModel()
    @AppStorage("onboardingComplete") private var onboardingComplete = false

    var body: some Scene {
        WindowGroup {
            Group {
                if !onboardingComplete {
                    OnboardingView(isComplete: $onboardingComplete)
                } else if authVM.isAuthenticated {
                    MainTabView()
                } else {
                    AuthView()
                        .environmentObject(authVM)
                }
            }
            .preferredColorScheme(.dark)
            .onAppear { authVM.checkSession() }
        }
        .modelContainer(for: RoutePointLocal.self)
    }

    init() {}
}
