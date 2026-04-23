import SwiftUI
import CoreLocation

struct PostDetailView: View {
    let post: Post
    @StateObject private var vm: PostDetailViewModel

    init(post: Post) {
        self.post = post
        _vm = StateObject(wrappedValue: PostDetailViewModel(post: post))
    }

    var body: some View {
        ZStack {
            Color.viaBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    mapSection
                    postInfo
                    commentsSection
                }
            }
        }
        .navigationTitle(post.trip?.title ?? "Маршрут")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                likeButton
            }
        }
        .onAppear { vm.load() }
        .safeAreaInset(edge: .bottom) { commentInput }
    }

    private var mapSection: some View {
        Group {
            if !vm.routePoints.isEmpty {
                RouteMapView(
                    coordinates: vm.routePoints.map { $0.coordinate },
                    waypoints: vm.waypoints,
                    isInteractive: true
                )
                .frame(height: 300)
            } else if let url = post.trip?.postcardURL {
                AsyncImageView(url: url)
                    .frame(height: 300)
                    .clipped()
            }
        }
    }

    private var postInfo: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let user = post.user {
                HStack(spacing: 10) {
                    AsyncImageView(url: user.avatarURL, placeholder: AnyView(
                        Image(systemName: "person.circle.fill").font(.system(size: 36)).foregroundColor(.viaSurface)
                    ))
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 2) {
                        Text(user.displayName ?? user.username)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.viaText)
                        Text("@\(user.username)")
                            .font(.system(size: 13))
                            .foregroundColor(.viaTextSecondary)
                    }
                    Spacer()
                    Text(post.createdAt.timeAgo)
                        .font(.system(size: 13))
                        .foregroundColor(.viaTextSecondary)
                }
            }

            HStack(spacing: 12) {
                StatBadge(title: "Расстояние", value: (post.trip?.distanceKm ?? 0).kmString, icon: "road.lanes")
                StatBadge(title: "Время", value: TimeInterval(post.trip?.durationSec ?? 0).formatted, icon: "clock")
                StatBadge(title: "Лайки", value: "\(vm.likesCount)", icon: "heart")
            }

            if let caption = post.caption, !caption.isEmpty {
                Text(caption)
                    .font(.system(size: 15))
                    .foregroundColor(.viaText)
            }
        }
        .padding(16)
    }

    private var likeButton: some View {
        Button {
            Task { await vm.toggleLike() }
        } label: {
            Image(systemName: vm.isLiked ? "heart.fill" : "heart")
                .foregroundColor(vm.isLiked ? .viaAccent : .viaTextSecondary)
                .font(.system(size: 20))
        }
    }

    private var commentsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Комментарии (\(vm.comments.count))")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.viaText)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

            Divider().background(Color.viaSurface)

            if vm.comments.isEmpty {
                Text("Будь первым кто оставит комментарий")
                    .font(.system(size: 14))
                    .foregroundColor(.viaTextSecondary)
                    .padding(16)
            } else {
                ForEach(vm.comments) { comment in
                    CommentRow(comment: comment)
                    Divider().background(Color.viaSurface)
                }
            }
        }
    }

    private var commentInput: some View {
        HStack(spacing: 12) {
            TextField("Написать комментарий...", text: $vm.commentText)
                .textFieldStyle(ViaTextFieldStyle())

            Button {
                Task { await vm.submitComment() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(vm.commentText.isEmpty ? .viaSurface : .viaPrimary)
            }
            .disabled(vm.commentText.isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.viaBackground)
    }
}

struct CommentRow: View {
    let comment: Comment

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            AsyncImageView(url: comment.user?.avatarURL, placeholder: AnyView(
                Image(systemName: "person.circle.fill").font(.system(size: 32)).foregroundColor(.viaSurface)
            ))
            .frame(width: 32, height: 32)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(comment.user?.displayName ?? comment.user?.username ?? "")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.viaText)
                    Spacer()
                    Text(comment.createdAt.timeAgo)
                        .font(.system(size: 11))
                        .foregroundColor(.viaTextSecondary)
                }
                Text(comment.body)
                    .font(.system(size: 14))
                    .foregroundColor(.viaText)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
