import Foundation
import Combine

@MainActor
final class PostDetailViewModel: ObservableObject {
    @Published var comments: [Comment] = []
    @Published var routePoints: [RoutePoint] = []
    @Published var waypoints: [Waypoint] = []
    @Published var isLiked = false
    @Published var likesCount: Int
    @Published var commentText = ""
    @Published var isLoading = false

    private let post: Post
    private let supabase = SupabaseService.shared

    init(post: Post) {
        self.post = post
        self.likesCount = post.likesCount
    }

    func load() {
        Task {
            async let commentsTask: () = loadComments()
            async let routeTask: () = loadRoute()
            async let likeTask: () = checkLike()
            _ = await (commentsTask, routeTask, likeTask)
        }
    }

    private func loadComments() async {
        comments = (try? await supabase.fetchComments(postID: post.id)) ?? []
    }

    private func loadRoute() async {
        routePoints = (try? await supabase.fetchRoutePoints(tripID: post.tripID)) ?? []
        waypoints = (try? await supabase.fetchWaypoints(tripID: post.tripID)) ?? []
    }

    private func checkLike() async {
        guard let userID = await supabase.currentUserID else { return }
        isLiked = (try? await supabase.isPostLiked(postID: post.id, userID: userID)) ?? false
    }

    func toggleLike() async {
        guard let userID = await supabase.currentUserID else { return }
        do {
            if isLiked {
                try await supabase.unlikePost(postID: post.id, userID: userID)
                isLiked = false
                likesCount -= 1
            } else {
                try await supabase.likePost(postID: post.id, userID: userID)
                isLiked = true
                likesCount += 1
            }
        } catch {}
    }

    func submitComment() async {
        guard let userID = await supabase.currentUserID, !commentText.isEmpty else { return }
        let text = commentText
        commentText = ""
        do {
            let comment = try await supabase.addComment(postID: post.id, userID: userID, body: text)
            comments.append(comment)
        } catch {}
    }
}
