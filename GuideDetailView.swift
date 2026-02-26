import SwiftUI

struct GuideDetailView: View {
    let guide: Guide
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Header Image / Background
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(
                        colors: [.blue, .purple.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 180)
                    
                    HStack(alignment: .bottom, spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(.white)
                                .frame(width: 90, height: 90)
                                .shadow(radius: 10)
                            
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .frame(width: 80, height: 80)
                                .foregroundColor(.blue)
                        }
                        .offset(y: 40)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(guide.name)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text("\(guide.rating, specifier: "%.1f")")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.bottom, 8)
                        .offset(y: 0)
                    }
                    .padding(.horizontal, 20)
                }
                
                VStack(alignment: .leading, spacing: 24) {
                    // Quick Stats / Info
                    HStack {
                        Spacer()
                        VStack {
                            Text("Experience")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("5+ Years")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                        Divider().frame(height: 30)
                        Spacer()
                        VStack {
                            Text("Language")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(guide.languages.count) Spoken")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                        Divider().frame(height: 30)
                        Spacer()
                        VStack {
                            Text("Status")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(guide.verified ? "Verified" : "Active")
                                .fontWeight(.semibold)
                                .foregroundColor(guide.verified ? .green : .blue)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.secondary.opacity(0.05))
                    .cornerRadius(16)
                    .padding(.top, 50)
                    
                    // Bio
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About the Guide")
                            .font(.headline)
                        Text(guide.bio)
                            .font(.body)
                            .lineSpacing(4)
                            .foregroundColor(.secondary)
                    }
                    
                    // Specialties Chips
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Specialties")
                            .font(.headline)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(guide.specialties, id: \.self) { specialty in
                                Text(specialty)
                                    .font(.subheadline)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    
                    // Interaction Buttons
                    HStack(spacing: 16) {
                        Button(action: { /* Message action */ }) {
                            HStack {
                                Image(systemName: "message.fill")
                                Text("Message")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        
                        Button(action: { /* Book action */ }) {
                            HStack {
                                Image(systemName: "calendar.badge.plus")
                                Text("Book Now")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topTrailing) {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundColor(.white.opacity(0.8))
                    .padding()
            }
        }
    }
}

// Helper view for chips
struct FlowLayout<Content: View>: View {
    let spacing: CGFloat
    let content: () -> Content
    
    var body: some View {
        // Simple H-stack for now, can be expanded to a true wrapping flow layout later
        HStack(spacing: spacing) {
            content()
        }
    }
}
