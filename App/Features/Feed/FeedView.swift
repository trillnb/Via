import SwiftUI

struct FeedView: View {
    @StateObject private var vm = FeedViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView().tint(.viaPrimary)
                } else if vm.posts.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 1) {
                            ForEach(vm.posts) { post in
                                PostCard(post: post)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Лента")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear { vm.load() }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.stack")
                .font(.system(size: 48))
                .foregroundColor(.viaSurface)
            Text("Здесь появятся маршруты")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.viaTextSecondary)
            Text("Опубликуй первый маршрут или найди путешественников в Explore")
                .font(.system(size: 14))
                .foregroundColor(.viaTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

struct PostCard: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let user = post.user {
                HStack(spacing: 10) {
                    AsyncImageView(url: user.avatarURL, placeholder: AnyView(
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.viaSurface)
                    ))
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 2) {
                        Text(user.displayName ?? user.username)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.viaText)
                        Text("@\(user.username)")
                            .font(.system(size: 12))
                            .foregroundColor(.viaTextSecondary)
                    }
                    Spacer()
                    Text(post.createdAt.timeAgo)
                        .font(.system(size: 12))
                        .foregroundColor(.viaTextSecondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            AsyncImageView(url: post.trip?.postcardURL)
                .frame(maxWidth: .infinity)
                .frame(height: 280)
                .clipped()

            VStack(alignment: .leading, spacing: 8) {
                if let trip = post.trip {
                    HStack(spacing: 16) {
                        Label(trip.distanceKm?.kmString ?? "—", systemImage: "road.lanes")
                        Label(TimeInterval(trip.durationSec ?? 0).formatted, systemImage: "clock")
                    }
                    .font(.system(size: 13))
                    .foregroundColor(.viaTextSecondary)
                }

                if let caption = post.caption, !caption.isEmpty {
                    Text(caption)
                        .font(.system(size: 14))
                        .foregroundColor(.viaText)
                        .lineLimit(3)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider().background(Color.viaSurface)
        }
        .background(Color.viaBackground)
    }
}

extension Date {
    var timeAgo: String {
        let interval = Date().timeIntervalSince(self)
        switch interval {
        case ..<60: return "Только что"
        case ..<3600: return "\(Int(interval / 60)) мин"
        case ..<86400: return "\(Int(interval / 3600)) ч"
        default: return "\(Int(interval / 86400)) д"
        }
    }
}
