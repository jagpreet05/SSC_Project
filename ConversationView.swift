import SwiftUI

// MARK: - Shared Chat UI (used by both tourist and guide)
struct ConversationView: View {
    @Binding var conversation: Conversation
    let isGuide: Bool                      // determines bubble alignment + send attribution

    @State private var newMessage = ""
    @State private var scrollProxy: ScrollViewProxy? = nil

    private var otherName: String {
        isGuide ? "Tourist" : conversation.guide.name.components(separatedBy: " ").first ?? conversation.guide.name
    }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: Chat Header
            chatHeader

            Divider()

            // MARK: Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(conversation.messages) { message in
                            MessageBubble(message: message, isGuide: isGuide)
                                .id(message.id)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .onAppear {
                    scrollProxy = proxy
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: conversation.messages.count) { _ in
                    scrollToBottom(proxy: proxy)
                }
            }

            Divider()

            // MARK: Input Bar
            inputBar
        }
        .background(Theme.background)
        .navigationBarHidden(false)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    Text(isGuide ? "Tourist" : conversation.guide.name)
                        .font(.system(size: 15, weight: .semibold))
                    if !isGuide && conversation.guide.verified {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 10))
                                .foregroundColor(Theme.success)
                            Text("Verified Guide · \(conversation.guide.city)")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            if !isGuide {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        GuideDetailView(guide: conversation.guide)
                    } label: {
                        Text("Profile")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Theme.primary)
                    }
                }
            }
        }
    }

    // MARK: - Chat Header (avatar + status)
    var chatHeader: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(conversation.guide.primaryCategoryColor.opacity(0.15))
                    .frame(width: 42, height: 42)
                Image(systemName: isGuide ? "person.2.fill" : "person.fill")
                    .font(.system(size: 18))
                    .foregroundColor(conversation.guide.primaryCategoryColor)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(isGuide ? "Jagpreet Singh" : conversation.guide.name)
                        .font(.system(size: 14, weight: .semibold))
                    if conversation.guide.verified && !isGuide {
                        VerifiedBadge()
                    }
                }
                HStack(spacing: 4) {
                    Circle().fill(Theme.success).frame(width: 6, height: 6)
                    Text("Active now")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.surface)
    }

    // MARK: - Input Bar
    var inputBar: some View {
        HStack(spacing: 12) {
            TextField("Type a message…", text: $newMessage, axis: .vertical)
                .font(.system(size: 15))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Theme.surface)
                .cornerRadius(22)
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Theme.primary.opacity(newMessage.isEmpty ? 0.12 : 0.35), lineWidth: 1)
                )
                .lineLimit(4)

            Button(action: sendMessage) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 34))
                    .foregroundColor(newMessage.trimmingCharacters(in: .whitespaces).isEmpty
                                     ? Color.secondary.opacity(0.3) : Theme.primary)
            }
            .disabled(newMessage.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Theme.background)
    }

    // MARK: - Helpers
    func sendMessage() {
        let trimmed = newMessage.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let msg = Message(text: trimmed, timestamp: Date(), isFromGuide: isGuide)
        conversation.messages.append(msg)
        newMessage = ""
    }

    func scrollToBottom(proxy: ScrollViewProxy) {
        if let last = conversation.messages.last {
            withAnimation(.easeOut(duration: 0.25)) {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: Message
    let isGuide: Bool

    // If I am a guide, guide messages are "mine" (right); tourist messages are "theirs" (left)
    // If I am a tourist, tourist messages are "mine" (right); guide messages are "theirs" (left)
    private var isMine: Bool {
        isGuide ? message.isFromGuide : !message.isFromGuide
    }

    var body: some View {
        HStack {
            if isMine { Spacer(minLength: 56) }

            VStack(alignment: isMine ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundColor(isMine ? .white : .primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        isMine
                            ? (isGuide ? Theme.teal : Theme.primary)  // Guide sends in teal, tourist in indigo
                            : Theme.surface
                    )
                    .cornerRadius(18, corners: isMine
                                  ? [.topLeft, .topRight, .bottomLeft]
                                  : [.topLeft, .topRight, .bottomRight])
                    .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)

                Text(message.timeLabel)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
            }

            if !isMine { Spacer(minLength: 56) }
        }
    }
}
