import SwiftUI

// MARK: - Messages List (Tourist side)
struct MessagesView: View {
    @State private var conversations = Conversation.mockConversations

    var body: some View {
        NavigationView {
            Group {
                if conversations.isEmpty {
                    emptyState
                } else {
                    conversationList
                }
            }
            .background(Theme.background)
            .navigationTitle("Messages")
        }
    }

    // MARK: - List
    var conversationList: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach($conversations) { $convo in
                    NavigationLink {
                        ConversationView(conversation: $convo, isGuide: false)
                    } label: {
                        ConversationRow(conversation: convo)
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
    }

    // MARK: - Empty State
    var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 52))
                .foregroundColor(.secondary.opacity(0.35))
            Text("No messages yet")
                .font(.system(size: 18, weight: .semibold))
            Text("Book a guide to start a conversation.\nThey'll reach out to confirm your experience.")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .padding(.top, 80)
    }
}

// MARK: - Conversation Row
struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(spacing: 14) {
            // Guide avatar
            ZStack(alignment: .bottomTrailing) {
                ZStack {
                    Circle()
                        .fill(conversation.guide.primaryCategoryColor.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: "person.fill")
                        .font(.system(size: 22))
                        .foregroundColor(conversation.guide.primaryCategoryColor)
                }
                if conversation.guide.verified {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.success)
                        .background(Circle().fill(Theme.background).frame(width: 16, height: 16))
                }
            }

            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(conversation.guide.name)
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text(conversation.lastTimestamp)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Text(conversation.lastPreview)
                    .font(.system(size: 13))
                    .foregroundColor(conversation.hasUnread ? .primary : .secondary)
                    .fontWeight(conversation.hasUnread ? .medium : .regular)
                    .lineLimit(1)
                Text(conversation.guide.city)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }

            // Unread dot
            if conversation.hasUnread {
                Circle()
                    .fill(Theme.primary)
                    .frame(width: 8, height: 8)
            }
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(conversation.hasUnread ? Theme.primary.opacity(0.20) : Color.clear, lineWidth: 1)
        )
    }
}
