import Foundation
import Supabase

// Replace with your Supabase project URL and anon key
private let supabaseURL = URL(string: "https://aldbdysmekvkhkizzcyk.supabase.co")!
private let supabaseKey = "sb_publishable_sZAr7eqYlCLN7gynAjvl_Q_abaZg_CN"

@MainActor
final class SupabaseService {
    static let shared = SupabaseService()
    let client: SupabaseClient

    private init() {
        client = SupabaseClient(supabaseURL: supabaseURL, supabaseKey: supabaseKey)
    }

    var currentUserID: UUID? {
        get async {
            try? await client.auth.session.user.id
        }
    }

    // MARK: - Auth

    func signUp(email: String, password: String) async throws {
        try await client.auth.signUp(email: email, password: password)
    }

    func signIn(email: String, password: String) async throws {
        try await client.auth.signIn(email: email, password: password)
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
    }

    // MARK: - Users

    func createProfile(id: UUID, username: String, displayName: String?) async throws {
        let data: [String: AnyJSON] = [
            "id": .string(id.uuidString),
            "username": .string(username),
            "display_name": displayName.map { .string($0) } ?? .null
        ]
        try await client.from("users").insert(data).execute()
    }

    func fetchProfile(id: UUID) async throws -> ViaUser {
        try await client.from("users")
            .select()
            .eq("id", value: id.uuidString)
            .single()
            .execute()
            .value
    }

    func updateUsername(id: UUID, username: String, displayName: String?) async throws {
        struct UpdateData: Encodable {
            let username: String
            let display_name: String?
        }
        try await client.from("users")
            .update(UpdateData(username: username, display_name: displayName))
            .eq("id", value: id.uuidString)
            .execute()
    }

    func updateProfile(_ user: ViaUser) async throws {
        struct UpdateData: Encodable {
            let display_name: String?
            let bio: String?
            let avatar_url: String?
        }
        let update = UpdateData(display_name: user.displayName, bio: user.bio, avatar_url: user.avatarURL)
        try await client.from("users")
            .update(update)
            .eq("id", value: user.id.uuidString)
            .execute()
    }

    // MARK: - Trips

    func createTrip(userID: UUID, title: String?) async throws -> Trip {
        struct NewTrip: Encodable {
            let user_id: String
            let title: String?
            let status: String
            let visibility: String
            let started_at: String
        }
        let formatter = ISO8601DateFormatter()
        let new = NewTrip(
            user_id: userID.uuidString,
            title: title,
            status: "active",
            visibility: "public",
            started_at: formatter.string(from: Date())
        )
        return try await client.from("trips").insert(new).select().single().execute().value
    }

    func updateTrip(_ trip: Trip) async throws {
        try await client.from("trips")
            .update(trip)
            .eq("id", value: trip.id.uuidString)
            .execute()
    }

