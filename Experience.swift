import Foundation
import CoreLocation
import SwiftUI

// MARK: - Experience Category
enum ExperienceCategory: String, CaseIterable, Codable {
    case food       = "Food"
    case heritage   = "Heritage"
    case art        = "Art"
    case spiritual  = "Spiritual"
    case nature     = "Nature"

    var icon: String {
        switch self {
        case .food:      return "fork.knife"
        case .heritage:  return "building.columns.fill"
        case .art:       return "paintpalette.fill"
        case .spiritual: return "sparkles"
        case .nature:    return "leaf.fill"
        }
    }

    var color: Color {
        switch self {
        case .food:      return Color(red: 0.96, green: 0.62, blue: 0.18)  // warm amber
        case .heritage:  return Color(red: 0.25, green: 0.20, blue: 0.65)  // indigo
        case .art:       return Color(red: 0.72, green: 0.23, blue: 0.73)  // purple
        case .spiritual: return Color(red: 0.18, green: 0.62, blue: 0.62)  // teal
        case .nature:    return Color(red: 0.22, green: 0.63, blue: 0.36)  // green
        }
    }
}

// MARK: - Experience Difficulty
enum ExperienceDifficulty: String, Codable {
    case easy     = "Easy"
    case moderate = "Moderate"
    case active   = "Active"

    var color: Color {
        switch self {
        case .easy:     return .green
        case .moderate: return Color(red: 0.96, green: 0.62, blue: 0.18)
        case .active:   return .red
        }
    }
}

// MARK: - Experience Stop
struct ExperienceStop: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let icon: String        // SF Symbol name
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    init(id: UUID = UUID(), name: String, description: String, icon: String,
         latitude: Double, longitude: Double) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.latitude = latitude
        self.longitude = longitude
    }
}

// MARK: - Experience Model
struct Experience: Identifiable, Codable {
    let id: UUID
    let title: String
    let subtitle: String
    let description: String
    let category: ExperienceCategory
    let difficulty: ExperienceDifficulty
    let durationMinutes: Int
    let pricePerPerson: Int   // in INR
    let city: String
    let stops: [ExperienceStop]
    let guideId: UUID

    var durationText: String {
        let hours = durationMinutes / 60
        let mins  = durationMinutes % 60
        if hours == 0 { return "\(mins) min" }
        if mins  == 0 { return "\(hours) hr" }
        return "\(hours) hr \(mins) min"
    }

    init(id: UUID = UUID(), title: String, subtitle: String, description: String,
         category: ExperienceCategory, difficulty: ExperienceDifficulty,
         durationMinutes: Int, pricePerPerson: Int, city: String,
         stops: [ExperienceStop], guideId: UUID) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.category = category
        self.difficulty = difficulty
        self.durationMinutes = durationMinutes
        self.pricePerPerson = pricePerPerson
        self.city = city
        self.stops = stops
        self.guideId = guideId
    }
}

