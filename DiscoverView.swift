import SwiftUI

struct DiscoverView: View {
    @State private var selectedCollection: PlaceCollection = .all
    @State private var autoScrollIndex = 0
    @State private var searchQuery = ""

    private var isSearching: Bool { !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty }

    private var filteredPlaces: [Place] {
        isSearching
            ? Place.mockPlaces.filter { $0.name.localizedCaseInsensitiveContains(searchQuery) || $0.city.localizedCaseInsensitiveContains(searchQuery) || $0.category.rawValue.localizedCaseInsensitiveContains(searchQuery) }
            : Place.places(in: selectedCollection)
    }

    private var filteredGuides: [Guide] {
        guard isSearching else { return [] }
        return Guide.mockGuides.filter { $0.name.localizedCaseInsensitiveContains(searchQuery) || $0.city.localizedCaseInsensitiveContains(searchQuery) || $0.specialties.joined(separator: " ").localizedCaseInsensitiveContains(searchQuery) }
    }

    private var filteredExperiences: [Experience] {
        guard isSearching else { return [] }
        return Experience.mockExperiences.filter { $0.title.localizedCaseInsensitiveContains(searchQuery) || $0.city.localizedCaseInsensitiveContains(searchQuery) || $0.category.rawValue.localizedCaseInsensitiveContains(searchQuery) }
    }

    private var featuredPlaces: [Place] {
        Array(Place.mockPlaces.prefix(3))
    }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 26) {

                    // MARK: Search Bar
                    searchBar

                    if isSearching {
                        // MARK: Search Results
                        searchResultsSection
                    } else {
                        // MARK: Featured Banner
                        featuredBanner

                        // MARK: Collection Filter
                        collectionsRow

                        // MARK: Places Grid
                        placesSection

                        // MARK: Cultural Experiences
                        experiencesSection

                        // MARK: Top Guides Strip
                        guidesSection
                    }
                }
                .padding(.bottom, 28)
            }
            .background(Theme.background)
            .navigationTitle("Discover")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Search Bar
    var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(searchQuery.isEmpty ? .secondary : Theme.primary)
            TextField("Places, guides, experiences…", text: $searchQuery)
                .autocorrectionDisabled()
            if !searchQuery.isEmpty {
                Button(action: { searchQuery = "" }) {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }

    // MARK: - Search Results
    @ViewBuilder
    var searchResultsSection: some View {
        let noResults = filteredPlaces.isEmpty && filteredGuides.isEmpty && filteredExperiences.isEmpty
        if noResults {
            VStack(spacing: 12) {
                Image(systemName: "magnifyingglass").font(.system(size: 36)).foregroundColor(.secondary.opacity(0.35))
                Text("No results for \"\(searchQuery)\"")
                    .font(.system(size: 16, weight: .semibold))
                Text("Try a city name, guide name, or experience type.")
                    .font(.system(size: 13)).foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 50)
        } else {
            VStack(alignment: .leading, spacing: 20) {
                if !filteredPlaces.isEmpty {
                    sectionHeader("PLACES (\(filteredPlaces.count))")
                    ForEach(filteredPlaces) { place in
                        NavigationLink { PlaceDetailView(place: place) } label: { DiscoverPlaceCard(place: place) }.buttonStyle(PlainButtonStyle())
                    }.padding(.horizontal, 20)
                }
                if !filteredGuides.isEmpty {
                    sectionHeader("GUIDES (\(filteredGuides.count))")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(filteredGuides) { guide in
                                NavigationLink { GuideDetailView(guide: guide) } label: { FeaturedGuideCard(guide: guide) {} }.buttonStyle(PlainButtonStyle())
                            }
                        }.padding(.horizontal, 20)
                    }
                }
                if !filteredExperiences.isEmpty {
                    sectionHeader("EXPERIENCES (\(filteredExperiences.count))")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(filteredExperiences) { exp in
                                NavigationLink { ExperienceDetailView(experience: exp, guide: Guide.mockGuides.first { $0.id == exp.guideId }) } label: { CompactExperienceCard(experience: exp) }.buttonStyle(PlainButtonStyle())
                            }
                        }.padding(.horizontal, 20)
                    }
                }
            }
        }
    }

    func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(.secondary)
            .tracking(1.2)
            .padding(.horizontal, 20)
    }

    // MARK: - Featured Banner
    var featuredBanner: some View {
        TabView(selection: $autoScrollIndex) {
            ForEach(Array(featuredPlaces.enumerated()), id: \.offset) { i, place in
                NavigationLink {
                    PlaceDetailView(place: place)
                } label: {
                    FeaturedBannerCard(place: place)
                }
                .buttonStyle(PlainButtonStyle())
                .tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .frame(height: 210)
        .task {
            // Auto-scroll — .task runs on the main actor, no isolation issues
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_500_000_000)
                withAnimation {
                    autoScrollIndex = (autoScrollIndex + 1) % max(featuredPlaces.count, 1)
                }
            }
        }
    }

    // MARK: - Collection Chips
    var collectionsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(PlaceCollection.allCases, id: \.self) { col in
                    CollectionChip(
                        label: col.rawValue,
                        icon: col.icon,
                        isSelected: selectedCollection == col
                    ) {
                        withAnimation { selectedCollection = col }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
    }

    // MARK: - Places Section
    var placesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("PLACES")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, 20)

            if filteredPlaces.isEmpty {
                Text("No places in this category yet.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 20)
            } else {
                VStack(spacing: 14) {
                    ForEach(filteredPlaces) { place in
                        NavigationLink {
                            PlaceDetailView(place: place)
                        } label: {
                            DiscoverPlaceCard(place: place)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Cultural Experiences Section
    var experiencesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("CULTURAL EXPERIENCES")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(Experience.mockExperiences) { exp in
                        NavigationLink {
                            ExperienceDetailView(
                                experience: exp,
                                guide: Guide.mockGuides.first { $0.id == exp.guideId }
                            )
                        } label: {
                            CompactExperienceCard(experience: exp)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 4)
            }
        }
    }

    // MARK: - Top Guides Strip
    var guidesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("TOP GUIDES")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(Guide.mockGuides) { guide in
                        NavigationLink {
                            GuideDetailView(guide: guide)
                        } label: {
                            FeaturedGuideCard(guide: guide) {}
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 4)
            }
        }
    }
}

