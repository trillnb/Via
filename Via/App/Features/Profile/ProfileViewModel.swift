import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var user: ViaUser?
    @Published var trips: [Trip] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var showEditSheet = false
    @Published var isFollowing = false
    @Published var followersCount = 0
    @Published var followingCount = 0

    private let supabase = SupabaseService.shared
    let userID: UUID?
    var isOwnProfile: Bool = false

    init(userID: UUID? = nil) {
        self.userID = userID
    }

    func load() {
        Task {
            isLoading = true
            do {
                let currentID = await supabase.currentUserID
                let id = userID ?? currentID
                guard let id else { return }
                isOwnProfile = (id == currentID)

                async let userFetch = supabase.fetchProfile(id: id)
                async let tripsFetch = supabase.fetchUserTrips(userID: id)
                async let followersFetch = supabase.fetchFollowersCount(userID: id)
                async let followingFetch = supabase.fetchFollowingCount(userID: id)

                user = try await userFetch
                trips = try await tripsFetch
                followersCount = (try? await followersFetch) ?? 0
                followingCount = (try? await followingFetch) ?? 0

                if !isOwnProfile, let currentID {
                    isFollowing = (try? await supabase.isFollowing(followerID: currentID, followingID: id)) ?? false
                }
            } catch {
                self.error = error.localizedDescription
            }
            isLoading = false
        }
    }

    func toggleFollow() {
        guard let targetID = userID else { return }
        Task {
            guard let currentID = await supabase.currentUserID else { return }
            do {
                if isFollowing {
                    try await supabase.unfollowUser(followerID: currentID, followingID: targetID)
                    isFollowing = false
                    followersCount -= 1
                } else {
                    try await supabase.followUser(followerID: currentID, followingID: targetID)
                    isFollowing = true
                    followersCount += 1
                }
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    var totalDistanceKm: Double {
        trips.compactMap { $0.distanceKm }.reduce(0, +)
    }

    var completedTrips: [Trip] {
        trips.filter { $0.status == .completed }
    }
}
