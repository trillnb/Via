import Foundation
import MapKit
import Combine

@MainActor
final class MapViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 55.75, longitude: 37.62),
        span: MKCoordinateSpan(latitudeDelta: 5, longitudeDelta: 5)
    )
    @Published var selectedPost: Post?
    @Published var isLoading = false
    @Published var error: String?
    @Published var routePoints: [UUID: [RoutePoint]] = [:]

    private let supabase = SupabaseService.shared
    private let location = LocationService.shared

    func loadPosts() {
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

    func loadRoutePoints(for trip: Trip) {
        Task {
            guard routePoints[trip.id] == nil else { return }
            let points = try? await supabase.fetchRoutePoints(tripID: trip.id)
            routePoints[trip.id] = points ?? []
        }
    }

    func centerOnUser() {
        guard let loc = location.currentLocation else { return }
        region = MKCoordinateRegion(
            center: loc.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    }
}
