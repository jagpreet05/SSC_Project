import SwiftUI
import MapKit

struct GuideDetailView: View {
    let guide: Guide
    @Environment(\.dismiss) var dismiss
    @State private var selectedExperience: Experience?
    @State private var showBookConfirm = false

    private var guideExperiences: [Experience] {
        Experience.mockExperiences.filter { $0.guideId == guide.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: Hero Header
                ZStack(alignment: .bottomLeading) {
                    Theme.heroGradient
                        .frame(height: 200)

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

                    // Avatar + name
                    HStack(alignment: .bottom, spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(.white)
                                .frame(width: 86, height: 86)
                                .shadow(radius: 10)
                            Image(systemName: "person.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 46, height: 46)
                                .foregroundColor(guide.primaryCategoryColor)
                        }
                        .offset(y: 34)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(guide.name)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                            Text(guide.city)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(.bottom, 10)
                    }
                    .padding(.horizontal, 20)
                }

                VStack(alignment: .leading, spacing: 26) {

                    // MARK: Trust Row (verified + license + reviews)
                    HStack(spacing: 12) {
                        if guide.verified { VerifiedBadge() }
                        Text("Lic. \(guide.licenseNumber)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.secondary.opacity(0.1))
                            .clipShape(Capsule())
                        Spacer()
                        StarRatingView(rating: guide.rating, reviewCount: guide.reviewCount, fontSize: 13)
                    }
                    .padding(.top, 48)

                    // MARK: Stats Bar
                    HStack(spacing: 0) {
                        StatCell(value: "₹\(guide.pricePerHour)", label: "Per Hour")
                        Divider().frame(height: 36)
                        StatCell(value: "\(guide.languages.count)", label: "Languages")
                        Divider().frame(height: 36)
                        StatCell(value: "\(guide.reviewCount)+", label: "Reviews")
                    }
                    .padding()
                    .background(Theme.accent.opacity(0.08))
                    .cornerRadius(Theme.cornerRadiusSmall)

                    // MARK: Bio
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About")
                            .font(.system(size: 17, weight: .semibold))
                        Text(guide.bio)
                            .font(.system(size: 15))
                            .lineSpacing(5)
                            .foregroundColor(.secondary)
                    }

                    // MARK: Languages & Specialties
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Languages")
                            .font(.system(size: 17, weight: .semibold))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(guide.languages, id: \.self) { lang in
                                    TagView(label: lang, color: Theme.primary, filled: false)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Specialties")
                            .font(.system(size: 17, weight: .semibold))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(guide.specialties, id: \.self) { spec in
                                    TagView(label: spec, color: Color.categoryColor(for: spec), filled: true)
                                }
                            }
                        }
                    }

                    // MARK: Offered Experiences
                    if !guideExperiences.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Offered Experiences")
                                .font(.system(size: 17, weight: .semibold))

                            ForEach(guideExperiences) { exp in
                                Button(action: { selectedExperience = exp }) {
                                    MiniExperienceRow(experience: exp)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    // MARK: Reviews
                    VStack(alignment: .leading, spacing: 16) {
                        Text("What travellers say")
                            .font(.system(size: 17, weight: .semibold))

                        ForEach(Guide.mockReviews(for: guide)) { review in
                            ReviewCard(review: review)
                        }
                    }

                    // MARK: Action Buttons
                    HStack(spacing: 14) {
                        SecondaryButton("Message", icon: "message.fill") {
                            // message action
                        }
                        PrimaryButton("Book Now", icon: "calendar.badge.plus") {
                            showBookConfirm = true
                        }
                    }
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .sheet(item: $selectedExperience) { exp in
            ExperienceDetailView(experience: exp, guide: guide)
        }
        .alert("Booking Request Sent", isPresented: $showBookConfirm) {
            Button("Done", role: .cancel) {}
        } message: {
            Text("Your request has been sent to \(guide.name). They'll confirm within a few hours.")
        }
    }
}

// MARK: - Stat Cell
struct StatCell: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 16, weight: .bold))
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Mini Experience Row
struct MiniExperienceRow: View {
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
                    .foregroundColor(.primary)
                HStack(spacing: 8) {
                    Text(experience.durationText)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text("·")
                        .foregroundColor(.secondary)
                    Text("₹\(experience.pricePerPerson)/person")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.accent)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .padding(14)
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadiusSmall)
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Review Card
struct ReviewCard: View {
    let review: GuideReview
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(review.countryFlag)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text(review.reviewerName)
                        .font(.system(size: 13, weight: .semibold))
                    Text("\(review.country) · \(review.date)")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                StarRatingView(rating: review.rating, reviewCount: 0, fontSize: 12)
            }
            Text("\u{201C}\(review.comment)\u{201D}")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .lineSpacing(4)
                .italic()
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadiusSmall)
    }
}
