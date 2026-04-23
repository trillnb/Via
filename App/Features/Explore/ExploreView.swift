import SwiftUI

struct ExploreView: View {
    @StateObject private var vm = ExploreViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    searchBar
                    if vm.isLoading {
                        ProgressView().tint(.viaPrimary).padding(.top, 40)
                        Spacer()
                    } else if vm.posts.isEmpty {
                        emptyState
                    } else {
                        resultsGrid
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
            Image(systemName: "magnifyingglass")
                .foregroundColor(.viaTextSecondary)
            TextField("Маршруты, места, пользователи...", text: $vm.searchQuery)
                .foregroundColor(.viaText)
                .autocapitalization(.none)
                .onChange(of: vm.searchQuery) { _ in vm.search() }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.viaSurface)
        .cornerRadius(10)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var resultsGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 2) {
                ForEach(vm.posts) { post in
                    ExplorePostTile(post: post)
                }
            }
        }
    }

    private var emptyState: some View {
        Spacer()
    }
}

struct ExplorePostTile: View {
    let post: Post

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImageView(url: post.trip?.postcardURL)
                .frame(width: (UIScreen.main.bounds.width - 2) / 2)
                .frame(height: 180)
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
}
