import Foundation
import Combine

@MainActor
final class PostCreateViewModel: ObservableObject {
    @Published var caption = ""
    @Published var visibility: TripVisibility = .public
    @Published var isLoading = false
    @Published var error: String?

    private let supabase = SupabaseService.shared

    func publish(trip: Trip) async {
        guard let userID = await supabase.currentUserID else { return }
        isLoading = true
        var updatedTrip = trip
        updatedTrip.visibility = visibility
        do {
            try await supabase.updateTrip(updatedTrip)
            _ = try await supabase.createPost(userID: userID, tripID: trip.id, caption: caption.isEmpty ? nil : caption)
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}
