import Foundation
import CoreLocation
import SwiftUI

// MARK: - Guide Model
/// Represents a local guide verified by the LocalLens platform.
struct Guide: Identifiable, Codable {
    let id: UUID
    let name: String
    let bio: String
    let languages: [String]
    let specialties: [String]
    let rating: Double
    let reviewCount: Int
    let verified: Bool
    let pricePerHour: Int      // in INR
    let licenseNumber: String  // trust signal: official guide license
    let city: String
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id, name, bio, languages, specialties, rating, reviewCount,
             verified, pricePerHour, licenseNumber, city, latitude, longitude
    }

    init(id: UUID = UUID(), name: String, bio: String, languages: [String],
         specialties: [String], rating: Double, reviewCount: Int, verified: Bool,
         pricePerHour: Int, licenseNumber: String, city: String,
         latitude: Double, longitude: Double) {
        self.id = id
        self.name = name
        self.bio = bio
        self.languages = languages
        self.specialties = specialties
        self.rating = rating
        self.reviewCount = reviewCount
        self.verified = verified
        self.pricePerHour = pricePerHour
        self.licenseNumber = licenseNumber
        self.city = city
        self.latitude = latitude
        self.longitude = longitude
    }

    // Computed property: category color for map pin
    var primaryCategoryColor: Color {
        Color.categoryColor(for: specialties.first ?? "")
    }
}

// MARK: - Guide Review
struct GuideReview: Identifiable {
    let id = UUID()
    let reviewerName: String
    let country: String
    let countryFlag: String
    let rating: Double
    let comment: String
    let date: String
}

// MARK: - Mock Data
extension Guide {
    static let mockGuides: [Guide] = [
        Guide(
            name: "Arjun Mehta",
            bio: "Born and raised in Old Delhi's bylanes, I grew up watching Mughal history come alive around me. I specialise in hidden culinary gems — the street vendors that don't appear on any tourist map — and in sharing what daily life has looked like in this city for 400 years.",
            languages: ["Hindi", "English", "Punjabi"],
            specialties: ["Food", "History"],
            rating: 4.8,
            reviewCount: 134,
            verified: true,
            pricePerHour: 800,
            licenseNumber: "DL-TG-2234",
            city: "Delhi",
            latitude: 28.6508,
            longitude: 77.2310
        ),
        Guide(
            name: "Priya Sharma",
            bio: "Art historian turned guide. I studied Jaipur's textile heritage at the University of Rajasthan and have spent 8 years documenting the craftsmanship of the pink city. I believe architecture isn't just about buildings — it's the story of the people who built and lived in them.",
            languages: ["Hindi", "English", "French"],
            specialties: ["Art", "Architecture"],
            rating: 4.9,
            reviewCount: 218,
            verified: true,
            pricePerHour: 950,
            licenseNumber: "RJ-TG-0891",
            city: "Jaipur",
            latitude: 26.9124,
            longitude: 75.7873
        ),
        Guide(
            name: "Rohan Nair",
            bio: "A fourth-generation Mumbaikar, I know this city's soul beyond the guidebooks. From the colonial architecture of Fort to the fishing villages of Versova, I connect visitors with the real Mumbai — the one that never makes it into the travel brochures.",
            languages: ["Hindi", "English", "Marathi"],
            specialties: ["Architecture", "History"],
            rating: 4.7,
            reviewCount: 89,
            verified: true,
            pricePerHour: 700,
            licenseNumber: "MH-TG-4412",
            city: "Mumbai",
            latitude: 18.9320,
            longitude: 72.8347
        ),
        Guide(
            name: "Ananya Das",
            bio: "I was ordained as a pujari's apprentice at 14, and have spent my adult life interpreting the spiritual landscape of Varanasi for international visitors. I guide with deep respect for the sacred nature of this city, and I always ask permission before entering private rituals.",
            languages: ["Hindi", "English", "German", "Bengali"],
            specialties: ["Spiritual", "History"],
            rating: 4.95,
            reviewCount: 312,
            verified: true,
            pricePerHour: 850,
            licenseNumber: "UP-TG-0067",
            city: "Varanasi",
            latitude: 25.3176,
            longitude: 82.9739
        )
    ]
}

