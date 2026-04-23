import Foundation

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var user: ViaUser?
    @Published var trips: [Trip] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var showEditSheet = false

    private let supabase = SupabaseService.shared
    let userID: UUID?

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
                async let userFetch = supabase.fetchProfile(id: id)
                async let tripsFetch = supabase.fetchUserTrips(userID: id)
                user = try await userFetch
                trips = try await tripsFetch
            } catch {
                self.error = error.localizedDescription
            }
            isLoading = false
        }
    }

    var totalDistanceKm: Double {
        trips.compactMap { $0.distanceKm }.reduce(0, +)
    }

    var completedTrips: [Trip] {
        trips.filter { $0.status == .completed }
    }
}
