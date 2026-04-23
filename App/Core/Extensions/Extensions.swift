import Foundation
import CoreLocation
import MapKit

extension CLLocationCoordinate2D {
    func distance(to other: CLLocationCoordinate2D) -> CLLocationDistance {
        let from = CLLocation(latitude: latitude, longitude: longitude)
        let to = CLLocation(latitude: other.latitude, longitude: other.longitude)
        return from.distance(from: to)
    }
}

extension Array where Element == CLLocationCoordinate2D {
    func totalDistance() -> Double {
        guard count > 1 else { return 0 }
        var total: Double = 0
        for i in 1..<count {
            total += self[i - 1].distance(to: self[i])
        }
        return total / 1000
    }
}

extension TimeInterval {
    var formatted: String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        let seconds = Int(self) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

extension Double {
    var kmString: String { String(format: "%.1f км", self) }
}