// MARK: - Mock Reviews
extension Guide {
    /// Returns mock reviews for any guide. In a real app, this would be per-guide.
    static func mockReviews(for guide: Guide) -> [GuideReview] {
        switch guide.name {
        case "Arjun Mehta":
            return [
                GuideReview(reviewerName: "Emma Fischer", country: "Germany", countryFlag: "🇩🇪", rating: 5.0,
                            comment: "Arjun took us down alleys I would never have found alone. The food was extraordinary and he made us feel completely safe the whole time.",
                            date: "Jan 2026"),
                GuideReview(reviewerName: "Takeshi Mori", country: "Japan", countryFlag: "🇯🇵", rating: 4.8,
                            comment: "Excellent depth of historical knowledge. He explained the Mughal period in a way that finally made it click for me.",
                            date: "Dec 2025"),
                GuideReview(reviewerName: "Sarah Mitchell", country: "Australia", countryFlag: "🇦🇺", rating: 4.7,
                            comment: "Patient, funny, incredibly knowledgeable. Would book again without hesitation.",
                            date: "Nov 2025")
            ]
        case "Priya Sharma":
            return [
                GuideReview(reviewerName: "Claire Dubois", country: "France", countryFlag: "🇫🇷", rating: 5.0,
                            comment: "A genuinely brilliant art historian. Priya's insight into the block printing tradition was the highlight of my entire India trip.",
                            date: "Feb 2026"),
                GuideReview(reviewerName: "Marco Rossi", country: "Italy", countryFlag: "🇮🇹", rating: 5.0,
                            comment: "As an architect myself, I was blown away by her knowledge of Rajput spatial design. Superb.",
                            date: "Jan 2026"),
                GuideReview(reviewerName: "Aiko Tanaka", country: "Japan", countryFlag: "🇯🇵", rating: 4.8,
                            comment: "We spent 6 hours together and it felt like 6 minutes. The textile museum visit she arranged was exclusive and unforgettable.",
                            date: "Dec 2025")
            ]
        case "Rohan Nair":
            return [
                GuideReview(reviewerName: "James O'Brien", country: "Ireland", countryFlag: "🇮🇪", rating: 4.8,
                            comment: "Rohan knows every corner of this mad, brilliant city. Took us to a 100-year-old Irani café that I'm still thinking about.",
                            date: "Jan 2026"),
                GuideReview(reviewerName: "Liu Yang", country: "China", countryFlag: "🇨🇳", rating: 4.7,
                            comment: "The Dharavi community tour was handled with complete respect and empathy. Rohan clearly cares deeply about the city.",
                            date: "Feb 2026")
            ]
        default: // Ananya Das
            return [
                GuideReview(reviewerName: "Brother Thomas", country: "United States", countryFlag: "🇺🇸", rating: 5.0,
                            comment: "The most profound experience of my life. Ananya guided us through the Ganga Aarti with such reverence and knowledge.",
                            date: "Feb 2026"),
                GuideReview(reviewerName: "Amelia Johansson", country: "Sweden", countryFlag: "🇸🇪", rating: 5.0,
                            comment: "I was nervous about visiting such a sacred place as an outsider. Ananya made me feel respected and welcome throughout.",
                            date: "Jan 2026"),
                GuideReview(reviewerName: "Rajesh Kumar", country: "Singapore", countryFlag: "🇸🇬", rating: 4.9,
                            comment: "Even as someone of Indian heritage, this tour opened my eyes. Ananya's depth of knowledge is extraordinary.",
                            date: "Dec 2025")
            ]
        }
    }
}
