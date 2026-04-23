import SwiftUI
import MapKit
import SwiftData

struct TrackingView: View {
    @StateObject private var vm = TrackingViewModel()
    @Environment(\.modelContext) private var context
    @State private var showStartSheet = true
    @State private var tripTitle = ""
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 55.75, longitude: 37.62),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )

    var body: some View {
        ZStack {
            Color.viaBackground.ignoresSafeArea()

            if vm.trip != nil {
                activeTrackingView
            } else {
                emptyStateView
            }
        }
        .onAppear { vm.setup(context: context) }
        .sheet(isPresented: $showStartSheet) {
            startTripSheet
        }
        .sheet(isPresented: $vm.showWaypointSheet) {
            if let trip = vm.trip {
                AddWaypointView(tripID: trip.id, currentLocation: LocationService.shared.currentLocation?.coordinate) { waypoint in
                    vm.addWaypoint(waypoint)
                }
            }
        }
        .sheet(isPresented: $vm.showCompleteSheet) {
            if let trip = vm.trip {
                TripCompleteView(trip: trip, waypoints: vm.waypoints, routeCoordinates: vm.routeCoordinates, distanceKm: vm.distanceKm, durationSec: vm.elapsedSeconds)
            }
        }
        .alert("Ошибка", isPresented: .constant(vm.error != nil)) {
            Button("OK") { vm.error = nil }
        } message: {
            Text(vm.error ?? "")
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "map.fill")
                .font(.system(size: 60))
                .foregroundColor(.viaPrimary)
            Text("Готов к путешествию?")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.viaText)
            Button("Начать") { showStartSheet = true }
                .buttonStyle(ViaButtonStyle())
                .padding(.horizontal, 40)
        }
    }

    private var activeTrackingView: some View {
        VStack(spacing: 0) {
            if vm.isOffline {
                HStack(spacing: 6) {
                    Image(systemName: "wifi.slash")
                        .font(.system(size: 12))
                    Text("Офлайн — маршрут сохраняется локально")
                        .font(.system(size: 12))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(Color.viaAccent)
            }

            ZStack(alignment: .bottom) {
                RouteMapView(
                    coordinates: vm.routeCoordinates,
                    waypoints: vm.waypoints,
                    showsUserLocation: true
                )
                .ignoresSafeArea(edges: .top)

                statsBar
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
            }

            controlBar
                .background(Color.viaSurface)
        }
    }

    private var statsBar: some View {
        HStack(spacing: 12) {
            StatBadge(title: "Км", value: vm.distanceKm.kmString)
            StatBadge(title: "Время", value: TimeInterval(vm.elapsedSeconds).formatted)
            StatBadge(title: "Точки", value: "\(vm.waypoints.count)")
        }
    }

    private var controlBar: some View {
        HStack(spacing: 16) {
            Button {
                if vm.isPaused { vm.resumeTracking() } else { vm.pauseTracking() }
            } label: {
                Image(systemName: vm.isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.viaText)
                    .frame(width: 56, height: 56)
                    .background(Color.viaSurface)
                    .clipShape(Circle())
            }

            Button {
                vm.showWaypointSheet = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 72, height: 72)
                    .background(Color.viaPrimary)
                    .clipShape(Circle())
                    .shadow(color: .viaPrimary.opacity(0.4), radius: 8)
            }

            Button {
                Task { await vm.finishTrip() }
            } label: {
                Image(systemName: "stop.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.viaAccent)
                    .frame(width: 56, height: 56)
                    .background(Color.viaSurface)
                    .clipShape(Circle())
            }
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }

    private var startTripSheet: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                VStack(spacing: 20) {
                    TextField("Название путешествия (опционально)", text: $tripTitle)
                        .textFieldStyle(ViaTextFieldStyle())
                    Button("Начать путешествие") {
                        showStartSheet = false
                        Task { await vm.startTrip(title: tripTitle.isEmpty ? nil : tripTitle) }
                    }
                    .buttonStyle(ViaButtonStyle())
                    .disabled(vm.isLoading)
                }
                .padding(24)
            }
            .navigationTitle("Новое путешествие")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }
}

struct WaypointPin: View {
    let category: WaypointCategory?

    var body: some View {
        Image(systemName: category?.icon ?? "mappin")
            .font(.system(size: 14))
            .foregroundColor(.white)
            .frame(width: 30, height: 30)
            .background(Color.viaAccent)
            .clipShape(Circle())
    }
}
