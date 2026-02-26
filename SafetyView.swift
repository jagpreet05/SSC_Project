import SwiftUI

struct SafetyView: View {
    @State private var showingSOSAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Safety Status Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Your Safety Status")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("Secure & Protected")
                                .font(.headline)
                                .foregroundColor(.green)
                        }
                        Spacer()
                        Image(systemName: "checkmark.shield.fill")
                            .font(.title)
                            .foregroundColor(.green)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(16)
                    
                    // Emergency SOS Section
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.red)
                            .padding(.top)
                        
                        Text("Emergency SOS")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Instantly notify local authorities and share your live location with your emergency contacts.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: {
                            withAnimation {
                                showingSOSAlert = true
                            }
                        }) {
                            Text("TRIGGER SOS")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(12)
                                .shadow(color: .red.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.05), radius: 15, x: 0, y: 10)
                    
                    // Quick Contacts
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Local Emergency Services")
                            .font(.headline)
                        
                        HStack(spacing: 12) {
                            EmergencyContactCard(title: "Police", number: "100", icon: "vial.viewfinder", color: .blue)
                            EmergencyContactCard(title: "Ambulance", number: "102", icon: "cross.case.fill", color: .red)
                        }
                        
                        HStack(spacing: 12) {
                            EmergencyContactCard(title: "Fire", number: "101", icon: "flame.fill", color: .orange)
                            EmergencyContactCard(title: "Women's Help", number: "1091", icon: "person.2.fill", color: .purple)
                        }
                    }
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Safety Suite")
            .alert("Confirm SOS Trigger", isPresented: $showingSOSAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Trigger Now", role: .destructive) {
                    // Logic for real SOS would go here
                }
            } message: {
                Text("Are you sure you want to broadcast an emergency signal?")
            }
        }
    }
}

struct EmergencyContactCard: View {
    let title: String
    let number: String
    let icon: String
    let color: Color
    
    var body: some View {
        Button(action: { /* Call action */ }) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(number)
                        .font(.headline)
                        .foregroundColor(.primary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.white)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
        }
    }
}
