import SwiftUI

struct GuideAvailabilityView: View {
    let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    @State private var availability: [String: Set<String>] = [
        "Mon": ["Morning", "Afternoon"],
        "Tue": ["Morning"],
        "Wed": [],
        "Thu": ["Morning", "Afternoon", "Evening"],
        "Fri": ["Afternoon", "Evening"],
        "Sat": ["Morning", "Afternoon", "Evening"],
        "Sun": []
    ]
    @State private var showSaved = false
    let slots = ["Morning", "Afternoon", "Evening"]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Info Banner
                    HStack(spacing: 12) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(Theme.teal)
                            .font(.system(size: 20))
                        Text("Tourists only see your available slots. Set your schedule so they can book with confidence.")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .lineSpacing(3)
                    }
                    .padding()
                    .background(Theme.teal.opacity(0.08))
                    .cornerRadius(Theme.cornerRadius)

                    // Weekly Schedule
                    Text("WEEKLY SCHEDULE")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                        .tracking(1.2)

                    ForEach(days, id: \.self) { day in
                        VStack(alignment: .leading, spacing: 10) {
                            // Day header
                            HStack {
                                Text(day)
                                    .font(.system(size: 15, weight: .semibold))
                                Spacer()
                                let daySlots = availability[day] ?? []
                                Text(daySlots.isEmpty ? "Not available" : daySlots.sorted().joined(separator: " · "))
                                    .font(.system(size: 12))
                                    .foregroundColor(daySlots.isEmpty ? .secondary : Theme.teal)
                            }

                            // Time slot chips
                            HStack(spacing: 10) {
                                ForEach(slots, id: \.self) { slot in
                                    let isOn = availability[day]?.contains(slot) ?? false
                                    Button(action: { toggleSlot(day: day, slot: slot) }) {
                                        HStack(spacing: 5) {
                                            Image(systemName: slotIcon(slot))
                                                .font(.system(size: 11))
                                            Text(slot)
                                                .font(.system(size: 12, weight: .medium))
                                        }
                                        .foregroundColor(isOn ? .white : .secondary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(isOn ? Theme.teal : Theme.surface)
                                        .cornerRadius(20)
                                        .overlay(
                                            Capsule()
                                                .stroke(isOn ? Color.clear : Color.secondary.opacity(0.25), lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        .padding()
                        .background(Theme.surface)
                        .cornerRadius(Theme.cornerRadius)
                        .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
                    }

                    // Save Button
                    Button(action: {
                        withAnimation { showSaved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showSaved = false
                        }
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: showSaved ? "checkmark.circle.fill" : "calendar.badge.plus")
                            Text(showSaved ? "Availability Saved!" : "Update Availability")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(showSaved ? Theme.success : Theme.teal)
                        .foregroundColor(.white)
                        .cornerRadius(Theme.cornerRadiusSmall)
                        .animation(.easeInOut(duration: 0.25), value: showSaved)
                    }
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, Theme.padding)
                .padding(.top, 12)
            }
            .background(Theme.background)
            .navigationTitle("My Availability")
        }
    }

    func toggleSlot(day: String, slot: String) {
        withAnimation(.spring(response: 0.25)) {
            if availability[day]?.contains(slot) == true {
                availability[day]?.remove(slot)
            } else {
                availability[day, default: []].insert(slot)
            }
        }
    }

    func slotIcon(_ slot: String) -> String {
        switch slot {
        case "Morning":   return "sunrise.fill"
        case "Afternoon": return "sun.max.fill"
        default:          return "moon.fill"
        }
    }
}
