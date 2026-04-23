import SwiftUI

struct TripCompleteView: View {
    let trip: Trip
    let waypoints: [Waypoint]
    let distanceKm: Double
    let durationSec: Double

    @StateObject private var vm = TripCompleteViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        header

                        statsGrid

                        if let postcard = vm.postcardImage {
                            Image(uiImage: postcard)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(16)
                                .padding(.horizontal, 16)
                        } else {
                            ProgressView("Генерируем открытку...")
                                .tint(.viaPrimary)
                                .foregroundColor(.viaTextSecondary)
                                .frame(height: 200)
                        }

                        publishButton

                        Button("Сохранить в галерею") {
                            vm.saveToPhotoLibrary()
                        }
                        .font(.system(size: 15))
                        .foregroundColor(.viaPrimary)

                        Button("Завершить") { dismiss() }
                            .font(.system(size: 15))
                            .foregroundColor(.viaTextSecondary)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Путешествие завершено!")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $vm.showPublishSheet) {
                PostCreateView(trip: trip, postcardImage: vm.postcardImage)
            }
        }
        .onAppear {
            Task { await vm.generate(trip: trip, waypoints: waypoints, distanceKm: distanceKm, durationSec: durationSec) }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(.viaPrimary)
            Text(trip.title ?? "Путешествие завершено")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.viaText)
        }
    }

    private var statsGrid: some View {
        HStack(spacing: 12) {
            StatBadge(title: "Расстояние", value: distanceKm.kmString, icon: "road.lanes")
            StatBadge(title: "Время", value: TimeInterval(durationSec).formatted, icon: "clock")
            StatBadge(title: "Точки", value: "\(waypoints.count)", icon: "mappin")
        }
    }

    private var publishButton: some View {
        Button("Опубликовать маршрут") {
            vm.showPublishSheet = true
        }
        .buttonStyle(ViaButtonStyle())
    }
}
