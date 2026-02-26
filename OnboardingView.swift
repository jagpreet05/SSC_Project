import SwiftUI

// MARK: - Onboarding Flow (Phase 2: with role split + tourist identity)
struct OnboardingView: View {
    @AppStorage("hasOnboarded")    private var hasOnboarded    = false
    @AppStorage("selectedCity")    private var selectedCity    = "Delhi"
    @AppStorage("selectedLang")    private var selectedLang    = "English"
    @AppStorage("touristName")     private var touristName     = ""
    @AppStorage("touristEmail")    private var touristEmail    = ""
    @AppStorage("touristPhone")    private var touristPhone    = ""
    @AppStorage("touristNationality") private var nationality  = "India"
    @AppStorage("userRole")        private var userRole        = "tourist"

    @State private var currentPage = 0
    @State private var selectedInterests: Set<String> = ["Food", "History"]
    @State private var showGuideVerification = false

    // Step 0 — role   Step 1 — city   Step 2 — identity   Step 3 — interests   Step 4 — language
    let totalPages = 5

    let cities     = [("Delhi","building.columns.fill"), ("Jaipur","star.fill"),
                      ("Mumbai","water.waves"), ("Varanasi","sparkles"), ("Goa","sun.max.fill")]
    let interests  = ["Food","History","Art","Architecture","Spiritual","Nature"]
    let languages  = ["English","Hindi","French","German","Japanese","Spanish"]
    let nationalities = ["India","United States","United Kingdom","France","Germany",
                         "Japan","Australia","Canada","Singapore","UAE","Other"]

    var body: some View {
        ZStack {
            Theme.heroGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // Page indicator (hidden on role screen)
                if currentPage > 0 {
                    HStack(spacing: 8) {
                        ForEach(1..<totalPages, id: \.self) { i in
                            Capsule()
                                .fill(currentPage == i ? Color.white : Color.white.opacity(0.35))
                                .frame(width: currentPage == i ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }
                    .padding(.top, 60)
                }

                TabView(selection: $currentPage) {
                    rolePage.tag(0)
                    cityPage.tag(1)
                    identityPage.tag(2)
                    interestsPage.tag(3)
                    languagePage.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Continue / Done button (not shown on role page)
                if currentPage > 0 {
                    Button(action: advancePage) {
                        Text(currentPage < totalPages - 1 ? "Continue" : "Start Exploring")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.white)
                            .foregroundColor(Theme.primary)
                            .cornerRadius(Theme.cornerRadiusSmall)
                            .padding(.horizontal, Theme.padding)
                    }
                    .padding(.bottom, 50)
                }
            }
        }
        .sheet(isPresented: $showGuideVerification) {
            GuideVerificationView()
        }
    }

    // MARK: - Step 0: Role Selection
    var rolePage: some View {
        VStack(spacing: 36) {
            Spacer()
            VStack(spacing: 10) {
                Text("Welcome to")
                    .font(.system(size: 17))
                    .foregroundColor(.white.opacity(0.80))
                Text("LocalLens")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                Text("India's trusted guide discovery platform")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 14) {
                RoleCard(
                    icon: "airplane.arrival",
                    title: "I'm a Tourist",
                    subtitle: "Discover places, find trusted local guides, and explore India safely",
                    color: .white
                ) {
                    userRole = "tourist"
                    withAnimation { currentPage = 1 }
                }

                RoleCard(
                    icon: "person.badge.shield.checkmark.fill",
                    title: "I'm a Local Guide",
                    subtitle: "Apply to become a verified, licensed guide on LocalLens",
                    color: Theme.accent
                ) {
                    showGuideVerification = true
                }
            }
            .padding(.horizontal, Theme.padding)

            Spacer()
        }
    }

    // MARK: - Step 1: City
    var cityPage: some View {
        VStack(spacing: 22) {
            pageHeader(title: "Where are you headed?",
                       subtitle: "We'll show guides and places in your city.")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                ForEach(cities, id: \.0) { city, icon in
                    CityCard(name: city, icon: icon, isSelected: selectedCity == city) {
                        selectedCity = city
                    }
                }
            }
            .padding(.horizontal, Theme.padding)
            Spacer()
        }
    }

