import Foundation
import SwiftUI

// MARK: - Message
struct Message: Identifiable {
    let id = UUID()
    let text: String
    let timestamp: Date
    let isFromGuide: Bool   // true = guide sent it; false = tourist sent it

    var timeLabel: String {
        let diff = Date().timeIntervalSince(timestamp)
        switch diff {
        case ..<60:          return "Just now"
        case ..<3600:        return "\(Int(diff / 60))m ago"
        case ..<86400:       return "\(Int(diff / 3600))h ago"
        default:
            let f = DateFormatter(); f.dateFormat = "d MMM"
            return f.string(from: timestamp)
        }
    }
}

// MARK: - Conversation
struct Conversation: Identifiable {
    let id = UUID()
    let guide: Guide
    var messages: [Message]
    var hasUnread: Bool

    var lastMessage: Message? { messages.last }

    var lastTimestamp: String { lastMessage?.timeLabel ?? "" }
    var lastPreview: String   { lastMessage?.text ?? "" }
}

// MARK: - Mock Data
extension Conversation {
    static let mockConversations: [Conversation] = [
        Conversation(
            guide: Guide.mockGuides[0],        // Arjun Mehta – Delhi
            messages: [
                Message(text: "Hello! I saw you're interested in the Old Delhi Food Walk. Happy to answer any questions.", timestamp: Date().addingTimeInterval(-7200), isFromGuide: true),
                Message(text: "Yes! I'm arriving on 5th March. Is the walk suitable for first-timers?", timestamp: Date().addingTimeInterval(-6800), isFromGuide: false),
                Message(text: "Absolutely — it's designed for first-timers. We move at a relaxed pace and I explain the cultural context at every stop.", timestamp: Date().addingTimeInterval(-6600), isFromGuide: true),
                Message(text: "That sounds perfect. What time does it usually start?", timestamp: Date().addingTimeInterval(-6400), isFromGuide: false),
                Message(text: "I recommend 8 AM — the lanes are cooler and the morning street food is at its freshest. Shall I pencil you in?", timestamp: Date().addingTimeInterval(-300), isFromGuide: true),
            ],
            hasUnread: true
        ),
        Conversation(
            guide: Guide.mockGuides[1],        // Priya Sharma – Jaipur
            messages: [
                Message(text: "Namaste! Looking forward to showing you the Pink City. Do you have any mobility considerations I should know about?", timestamp: Date().addingTimeInterval(-86400), isFromGuide: true),
                Message(text: "No special needs, but I'd love to spend extra time at Amber Fort if possible.", timestamp: Date().addingTimeInterval(-82000), isFromGuide: false),
                Message(text: "Of course! I always build in extra time there — the Sheesh Mahal alone deserves 30 minutes. See you soon!", timestamp: Date().addingTimeInterval(-80000), isFromGuide: true),
            ],
            hasUnread: false
        )
    ]
}
