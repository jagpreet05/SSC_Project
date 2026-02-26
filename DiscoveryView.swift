import SwiftUI
import MapKit

struct DiscoveryView: View {
    @StateObject private var locationManager = LocationManager()
    @AppStorage("selectedCity") private var selectedCity = "Delhi"
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 28.6508, longitude: 77.2310),
        span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12)
    )
    @State private var selectedGuide: Guide?
    @State private var selectedCategory = "All"
    @State private var searchText = ""
    @State private var showSearchBar = false

    let categories = ["All", "Food", "History", "Art", "Architecture", "Spiritual"]

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {

                // MARK: Map Layer
                Map(coordinateRegion: $region,
                    showsUserLocation: true,
                    annotationItems: filteredGuides) { guide in
                    MapAnnotation(coordinate: guide.coordinate) {
                        GuideAnnotationView(guide: guide, isSelected: selectedGuide?.id == guide.id)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                    selectedGuide = selectedGuide?.id == guide.id ? nil : guide
                                }
                            }
                    }
                }
                .ignoresSafeArea(edges: .top)

                // MARK: Top Overlay Controls
                VStack(spacing: 0) {
                    // Search + Filter bar
                    VStack(spacing: 8) {
                        if showSearchBar {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.secondary)
                                TextField("Search guides by name…", text: $searchText)
                                    .font(.subheadline)
                                if !searchText.isEmpty {
                                    Button(action: { searchText = "" }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .padding(10)
                            .background(Color(uiColor: .systemBackground))
                            .cornerRadius(12)
                            .padding(.horizontal)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        // Category filter chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(categories, id: \.self) { cat in
                                    CategoryChip(
                                        title: cat,
                                        color: cat == "All" ? Theme.primary : Color.categoryColor(for: cat),
                                        isSelected: selectedCategory == cat
                                    ) {
                                        withAnimation { selectedCategory = cat }
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                        }
                    }
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .padding(.horizontal, 12)
                    .padding(.top, 10)
                    .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)

                    Spacer()

                    // MARK: Featured Guides row (visible when no guide is selected)
                    if selectedGuide == nil {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("NEARBY GUIDES")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.secondary)
                                .tracking(1.2)
                                .padding(.horizontal, Theme.padding)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(filteredGuides) { guide in
                                        FeaturedGuideCard(guide: guide) {
                                            withAnimation(.spring()) { selectedGuide = guide }
                                        }
                                    }
                                }
                                .padding(.horizontal, Theme.padding)
                                .padding(.bottom, 4)
                            }
                        }
                        .padding(.top, 12)
                        .padding(.bottom, 20)
                        .background(.ultraThinMaterial)
                        .cornerRadius(24, corners: [.topLeft, .topRight])
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    // MARK: Guide Preview Card (when a pin is tapped)
                    if let guide = selectedGuide {
                        GuidePreviewCard(guide: guide) {
                            withAnimation { selectedGuide = nil }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 24)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationTitle(cityTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation { showSearchBar.toggle() }
                    } label: {
                        Image(systemName: showSearchBar ? "xmark" : "magnifyingglass")
                            .fontWeight(.medium)
                    }
                }
            }
            .onAppear {
                locationManager.requestPermission()
                centerOnCity()
            }
            .onChange(of: selectedCity) { _ in centerOnCity() }
        }
    }

    // MARK: - Helpers

    var cityTitle: String { "Guides in \(selectedCity)" }

    var filteredGuides: [Guide] {
        var guides = Guide.mockGuides
        if selectedCategory != "All" {
            guides = guides.filter { $0.specialties.contains(selectedCategory) }
        }
        if !searchText.isEmpty {
            guides = guides.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        return guides
    }

    func centerOnCity() {
        let coords: [String: CLLocationCoordinate2D] = [
            "Delhi":    .init(latitude: 28.6508, longitude: 77.2310),
            "Jaipur":   .init(latitude: 26.9124, longitude: 75.7873),
            "Mumbai":   .init(latitude: 18.9320, longitude: 72.8347),
            "Varanasi": .init(latitude: 25.3176, longitude: 82.9739),
            "Goa":      .init(latitude: 15.2993, longitude: 74.1240)
        ]
        if let coord = coords[selectedCity] {
            withAnimation {
                region = MKCoordinateRegion(center: coord,
                    span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12))
            }
        }
    }
}

