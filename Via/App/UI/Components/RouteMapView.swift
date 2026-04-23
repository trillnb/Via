import SwiftUI
import MapKit

struct RouteMapView: UIViewRepresentable {
    var coordinates: [CLLocationCoordinate2D]
    var waypoints: [Waypoint] = []
    var showsUserLocation: Bool = false
    var isInteractive: Bool = true

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.showsUserLocation = showsUserLocation
        map.isScrollEnabled = isInteractive
        map.isZoomEnabled = isInteractive
        map.isPitchEnabled = false
        map.overrideUserInterfaceStyle = .dark
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        map.removeOverlays(map.overlays)
        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })

        guard !coordinates.isEmpty else { return }

        let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
        map.addOverlay(polyline)

        for wp in waypoints {
            let annotation = WaypointAnnotation(waypoint: wp)
            map.addAnnotation(annotation)
        }

        let region = regionFor(coordinates: coordinates)
        map.setRegion(region, animated: false)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    private func regionFor(coordinates: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        var minLat = coordinates[0].latitude
        var maxLat = coordinates[0].latitude
        var minLon = coordinates[0].longitude
        var maxLon = coordinates[0].longitude
        for c in coordinates {
            minLat = min(minLat, c.latitude)
            maxLat = max(maxLat, c.latitude)
            minLon = min(minLon, c.longitude)
            maxLon = max(maxLon, c.longitude)
        }
        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2)
        let span = MKCoordinateSpan(
            latitudeDelta: max((maxLat - minLat) * 1.4, 0.005),
            longitudeDelta: max((maxLon - minLon) * 1.4, 0.005)
        )
        return MKCoordinateRegion(center: center, span: span)
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor(red: 0.18, green: 0.55, blue: 0.96, alpha: 1)
                renderer.lineWidth = 4
                renderer.lineCap = .round
                renderer.lineJoin = .round
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let wp = annotation as? WaypointAnnotation else { return nil }
            let view = MKMarkerAnnotationView(annotation: wp, reuseIdentifier: "waypoint")
            view.markerTintColor = UIColor(red: 1.0, green: 0.42, blue: 0.30, alpha: 1)
            view.glyphImage = UIImage(systemName: wp.waypoint.category?.icon ?? "mappin")
            return view
        }
    }
}

final class WaypointAnnotation: NSObject, MKAnnotation {
    let waypoint: Waypoint
    var coordinate: CLLocationCoordinate2D { waypoint.coordinate }
    var title: String? { waypoint.title }

    init(waypoint: Waypoint) { self.waypoint = waypoint }
}
