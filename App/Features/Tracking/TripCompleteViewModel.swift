import Foundation
import UIKit
import Photos

@MainActor
final class TripCompleteViewModel: ObservableObject {
    @Published var postcardImage: UIImage?
    @Published var showPublishSheet = false
    @Published var error: String?

    private let imageService = ImageService.shared
    private let supabase = SupabaseService.shared

    func generate(trip: Trip, waypoints: [Waypoint], distanceKm: Double, durationSec: Double) async {
        let generator = PostcardGenerator()
        postcardImage = await generator.generate(trip: trip, waypoints: waypoints, distanceKm: distanceKm, durationSec: durationSec)

        guard let image = postcardImage else { return }
        do {
            let url = try await imageService.uploadPostcard(image, tripID: trip.id)
            var updated = trip
            updated.postcardURL = url
            try await supabase.updateTrip(updated)
        } catch {
            self.error = error.localizedDescription
        }
    }

    func saveToPhotoLibrary() {
        guard let image = postcardImage else { return }
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized else { return }
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        }
    }
}
