import Foundation
import SwiftData

@Model
final class RoutePointLocal {
    var id: UUID
    var tripID: UUID
    var latitude: Double
    var longitude: Double
    var altitude: Double?
    var speed: Double?
    var recordedAt: Date
    var isSynced: Bool

    init(tripID: UUID, latitude: Double, longitude: Double, altitude: Double? = nil, speed: Double? = nil) {
        self.id = UUID()
        self.tripID = tripID
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
        self.speed = speed
        self.recordedAt = Date()
        self.isSynced = false
    }
}