// MARK: - Annotation Pin
struct GuideAnnotationView: View {
    let guide: Guide
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .fill(isSelected ? guide.primaryCategoryColor : Color.white)
                    .frame(width: isSelected ? 50 : 42, height: isSelected ? 50 : 42)
                    .shadow(color: guide.primaryCategoryColor.opacity(0.4), radius: 6)
                    .overlay(
                        Circle().stroke(guide.primaryCategoryColor, lineWidth: isSelected ? 3 : 2)
                    )
                Image(systemName: "person.fill")
                    .font(.system(size: isSelected ? 20 : 16))
                    .foregroundColor(isSelected ? .white : guide.primaryCategoryColor)
            }
            .scaleEffect(isSelected ? 1.1 : 1.0)

            if isSelected {
                Text(guide.name.components(separatedBy: " ").first ?? "")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(guide.primaryCategoryColor)
                    .cornerRadius(6)
            }
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - Category Chip (pill shaped filter button)
struct CategoryChip: View {
    let title: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if title != "All" {
                    Circle()
                        .fill(isSelected ? Color.white : color)
                        .frame(width: 7, height: 7)
                }
                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(isSelected ? color : Color(uiColor: .systemBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
            .shadow(color: isSelected ? color.opacity(0.35) : .black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Featured Guide Card (horizontal scroll)
struct FeaturedGuideCard: View {
    let guide: Guide
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    Circle()
                        .fill(guide.primaryCategoryColor.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: "person.fill")
                        .font(.system(size: 22))
                        .foregroundColor(guide.primaryCategoryColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(guide.name.components(separatedBy: " ").first ?? guide.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    StarRatingView(rating: guide.rating, reviewCount: guide.reviewCount, fontSize: 11)

                    Text("₹\(guide.pricePerHour)/hr")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.accent)
                }
            }
            .padding(12)
            .frame(width: 120)
            .background(Theme.surface)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Guide Preview Card (shown after pin tap)
struct GuidePreviewCard: View {
    let guide: Guide
    let onDismiss: () -> Void
    @State private var showDetail = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(guide.primaryCategoryColor.opacity(0.15))
                    .frame(width: 58, height: 58)
                Image(systemName: "person.fill")
                    .font(.system(size: 24))
                    .foregroundColor(guide.primaryCategoryColor)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(guide.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    if guide.verified { VerifiedBadge() }
                }
                StarRatingView(rating: guide.rating, reviewCount: guide.reviewCount)
                HStack(spacing: 8) {
                    Text(guide.specialties.prefix(2).joined(separator: " · "))
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("₹\(guide.pricePerHour)/hr")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.accent)
                }
            }

            VStack(spacing: 8) {
                Button(action: { showDetail = true }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.primary)
                        .padding(10)
                        .background(Theme.primary.opacity(0.1))
                        .clipShape(Circle())
                }
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.secondary)
                        .padding(8)
                        .background(Color.secondary.opacity(0.1))
                        .clipShape(Circle())
                }
            }
        }
        .padding(14)
        .background(.ultraThickMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.12), radius: 16, x: 0, y: 6)
        .sheet(isPresented: $showDetail) {
            GuideDetailView(guide: guide)
        }
    }
}

// MARK: - Corner Radius Helper
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner
    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(roundedRect: rect, byRoundingCorners: corners,
                          cornerRadii: CGSize(width: radius, height: radius)).cgPath)
    }
}
