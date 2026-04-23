import Foundation

struct Post: Codable, Identifiable {
    let id: UUID
    let userID: UUID
    let tripID: UUID
    var caption: String?
    let likesCount: Int
    let viewsCount: Int
    let createdAt: Date

    // Joined fields
    var trip: Trip?
    var user: ViaUser?

    enum CodingKeys: String, CodingKey {
        case id, caption, trip, user
        case userID = "user_id"
        case tripID = "trip_id"
        case likesCount = "likes_count"
        case viewsCount = "views_count"
        case createdAt = "created_at"
    }
}
