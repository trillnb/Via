import Foundation
import Combine

@MainActor
final class ProfileEditViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var error: String?

    func save(user: ViaUser) async {
        isLoading = true
        do {
            try await SupabaseService.shared.updateProfile(user)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}
