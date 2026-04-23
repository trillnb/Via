import Foundation
import UIKit
import MapKit

final class PostcardGenerator {

    func generate(trip: Trip, waypoints: [Waypoint], routeCoordinates: [CLLocationCoordinate2D], distanceKm: Double, durationSec: Double) async -> UIImage? {
        async let mapSnapshotTask = takeMapSnapshot(coordinates: routeCoordinates, size: CGSize(width: 1080, height: 720))
        async let photosTask = downloadPhotos(from: waypoints.compactMap { $0.photoURL }.prefix(4).map { $0 })

        let (mapSnapshot, photos) = await (mapSnapshotTask, photosTask)

        let size = CGSize(width: 1080, height: 1350)
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let renderer = UIGraphicsImageRenderer(size: size)
                let image = renderer.image { ctx in
                    let cgCtx = ctx.cgContext
                    let bg = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
                    bg.setFill()
                    cgCtx.fill(CGRect(origin: .zero, size: size))

                    // Карта
                    if let map = mapSnapshot {
                        map.draw(in: CGRect(x: 0, y: 0, width: 1080, height: 720))
                        // Градиент поверх карты снизу
                        let colors = [UIColor.clear.cgColor, bg.cgColor] as CFArray
                        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.55, 1.0]) {
                            cgCtx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 400), end: CGPoint(x: 0, y: 720), options: [])
                        }
                    }

                    // Коллаж фото (до 4 штук)
                    if !photos.isEmpty {
                        let photoY: CGFloat = mapSnapshot != nil ? 560 : 40
                        let photoSize: CGFloat = 220
                        let spacing: CGFloat = 12
                        let totalWidth = CGFloat(photos.count) * photoSize + CGFloat(photos.count - 1) * spacing
                        var x = (1080 - totalWidth) / 2

                        for photo in photos {
                            let rect = CGRect(x: x, y: photoY, width: photoSize, height: photoSize)
                            // Округлённый прямоугольник
                            let path = UIBezierPath(roundedRect: rect, cornerRadius: 16)
                            cgCtx.saveGState()
                            path.addClip()
                            photo.draw(in: rect)
                            cgCtx.restoreGState()
                            // Обводка
                            UIColor.white.withAlphaComponent(0.15).setStroke()
                            path.lineWidth = 2
                            path.stroke()
                            x += photoSize + spacing
                        }
                    }

                    // Заголовок
                    let titleY: CGFloat = photos.isEmpty ? 760 : 820
                    let titleAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 52, weight: .black),
                        .foregroundColor: UIColor.white
                    ]
                    ((trip.title ?? "Via Trip") as NSString).draw(at: CGPoint(x: 40, y: titleY), withAttributes: titleAttrs)

                    // Статистика
                    let statsAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 28, weight: .semibold),
                        .foregroundColor: UIColor(red: 0.18, green: 0.55, blue: 0.96, alpha: 1)
                    ]
                    let stats = "\(String(format: "%.1f", distanceKm)) км  •  \(TimeInterval(durationSec).formatted)  •  \(waypoints.count) точек" as NSString
                    stats.draw(at: CGPoint(x: 40, y: titleY + 75), withAttributes: statsAttrs)

                    // Дата
                    let dateAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 24),
                        .foregroundColor: UIColor(white: 0.6, alpha: 1)
                    ]
                    let formatter = DateFormatter()
                    formatter.dateStyle = .long
                    (formatter.string(from: trip.startedAt) as NSString).draw(at: CGPoint(x: 40, y: titleY + 140), withAttributes: dateAttrs)

                    // Лого Via
                    let viaAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 28, weight: .bold),
                        .foregroundColor: UIColor(red: 0.18, green: 0.55, blue: 0.96, alpha: 1)
                    ]
                    ("Via" as NSString).draw(at: CGPoint(x: size.width - 90, y: size.height - 60), withAttributes: viaAttrs)
                }
                continuation.resume(returning: image)
            }
        }
    }

    // MARK: - Private

    private func takeMapSnapshot(coordinates: [CLLocationCoordinate2D], size: CGSize) async -> UIImage? {
        guard coordinates.count > 1 else { return nil }

        let options = MKMapSnapshotter.Options()
        options.size = size
        options.scale = 2
        options.mapType = .standard

        var minLat = coordinates[0].latitude, maxLat = coordinates[0].latitude
        var minLon = coordinates[0].longitude, maxLon = coordinates[0].longitude
        for c in coordinates {
            minLat = min(minLat, c.latitude); maxLat = max(maxLat, c.latitude)
            minLon = min(minLon, c.longitude); maxLon = max(maxLon, c.longitude)
        }
        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2, longitude: (minLon + maxLon) / 2)
        let span = MKCoordinateSpan(
            latitudeDelta: max((maxLat - minLat) * 1.4, 0.005),
            longitudeDelta: max((maxLon - minLon) * 1.4, 0.005)
        )
        options.region = MKCoordinateRegion(center: center, span: span)

        guard let snapshot = try? await MKMapSnapshotter(options: options).start() else { return nil }

        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            snapshot.image.draw(at: .zero)
            let path = UIBezierPath()
            let points = coordinates.map { snapshot.point(for: $0) }
            path.move(to: points[0])
            for point in points.dropFirst() { path.addLine(to: point) }
            UIColor(red: 0.18, green: 0.55, blue: 0.96, alpha: 1).setStroke()
            path.lineWidth = 5
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            path.stroke()
        }
    }

    private func downloadPhotos(from urls: [String]) async -> [UIImage] {
        await withTaskGroup(of: UIImage?.self) { group in
            for urlString in urls {
                group.addTask {
                    guard let url = URL(string: urlString),
                          let data = try? Data(contentsOf: url),
                          let image = UIImage(data: data) else { return nil }
                    return image
                }
            }
            var images: [UIImage] = []
            for await image in group {
                if let image { images.append(image) }
            }
            return images
        }
    }
}
