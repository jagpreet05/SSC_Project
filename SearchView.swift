import SwiftUI

// MARK: - Unified Search Result Model
enum SearchResultType {
    case place(Place)
    case guide(Guide)
    case experience(Experience)
}

struct SearchResult: Identifiable {
    let id = UUID()
    let type: SearchResultType
    var title: String
    var subtitle: String
    var icon: String
    var color: Color
}

// MARK: - SearchView
struct SearchView: View {
    @State private var query = ""
    @State private var isEditing = false
    @FocusState private var fieldFocused: Bool
    @State private var selectedExperience: Experience?
    @State private var selectedGuide: Guide?
    @State private var selectedPlace: Place?

    private var results: [SearchResult] { buildResults() }
    private var hasResults: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {

                // MARK: Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(query.isEmpty ? .secondary : Theme.primary)
                    TextField("Places, guides, experiences…", text: $query)
                        .focused($fieldFocused)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                    if !query.isEmpty {
                        Button(action: { query = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(12)
                .background(Theme.surface)
                .cornerRadius(Theme.cornerRadius)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)

                // MARK: Body
                if hasResults {
                    resultsView
                } else {
                    emptyStateView
                }
            }
            .background(Theme.background)
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
            .onAppear { fieldFocused = true }
            .sheet(item: $selectedPlace) { PlaceDetailView(place: $0) }
            .sheet(item: $selectedGuide) { GuideDetailView(guide: $0) }
            .sheet(item: $selectedExperience) { exp in
                ExperienceDetailView(
                    experience: exp,
                    guide: Guide.mockGuides.first { $0.id == exp.guideId }
                )
            }
        }
    }

    // MARK: - Empty State
    var emptyStateView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {

                // Explore by type
                VStack(alignment: .leading, spacing: 14) {
                    Text("EXPLORE BY TYPE")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                        .tracking(1.2)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ExploreTypeChip(label: "Places",      icon: "building.columns.fill", color: Theme.primary)   { query = "Delhi" }
                        ExploreTypeChip(label: "Guides",      icon: "person.badge.shield.checkmark.fill", color: Theme.teal)  { query = "Arjun" }
                        ExploreTypeChip(label: "Experiences", icon: "figure.walk",    color: Theme.accent)  { query = "Food" }
                    }
                }
                .padding(.horizontal, 20)

                // Recent / suggested
                VStack(alignment: .leading, spacing: 14) {
                    Text("SUGGESTED SEARCHES")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                        .tracking(1.2)

                    ForEach(["Jama Masjid", "Street food Delhi", "Varanasi sunrise", "Priya Sharma", "Rajput palace"], id: \.self) { suggestion in
                        Button(action: { query = suggestion }) {
                            HStack(spacing: 12) {
                                Image(systemName: "clock.arrow.circlepath")
                                    .foregroundColor(.secondary)
                                    .frame(width: 20)
                                Text(suggestion)
                                    .font(.system(size: 15))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "arrow.up.left")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 10)
                        }
                        Divider()
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Results
    var resultsView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                let places      = results.filter { if case .place      = $0.type { return true } ; return false }
                let guides      = results.filter { if case .guide      = $0.type { return true } ; return false }
                let experiences = results.filter { if case .experience = $0.type { return true } ; return false }

                if places.isEmpty && guides.isEmpty && experiences.isEmpty {
                    noResultsView
                } else {
                    if !places.isEmpty {
                        resultSection(title: "PLACES (\(places.count))", items: places)
                    }
                    if !guides.isEmpty {
                        resultSection(title: "GUIDES (\(guides.count))", items: guides)
                    }
                    if !experiences.isEmpty {
                        resultSection(title: "EXPERIENCES (\(experiences.count))", items: experiences)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
    }

    var noResultsView: some View {
        VStack(spacing: 14) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 44))
                .foregroundColor(.secondary.opacity(0.4))
            Text("No results for \"\(query)\"")
                .font(.system(size: 17, weight: .semibold))
            Text("Try searching for a city name, guide name, or experience type.")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    func resultSection(title: String, items: [SearchResult]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)

            ForEach(items) { result in
                Button(action: { handleTap(result) }) {
                    SearchResultRow(result: result)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    func handleTap(_ result: SearchResult) {
        switch result.type {
        case .place(let p):      selectedPlace = p
        case .guide(let g):      selectedGuide = g
        case .experience(let e): selectedExperience = e
        }
    }

    // MARK: - Search Logic (client-side, instant)
    func buildResults() -> [SearchResult] {
        let q = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return [] }
        var out: [SearchResult] = []

        // Places
        for p in Place.mockPlaces where
            p.name.lowercased().contains(q) ||
            p.city.lowercased().contains(q) ||
            p.description.lowercased().contains(q) ||
            p.category.rawValue.lowercased().contains(q) {
            out.append(SearchResult(
                type: .place(p),
                title: p.name,
                subtitle: "\(p.city) · \(p.category.rawValue)",
                icon: p.category.icon,
                color: p.category.color
            ))
        }
        // Guides
        for g in Guide.mockGuides where
            g.name.lowercased().contains(q) ||
            g.city.lowercased().contains(q) ||
            g.specialties.joined().lowercased().contains(q) ||
            g.languages.joined().lowercased().contains(q) {
            out.append(SearchResult(
                type: .guide(g),
                title: g.name,
                subtitle: "\(g.city) · \(g.specialties.prefix(2).joined(separator: ", "))",
                icon: "person.fill",
                color: g.primaryCategoryColor
            ))
        }
        // Experiences
        for e in Experience.mockExperiences where
            e.title.lowercased().contains(q) ||
            e.city.lowercased().contains(q) ||
            e.category.rawValue.lowercased().contains(q) ||
            e.description.lowercased().contains(q) {
            out.append(SearchResult(
                type: .experience(e),
                title: e.title,
                subtitle: "\(e.city) · \(e.durationText) · ₹\(e.pricePerPerson)/person",
                icon: e.category.icon,
                color: e.category.color
            ))
        }
        return out
    }
}

// MARK: - Search Result Row
struct SearchResultRow: View {
    let result: SearchResult
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(result.color.opacity(0.14))
                    .frame(width: 46, height: 46)
                Image(systemName: result.icon)
                    .font(.system(size: 18))
                    .foregroundColor(result.color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                Text(result.subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Explore Type Chip
struct ExploreTypeChip: View {
    let label: String
    let icon: String
    let color: Color
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color.opacity(0.09))
            .cornerRadius(Theme.cornerRadius)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
