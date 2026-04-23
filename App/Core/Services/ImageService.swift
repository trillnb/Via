import Foundation
import UIKit
import Supabase

@MainActor
final class ImageService {
    static let shared = ImageService()
    private let supabase = SupabaseService.shared

    func compress(_ image: UIImage, maxBytes: Int = 1_048_576) -> Data? {
        var quality: CGFloat = 0.9
        while quality > 0.1 {
            if let data = image.jpegData(compressionQuality: quality), data.count <= maxBytes {
                return data
            }
            quality -= 0.1
        }
        return image.jpegData(compressionQuality: 0.1)
    }

    func uploadWaypointPhoto(_ image: UIImage, waypointID: UUID) async throws -> String {
        guard let data = compress(image) else { throw ImageError.compressionFailed }
        let path = "waypoints/\(waypointID.uuidString).jpg"
        try await supabase.client.storage
            .from("photos")
            .upload(path, data: data, options: FileOptions(contentType: "image/jpeg"))
        let url = try supabase.client.storage.from("photos").getPublicURL(path: path)
        return url.absoluteString
    }

    func uploadAvatar(_ image: UIImage, userID: UUID) async throws -> String {
        guard let data = compress(image) else { throw ImageError.compressionFailed }
        let path = "avatars/\(userID.uuidString).jpg"
        try await supabase.client.storage
            .from("photos")
            .upload(path, data: data, options: FileOptions(contentType: "image/jpeg", upsert: true))
        let url = try supabase.client.storage.from("photos").getPublicURL(path: path)
        return url.absoluteString
    }

    func uploadPostcard(_ image: UIImage, tripID: UUID) async throws -> String {
        guard let data = image.pngData() else { throw ImageError.compressionFailed }
        let path = "postcards/\(tripID.uuidString).png"
        try await supabase.client.storage
            .from("photos")
            .upload(path, data: data, options: FileOptions(contentType: "image/png", upsert: true))
        let url = try supabase.client.storage.from("photos").getPublicURL(path: path)
        return url.absoluteString
    }
}

enum ImageError: Error {
    case compressionFailed
}
