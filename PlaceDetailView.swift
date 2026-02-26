import SwiftUI
import MapKit

struct PlaceDetailView: View {
    let place: Place
    @Environment(\.dismiss) var dismiss
    @State private var showFindGuide = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: Hero Header
                ZStack(alignment: .bottomLeading) {
                    Theme.categoryGradient(place.category.color)
                        .frame(height: 210)

                    // Back / close button (top-left, works for both nav-push and sheet)
                    HStack {
                        Button(action: { dismiss() }) {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Back")
                                    .font(.system(size: 15, weight: .medium))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color.black.opacity(0.25))
                            .clipShape(Capsule())
                        }
                        .padding(.leading, 16)
                        .padding(.top, 58)   // clears the status bar
                        Spacer()
                    }
                    .frame(maxHeight: .infinity, alignment: .top)

                    // Decorative icon
                    Image(systemName: place.category.icon)
                        .font(.system(size: 70, weight: .ultraLight))
                        .foregroundColor(.white.opacity(0.18))
                        .offset(x: 200, y: -70)

                    // Title block
                    VStack(alignment: .leading, spacing: 6) {
                        TagView(label: place.category.rawValue,
                                color: .white.opacity(0.28),
                                textColor: .white, filled: true)
                        Text(place.name)
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                        HStack(spacing: 8) {
                            StarRatingView(rating: place.rating,
                                          reviewCount: place.reviewCount,
                                          fontSize: 13, color: .white)
                            Text("·")
                                .foregroundColor(.white.opacity(0.6))
                            Text(place.city)
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.85))
                        }
                    }
                    .padding(20)
                }

                VStack(alignment: .leading, spacing: 26) {

                    // MARK: Practical Info Strip
                    HStack(spacing: 0) {
                        StatCell(value: place.isFree ? "Free" : "₹\(place.entryFee)", label: "Entry")
                        Divider().frame(height: 36)
                        StatCell(value: place.category.rawValue, label: "Type")
                        Divider().frame(height: 36)
                        StatCell(value: "\(place.reviewCount)+", label: "Reviews")
                    }
                    .padding()
                    .background(place.category.color.opacity(0.08))
                    .cornerRadius(Theme.cornerRadiusSmall)
                    .padding(.top, 20)

                    // MARK: Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About")
                            .font(.system(size: 17, weight: .semibold))
                        Text(place.description)
                            .font(.system(size: 15))
                            .lineSpacing(5)
                            .foregroundColor(.secondary)
                    }

                    // MARK: Visit Info
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Visitor Information")
                            .font(.system(size: 17, weight: .semibold))

                        InfoRow(icon: "clock.fill",
                                color: Theme.primary,
                                label: "Opening Hours",
                                value: place.openingHours)
                        InfoRow(icon: "sun.max.fill",
                                color: Theme.accent,
                                label: "Best Time to Visit",
                                value: place.bestTimeToVisit)
                    }

                    // MARK: Tips
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Visitor Tips")
                            .font(.system(size: 17, weight: .semibold))
                        VStack(spacing: 10) {
                            ForEach(Array(place.tips.enumerated()), id: \.offset) { i, tip in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(i + 1)")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(width: 22, height: 22)
                                        .background(place.category.color)
                                        .clipShape(Circle())
                                        .padding(.top, 1)
                                    Text(tip)
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                        .lineSpacing(3)
                                    Spacer()
                                }
                                if i < place.tips.count - 1 { Divider() }
                            }
                        }
                        .padding()
                        .background(Theme.surface)
                        .cornerRadius(Theme.cornerRadius)
                    }

                    // MARK: Mini Map
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Location")
                            .font(.system(size: 17, weight: .semibold))
                        Map(coordinateRegion: .constant(
                            MKCoordinateRegion(
                                center: place.coordinate,
                                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                            )),
                            annotationItems: [place]) { p in
                            MapAnnotation(coordinate: p.coordinate) {
                                ZStack {
                                    Circle().fill(place.category.color).frame(width: 32, height: 32)
                                    Image(systemName: place.category.icon)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .frame(height: 160)
                        .cornerRadius(Theme.cornerRadiusSmall)
                        .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                    }

                    // MARK: Find a Guide CTA
                    VStack(spacing: 12) {
                        Text("Want a guide for this place?")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                        PrimaryButton("Find a Local Guide", icon: "person.badge.shield.checkmark.fill") {
                            dismiss()
                        }
                    }
                    .padding(.bottom, 34)
                }
                .padding(.horizontal, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarHidden(true)  // hidden — custom back button above handles navigation
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let icon: String
    let color: Color
    let label: String
    let value: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.12))
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.system(size: 14))
                    .foregroundColor(.primary)
                    .lineSpacing(3)
            }
            Spacer()
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadiusSmall)
    }
}
