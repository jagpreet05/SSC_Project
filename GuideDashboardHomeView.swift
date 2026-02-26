import SwiftUI

// MARK: - Booking Request Model (mock)
struct BookingRequest: Identifiable {
    let id = UUID()
    let touristName: String
    let nationality: String
    let nationalityFlag: String
    let experience: Experience
    let requestedDate: Date
    var status: RequestStatus

    enum RequestStatus { case pending, accepted, declined }

    var formattedDate: String {
        let f = DateFormatter(); f.dateFormat = "d MMM yyyy"
        return f.string(from: requestedDate)
    }
}

// MARK: - Guide Dashboard Home
struct GuideDashboardHomeView: View {
    @AppStorage("touristName") private var guideName = "Arjun"
    @Binding var conversations: [Conversation]

    @State private var requests: [BookingRequest] = [
        BookingRequest(touristName: "Sophie Laurent", nationality: "France", nationalityFlag: "🇫🇷",
                       experience: Experience.mockExperiences[0],
                       requestedDate: Date().addingTimeInterval(86400 * 5), status: .pending),
        BookingRequest(touristName: "James Mitchell", nationality: "UK", nationalityFlag: "🇬🇧",
                       experience: Experience.mockExperiences[0],
                       requestedDate: Date().addingTimeInterval(86400 * 8), status: .pending)
    ]

    private var pendingRequests: [BookingRequest] { requests.filter { $0.status == .pending } }
    private var acceptedRequests: [BookingRequest] { requests.filter { $0.status == .accepted } }
    private var firstName: String { guideName.components(separatedBy: " ").first ?? guideName }

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 26) {

                    // MARK: Header
                    headerSection

                    // MARK: Stats Row
                    statsRow

                    // MARK: Pending Requests
                    if !pendingRequests.isEmpty {
                        requestsSection
                    }

                    // MARK: Upcoming Sessions
                    if !acceptedRequests.isEmpty {
                        upcomingSection
                    }

                    // MARK: My Experiences
                    experiencesSection

                    Spacer(minLength: 20)
                }
                .padding(.bottom, 20)
            }
            .background(Theme.background)
            .navigationBarHidden(true)
        }
    }

    // MARK: - Header
    var headerSection: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [Theme.teal, Theme.teal.opacity(0.70)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .cornerRadius(24, corners: [.bottomLeft, .bottomRight])
                .ignoresSafeArea(edges: .top)

            VStack(alignment: .leading, spacing: 5) {
                Text("Welcome back,")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.82))
                HStack(spacing: 8) {
                    Text(firstName)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.85))
                }
                Text("Verified Local Guide · Delhi")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.75))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
        }
    }

    // MARK: - Stats
    var statsRow: some View {
        HStack(spacing: 12) {
            DashboardStat(value: "4.9", label: "Rating", icon: "star.fill", color: Theme.accent)
            DashboardStat(value: "48", label: "Bookings", icon: "calendar.badge.checkmark", color: Theme.teal)
            DashboardStat(value: "₹1.2L", label: "Earned", icon: "indianrupeesign.circle.fill", color: Theme.success)
        }
        .padding(.horizontal, Theme.padding)
    }

    // MARK: - Pending Requests
    var requestsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("BOOKING REQUESTS (\(pendingRequests.count))")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, Theme.padding)

            ForEach(pendingRequests.map { $0.id }, id: \.self) { rid in
                if let idx = requests.firstIndex(where: { $0.id == rid }) {
                    BookingRequestCard(request: $requests[idx])
                        .padding(.horizontal, Theme.padding)
                }
            }
        }
    }

    // MARK: - Upcoming Sessions
    var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("UPCOMING SESSIONS")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, Theme.padding)

            ForEach(acceptedRequests) { req in
                HStack(spacing: 14) {
                    Text(req.nationalityFlag)
                        .font(.system(size: 28))
                        .frame(width: 46, height: 46)
                        .background(Circle().fill(Theme.teal.opacity(0.10)))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(req.touristName)
                            .font(.system(size: 15, weight: .semibold))
                        Text(req.experience.title)
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                        Text(req.formattedDate)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.teal)
                    }
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.success)
                }
                .padding()
                .background(Theme.surface)
                .cornerRadius(Theme.cornerRadius)
                .padding(.horizontal, Theme.padding)
            }
        }
    }

    // MARK: - My Experiences
    var experiencesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("MY EXPERIENCES")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1.2)
                .padding(.horizontal, Theme.padding)

            // Show only experiences for guides[0] (Arjun)
            let myExp = Experience.mockExperiences.filter {
                $0.guideId == Guide.mockGuides[0].id
            }
            ForEach(myExp) { exp in
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(exp.category.color.opacity(0.14))
                            .frame(width: 46, height: 46)
                        Image(systemName: exp.category.icon)
                            .font(.system(size: 18))
                            .foregroundColor(exp.category.color)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(exp.title)
                            .font(.system(size: 14, weight: .semibold))
                            .lineLimit(1)
                        Text("₹\(exp.pricePerPerson)/person · \(exp.durationText)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.secondary.opacity(0.4))
                }
                .padding()
                .background(Theme.surface)
                .cornerRadius(Theme.cornerRadius)
                .padding(.horizontal, Theme.padding)
            }
        }
    }
}

// MARK: - Dashboard Stat Card
struct DashboardStat: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 18, weight: .bold))
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(color.opacity(0.08))
        .cornerRadius(Theme.cornerRadius)
    }
}

// MARK: - Booking Request Card
struct BookingRequestCard: View {
    @Binding var request: BookingRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Tourist info
            HStack(spacing: 12) {
                Text(request.nationalityFlag)
                    .font(.system(size: 28))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Theme.primary.opacity(0.08)))
                VStack(alignment: .leading, spacing: 3) {
                    Text(request.touristName)
                        .font(.system(size: 15, weight: .semibold))
                    Text("\(request.nationality) · Requested \(request.formattedDate)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
                TagView(label: "Pending", color: Theme.accent, textColor: .white, filled: true)
            }

            // Experience info
            HStack(spacing: 8) {
                Image(systemName: request.experience.category.icon)
                    .font(.system(size: 13))
                    .foregroundColor(request.experience.category.color)
                Text(request.experience.title)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .padding(10)
            .background(request.experience.category.color.opacity(0.08))
            .cornerRadius(8)

            // Action buttons
            HStack(spacing: 12) {
                Button(action: { withAnimation { request.status = .declined } }) {
                    Text("Decline")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.danger)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Theme.danger.opacity(0.08))
                        .cornerRadius(Theme.cornerRadiusSmall)
                }
                Button(action: { withAnimation { request.status = .accepted } }) {
                    Text("Accept")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Theme.success)
                        .cornerRadius(Theme.cornerRadiusSmall)
                }
            }
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 3)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(Theme.accent.opacity(0.20), lineWidth: 1)
        )
    }
}
