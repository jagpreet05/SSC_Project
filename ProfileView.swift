import SwiftUI

struct ProfileView: View {
    private let trips = TripPlan.mockTrips

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {

                    // MARK: Profile Header Card
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Theme.heroGradient)
                                .frame(width: 90, height: 90)
                            Text("JS")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(.white)
                        }

                        VStack(spacing: 5) {
                            Text("Jagpreet Singh")
                                .font(.system(size: 20, weight: .bold))
                            Text("Travel Enthusiast · New Delhi")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }

                        // Trust badge
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(Theme.success)
                            Text("Verified Traveller · Trust Score 98%")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Theme.success)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.success.opacity(0.10))
                        .clipShape(Capsule())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .background(Theme.surface)
                    .cornerRadius(24)
                    .shadow(color: .black.opacity(0.05), radius: 12, x: 0, y: 6)

                    // MARK: Stats Row
                    HStack(spacing: 12) {
                        ProfileStatCard(value: "\(trips.count)", label: "Trips", icon: "map.fill", color: Theme.primary)
                        ProfileStatCard(value: "3", label: "Cities", icon: "building.2.fill", color: Theme.teal)
                        ProfileStatCard(value: "2", label: "Saved", icon: "bookmark.fill", color: Theme.accent)
                    }

                    // MARK: My Trips
                    VStack(alignment: .leading, spacing: 14) {
                        Text("MY TRIPS")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(1.2)

                        ForEach(trips) { trip in
                            TripPlanCard(trip: trip)
                        }
                    }

                    // MARK: Saved Experiences
                    VStack(alignment: .leading, spacing: 14) {
                        Text("SAVED EXPERIENCES")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(1.2)

                        ForEach(Experience.mockExperiences.prefix(2)) { exp in
                            SavedExperienceRow(experience: exp)
                        }
                    }

                    // MARK: Settings
                    VStack(spacing: 0) {
                        SettingsRow(icon: "person.fill",     title: "Personal Info",    color: Theme.primary)
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "shield.fill",     title: "Security & Trust", color: Theme.success)
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "creditcard.fill", title: "Payments",         color: Theme.accent)
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "bell.fill",       title: "Notifications",    color: .orange)
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "globe",           title: "Language",         color: Theme.teal)
                    }
                    .background(Theme.surface)
                    .cornerRadius(Theme.cornerRadius)
                    .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)

                    Button(action: {}) {
                        Text("Log Out")
                            .fontWeight(.semibold)
                            .foregroundColor(Theme.danger)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.danger.opacity(0.08))
                            .cornerRadius(Theme.cornerRadiusSmall)
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall)
                                    .stroke(Theme.danger.opacity(0.2), lineWidth: 1)
                            )
                    }
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, Theme.padding)
                .padding(.top, 12)
            }
            .background(Theme.background)
            .navigationTitle("Profile")
        }
    }
}

// MARK: - Profile Stat Card
struct ProfileStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 20, weight: .bold))
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.08))
        .cornerRadius(Theme.cornerRadius)
    }
}

// MARK: - Trip Plan Card
struct TripPlanCard: View {
    let trip: TripPlan
    @State private var showMessage = false
    @State private var conversation: Conversation = {
        // Find the matching conversation or use the first mock
        Conversation.mockConversations.first ?? Conversation.mockConversations[0]
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Trip info row
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.categoryColor(for: trip.experienceCategory).opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: categoryIcon(trip.experienceCategory))
                        .font(.system(size: 20))
                        .foregroundColor(Color.categoryColor(for: trip.experienceCategory))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.title)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)
                    Text("\(trip.guideName) · \(trip.city)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(trip.formattedDate)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: trip.status.icon)
                            .font(.system(size: 10))
                        Text(trip.status.rawValue)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(trip.status.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(trip.status.color.opacity(0.12))
                    .clipShape(Capsule())

                    Text("₹\(trip.priceTotal)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }

            // Message button — only for upcoming trips
            if trip.status == .upcoming {
                Button(action: { showMessage = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "bubble.left.fill")
                            .font(.system(size: 13))
                        Text("Message \(trip.guideName.components(separatedBy: " ").first ?? trip.guideName)")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(Theme.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Theme.primary.opacity(0.08))
                    .cornerRadius(Theme.cornerRadiusSmall)
                }
                .buttonStyle(PlainButtonStyle())
                .sheet(isPresented: $showMessage) {
                    ConversationView(conversation: $conversation, isGuide: false)
                }
            }
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    func categoryIcon(_ cat: String) -> String {
        switch cat {
        case "Food": return "fork.knife"
        case "Heritage": return "building.columns.fill"
        case "Art": return "paintpalette.fill"
        case "Spiritual": return "sparkles"
        default: return "leaf.fill"
        }
    }
}

// MARK: - Saved Experience Row
struct SavedExperienceRow: View {
    let experience: Experience
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(experience.category.color.opacity(0.15))
                    .frame(width: 46, height: 46)
                Image(systemName: experience.category.icon)
                    .font(.system(size: 18))
                    .foregroundColor(experience.category.color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(experience.title)
                    .font(.system(size: 14, weight: .semibold))
                Text("\(experience.city) · \(experience.durationText)")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "bookmark.fill")
                .font(.system(size: 14))
                .foregroundColor(Theme.accent)
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        Button(action: {}) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(color.opacity(0.12))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 15))
                        .foregroundColor(color)
                }
                Text(title)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.vertical, 13)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
