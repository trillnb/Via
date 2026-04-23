import Foundation

struct ViaUser: Codable, Identifiable {
    let id: UUID
    var username: String
    var displayName: String?
    var bio: String?
    var avatarURL: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, username, bio
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case createdAt = "created_at"
    }
}
