import SwiftUI

struct FeedView: View {
    @StateObject private var vm = FeedViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    feedTabs

                    if vm.isLoading {
                        Spacer()
                        ProgressView().tint(.viaPrimary)
                        Spacer()
                    } else if vm.currentPosts.isEmpty {
                        emptyState
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 1) {
                                ForEach(vm.currentPosts) { post in
                                    NavigationLink(destination: PostDetailView(post: post)) {
                                        PostCard(post: post, onLike: {
                                            Task { await vm.toggleLike(post: post) }
                                        }, isLiked: vm.likedPostIDs.contains(post.id))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .refreshable { await vm.loadAsync() }
                    }
                }
            }
            .navigationTitle("Лента")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear { vm.load() }
    }

    private var feedTabs: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(["Все", "Подписки"], id: \.self) { tab in
                    Button {
                        withAnimation { vm.selectedTab = tab }
                    } label: {
                        Text(tab)
                            .font(.system(size: 15, weight: vm.selectedTab == tab ? .semibold : .regular))
                            .foregroundColor(vm.selectedTab == tab ? .viaPrimary : .viaTextSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .overlay(alignment: .bottom) {
                                if vm.selectedTab == tab {
                                    Rectangle().fill(Color.viaPrimary).frame(height: 2)
                                }
                            }
                    }
                }
            }
            .background(Color.viaBackground)
            Divider().background(Color.viaSurface)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: vm.selectedTab == "Подписки" ? "person.2" : "photo.stack")
                .font(.system(size: 48))
                .foregroundColor(.viaSurface)
            Text(vm.selectedTab == "Подписки" ? "Подпишись на путешественников" : "Здесь появятся маршруты")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.viaTextSecondary)
            Text(vm.selectedTab == "Подписки" ? "Найди интересных людей в Explore" : "Опубликуй первый маршрут")
                .font(.system(size: 14))
                .foregroundColor(.viaTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }
}

struct PostCard: View {
    let post: Post
    var onLike: (() -> Void)? = nil
    var isLiked: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            userHeader
            postImage
            postFooter
            Divider().background(Color.viaSurface)
        }
        .background(Color.viaBackground)
    }

    private var userHeader: some View {
        HStack(spacing: 10) {
            AsyncImageView(url: post.user?.avatarURL, placeholder: AnyView(
                Image(systemName: "person.circle.fill").font(.system(size: 32)).foregroundColor(.viaSurface)
            ))
            .frame(width: 36, height: 36)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(post.user?.displayName ?? post.user?.username ?? "")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.viaText)
                Text("@\(post.user?.username ?? "")")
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

    private var postImage: some View {
        AsyncImageView(url: post.trip?.postcardURL)
            .frame(maxWidth: .infinity)
            .frame(height: 280)
            .clipped()
    }

    private var postFooter: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 16) {
                if let trip = post.trip {
                    Label(trip.distanceKm?.kmString ?? "—", systemImage: "road.lanes")
                    Label(TimeInterval(trip.durationSec ?? 0).formatted, systemImage: "clock")
                }
                Spacer()
                Button {
                    onLike?()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .foregroundColor(isLiked ? .viaAccent : .viaTextSecondary)
                        Text("\(post.likesCount)")
                            .foregroundColor(.viaTextSecondary)
                    }
                    .font(.system(size: 14))
                }
            }
            .font(.system(size: 13))
            .foregroundColor(.viaTextSecondary)

            if let caption = post.caption, !caption.isEmpty {
                Text(caption)
                    .font(.system(size: 14))
                    .foregroundColor(.viaText)
                    .lineLimit(2)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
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
