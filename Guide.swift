import Foundation
import CoreLocation

/// Represents a local guide in the LocalLens platform.
struct Guide: Identifiable, Codable {
    let id: UUID
    let name: String
    let bio: String
    let languages: [String]
    let specialties: [String] // e.g., "Street Food", "History", "Architecture"
    let rating: Double
    let verified: Bool
    let coordinate: CLLocationCoordinate2D
    
    // CodingKeys needed because CLLocationCoordinate2D doesn't conform to Codable by default
    enum CodingKeys: String, CodingKey {
        case id, name, bio, languages, specialties, rating, verified, latitude, longitude
    }
    
    init(id: UUID = UUID(), name: String, bio: String, languages: [String], specialties: [String], rating: Double, verified: Bool, coordinate: CLLocationCoordinate2D) {
        self.id = id
        self.name = name
        self.bio = bio
        self.languages = languages
        self.specialties = specialties
        self.rating = rating
        self.verified = verified
        self.coordinate = coordinate
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        bio = try container.decode(String.self, forKey: .bio)
        languages = try container.decode([String].self, forKey: .languages)
        specialties = try container.decode([String].self, forKey: .specialties)
        rating = try container.decode(Double.self, forKey: .rating)
        verified = try container.decode(Bool.self, forKey: .verified)
        let latitude = try container.decode(Double.self, forKey: .latitude)
        let longitude = try container.decode(Double.self, forKey: .longitude)
        coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(bio, forKey: .bio)
        try container.encode(languages, forKey: .languages)
        try container.encode(specialties, forKey: .specialties)
        try container.encode(rating, forKey: .rating)
        try container.encode(verified, forKey: .verified)
        try container.encode(coordinate.latitude, forKey: .latitude)
        try container.encode(coordinate.longitude, forKey: .longitude)
    }
}

extension Guide {
    static let mockGuides = [
        Guide(name: "Arjun Mehta",
              bio: "Born and raised in Old Delhi, I specialize in hidden culinary gems and Mughal history.",
              languages: ["Hindi", "English", "Punjabi"],
              specialties: ["Street Food", "History"],
              rating: 4.8,
              verified: true,
              coordinate: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090)),
        Guide(name: "Priya Sharma",
              bio: "Art historian with a passion for Jaipur's textile heritage and pink city architecture.",
              languages: ["Hindi", "English", "French"],
              specialties: ["Architecture", "Arts & Crafts"],
              rating: 4.9,
              verified: true,
              coordinate: CLLocationCoordinate2D(latitude: 26.9124, longitude: 75.7873))
    ]
}
