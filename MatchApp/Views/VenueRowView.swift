//
//  VenueRowView.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//

// VenueRowView.swift
import SwiftUI

struct VenueRowView: View {
    let venue: Venue
    @ObservedObject var db = DatabaseManager.shared

    var isSaved: Bool { db.isSaved(id: venue.id) }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {

            // Category Icon
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: iconName(for: venue.primaryCategory))
                    .foregroundColor(.blue)
                    .font(.system(size: 18, weight: .medium))
            }

            // Venue Info
            VStack(alignment: .leading, spacing: 4) {
                Text(venue.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)

                Text(venue.primaryCategory)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.blue)

                Text(venue.displayAddress)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(2)

                if let distance = venue.location.distance {
                    Text("\(distance)m away")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // Star Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    db.toggle(venue: venue)
                }
            }) {
                Image(systemName: isSaved ? "star.fill" : "star")
                    .font(.system(size: 20))
                    .foregroundColor(isSaved ? .yellow : .gray)
                    .scaleEffect(isSaved ? 1.2 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSaved)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(Color(.systemBackground))
    }

    private func iconName(for category: String) -> String {
        let lower = category.lowercased()
        if lower.contains("food") || lower.contains("restaurant") || lower.contains("cafe") {
            return "fork.knife"
        } else if lower.contains("shop") || lower.contains("store") {
            return "bag.fill"
        } else if lower.contains("park") || lower.contains("outdoor") {
            return "leaf.fill"
        } else if lower.contains("hotel") || lower.contains("lodging") {
            return "bed.double.fill"
        } else if lower.contains("gym") || lower.contains("sport") {
            return "figure.run"
        } else if lower.contains("bar") || lower.contains("night") {
            return "wineglass.fill"
        } else {
            return "mappin.circle.fill"
        }
    }
}

// MARK: - Saved Match Row View

struct SavedMatchRowView: View {
    let match: SavedMatch
    @ObservedObject var db = DatabaseManager.shared

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.yellow.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.system(size: 18))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(match.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)

                Text(match.category)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.yellow)

                Text(match.address)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            // Remove star (tap to unsave)
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    db.delete(id: match.id)
                }
            }) {
                Image(systemName: "star.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.yellow)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(Color(.systemBackground))
    }
}

#Preview {
    VenueRowView(
        venue: Venue(
            id: "1",
            name: "Starbucks Coffee",
            location: VenueLocation(
                address: "123 Main Street",
                city: "New York",
                state: "NY",
                country: "USA",
                formattedAddress: ["123 Main Street", "New York, NY"],
                distance: 120
            ),
            categories: [
                VenueCategory(
                    id: "c1",
                    name: "Cafe",
                    icon: CategoryIcon(
                        prefix: "https://example.com/",
                        suffix: ".png"
                    )
                )
            ]
        )
    )
}
