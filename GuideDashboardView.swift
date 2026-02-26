import SwiftUI

// MARK: - Guide Dashboard Shell
/// Replaces ContentView for users who signed in as guides.
struct GuideDashboardView: View {
    @State private var conversations = Conversation.mockConversations

    var body: some View {
        TabView {
            GuideDashboardHomeView(conversations: $conversations)
                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }

            GuideMessagesView(conversations: $conversations)
                .tabItem { Label("Messages", systemImage: "bubble.left.and.bubble.right.fill") }

            GuideAvailabilityView()
                .tabItem { Label("Availability", systemImage: "calendar.badge.plus") }
        }
        .tint(Theme.teal)     // guide shell uses teal to visually distinguish from tourist indigo
    }
}

// MARK: - Guide Messages Tab
/// Thin wrapper so the guide passes isGuide: true into ConversationView.
struct GuideMessagesView: View {
    @Binding var conversations: [Conversation]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach($conversations) { $convo in
                        NavigationLink {
                            ConversationView(conversation: $convo, isGuide: true)
                        } label: {
                            GuideConversationRow(conversation: convo)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .simultaneousGesture(TapGesture().onEnded {
                            convo.hasUnread = false
                        })
                    }
                }
                .padding(.horizontal, Theme.padding)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(Theme.background)
            .navigationTitle("Messages")
        }
    }
}

// MARK: - Guide Conversation Row (tourist name + nationality as subtitle)
struct GuideConversationRow: View {
    let conversation: Conversation
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Theme.teal.opacity(0.12))
                    .frame(width: 50, height: 50)
                Image(systemName: "person.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.teal)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Tourist · \(conversation.guide.city)")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text(conversation.lastTimestamp)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Text(conversation.lastPreview)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            if conversation.hasUnread {
                Circle().fill(Theme.teal).frame(width: 8, height: 8)
            }
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.04), radius: 5, x: 0, y: 2)
    }
}
