import SwiftUI
import CoreLocation

struct TripCompleteView: View {
    let trip: Trip
    let waypoints: [Waypoint]
    let routeCoordinates: [CLLocationCoordinate2D]
    let distanceKm: Double
    let durationSec: Double

    @StateObject private var vm = TripCompleteViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showFullPostcard = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        header
                        statsGrid
                        postcardSection
                        actionButtons
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Путешествие завершено!")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $vm.showPublishSheet) {
                PostCreateView(trip: trip, postcardImage: vm.postcardImage)
            }
            .fullScreenCover(isPresented: $showFullPostcard) {
                if let img = vm.postcardImage {
                    FullscreenPostcardView(image: img)
                }
            }
        }
        .onAppear {
            Task { await vm.generate(trip: trip, waypoints: waypoints, routeCoordinates: routeCoordinates, distanceKm: distanceKm, durationSec: durationSec) }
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

    private var postcardSection: some View {
        Group {
            if let postcard = vm.postcardImage {
                Image(uiImage: postcard)
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(16)
                    .onTapGesture { showFullPostcard = true }
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.black.opacity(0.4))
                            .clipShape(Circle())
                            .padding(12)
                    }
            } else {
                VStack(spacing: 12) {
                    ProgressView()
                        .tint(.viaPrimary)
                    Text("Генерируем открытку...")
                        .font(.system(size: 14))
                        .foregroundColor(.viaTextSecondary)
                }
                .frame(height: 200)
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 16) {
            Button("Опубликовать маршрут") {
                vm.showPublishSheet = true
            }
            .buttonStyle(ViaButtonStyle())
            .disabled(vm.postcardImage == nil)

            HStack(spacing: 24) {
                Button {
                    vm.saveToPhotoLibrary()
                } label: {
                    Label("Сохранить", systemImage: "square.and.arrow.down")
                        .font(.system(size: 15))
                        .foregroundColor(.viaPrimary)
                }

                Button {
                    dismiss()
                } label: {
                    Text("Завершить")
                        .font(.system(size: 15))
                        .foregroundColor(.viaTextSecondary)
                }
            }
        }
    }
}

struct FullscreenPostcardView: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(20)
                }
                Spacer()
            }
        }
    }
}
