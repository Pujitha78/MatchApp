//
//  Venue.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//

// Venue.swift
import Foundation

// MARK: - API Response Models

struct FoursquareResponse: Codable {
    let response: VenueResponse
}

struct VenueResponse: Codable {
    let venues: [Venue]
}

struct Venue: Codable, Identifiable {
    let id: String
    let name: String
    let location: VenueLocation
    let categories: [VenueCategory]

    var primaryCategory: String {
        categories.first?.name ?? "Venue"
    }

    var displayAddress: String {
        location.formattedAddress?.joined(separator: ", ") ?? "No address"
    }
}

struct VenueLocation: Codable {
    let address: String?
    let city: String?
    let state: String?
    let country: String?
    let formattedAddress: [String]?
    let distance: Int?
}

struct VenueCategory: Codable {
    let id: String
    let name: String
    let icon: CategoryIcon
}

struct CategoryIcon: Codable {
    let prefix: String
    let suffix: String
}

// MARK: - Saved Match (CoreData / SQLite model)

struct SavedMatch: Identifiable {
    let id: String
    let name: String
    let address: String
    let category: String
}
