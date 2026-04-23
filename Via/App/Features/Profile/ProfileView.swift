import SwiftUI

struct ProfileView: View {
    var userID: UUID? = nil
    @StateObject private var vm: ProfileViewModel

    init(userID: UUID? = nil) {
        self.userID = userID
        _vm = StateObject(wrappedValue: ProfileViewModel(userID: userID))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView().tint(.viaPrimary)
                } else if let user = vm.user {
                    ScrollView {
                        VStack(spacing: 0) {
                            profileHeader(user: user)
                            statsRow
                            tripsGrid
                        }
                    }
                }
            }
            .navigationTitle(vm.user.map { "@\($0.username)" } ?? "Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if userID == nil {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            vm.showEditSheet = true
                        } label: {
                            Image(systemName: "pencil")
                                .foregroundColor(.viaPrimary)
                        }
                    }
                }
            }
            .sheet(isPresented: $vm.showEditSheet) {
                if let user = vm.user {
                    ProfileEditView(user: user) { updated in
                        vm.user = updated
                    }
                }
            }
        }
        .onAppear { vm.load() }
    }

    private func profileHeader(user: ViaUser) -> some View {
        VStack(spacing: 12) {
            AsyncImageView(url: user.avatarURL, placeholder: AnyView(
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.viaSurface)
            ))

            .frame(width: 96, height: 96)
            .clipShape(Circle())

            VStack(spacing: 4) {
                Text(user.displayName ?? user.username)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.viaText)
                Text("@\(user.username)")
                    .font(.system(size: 14))
                    .foregroundColor(.viaTextSecondary)
                if let bio = user.bio, !bio.isEmpty {
                    Text(bio)
                        .font(.system(size: 14))
                        .foregroundColor(.viaTextSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.top, 4)
                }
            }

            if !vm.isOwnProfile {
                Button {
                    vm.toggleFollow()
                } label: {
                    Text(vm.isFollowing ? "Отписаться" : "Подписаться")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(vm.isFollowing ? .viaTextSecondary : .white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 10)
                        .background(vm.isFollowing ? Color.viaSurface : Color.viaPrimary)
                        .cornerRadius(20)
                }
            }
        }
        .padding(.vertical, 24)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatBadge(title: "Маршрутов", value: "\(vm.completedTrips.count)")
            StatBadge(title: "Километров", value: vm.totalDistanceKm.kmString)
            StatBadge(title: "Подписчики", value: "\(vm.followersCount)")
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
    }

    private var tripsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(vm.completedTrips) { trip in
                TripCard(trip: trip)
            }
        }
        .padding(.horizontal, 16)
    }
}

struct TripCard: View {
    let trip: Trip

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImageView(url: trip.postcardURL)
                .frame(height: 120)
                .cornerRadius(10)
                .clipped()

            VStack(alignment: .leading, spacing: 2) {
                Text(trip.title ?? "Маршрут")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.viaText)
                    .lineLimit(1)
                if let km = trip.distanceKm {
                    Text(km.kmString)
                        .font(.system(size: 11))
                        .foregroundColor(.viaTextSecondary)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .background(Color.viaSurface)
        .cornerRadius(12)
    }
}
