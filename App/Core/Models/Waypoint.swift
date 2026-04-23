import Foundation
import CoreLocation

enum WaypointCategory: String, Codable, CaseIterable {
    case food = "food"
    case nature = "nature"
    case architecture = "architecture"
    case viewpoint = "viewpoint"
    case accommodation = "accommodation"
    case transport = "transport"
    case other = "other"

    var displayName: String {
        switch self {
        case .food: return "Еда"
        case .nature: return "Природа"
        case .architecture: return "Архитектура"
        case .viewpoint: return "Смотровая"
        case .accommodation: return "Жильё"
        case .transport: return "Транспорт"
        case .other: return "Другое"
        }
    }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .nature: return "tree"
        case .architecture: return "building.columns"
        case .viewpoint: return "binoculars"
        case .accommodation: return "bed.double"
        case .transport: return "tram"
        case .other: return "mappin"
        }
    }
}

struct Waypoint: Codable, Identifiable {
    let id: UUID
    let tripID: UUID
    var title: String?
    var description: String?
    var category: WaypointCategory?
    var photoURL: String?
    let latitude: Double
    let longitude: Double
    let recordedAt: Date

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    enum CodingKeys: String, CodingKey {
        case id, title, description, category
        case tripID = "trip_id"
        case photoURL = "photo_url"
        case latitude, longitude
        case recordedAt = "recorded_at"
    }
}