    // MARK: - Step 2: Tourist Identity
    var identityPage: some View {
        ScrollView {
            VStack(spacing: 20) {
                pageHeader(title: "About you",
                           subtitle: "Used to personalise your experience and for booking confirmations.")

                VStack(spacing: 14) {
                    WhiteField(label: "Full Name", placeholder: "Your name", text: $touristName,
                               icon: "person.fill")
                    WhiteField(label: "Email Address", placeholder: "you@example.com", text: $touristEmail,
                               icon: "envelope.fill", keyboard: .emailAddress)
                    WhiteField(label: "Mobile Number", placeholder: "+1 555 000 0000", text: $touristPhone,
                               icon: "phone.fill", keyboard: .phonePad)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Nationality", systemImage: "globe")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        Picker("Nationality", selection: $nationality) {
                            ForEach(nationalities, id: \.self) { Text($0) }
                        }
                        .pickerStyle(.menu)
                        .padding(12)
                        .background(Color.white.opacity(0.18))
                        .cornerRadius(Theme.cornerRadiusSmall)
                        .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, Theme.padding)
                Spacer(minLength: 20)
            }
        }
    }

    // MARK: - Step 3: Interests
    var interestsPage: some View {
        VStack(spacing: 22) {
            pageHeader(title: "What draws you?", subtitle: "Select all that interest you.")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                ForEach(interests, id: \.self) { interest in
                    InterestCard(
                        label: interest, icon: interestIcon(interest),
                        color: Color.categoryColor(for: interest),
                        isSelected: selectedInterests.contains(interest)
                    ) {
                        if selectedInterests.contains(interest) { selectedInterests.remove(interest) }
                        else { selectedInterests.insert(interest) }
                    }
                }
            }
            .padding(.horizontal, Theme.padding)
            Spacer()
        }
    }

    // MARK: - Step 4: Language
    var languagePage: some View {
        VStack(spacing: 22) {
            pageHeader(title: "Your language", subtitle: "We'll match you with guides who speak it.")

            VStack(spacing: 10) {
                ForEach(languages, id: \.self) { lang in
                    Button(action: { selectedLang = lang }) {
                        HStack {
                            Text(lang)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(selectedLang == lang ? Theme.primary : .white)
                            Spacer()
                            if selectedLang == lang {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Theme.primary)
                            }
                        }
                        .padding()
                        .background(selectedLang == lang ? Color.white : Color.white.opacity(0.15))
                        .cornerRadius(Theme.cornerRadiusSmall)
                    }
                    .padding(.horizontal, Theme.padding)
                }
            }
            Spacer()
        }
    }

    // MARK: - Helpers
    func pageHeader(title: String, subtitle: String) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.75))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.top, 28)
    }

    func advancePage() {
        if currentPage < totalPages - 1 {
            withAnimation { currentPage += 1 }
        } else {
            if touristName.isEmpty { touristName = "Traveller" }
            hasOnboarded = true
        }
    }

    func interestIcon(_ i: String) -> String {
        switch i {
        case "Food": return "fork.knife"
        case "History": return "building.columns.fill"
        case "Art": return "paintpalette.fill"
        case "Architecture": return "building.2.fill"
        case "Spiritual": return "sparkles"
        default: return "leaf.fill"
        }
    }
}

// MARK: - Role Card
struct RoleCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.18))
                        .frame(width: 52, height: 52)
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(color == .white ? Theme.primary : color)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.78))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(16)
            .background(Color.white.opacity(0.14))
            .cornerRadius(Theme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - White Text Field (for onboarding identity step)
struct WhiteField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    let icon: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(label, systemImage: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .autocorrectionDisabled()
                .foregroundColor(.white)
                .padding(12)
                .background(Color.white.opacity(0.18))
                .cornerRadius(Theme.cornerRadiusSmall)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall)
                        .stroke(!text.isEmpty ? Color.white.opacity(0.6) : Color.clear, lineWidth: 1)
                )
        }
    }
}

// MARK: - City Card
struct CityCard: View {
    let name: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 26))
                    .foregroundColor(isSelected ? Theme.primary : .white)
                    .frame(width: 52, height: 52)
                    .background(isSelected ? Color.white : Color.white.opacity(0.18))
                    .clipShape(Circle())
                Text(name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? Color.white.opacity(0.25) : Color.white.opacity(0.10))
            .cornerRadius(Theme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .stroke(isSelected ? Color.white : Color.white.opacity(0.20), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Interest Card
struct InterestCard: View {
    let label: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.80))
                    .frame(width: 36)
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
            }
            .padding(14)
            .background(isSelected ? Color.white.opacity(0.30) : Color.white.opacity(0.12))
            .cornerRadius(Theme.cornerRadiusSmall)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall)
                    .stroke(isSelected ? Color.white : Color.white.opacity(0.20), lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

