import SwiftUI
import MapKit

// MARK: - Guide Live Location View
/// Shown when a trip is within 10 minutes — displays the guide's (mock) location
/// on a map with an ETA indicator and guide info card at the bottom.
struct GuideLiveLocationView: View {
    let trip: TripPlan
    @Environment(\.dismiss) private var dismiss

    // Mock guide location — slightly south of Chandni Chowk metro, Delhi
    private let guideCoord = CLLocationCoordinate2D(latitude: 28.6508, longitude: 77.2307)
    // Mock tourist location — Red Fort area
    private let touristCoord = CLLocationCoordinate2D(latitude: 28.6562, longitude: 77.2410)

    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 28.6535, longitude: 77.2358),
        span: MKCoordinateSpan(latitudeDelta: 0.018, longitudeDelta: 0.018)
    )

    private var minsLeft: Int {
        max(0, Int(trip.scheduledDate.timeIntervalSinceNow / 60))
    }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                // MARK: Map
                Map(coordinateRegion: $region, annotationItems: mapAnnotations) { item in
                    MapAnnotation(coordinate: item.coordinate) {
                        GuideMapPin(item: item)
                    }
                }
                .ignoresSafeArea(edges: .top)

                // MARK: Bottom card
                guideInfoCard
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    Text("Guide Location")
                        .font(.system(size: 15, weight: .semibold))
                }
            }
        }
    }

    // MARK: - Map annotations
    private var mapAnnotations: [MapItem] {
        [
            MapItem(id: "guide",   label: trip.guideName.components(separatedBy: " ").first ?? "Guide",
                    icon: "person.fill", color: Theme.teal,     coordinate: guideCoord),
            MapItem(id: "tourist", label: "You",
                    icon: "location.fill", color: Theme.primary, coordinate: touristCoord)
        ]
    }

    // MARK: - Guide info card
    var guideInfoCard: some View {
        VStack(spacing: 0) {
            // Drag handle
            Capsule()
                .fill(Color.secondary.opacity(0.3))
                .frame(width: 36, height: 4)
                .padding(.top, 12)

            // ETA bar
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Theme.success.opacity(0.12)).frame(width: 46, height: 46)
                    Image(systemName: "location.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.success)
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Circle().fill(Theme.success).frame(width: 7, height: 7)
                        Text(minsLeft == 0 ? "Guide has arrived!" : "Guide arrives in \(minsLeft) min")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(minsLeft == 0 ? Theme.success : .primary)
                    }
                    Text(trip.guideName + " · " + trip.city)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                Spacer()
                // Live pulse dot
                PulseDot(color: Theme.success)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Divider().padding(.vertical, 14).padding(.horizontal, 20)

            // Trip detail row
            HStack(spacing: 16) {
                infoChip(icon: "sparkles",        text: trip.title,     color: Theme.primary)
                infoChip(icon: "calendar",         text: trip.formattedDate, color: Theme.teal)
                infoChip(icon: "indianrupeesign",  text: "₹\(trip.priceTotal)", color: Theme.accent)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.background)
                .shadow(color: .black.opacity(0.12), radius: 16, x: 0, y: -4)
        )
    }

    func infoChip(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundColor(color)
            Text(text)
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.08))
        .cornerRadius(20)
    }
}

// MARK: - Map Annotation Items
struct MapItem: Identifiable {
    let id: String
    let label: String
    let icon: String
    let color: Color
    let coordinate: CLLocationCoordinate2D
}

// MARK: - Custom Map Pin
struct GuideMapPin: View {
    let item: MapItem
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(item.color)
                    .frame(width: 38, height: 38)
                    .shadow(color: item.color.opacity(0.5), radius: 6, x: 0, y: 3)
                Image(systemName: item.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            Text(item.label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(item.color)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(item.color.opacity(0.12)))
                .padding(.top, 3)
        }
    }
}

// MARK: - Pulsing Dot (live indicator)
struct PulseDot: View {
    let color: Color
    @State private var pulse = false
    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.25))
                .frame(width: pulse ? 28 : 16, height: pulse ? 28 : 16)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: pulse)
            Circle().fill(color).frame(width: 10, height: 10)
        }
        .onAppear { pulse = true }
    }
}
