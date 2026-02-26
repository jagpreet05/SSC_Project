import Foundation
import SwiftUI

// MARK: - Trip Status
enum TripStatus: String, Codable {
    case upcoming   = "Upcoming"
    case completed  = "Completed"
    case cancelled  = "Cancelled"

    var color: Color {
        switch self {
        case .upcoming:  return Color(red: 0.25, green: 0.20, blue: 0.65)  // indigo
        case .completed: return Color(red: 0.17, green: 0.73, blue: 0.47)  // green
        case .cancelled: return .secondary
        }
    }

    var icon: String {
        switch self {
        case .upcoming:  return "calendar.badge.clock"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle.fill"
        }
    }
}

// MARK: - Trip Plan Model
struct TripPlan: Identifiable, Codable {
    let id: UUID
    let title: String           // experience title
    let guideName: String
    let city: String
    let scheduledDate: Date
    let status: TripStatus
    let priceTotal: Int         // in INR
    let experienceCategory: String

    init(id: UUID = UUID(), title: String, guideName: String, city: String,
         scheduledDate: Date, status: TripStatus, priceTotal: Int,
         experienceCategory: String) {
        self.id = id
        self.title = title
        self.guideName = guideName
        self.city = city
        self.scheduledDate = scheduledDate
        self.status = status
        self.priceTotal = priceTotal
        self.experienceCategory = experienceCategory
    }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f.string(from: scheduledDate)
    }
}

// MARK: - Mock Data
extension TripPlan {
    static let mockTrips: [TripPlan] = [
        // Demo trip — 8 minutes from now, triggers the Guide Live Location banner
        TripPlan(
            title: "Old Delhi Food Walk",
            guideName: "Arjun Mehta",
            city: "Delhi",
            scheduledDate: Date().addingTimeInterval(8 * 60),   // 8 min from now
            status: .upcoming,
            priceTotal: 1200,
            experienceCategory: "Food"
        ),
        TripPlan(
            title: "Pink City Heritage Trail",
            guideName: "Priya Sharma",
            city: "Jaipur",
            scheduledDate: Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date(),
            status: .completed,
            priceTotal: 1600,
            experienceCategory: "Heritage"
        ),
        TripPlan(
            title: "Varanasi Ghat Sunrise",
            guideName: "Ananya Das",
            city: "Varanasi",
            scheduledDate: Calendar.current.date(byAdding: .day, value: -45, to: Date()) ?? Date(),
            status: .completed,
            priceTotal: 1400,
            experienceCategory: "Spiritual"
        )
    ]
}
