import Foundation
import CoreLocation

struct RoutePoint: Codable, Identifiable {
    let id: UUID
    let tripID: UUID
    let latitude: Double
    let longitude: Double
    var altitude: Double?
    var speed: Double?
    let recordedAt: Date

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    enum CodingKeys: String, CodingKey {
        case id, latitude, longitude, altitude, speed
        case tripID = "trip_id"
        case recordedAt = "recorded_at"
    }
}
