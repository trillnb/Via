import Foundation

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var error: String?

    private let supabase = SupabaseService.shared

    func load() {
        Task {
            isLoading = true
            do {
                posts = try await supabase.fetchPublicPosts()
            } catch {
                self.error = error.localizedDescription
            }
            isLoading = false
        }
    }
}