    func fetchPublicTrips() async throws -> [Trip] {
        try await client.from("trips")
            .select()
            .eq("status", value: "completed")
            .eq("visibility", value: "public")
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func fetchUserTrips(userID: UUID) async throws -> [Trip] {
        try await client.from("trips")
            .select()
            .eq("user_id", value: userID.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    // MARK: - Route Points

    func insertRoutePoints(_ points: [RoutePointLocal], tripID: UUID) async throws {
        struct PointData: Encodable {
            let id: String
            let trip_id: String
            let latitude: Double
            let longitude: Double
            let altitude: Double?
            let speed: Double?
            let recorded_at: String
        }
        let formatter = ISO8601DateFormatter()
        let data = points.map { p in
            PointData(
                id: p.id.uuidString,
                trip_id: tripID.uuidString,
                latitude: p.latitude,
                longitude: p.longitude,
                altitude: p.altitude,
                speed: p.speed,
                recorded_at: formatter.string(from: p.recordedAt)
            )
        }
        try await client.from("route_points").upsert(data).execute()
    }

    func fetchRoutePoints(tripID: UUID) async throws -> [RoutePoint] {
        try await client.from("route_points")
            .select()
            .eq("trip_id", value: tripID.uuidString)
            .order("recorded_at", ascending: true)
            .execute()
            .value
    }

    // MARK: - Waypoints

    func insertWaypoint(_ waypoint: Waypoint) async throws {
        struct WaypointData: Encodable {
            let id: String
            let trip_id: String
            let title: String?
            let description: String?
            let category: String?
            let photo_url: String?
            let latitude: Double
            let longitude: Double
            let recorded_at: String
        }
        let formatter = ISO8601DateFormatter()
        let data = WaypointData(
            id: waypoint.id.uuidString,
            trip_id: waypoint.tripID.uuidString,
            title: waypoint.title,
            description: waypoint.description,
            category: waypoint.category?.rawValue,
            photo_url: waypoint.photoURL,
            latitude: waypoint.latitude,
            longitude: waypoint.longitude,
            recorded_at: formatter.string(from: waypoint.recordedAt)
        )
        try await client.from("waypoints").insert(data).execute()
    }

    func fetchWaypoints(tripID: UUID) async throws -> [Waypoint] {
        try await client.from("waypoints")
            .select()
            .eq("trip_id", value: tripID.uuidString)
            .order("recorded_at", ascending: true)
            .execute()
            .value
    }

    // MARK: - Posts

    func createPost(userID: UUID, tripID: UUID, caption: String?) async throws -> Post {
        struct NewPost: Encodable {
            let user_id: String
            let trip_id: String
            let caption: String?
        }
        let new = NewPost(user_id: userID.uuidString, trip_id: tripID.uuidString, caption: caption)
        return try await client.from("posts").insert(new).select().single().execute().value
    }

    func fetchPublicPosts() async throws -> [Post] {
        try await client.from("posts")
            .select("*, trip:trips(*), user:users(*)")
            .order("created_at", ascending: false)
            .limit(50)
            .execute()
            .value
    }

    func fetchFollowingPosts(userID: UUID) async throws -> [Post] {
        try await client.from("posts")
            .select("*, trip:trips(*), user:users(*)")
            .in("user_id", values: try await fetchFollowingIDs(userID: userID).map { $0.uuidString })
            .order("created_at", ascending: false)
            .limit(50)
            .execute()
            .value
    }

    // MARK: - Likes

    func likePost(postID: UUID, userID: UUID) async throws {
        struct LikeData: Encodable { let user_id: String; let post_id: String }
        try await client.from("likes")
            .insert(LikeData(user_id: userID.uuidString, post_id: postID.uuidString))
            .execute()
    }

    func unlikePost(postID: UUID, userID: UUID) async throws {
        try await client.from("likes")
            .delete()
            .eq("user_id", value: userID.uuidString)
            .eq("post_id", value: postID.uuidString)
            .execute()
    }

    func isPostLiked(postID: UUID, userID: UUID) async throws -> Bool {
        let result: [String: String] = try await client.from("likes")
            .select("post_id")
            .eq("user_id", value: userID.uuidString)
            .eq("post_id", value: postID.uuidString)
            .limit(1)
            .execute()
            .value
        return !result.isEmpty
    }

    // MARK: - Comments

    func fetchComments(postID: UUID) async throws -> [Comment] {
        try await client.from("comments")
            .select("*, user:users(*)")
            .eq("post_id", value: postID.uuidString)
            .order("created_at", ascending: true)
            .execute()
            .value
    }

    func addComment(postID: UUID, userID: UUID, body: String) async throws -> Comment {
        struct NewComment: Encodable { let post_id: String; let user_id: String; let body: String }
        return try await client.from("comments")
            .insert(NewComment(post_id: postID.uuidString, user_id: userID.uuidString, body: body))
            .select("*, user:users(*)")
            .single()
            .execute()
            .value
    }

    // MARK: - Follows

    func followUser(followerID: UUID, followingID: UUID) async throws {
        struct FollowData: Encodable { let follower_id: String; let following_id: String }
        try await client.from("follows")
            .insert(FollowData(follower_id: followerID.uuidString, following_id: followingID.uuidString))
            .execute()
    }

    func unfollowUser(followerID: UUID, followingID: UUID) async throws {
        try await client.from("follows")
            .delete()
            .eq("follower_id", value: followerID.uuidString)
            .eq("following_id", value: followingID.uuidString)
            .execute()
    }

    func isFollowing(followerID: UUID, followingID: UUID) async throws -> Bool {
        let result: [[String: String]] = try await client.from("follows")
            .select("following_id")
            .eq("follower_id", value: followerID.uuidString)
            .eq("following_id", value: followingID.uuidString)
            .limit(1)
            .execute()
            .value
        return !result.isEmpty
    }

    func fetchFollowingIDs(userID: UUID) async throws -> [UUID] {
        struct Row: Decodable { let following_id: UUID }
        let rows: [Row] = try await client.from("follows")
            .select("following_id")
            .eq("follower_id", value: userID.uuidString)
            .execute()
            .value
        return rows.map { $0.following_id }
    }

    func fetchFollowersCount(userID: UUID) async throws -> Int {
        struct Row: Decodable { let follower_id: UUID }
        let rows: [Row] = try await client.from("follows")
            .select("follower_id")
            .eq("following_id", value: userID.uuidString)
            .execute()
            .value
        return rows.count
    }

    func fetchFollowingCount(userID: UUID) async throws -> Int {
        let ids = try await fetchFollowingIDs(userID: userID)
        return ids.count
    }

    // MARK: - Search

    func searchUsers(query: String) async throws -> [ViaUser] {
        try await client.from("users")
            .select()
            .or("username.ilike.%\(query)%,display_name.ilike.%\(query)%")
            .limit(20)
            .execute()
            .value
    }
}

enum AuthError: Error {
    case noUser
}
