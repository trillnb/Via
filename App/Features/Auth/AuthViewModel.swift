import Foundation
import AuthenticationServices

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var username = ""
    @Published var displayName = ""
    @Published var isSignUp = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false

    private let supabase = SupabaseService.shared

    func submit() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                if isSignUp {
                    try await supabase.signUp(email: email, password: password)
                    if !username.isEmpty, let id = await supabase.currentUserID {
                        try await supabase.updateUsername(id: id, username: username, displayName: displayName.isEmpty ? nil : displayName)
                    }
                } else {
                    try await supabase.signIn(email: email, password: password)
                }
                isAuthenticated = true
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func resetPassword() {
        guard !email.isEmpty else {
            errorMessage = "Введите email"
            return
        }
        Task {
            isLoading = true
            do {
                try await supabase.resetPassword(email: email)
                errorMessage = "Письмо отправлено"
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func signOut() {
        Task {
            try? await supabase.signOut()
            isAuthenticated = false
        }
    }

    func checkSession() {
        Task {
            if let _ = await supabase.currentUserID {
                isAuthenticated = true
            }
        }
    }
}
