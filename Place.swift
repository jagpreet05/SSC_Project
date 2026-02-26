import Foundation
import CoreLocation
import SwiftUI

// MARK: - Place Category
enum PlaceCategory: String, CaseIterable, Codable {
    case temple      = "Temple"
    case market      = "Market"
    case monument    = "Monument"
    case museum      = "Museum"
    case park        = "Park"
    case beach       = "Beach"
    case palace      = "Palace"

    var icon: String {
        switch self {
        case .temple:   return "sparkles"
        case .market:   return "bag.fill"
        case .monument: return "building.columns.fill"
        case .museum:   return "photo.artframe"
        case .park:     return "leaf.fill"
        case .beach:    return "water.waves"
        case .palace:   return "crown.fill"
        }
    }

    var color: Color {
        switch self {
        case .temple:   return Color(red: 0.18, green: 0.62, blue: 0.62)  // teal
        case .market:   return Color(red: 0.96, green: 0.62, blue: 0.18)  // amber
        case .monument: return Color(red: 0.25, green: 0.20, blue: 0.65)  // indigo
        case .museum:   return Color(red: 0.72, green: 0.23, blue: 0.73)  // purple
        case .park:     return Color(red: 0.22, green: 0.63, blue: 0.36)  // green
        case .beach:    return Color(red: 0.18, green: 0.50, blue: 0.80)  // blue
        case .palace:   return Color(red: 0.82, green: 0.40, blue: 0.18)  // burnt orange
        }
    }
}

// MARK: - Place Collection (editorial groupings for Discover tab)
enum PlaceCollection: String, CaseIterable {
    case all           = "All"
    case sacredSites   = "Sacred Sites"
    case streetFood    = "Street Food"
    case royalPalaces  = "Royal Palaces"
    case hiddenGems    = "Hidden Gems"

    var icon: String {
        switch self {
        case .all:          return "square.grid.2x2.fill"
        case .sacredSites:  return "sparkles"
        case .streetFood:   return "fork.knife"
        case .royalPalaces: return "crown.fill"
        case .hiddenGems:   return "eye.fill"
        }
    }
}

// MARK: - Place Model
struct Place: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let category: PlaceCategory
    let collections: [String]   // which PlaceCollection.rawValues this belongs to
    let city: String
    let rating: Double
    let reviewCount: Int
    let entryFee: Int           // INR; 0 = free
    let openingHours: String
    let bestTimeToVisit: String
    let tips: [String]
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var isFree: Bool { entryFee == 0 }

    init(id: UUID = UUID(), name: String, description: String, category: PlaceCategory,
         collections: [String], city: String, rating: Double, reviewCount: Int,
         entryFee: Int, openingHours: String, bestTimeToVisit: String,
         tips: [String], latitude: Double, longitude: Double) {
        self.id = id; self.name = name; self.description = description
        self.category = category; self.collections = collections; self.city = city
        self.rating = rating; self.reviewCount = reviewCount; self.entryFee = entryFee
        self.openingHours = openingHours; self.bestTimeToVisit = bestTimeToVisit
        self.tips = tips; self.latitude = latitude; self.longitude = longitude
    }
}

