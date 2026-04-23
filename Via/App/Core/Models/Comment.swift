import Foundation

struct Comment: Codable, Identifiable {
    let id: UUID
    let postID: UUID
    let userID: UUID
    var body: String
    let createdAt: Date
    var user: ViaUser?

    enum CodingKeys: String, CodingKey {
        case id, body, user
        case postID = "post_id"
        case userID = "user_id"
        case createdAt = "created_at"
    }
}
