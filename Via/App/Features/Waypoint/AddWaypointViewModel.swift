import Foundation
import Combine
import CoreLocation
import UIKit

@MainActor
final class AddWaypointViewModel: ObservableObject {
    @Published var title = ""
    @Published var description = ""
    @Published var category: WaypointCategory = .other
    var selectedImage: UIImage?
    @Published var isLoading = false
    @Published var error: String?

    private let imageService = ImageService.shared

    func save(tripID: UUID, location: CLLocationCoordinate2D?) async -> Waypoint? {
        let coord = location ?? CLLocationCoordinate2D(latitude: 0, longitude: 0)
        isLoading = true

        var photoURL: String?
        if let image = selectedImage {
            let waypointID = UUID()
            photoURL = try? await imageService.uploadWaypointPhoto(image, waypointID: waypointID)
        }

        let waypoint = Waypoint(
            id: UUID(),
            tripID: tripID,
            title: title.isEmpty ? nil : title,
            description: description.isEmpty ? nil : description,
            category: category,
            photoURL: photoURL,
            latitude: coord.latitude,
            longitude: coord.longitude,
            recordedAt: Date()
        )

        isLoading = false
        return waypoint
    }
}