// MARK: - Featured Banner Card
struct FeaturedBannerCard: View {
    let place: Place
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Theme.categoryGradient(place.category.color)
                .cornerRadius(Theme.cornerRadius)

            Image(systemName: place.category.icon)
                .font(.system(size: 70, weight: .ultraLight))
                .foregroundColor(.white.opacity(0.18))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding()

            VStack(alignment: .leading, spacing: 6) {
                TagView(label: place.category.rawValue,
                        color: .white.opacity(0.28), textColor: .white, filled: true)
                Text(place.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                HStack(spacing: 6) {
                    Image(systemName: "mappin.fill")
                        .font(.system(size: 11))
                    Text(place.city)
                        .font(.system(size: 13))
                }
                .foregroundColor(.white.opacity(0.85))
            }
            .padding(16)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Discover Place Card (full-width list card)
struct DiscoverPlaceCard: View {
    let place: Place
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(place.category.color.opacity(0.15))
                    .frame(width: 58, height: 58)
                Image(systemName: place.category.icon)
                    .font(.system(size: 24))
                    .foregroundColor(place.category.color)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(place.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                HStack(spacing: 6) {
                    Text(place.city)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text("·")
                        .foregroundColor(.secondary)
                    StarRatingView(rating: place.rating, reviewCount: place.reviewCount, fontSize: 11)
                }
                Text(place.isFree ? "Free Entry" : "Entry: ₹\(place.entryFee)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(place.isFree ? Theme.success : Theme.accent)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Compact Experience Card (horizontal scroll)
struct CompactExperienceCard: View {
    let experience: Experience
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Gradient header
            ZStack(alignment: .bottomLeading) {
                Theme.categoryGradient(experience.category.color)
                    .frame(width: 190, height: 105)

                Image(systemName: experience.category.icon)
                    .font(.system(size: 36, weight: .ultraLight))
                    .foregroundColor(.white.opacity(0.22))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(10)

                TagView(label: experience.durationText,
                        color: .white.opacity(0.25), textColor: .white, filled: true)
                    .padding(10)
            }

            // Info strip
            VStack(alignment: .leading, spacing: 5) {
                Text(experience.title)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                Text("₹\(experience.pricePerPerson)/person · \(experience.city)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(10)
            .frame(width: 190, alignment: .leading)
            .background(Theme.surface)
        }
        .frame(width: 190)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
        .shadow(color: .black.opacity(0.09), radius: 8, x: 0, y: 4)
    }
}


// MARK: - Collection Filter Chip
struct CollectionChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(isSelected ? .white : Theme.primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Theme.primary : Theme.primary.opacity(0.10))
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(isSelected ? Color.clear : Theme.primary.opacity(0.30), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
