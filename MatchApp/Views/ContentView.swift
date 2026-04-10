//
//  ContentView.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//

import SwiftUI

struct ContentView: View {

    // MARK: - State

    @State private var selectedTab: DrawerTab = .allMatches
    @State private var isDrawerOpen: Bool = false
    @ObservedObject var db = DatabaseManager.shared

    // Drawer width constant (like Gmail ~75% of screen)
    private let drawerWidth: CGFloat = UIScreen.main.bounds.width * 0.78

    var body: some View {
        ZStack(alignment: .leading) {

            // MARK: Main Content
            mainContent
                .offset(x: isDrawerOpen ? drawerWidth : 0)
                .animation(.easeInOut(duration: 0.3), value: isDrawerOpen)

            // MARK: Scrim Overlay (dim background when drawer open)
            if isDrawerOpen {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .offset(x: drawerWidth)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isDrawerOpen = false
                        }
                    }
                    .transition(.opacity)
            }

            // MARK: Drawer Panel
            DrawerView(
                selectedTab: $selectedTab,
                isDrawerOpen: $isDrawerOpen,
                db: db
            )
            .frame(width: drawerWidth)
            .offset(x: isDrawerOpen ? 0 : -drawerWidth)
            .animation(.easeInOut(duration: 0.3), value: isDrawerOpen)
            .shadow(color: .black.opacity(0.18), radius: 12, x: 4, y: 0)
            .ignoresSafeArea()
        }
        // Edge swipe gesture to open drawer
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.startLocation.x < 24 && value.translation.width > 80 {
                        withAnimation(.easeInOut(duration: 0.3)) { isDrawerOpen = true }
                    } else if value.translation.width < -80 {
                        withAnimation(.easeInOut(duration: 0.3)) { isDrawerOpen = false }
                    }
                }
        )
    }

    // MARK: - Main Content (toolbar + fragment)

    private var mainContent: some View {
        NavigationView {
            Group {
                switch selectedTab {
                case .allMatches:
                    AllMatchesView(db: db)
                case .savedMatches:
                    SavedMatchesView(db: db)
                }
            }
            .navigationTitle(selectedTab.title)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isDrawerOpen.toggle()
                        }
                    }) {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.primary)
                    }
                }

                if selectedTab == .allMatches && !db.savedIDs.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Text("\(db.savedIDs.count) saved")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

#Preview {
    ContentView()
}
