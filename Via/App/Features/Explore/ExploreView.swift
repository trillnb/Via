import SwiftUI

struct ExploreView: View {
    @StateObject private var vm = ExploreViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    searchBar
                    segmentControl
                    Divider().background(Color.viaSurface)

                    if vm.isLoading {
                        Spacer()
                        ProgressView().tint(.viaPrimary)
                        Spacer()
                    } else if vm.selectedSegment == 0 {
                        postsContent
                    } else {
                        usersContent
                    }
                }
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear { vm.loadAll() }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundColor(.viaTextSecondary)
            TextField("Поиск...", text: $vm.searchQuery)
                .foregroundColor(.viaText)
                .autocapitalization(.none)
                .onChange(of: vm.searchQuery) { vm.search() }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.viaSurface)
        .cornerRadius(10)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var segmentControl: some View {
        HStack(spacing: 0) {
            ForEach(["Маршруты", "Люди"].indices, id: \.self) { i in
                Button {
                    withAnimation { vm.selectedSegment = i; vm.search() }
                } label: {
                    Text(["Маршруты", "Люди"][i])
                        .font(.system(size: 15, weight: vm.selectedSegment == i ? .semibold : .regular))
                        .foregroundColor(vm.selectedSegment == i ? .viaPrimary : .viaTextSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) {
                            if vm.selectedSegment == i {
                                Rectangle().fill(Color.viaPrimary).frame(height: 2)
                            }
                        }
                }
            }
        }
    }

    private var postsContent: some View {
        Group {
            if vm.posts.isEmpty {
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 2) {
                        ForEach(vm.posts) { post in
                            NavigationLink(destination: PostDetailView(post: post)) {
                                ExplorePostTile(post: post)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var usersContent: some View {
        Group {
            if vm.users.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    if !vm.searchQuery.isEmpty {
                        Text("Никого не найдено")
                            .foregroundColor(.viaTextSecondary)
                    } else {
                        Text("Введи имя или username")
                            .foregroundColor(.viaTextSecondary)
                    }
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(vm.users) { user in
                            NavigationLink(destination: ProfileView(userID: user.id)) {
                                UserRow(user: user)
                            }
                            .buttonStyle(.plain)
                            Divider().background(Color.viaSurface)
                        }
                    }
                }
            }
        }
    }
}

struct UserRow: View {
    let user: ViaUser

    var body: some View {
        HStack(spacing: 12) {
            AsyncImageView(url: user.avatarURL, placeholder: AnyView(
                Image(systemName: "person.circle.fill").font(.system(size: 40)).foregroundColor(.viaSurface)
            ))
            .frame(width: 44, height: 44)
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
            Image(systemName: "chevron.right")
                .font(.system(size: 13))
                .foregroundColor(.viaTextSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

struct ExplorePostTile: View {
    let post: Post

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                AsyncImageView(url: post.trip?.postcardURL)
                    .frame(width: geo.size.width, height: 180)
                    .clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.trip?.title ?? "Маршрут")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    if let km = post.trip?.distanceKm {
                        Text(km.kmString)
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(8)
            }
            .clipped()
        }
        .frame(height: 180)
    }
}
