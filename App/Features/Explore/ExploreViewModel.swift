import Foundation

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var searchQuery = ""
    @Published var posts: [Post] = []
    @Published var users: [ViaUser] = []
    @Published var isLoading = false
    @Published var selectedTab = 0

    private let supabase = SupabaseService.shared
    private var allPosts: [Post] = []

    func loadAll() {
        Task {
            isLoading = true
            allPosts = (try? await supabase.fetchPublicPosts()) ?? []
            posts = allPosts
            isLoading = false
        }
    }

    func search() {
        let q = searchQuery.lowercased()
        guard !q.isEmpty else {
            posts = allPosts
            return
        }
        posts = allPosts.filter { post in
            let title = post.trip?.title?.lowercased() ?? ""
            let caption = post.caption?.lowercased() ?? ""
            return title.contains(q) || caption.contains(q)
        }
    }
}
