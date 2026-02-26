import SwiftUI

struct SafetyView: View {
    @State private var showingSOSAlert = false

    // Dynamic safety status based on time of day
    private var safetyStatus: (label: String, color: Color, icon: String, bg: Color) {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<18:
            return ("All Clear", Theme.success, "checkmark.shield.fill", Theme.success.opacity(0.10))
        case 18..<21:
            return ("Stay Aware", Theme.accent, "exclamationmark.shield.fill", Theme.accent.opacity(0.10))
        default:
            return ("Be Cautious", Color(red: 0.92, green: 0.26, blue: 0.26), "shield.slash.fill",
                    Color(red: 0.92, green: 0.26, blue: 0.26).opacity(0.10))
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {

                    // MARK: Safety Status Card
                    HStack(spacing: 14) {
                        Image(systemName: safetyStatus.icon)
                            .font(.system(size: 32))
                            .foregroundColor(safetyStatus.color)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Current Status")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            Text(safetyStatus.label)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(safetyStatus.color)
                            Text(statusDescription)
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(safetyStatus.bg)
                    .cornerRadius(Theme.cornerRadius)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.cornerRadius)
                            .stroke(safetyStatus.color.opacity(0.25), lineWidth: 1)
                    )

                    // MARK: SOS Card
                    VStack(spacing: 14) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(Theme.danger)
                            .padding(.top, 4)

                        VStack(spacing: 6) {
                            Text("Emergency SOS")
                                .font(.system(size: 20, weight: .bold))
                            Text("Instantly notify local authorities and share your live location with your emergency contacts.")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .padding(.horizontal)
                        }

                        Button(action: {
                            withAnimation { showingSOSAlert = true }
                        }) {
                            HStack(spacing: 10) {
                                Image(systemName: "phone.fill")
                                Text("TRIGGER SOS")
                                    .fontWeight(.bold)
                                    .tracking(1)
                            }
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.danger)
                            .cornerRadius(Theme.cornerRadiusSmall)
                            .shadow(color: Theme.danger.opacity(0.4), radius: 12, x: 0, y: 6)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 4)
                    }
                    .padding()
                    .background(Theme.surface)
                    .cornerRadius(Theme.cornerRadius)
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)

                    // MARK: Emergency Numbers
                    VStack(alignment: .leading, spacing: 14) {
                        Text("EMERGENCY SERVICES")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(1.2)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            EmergencyContactCard(title: "Police",       number: "100",  icon: "shield.lefthalf.filled",  color: .blue)
                            EmergencyContactCard(title: "Ambulance",    number: "102",  icon: "cross.case.fill",          color: Theme.danger)
                            EmergencyContactCard(title: "Fire",         number: "101",  icon: "flame.fill",               color: .orange)
                            EmergencyContactCard(title: "Women's Help", number: "1091", icon: "person.2.fill",            color: .purple)
                        }
                    }

                    // MARK: Trusted Contact (Guide)
                    VStack(alignment: .leading, spacing: 14) {
                        Text("YOUR TRUSTED CONTACT")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(1.2)

                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Theme.primary.opacity(0.12))
                                    .frame(width: 46, height: 46)
                                Image(systemName: "person.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(Theme.primary)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Arjun Mehta")
                                    .font(.system(size: 15, weight: .semibold))
                                Text("Your upcoming guide · Delhi")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button(action: {}) {
                                Image(systemName: "phone.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(Theme.success)
                                    .clipShape(Circle())
                            }
                        }
                        .padding()
                        .background(Theme.surface)
                        .cornerRadius(Theme.cornerRadius)
                        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
                    }

                    // MARK: Cultural Safety Tips
                    VStack(alignment: .leading, spacing: 14) {
                        Text("CULTURAL ETIQUETTE")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(1.2)

                        ForEach(culturalTips) { tip in
                            CulturalTipRow(tip: tip)
                        }
                    }
                    .padding(.bottom, 16)
                }
                .padding(.horizontal, Theme.padding)
                .padding(.top, 12)
            }
            .background(Theme.background)
            .navigationTitle("Safety Suite")
            .alert("Confirm SOS Trigger", isPresented: $showingSOSAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Trigger Now", role: .destructive) {
                    // Real app: share location, call emergency number
                }
            } message: {
                Text("This will broadcast an emergency signal and share your GPS location with local authorities. Only use in a genuine emergency.")
            }
        }
    }

    var statusDescription: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<18: return "Daytime — low risk in most areas"
        case 18..<21: return "Evening — stay in lit, busy areas"
        default:      return "Night — stay with your guide or in your accommodation"
        }
    }

    var culturalTips: [CulturalTip] {
        [
            CulturalTip(icon: "shoe.fill",         title: "Remove footwear",  body: "Always remove shoes before entering temples, mosques, and many homes. Look for shoe racks at the entrance."),
            CulturalTip(icon: "tshirt.fill",        title: "Dress respectfully", body: "Cover shoulders and knees at religious sites. Light scarves or shawls are widely available at entrance gates."),
            CulturalTip(icon: "camera.fill",        title: "Ask before photographing", body: "Always ask permission before photographing people, especially at sacred sites or in private ceremonies."),
            CulturalTip(icon: "hand.raised.fill",   title: "Right hand customs",  body: "Use your right hand for receiving food, giving gifts, and greeting people. The left hand is considered unclean in many traditions.")
        ]
    }
}

// MARK: - Emergency Contact Card
struct EmergencyContactCard: View {
    let title: String
    let number: String
    let icon: String
    let color: Color

    var body: some View {
        Button(action: {
            Task { @MainActor in
                guard let url = URL(string: "tel://\(number)"),
                      UIApplication.shared.canOpenURL(url) else { return }
                UIApplication.shared.open(url)
            }
        }) {
            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(number)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Theme.surface)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Cultural Tip Models + Row
struct CulturalTip: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let body: String
}

struct CulturalTipRow: View {
    let tip: CulturalTip
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: { withAnimation(.spring(response: 0.3)) { isExpanded.toggle() } }) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Theme.teal.opacity(0.12))
                            .frame(width: 36, height: 36)
                        Image(systemName: tip.icon)
                            .font(.system(size: 15))
                            .foregroundColor(Theme.teal)
                    }
                    Text(tip.title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            .padding()

            if isExpanded {
                Text(tip.body)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .lineSpacing(4)
                    .padding(.horizontal)
                    .padding(.bottom, 14)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}
