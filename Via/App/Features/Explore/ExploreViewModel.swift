import Foundation
import Combine

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var searchQuery = ""
    @Published var posts: [Post] = []
    @Published var users: [ViaUser] = []
    @Published var isLoading = false
    @Published var selectedSegment = 0  // 0 = маршруты, 1 = люди

    private let supabase = SupabaseService.shared
    private var allPosts: [Post] = []
    private var searchTask: Task<Void, Never>?

    func loadAll() {
        Task {
            isLoading = true
            allPosts = (try? await supabase.fetchPublicPosts()) ?? []
            posts = allPosts
            isLoading = false
        }
    }

    func search() {
        searchTask?.cancel()
        let q = searchQuery.lowercased().trimmingCharacters(in: .whitespaces)

        guard !q.isEmpty else {
            posts = allPosts
            users = []
            return
        }

        searchTask = Task {
            isLoading = true
            if selectedSegment == 0 {
                posts = allPosts.filter { post in
                    let title = post.trip?.title?.lowercased() ?? ""
                    let caption = post.caption?.lowercased() ?? ""
                    return title.contains(q) || caption.contains(q)
                }
            } else {
                users = (try? await supabase.searchUsers(query: q)) ?? []
            }
            isLoading = false
        }
    }
}
