import Foundation

enum TripStatus: String, Codable {
    case active, completed, draft
}

enum TripVisibility: String, Codable {
    case `public`, friends, `private`
}

struct Trip: Codable, Identifiable {
    let id: UUID
    let userID: UUID
    var title: String?
    var description: String?
    var status: TripStatus
    var visibility: TripVisibility
    var distanceKm: Double?
    var durationSec: Int?
    let startedAt: Date
    var finishedAt: Date?
    var postcardURL: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, title, description, status, visibility
        case userID = "user_id"
        case distanceKm = "distance_km"
        case durationSec = "duration_sec"
        case startedAt = "started_at"
        case finishedAt = "finished_at"
        case postcardURL = "postcard_url"
        case createdAt = "created_at"
    }
}