// MARK: - Mock Data
extension Place {
    static let mockPlaces: [Place] = [

        Place(name: "Jama Masjid",
              description: "Commissioned by Mughal emperor Shah Jahan in 1644, this is India's largest mosque. The courtyard can hold over 25,000 worshippers and offers one of Old Delhi's most breathtaking panoramas from its minarets.",
              category: .temple,
              collections: ["Sacred Sites", "Hidden Gems"],
              city: "Delhi",
              rating: 4.7, reviewCount: 4821,
              entryFee: 0,
              openingHours: "7:00 AM – 12:00 PM, 1:30 PM – 6:30 PM",
              bestTimeToVisit: "Early morning (7–9 AM) — before tour groups arrive",
              tips: [
                  "Women must cover their heads; scarves are available at the entrance gates.",
                  "Non-Muslims can enter all areas except during prayer times.",
                  "Climb the South Minaret for a panoramic view of Old Delhi (small fee).",
                  "Remove footwear before entering — shoe storage is free."
              ],
              latitude: 28.6507, longitude: 77.2334),

        Place(name: "Chandni Chowk",
              description: "One of the oldest and busiest markets in India, built in the 17th century as the commercial heart of Mughal Delhi. Its lanes divide by trade — electronics, spices, silver, books, wedding goods — each unchanged for generations.",
              category: .market,
              collections: ["Street Food", "Hidden Gems"],
              city: "Delhi",
              rating: 4.5, reviewCount: 6210,
              entryFee: 0,
              openingHours: "9:00 AM – 8:00 PM (closed Sundays for most shops)",
              bestTimeToVisit: "10 AM – 1 PM on weekdays to avoid peak crowds",
              tips: [
                  "Wear comfortable shoes — you will walk on uneven cobblestone lanes.",
                  "Paranthe Wali Gali is the dedicated food lane; go hungry.",
                  "Bargain respectfully — most listed prices have 20-30% negotiation room.",
                  "Watch your belongings carefully in the densest sections."
              ],
              latitude: 28.6561, longitude: 77.2303),

        Place(name: "Hawa Mahal",
              description: "The Palace of Winds, built in 1799 by Maharaja Sawai Pratap Singh. Its 953 latticed sandstone windows were designed so royal women could observe street festivities unseen. No other facade quite like it exists anywhere in the world.",
              category: .palace,
              collections: ["Royal Palaces"],
              city: "Jaipur",
              rating: 4.6, reviewCount: 8934,
              entryFee: 50,
              openingHours: "9:00 AM – 5:00 PM (all days)",
              bestTimeToVisit: "Sunrise — the pink sandstone glows at dawn",
              tips: [
                  "The best view is from outside, across the street — the full facade is only visible from street level.",
                  "Combine this with City Palace and Jantar Mantar in a single morning walk.",
                  "Carry water — the interior chambers can be warm with limited shade.",
                  "Photography from the upper levels gives excellent city views."
              ],
              latitude: 26.9239, longitude: 75.8267),

        Place(name: "Dasaswamedh Ghat",
              description: "The most sacred ghat in Varanasi, where the Ganga Aarti ceremony has taken place every single evening without interruption for centuries. Seven priests perform the ritual with fire, incense, and bells as thousands watch from the riverbank and boats.",
              category: .temple,
              collections: ["Sacred Sites"],
              city: "Varanasi",
              rating: 4.9, reviewCount: 12043,
              entryFee: 0,
              openingHours: "Open all day; Aarti at sunrise (~5:30 AM) and sunset (~6:30 PM)",
              bestTimeToVisit: "Sunset Aarti (arrive 40 minutes early for a riverside spot)",
              tips: [
                  "Book a boat in advance for the sunset Aarti — the view from the river is extraordinary.",
                  "Dress modestly and remove footwear on the ghat steps.",
                  "Photography is permitted but ask before photographing individuals at prayer.",
                  "Avoid touching any ritual items or offerings."
              ],
              latitude: 25.3078, longitude: 83.0109),

        Place(name: "Gateway of India",
              description: "Completed in 1924 to commemorate the visit of King George V, this Indo-Saracenic arch became the symbol of Mumbai's colonial era — and then the site from which the last British troops departed India in 1948, marking independence.",
              category: .monument,
              collections: ["Royal Palaces", "Hidden Gems"],
              city: "Mumbai",
              rating: 4.4, reviewCount: 15600,
              entryFee: 0,
              openingHours: "Open 24 hours",
              bestTimeToVisit: "Early morning (7–9 AM) or after 8 PM to avoid day-trip crowds",
              tips: [
                  "Take a ferry from here to Elephanta Caves — a UNESCO World Heritage site 1 hour away.",
                  "The Taj Mahal Palace Hotel behind you is worth walking through the lobby.",
                  "Street food vendors on the waterfront are generally reliable.",
                  "Evening light from the sea makes for excellent photographs."
              ],
              latitude: 18.9219, longitude: 72.8347),

        Place(name: "Amber Fort",
              description: "A stunning Rajput fortress overlooking Maota Lake, with palaces, temples, and gardens spread across four interconnected courtyards. The Sheesh Mahal (Mirror Palace) inside is one of the most intricate examples of decorative inlay work in the world.",
              category: .monument,
              collections: ["Royal Palaces", "Sacred Sites"],
              city: "Jaipur",
              rating: 4.8, reviewCount: 9872,
              entryFee: 100,
              openingHours: "8:00 AM – 5:30 PM (all days)",
              bestTimeToVisit: "8–10 AM — before tour buses arrive and before the afternoon heat",
              tips: [
                  "Hire a local guide inside the fort — the history of each courtyard is not obvious from plaques alone.",
                  "The light-and-sound show in the evenings is well produced.",
                  "The jeep ride up is comfortable; walking is possible but steep in summer.",
                  "The view of the fort from the road below at sunset is excellent for photography."
              ],
              latitude: 26.9855, longitude: 75.8513)
    ]

    /// Returns places for a given city
    static func places(for city: String) -> [Place] {
        mockPlaces.filter { $0.city == city }
    }

    /// Returns places matching a collection
    static func places(in collection: PlaceCollection) -> [Place] {
        if collection == .all { return mockPlaces }
        return mockPlaces.filter { $0.collections.contains(collection.rawValue) }
    }
}