// MARK: - Mock Data
extension Experience {
    static let mockExperiences: [Experience] = [

        // 1. Old Delhi Food Walk
        Experience(
            title: "Old Delhi Food Walk",
            subtitle: "Mughal Flavours & Hidden Kitchens",
            description: "Navigate the dense, aromatic lanes of Chandni Chowk with Arjun as your guide. You'll taste dishes that haven't changed in 200 years, meet the families behind legendary street stalls, and discover that Delhi's best food is almost always found behind an unmarked door.",
            category: .food,
            difficulty: .easy,
            durationMinutes: 180,
            pricePerPerson: 1200,
            city: "Delhi",
            stops: [
                ExperienceStop(name: "Paranthe Wali Gali",
                               description: "The alley of stuffed flatbreads — a 19th-century institution. Each shop has its own secret masala.",
                               icon: "flame.fill",
                               latitude: 28.6581, longitude: 77.2311),
                ExperienceStop(name: "Jama Masjid Courtyard",
                               description: "India's largest mosque doubles as a backdrop for the city's most famous kebab vendors at dusk.",
                               icon: "building.columns",
                               latitude: 28.6507, longitude: 77.2334),
                ExperienceStop(name: "Khari Baoli Spice Market",
                               description: "Asia's largest wholesale spice market. The colour and aroma are unlike anything else on earth.",
                               icon: "sparkles",
                               latitude: 28.6561, longitude: 77.2239),
                ExperienceStop(name: "Karim's Restaurant",
                               description: "Founded in 1913, a short walk from the Mughal court it once supplied. The nihari is non-negotiable.",
                               icon: "fork.knife",
                               latitude: 28.6498, longitude: 77.2347)
            ],
            guideId: Guide.mockGuides[0].id
        ),

        // 2. Jaipur Pink City Heritage Trail
        Experience(
            title: "Pink City Heritage Trail",
            subtitle: "Royal Architecture & Living Crafts",
            description: "Jaipur is a city built from a single royal decree in 1727. Priya leads you through its geometric grid of bazaars, into workshops where block printers still use centuries-old carved wooden blocks, and behind the sculpted façades that justified the UNESCO World Heritage designation.",
            category: .heritage,
            difficulty: .moderate,
            durationMinutes: 240,
            pricePerPerson: 1600,
            city: "Jaipur",
            stops: [
                ExperienceStop(name: "Hawa Mahal (Exterior)",
                               description: "953 latticed windows designed so veiled women could watch the city below unseen. Start here at golden hour.",
                               icon: "building.2.fill",
                               latitude: 26.9239, longitude: 75.8267),
                ExperienceStop(name: "Johari Bazaar",
                               description: "Jaipur's jewellery quarter. Priya introduces you to a third-generation gem cutter who explains the city's semi-precious stone trade.",
                               icon: "sparkle",
                               latitude: 26.9183, longitude: 75.8228),
                ExperienceStop(name: "Block Printing Workshop",
                               description: "Step into a working workshop. Try your hand at the 500-year-old craft on a piece of fabric you can take home.",
                               icon: "paintpalette.fill",
                               latitude: 26.9100, longitude: 75.8170),
                ExperienceStop(name: "City Palace (Outer Courts)",
                               description: "Still a working royal residence. The outer courts hold a remarkable textile museum rarely visited by tourists.",
                               icon: "building.columns.fill",
                               latitude: 26.9259, longitude: 75.8236)
            ],
            guideId: Guide.mockGuides[1].id
        ),

        // 3. Varanasi Ghat Sunrise
        Experience(
            title: "Varanasi Ghat Sunrise",
            subtitle: "A Morning on the Sacred River",
            description: "There is no experience in India quite like arriving at Assi Ghat before dawn. Ananya guides you through the morning rituals that have taken place here without interruption for 3,000 years — the bells, the prayers, the river light — with quiet explanation and absolute respect for what you're witnessing.",
            category: .spiritual,
            difficulty: .easy,
            durationMinutes: 210,
            pricePerPerson: 1400,
            city: "Varanasi",
            stops: [
                ExperienceStop(name: "Assi Ghat",
                               description: "Start point. The southernmost ghat, quieter than Dasaswamedh, and a favourite of scholars and sadhus.",
                               icon: "water.waves",
                               latitude: 25.2938, longitude: 82.9984),
                ExperienceStop(name: "Ganga Boat Crossing",
                               description: "A wooden rowboat takes you onto the river at first light. The view of the ghats from the water is transformative.",
                               icon: "ferry.fill",
                               latitude: 25.3057, longitude: 83.0066),
                ExperienceStop(name: "Dasaswamedh Ghat",
                               description: "The most sacred ghat. Morning prayers here have continued every single day for centuries.",
                               icon: "sparkles",
                               latitude: 25.3078, longitude: 83.0109),
                ExperienceStop(name: "Vishwanath Gali",
                               description: "The narrow lane leading to the Golden Temple. Ananya explains the significance of the offerings being carried.",
                               icon: "figure.walk",
                               latitude: 25.3106, longitude: 83.0106)
            ],
            guideId: Guide.mockGuides[3].id
        )
    ]
}
