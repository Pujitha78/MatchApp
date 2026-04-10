//
//  AllMatchesView.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//

// AllMatchesView.swift
import SwiftUI

struct AllMatchesView: View {
    @StateObject private var api = VenueAPIService()
    @ObservedObject var db = DatabaseManager.shared

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if api.isLoading {
                loadingView
            } else if let error = api.errorMessage {
                errorView(message: error)
            } else if api.venues.isEmpty {
                emptyView
            } else {
                matchList
            }
        }
        .onAppear { api.fetchVenues() }
    }

    // MARK: - Match List

    private var matchList: some View {
        List {
            ForEach(api.venues) { venue in
                VenueRowView(venue: venue, db: db)
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    .padding(.vertical, 1)
            }
        }
        .listStyle(.plain)
        .refreshable { api.fetchVenues() }
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.4)
                .tint(.blue)
            Text("Fetching matches nearby...")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Error View

    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundColor(.red.opacity(0.7))
            Text("Failed to load matches")
                .font(.system(size: 17, weight: .semibold))
            Text(message)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button("Retry") { api.fetchVenues() }
                .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "map.circle")
                .font(.system(size: 52))
                .foregroundColor(.blue.opacity(0.5))
            Text("No matches found")
                .font(.system(size: 17, weight: .semibold))
        }
    }
}

#Preview {
    AllMatchesView()
}
