import Foundation
import UIKit
import MapKit

final class PostcardGenerator {
    func generate(trip: Trip, waypoints: [Waypoint], distanceKm: Double, durationSec: Double) async -> UIImage? {
        let size = CGSize(width: 1080, height: 1350)
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let renderer = UIGraphicsImageRenderer(size: size)
                let image = renderer.image { ctx in
                    let context = ctx.cgContext
                    UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1).setFill()
                    context.fill(CGRect(origin: .zero, size: size))

                    let titleAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 48, weight: .black),
                        .foregroundColor: UIColor.white
                    ]
                    let title = (trip.title ?? "Via Trip") as NSString
                    title.draw(at: CGPoint(x: 40, y: 60), withAttributes: titleAttrs)

                    let statsY: CGFloat = 140
                    let statsAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 28, weight: .semibold),
                        .foregroundColor: UIColor(red: 0.18, green: 0.55, blue: 0.96, alpha: 1)
                    ]
                    let stats = "\(String(format: "%.1f", distanceKm)) км  •  \(TimeInterval(durationSec).formatted)  •  \(waypoints.count) точек" as NSString
                    stats.draw(at: CGPoint(x: 40, y: statsY), withAttributes: statsAttrs)

                    let dateAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 22),
                        .foregroundColor: UIColor(white: 0.6, alpha: 1)
                    ]
                    let formatter = DateFormatter()
                    formatter.dateStyle = .medium
                    let dateStr = formatter.string(from: trip.startedAt) as NSString
                    dateStr.draw(at: CGPoint(x: 40, y: size.height - 80), withAttributes: dateAttrs)

                    let viaAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                        .foregroundColor: UIColor(red: 0.18, green: 0.55, blue: 0.96, alpha: 1)
                    ]
                    ("Via" as NSString).draw(at: CGPoint(x: size.width - 80, y: size.height - 80), withAttributes: viaAttrs)
                }
                continuation.resume(returning: image)
            }
        }
    }
}
