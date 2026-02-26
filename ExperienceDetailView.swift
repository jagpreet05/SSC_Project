import SwiftUI
import MapKit

struct ExperienceDetailView: View {
    let experience: Experience
    let guide: Guide?
    @Environment(\.dismiss) var dismiss
    @State private var showBookConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: Hero Header
                ZStack(alignment: .bottomLeading) {
                    Theme.categoryGradient(experience.category.color)
                        .frame(height: 220)

                    // Close button
                    HStack {
                        Spacer()
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white.opacity(0.80))
                                .padding(18)
                        }
                    }
                    .frame(maxHeight: .infinity, alignment: .top)

                    // Category icon (decorative)
                    Image(systemName: experience.category.icon)
                        .font(.system(size: 80, weight: .ultraLight))
                        .foregroundColor(.white.opacity(0.18))
                        .offset(x: 200, y: -50)

                    // Title area
                    VStack(alignment: .leading, spacing: 6) {
                        TagView(label: experience.category.rawValue,
                                color: .white.opacity(0.30),
                                textColor: .white,
                                filled: true)
                        Text(experience.title)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        Text(experience.subtitle)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.80))
                    }
                    .padding(20)
                }

                VStack(alignment: .leading, spacing: 26) {

                    // MARK: Quick Info Strip
                    HStack(spacing: 0) {
                        StatCell(value: experience.durationText, label: "Duration")
                        Divider().frame(height: 36)
                        StatCell(value: "₹\(experience.pricePerPerson)", label: "Per Person")
                        Divider().frame(height: 36)
                        StatCell(value: experience.difficulty.rawValue, label: "Difficulty")
                    }
                    .padding()
                    .background(experience.category.color.opacity(0.08))
                    .cornerRadius(Theme.cornerRadiusSmall)
                    .padding(.top, 20)

                    // MARK: Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About this experience")
                            .font(.system(size: 17, weight: .semibold))
                        Text(experience.description)
                            .font(.system(size: 15))
                            .lineSpacing(5)
                            .foregroundColor(.secondary)
                    }

                    // MARK: Stop-by-Stop Itinerary
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Your Itinerary")
                            .font(.system(size: 17, weight: .semibold))

                        ForEach(Array(experience.stops.enumerated()), id: \.offset) { index, stop in
                            StopRow(stop: stop, index: index + 1,
                                    color: experience.category.color,
                                    isLast: index == experience.stops.count - 1)
                        }
                    }

                    // MARK: Route Mini Map
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Route Map")
                            .font(.system(size: 17, weight: .semibold))

                        routeMap
                            .frame(height: 180)
                            .cornerRadius(Theme.cornerRadiusSmall)
                            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)
                    }

                    // MARK: Guide Attribution
                    if let g = guide {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Your Guide")
                                .font(.system(size: 17, weight: .semibold))
                            GuideAttributionRow(guide: g)
                        }
                    }

                    // MARK: Book CTA
                    PrimaryButton("Book Experience \(guide.map { "with \($0.name.components(separatedBy: " ").first ?? "")" } ?? "")",
                                  icon: "calendar.badge.plus") {
                        showBookConfirm = true
                    }
                    .padding(.bottom, 34)
                }
                .padding(.horizontal, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .alert("Request Sent!", isPresented: $showBookConfirm) {
            Button("Great!", role: .cancel) {}
        } message: {
            Text("Your booking request for \"\(experience.title)\" has been sent. \(guide?.name ?? "Your guide") will confirm shortly.")
        }
    }

    // MARK: - Route Map
    var routeMap: some View {
        let center = experience.stops.first.map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        } ?? CLLocationCoordinate2D(latitude: 28.6, longitude: 77.2)

        return Map(
            coordinateRegion: .constant(
                MKCoordinateRegion(center: center,
                                   span: MKCoordinateSpan(latitudeDelta: 0.04, longitudeDelta: 0.04))
            ),
            annotationItems: experience.stops
        ) { stop in
            MapAnnotation(coordinate: stop.coordinate) {
                ZStack {
                    Circle()
                        .fill(experience.category.color)
                        .frame(width: 28, height: 28)
                    Image(systemName: stop.icon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Stop Row (itinerary)
struct StopRow: View {
    let stop: ExperienceStop
    let index: Int
    let color: Color
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Timeline column
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(color)
                        .frame(width: 32, height: 32)
                    Text("\(index)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
                if !isLast {
                    Rectangle()
                        .fill(color.opacity(0.25))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                        .padding(.vertical, 4)
                }
            }
            .frame(width: 32)

            // Content
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(stop.name)
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Image(systemName: stop.icon)
                        .font(.system(size: 13))
                        .foregroundColor(color)
                }
                Text(stop.description)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .lineSpacing(4)
                    .padding(.bottom, isLast ? 0 : 16)
            }
        }
    }
}

// MARK: - Guide Attribution
struct GuideAttributionRow: View {
    let guide: Guide
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(guide.primaryCategoryColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                Image(systemName: "person.fill")
                    .font(.system(size: 20))
                    .foregroundColor(guide.primaryCategoryColor)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(guide.name)
                        .font(.system(size: 15, weight: .semibold))
                    if guide.verified { VerifiedBadge() }
                }
                StarRatingView(rating: guide.rating, reviewCount: guide.reviewCount, fontSize: 12)
                Text(guide.languages.prefix(3).joined(separator: " · "))
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadiusSmall)
    }
}
