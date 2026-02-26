import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Card
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Theme.mainGradient)
                                .frame(width: 100, height: 100)
                            
                            Text("JS")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        
                        VStack(spacing: 4) {
                            Text("Jagpreet Singh")
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("Travel Enthusiast")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: .black.opacity(0.05), radius: 15, x: 0, y: 10)
                    
                    // Stats / Badges
                    HStack(spacing: 20) {
                        ProfileStatItem(title: "Trips", value: "12")
                        ProfileStatItem(title: "Trust Score", value: "98%")
                        ProfileStatItem(title: "Verified", value: "Yes")
                    }
                    
                    // Settings/Actions list
                    VStack(spacing: 0) {
                        SettingsRow(icon: "person.fill", title: "Personal Info", color: .blue)
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "shield.fill", title: "Security & Trust", color: .green)
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "creditcard.fill", title: "Payments", color: .orange)
                        Divider().padding(.leading, 56)
                        SettingsRow(icon: "bell.fill", title: "Notifications", color: .red)
                    }
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                    
                    Button(action: {}) {
                        Text("Log Out")
                            .fontWeight(.semibold)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(16)
                    }
                }
                .padding()
            }
            .background(Color.secondary.opacity(0.05))
            .navigationTitle("Profile")
        }
    }
}

struct ProfileStatItem: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}
