import SwiftUI

struct HomeView: View {
    @AppStorage("selectedCity")  private var selectedCity  = "Delhi"
    @AppStorage("touristName")   private var touristName   = "Traveller"
    @AppStorage("selectedTab")   private var selectedTab   = 0
    @State private var showSOS        = false
    @State private var showMap        = false
    @State private var showLiveGuide  = false

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Good night"
        }
    }

    private var firstName: String {
        touristName.components(separatedBy: " ").first ?? touristName
    }

    private var nearbyPlaces: [Place] {
        Place.places(for: selectedCity)
    }

    private var upcomingTrip: TripPlan? {
        TripPlan.mockTrips.first { $0.status == .upcoming }
    }

    /// Returns true when ANY upcoming trip starts within 10 minutes (600 seconds)
    private var isGuideImminent: Bool {
        TripPlan.mockTrips.contains {
            $0.status == .upcoming &&
            $0.scheduledDate.timeIntervalSinceNow < 600 &&
            $0.scheduledDate.timeIntervalSinceNow > -300  // up to 5 min past start
        }
    }

    private var imminentTrip: TripPlan? {
        TripPlan.mockTrips.first {
            $0.status == .upcoming &&
            $0.scheduledDate.timeIntervalSinceNow < 600 &&
            $0.scheduledDate.timeIntervalSinceNow > -300
        }
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: Header
                    headerSection

                    // MARK: Guide On The Way Banner (10-min before trip)
                    if isGuideImminent, let trip = imminentTrip {
                        guideImminentBanner(trip)
                    }

                    // MARK: Quick Actions
                    quickActionsSection

                    // MARK: Upcoming Trip
                    if let trip = upcomingTrip {
                        upcomingTripSection(trip)
                    }

                    // MARK: Nearby Places
                    nearbyPlacesSection

                    // MARK: Safety Pulse
                    safetyPulseSection

                    Spacer(minLength: 20)
                }
                .padding(.top, 12)
            }
            .background(Theme.background)
            .navigationBarHidden(true)
            .sheet(isPresented: $showMap) { DiscoveryView() }
            .sheet(isPresented: $showLiveGuide) {
                if let trip = imminentTrip ?? upcomingTrip {
                    GuideLiveLocationView(trip: trip)
                }
            }
            .alert("Confirm SOS Trigger", isPresented: $showSOS) {
                Button("Cancel", role: .cancel) {}
                Button("Trigger Now", role: .destructive) {}
            } message: {
                Text("This will broadcast your location to local emergency services. Only use in a genuine emergency.")
            }
        }
    }

    // MARK: - Header
    var headerSection: some View {
        ZStack(alignment: .bottomLeading) {
            Theme.heroGradient
                .frame(maxWidth: .infinity)
                .frame(height: 160)
                .cornerRadius(24, corners: [.bottomLeft, .bottomRight])
                .ignoresSafeArea(edges: .top)

            VStack(alignment: .leading, spacing: 6) {
                Text(greeting)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.80))
                Text(firstName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                HStack(spacing: 6) {
                    Image(systemName: "mappin.fill")
                        .font(.system(size: 12))
                    Text(selectedCity)
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.85))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.18))
                .clipShape(Capsule())
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    // MARK: - Quick Actions
    var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("QUICK ACTIONS")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, 20)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                 GridItem(.flexible()), GridItem(.flexible())],
                      spacing: 12) {
                QuickActionCard(icon: "person.badge.shield.checkmark.fill",
                                label: "Find Guide",
                                color: Theme.primary) {
                    selectedTab = 1          // → Discover tab
                }
                QuickActionCard(icon: "map.fill",
                                label: "View Map",
                                color: Theme.teal) {
                    showMap = true
                }
                QuickActionCard(icon: "exclamationmark.triangle.fill",
                                label: "SOS",
                                color: Theme.danger) {
                    showSOS = true
                }
                QuickActionCard(icon: "calendar.badge.clock",
                                label: "My Trips",
                                color: Theme.accent) {
                    selectedTab = 3          // → Profile tab
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Upcoming Trip
    func upcomingTripSection(_ trip: TripPlan) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("UPCOMING TRIP")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, 20)

            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Theme.primary.opacity(0.12))
                        .frame(width: 52, height: 52)
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 22))
                        .foregroundColor(Theme.primary)
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(trip.title)
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(1)
                    Text("with \(trip.guideName) · \(trip.city)")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Text(trip.formattedDate)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.primary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(daysUntil(trip.scheduledDate))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Theme.primary)
                    Text("away")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Theme.surface)
            .cornerRadius(Theme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(Theme.primary.opacity(0.15), lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Nearby Places
    var nearbyPlacesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("PLACES IN \(selectedCity.uppercased())")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)
                    .tracking(1.2)
                Spacer()
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(nearbyPlaces) { place in
                        NavigationLink {
                            PlaceDetailView(place: place)
                        } label: {
                            HomePlaceCard(place: place)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 4)
            }
        }
    }

    // MARK: - Safety Pulse
    var safetyPulseSection: some View {
        let h = Calendar.current.component(.hour, from: Date())
        let (label, color, icon): (String, Color, String) = {
            switch h {
            case 6..<18: return ("All Clear", Theme.success, "checkmark.shield.fill")
            case 18..<21: return ("Stay Aware", Theme.accent, "exclamationmark.shield.fill")
            default:     return ("Be Cautious", Theme.danger, "shield.slash.fill")
            }
        }()

        return HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 26))
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: 3) {
                Text("Safety Status: \(label)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
                Text("Tap Safety tab for emergency contacts and cultural tips.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(color.opacity(0.08))
        .cornerRadius(Theme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(color.opacity(0.20), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }

    func daysUntil(_ date: Date) -> String {
        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
        return days == 0 ? "Today" : "In \(days) days"
    }

    // MARK: - Guide Imminent Banner
    func guideImminentBanner(_ trip: TripPlan) -> some View {
        let minsLeft = max(0, Int(trip.scheduledDate.timeIntervalSinceNow / 60))
        return Button(action: { showLiveGuide = true }) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Theme.success.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: "location.fill")
                        .font(.system(size: 18))
                        .foregroundColor(Theme.success)
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Circle().fill(Theme.success).frame(width: 7, height: 7)
                        Text("Guide is on the way!")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Theme.success)
                    }
                    Text("\(trip.guideName) · \(minsLeft == 0 ? "Arriving now" : "\(minsLeft) min away")")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Text(trip.title)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "map.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.success)
                    .padding(8)
                    .background(Theme.success.opacity(0.12))
                    .clipShape(Circle())
            }
            .padding()
            .background(Theme.success.opacity(0.07))
            .cornerRadius(Theme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(Theme.success.opacity(0.30), lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Quick Action Card
struct QuickActionCard: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(color.opacity(0.12))
                        .frame(width: 50, height: 50)
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Home Place Card (compact horizontal card)
struct HomePlaceCard: View {
    let place: Place

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Theme.categoryGradient(place.category.color)
                    .frame(width: 170, height: 100)

                Image(systemName: place.category.icon)
                    .font(.system(size: 36, weight: .ultraLight))
                    .foregroundColor(.white.opacity(0.22))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(10)

                Group {
                    if place.isFree {
                        TagView(label: "Free Entry", color: Theme.success, textColor: .white, filled: true)
                    } else {
                        TagView(label: "₹\(place.entryFee)", color: .white.opacity(0.25), textColor: .white, filled: true)
                    }
                }
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(place.name)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                StarRatingView(rating: place.rating, reviewCount: place.reviewCount, fontSize: 11)
            }
            .padding(10)
            .frame(width: 170, alignment: .leading)
            .background(Theme.surface)
        }
        .frame(width: 170)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
        .shadow(color: .black.opacity(0.09), radius: 8, x: 0, y: 4)
    }
}

