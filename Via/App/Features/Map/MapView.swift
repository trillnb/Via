import SwiftUI
import MapKit

struct MapView: View {
    @StateObject private var vm = MapViewModel()
    @State private var showPostDetail = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Map(coordinateRegion: $vm.region, showsUserLocation: true, annotationItems: vm.posts) { post in
                MapAnnotation(coordinate: post.trip?.route?.center ?? CLLocationCoordinate2D()) {
                    RouteMapPin(post: post)
                        .onTapGesture {
                            vm.selectedPost = post
                            showPostDetail = true
                            if let trip = post.trip { vm.loadRoutePoints(for: trip) }
                        }
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 12) {
                Button {
                    vm.centerOnUser()
                } label: {
                    Image(systemName: "location.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.viaPrimary)
                        .frame(width: 44, height: 44)
                        .background(Color.viaSurface)
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
            }
            .padding(16)
        }
        .onAppear { vm.loadPosts() }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { vm.loadPosts() } label: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.viaPrimary)
                }
            }
        }
        .sheet(isPresented: $showPostDetail) {
            if let post = vm.selectedPost {
                PostPreviewSheet(post: post, routePoints: vm.routePoints[post.tripID] ?? [])
            }
        }
    }
}

struct RouteMapPin: View {
    let post: Post

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(Color.viaPrimary)
                    .frame(width: 36, height: 36)
                Image(systemName: "figure.walk")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            Triangle()
                .fill(Color.viaPrimary)
                .frame(width: 10, height: 6)
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.closeSubpath()
        }
    }
}

struct PostPreviewSheet: View {
    let post: Post
    let routePoints: [RoutePoint]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if !routePoints.isEmpty {
                            RouteMapView(
                                coordinates: routePoints.map { $0.coordinate },
                                isInteractive: false
                            )
                            .frame(height: 200)
                            .cornerRadius(12)
                        } else if let postcardURL = post.trip?.postcardURL {
                            AsyncImageView(url: postcardURL)
                                .frame(height: 200)
                                .cornerRadius(12)
                        }

                        if let trip = post.trip {
                            HStack(spacing: 12) {
                                StatBadge(title: "Расстояние", value: (trip.distanceKm ?? 0).kmString, icon: "road.lanes")
                                StatBadge(title: "Время", value: TimeInterval(trip.durationSec ?? 0).formatted, icon: "clock")
                            }
                        }

                        if let caption = post.caption, !caption.isEmpty {
                            Text(caption)
                                .font(.system(size: 15))
                                .foregroundColor(.viaTextSecondary)
                        }

                        if let user = post.user {
                            HStack {
                                AsyncImageView(url: user.avatarURL)
                                    .frame(width: 32, height: 32)
                                    .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(user.displayName ?? user.username)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.viaText)
                                    Text("@\(user.username)")
                                        .font(.system(size: 12))
                                        .foregroundColor(.viaTextSecondary)
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(post.trip?.title ?? "Маршрут")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(.viaPrimary)
                }
            }
        }
    }
}

// Extension to get center of trip route (stub — real impl needs PostGIS decode)
extension Trip {
    var route: TripRoute? { nil }
}

struct TripRoute {
    var center: CLLocationCoordinate2D
}
