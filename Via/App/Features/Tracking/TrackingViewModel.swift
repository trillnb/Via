import Foundation
import Combine
import CoreLocation
import SwiftData

@MainActor
final class TrackingViewModel: ObservableObject {
    @Published var trip: Trip?
    @Published var routeCoordinates: [CLLocationCoordinate2D] = []
    @Published var waypoints: [Waypoint] = []
    @Published var isPaused = false
    @Published var elapsedSeconds: Double = 0
    @Published var distanceKm: Double = 0
    @Published var currentSpeed: Double = 0
    @Published var isLoading = false
    @Published var showWaypointSheet = false
    @Published var showCompleteSheet = false
    @Published var error: String?
    @Published var isOffline = false

    private let supabase = SupabaseService.shared
    private let location = LocationService.shared
    private let network = NetworkMonitor.shared
    private var cancellables = Set<AnyCancellable>()
    private var timer: AnyCancellable?
    private var modelContext: ModelContext?

    func setup(context: ModelContext) {
        self.modelContext = context
        subscribeToNetwork()
    }

    func startTrip(title: String?) async {
        guard let userID = await supabase.currentUserID else { return }
        isLoading = true
        do {
            trip = try await supabase.createTrip(userID: userID, title: title)
            startTracking()
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    private func startTracking() {
        isPaused = false
        location.startTracking()
        subscribeToLocation()
        startTimer()
    }

    func pauseTracking() {
        isPaused = true
        location.stopTracking()
        timer?.cancel()
    }

    func resumeTracking() {
        isPaused = false
        location.startTracking()
        subscribeToLocation()
        startTimer()
    }

    func finishTrip() async {
        guard var trip else { return }
        location.stopTracking()
        timer?.cancel()
        cancellables.removeAll()

        trip.status = .completed
        trip.distanceKm = distanceKm
        trip.durationSec = Int(elapsedSeconds)
        trip.finishedAt = Date()

        do {
            try await supabase.updateTrip(trip)
            await syncUnsyncedPoints(tripID: trip.id)
            self.trip = trip
        } catch {
            self.error = error.localizedDescription
        }

        showCompleteSheet = true
    }

    private func subscribeToLocation() {
        location.locationPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] loc in self?.handleLocation(loc) }
            .store(in: &cancellables)
    }

    private func subscribeToNetwork() {
        network.$isConnected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                guard let self else { return }
                self.isOffline = !connected
                if connected, let tripID = self.trip?.id {
                    Task { await self.syncUnsyncedPoints(tripID: tripID) }
                }
            }
            .store(in: &cancellables)
    }

    private func handleLocation(_ loc: CLLocation) {
        guard !isPaused, let tripID = trip?.id else { return }
        let coord = loc.coordinate
        routeCoordinates.append(coord)
        currentSpeed = max(loc.speed, 0) * 3.6
        if routeCoordinates.count > 1 {
            distanceKm = routeCoordinates.totalDistance()
        }
        let point = RoutePointLocal(
            tripID: tripID,
            latitude: coord.latitude,
            longitude: coord.longitude,
            altitude: loc.altitude,
            speed: loc.speed
        )
        modelContext?.insert(point)
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, !self.isPaused else { return }
                self.elapsedSeconds += 1
            }
    }

    func syncUnsyncedPoints(tripID: UUID) async {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<RoutePointLocal>(
            predicate: #Predicate { $0.tripID == tripID && !$0.isSynced }
        )
        guard let points = try? context.fetch(descriptor), !points.isEmpty else { return }
        do {
            try await supabase.insertRoutePoints(points, tripID: tripID)
            points.forEach { $0.isSynced = true }
            try? context.save()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func addWaypoint(_ waypoint: Waypoint) {
        waypoints.append(waypoint)
        Task { try? await supabase.insertWaypoint(waypoint) }
    }
}
