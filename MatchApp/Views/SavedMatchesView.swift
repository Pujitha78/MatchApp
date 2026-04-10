//
//  SavedMatchesView.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//

// SavedMatchesView.swift
import SwiftUI

struct SavedMatchesView: View {
    @ObservedObject var db = DatabaseManager.shared
    @State private var savedMatches: [SavedMatch] = []

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if savedMatches.isEmpty {
                emptyView
            } else {
                savedList
            }
        }
        .onAppear { reload() }
        .onChange(of: db.savedIDs) { _ in reload() }
    }

    // MARK: - Saved List

    private var savedList: some View {
        List {
            Section {
                ForEach(savedMatches) { match in
                    SavedMatchRowView(match: match, db: db)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .padding(.vertical, 1)
                }
                .onDelete { indexSet in
                    indexSet.forEach { db.delete(id: savedMatches[$0].id) }
                }
            } header: {
                Text("\(savedMatches.count) Saved \(savedMatches.count == 1 ? "Match" : "Matches")")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .padding(.horizontal, 16)
            }
        }
        .listStyle(.plain)
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.12))
                    .frame(width: 90, height: 90)
                Image(systemName: "star.slash")
                    .font(.system(size: 40))
                    .foregroundColor(.yellow.opacity(0.6))
            }

            VStack(spacing: 8) {
                Text("No Saved Matches")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)

                Text("Tap the ☆ star on any match\nto save it here.")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func reload() {
        savedMatches = db.fetchAll()
    }
}

#Preview {
    SavedMatchesView()
}
