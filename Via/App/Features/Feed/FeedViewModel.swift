import Foundation
import Combine

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var allPosts: [Post] = []
    @Published var followingPosts: [Post] = []
    @Published var likedPostIDs: Set<UUID> = []
    @Published var isLoading = false
    @Published var selectedTab = "Все"
    @Published var error: String?

    private let supabase = SupabaseService.shared

    var currentPosts: [Post] {
        selectedTab == "Подписки" ? followingPosts : allPosts
    }

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        isLoading = true
        do {
            allPosts = try await supabase.fetchPublicPosts()
            if let userID = await supabase.currentUserID {
                followingPosts = (try? await supabase.fetchFollowingPosts(userID: userID)) ?? []
            }
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func toggleLike(post: Post) async {
        guard let userID = await supabase.currentUserID else { return }
        do {
            if likedPostIDs.contains(post.id) {
                try await supabase.unlikePost(postID: post.id, userID: userID)
                likedPostIDs.remove(post.id)
            } else {
                try await supabase.likePost(postID: post.id, userID: userID)
                likedPostIDs.insert(post.id)
            }
        } catch {}
    }
}
