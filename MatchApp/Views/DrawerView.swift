//
//  DrawerView.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//

// DrawerView.swift
import SwiftUI

enum DrawerTab: Int, CaseIterable {
    case allMatches
    case savedMatches

    var title: String {
        switch self {
        case .allMatches:   return "All Matches"
        case .savedMatches: return "Saved Matches"
        }
    }

    var icon: String {
        switch self {
        case .allMatches:   return "map.fill"
        case .savedMatches: return "star.fill"
        }
    }

    var activeColor: Color {
        switch self {
        case .allMatches:   return .blue
        case .savedMatches: return .yellow
        }
    }
}

struct DrawerView: View {
    @Binding var selectedTab: DrawerTab
    @Binding var isDrawerOpen: Bool
    @ObservedObject var db = DatabaseManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // MARK: Header
            drawerHeader

            Divider()
                .padding(.top, 8)

            // MARK: Navigation Items
            VStack(alignment: .leading, spacing: 4) {
                ForEach(DrawerTab.allCases, id: \.rawValue) { tab in
                    DrawerItemView(
                        tab: tab,
                        isSelected: selectedTab == tab,
                        badge: tab == .savedMatches ? db.savedIDs.count : 0
                    ) {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            selectedTab = tab
                            isDrawerOpen = false
                        }
                    }
                }
            }
            .padding(.top, 8)

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
    }

    // MARK: - Header

    private var drawerHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 48, height: 48)
                    Text("M")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }
                Spacer()
            }
            .padding(.top, 52)
            .padding(.horizontal, 16)

            Text("Match App")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
    }
}

// MARK: - Drawer Item Row
    struct DrawerItemView: View {
        let tab: DrawerTab
        let isSelected: Bool
        let badge: Int
        let onTap: () -> Void
        
        var body: some View {
            Button(action: onTap) {
                HStack(spacing: 14) {
                    Image(systemName: tab.icon)
                        .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? tab.activeColor : .secondary)
                        .frame(width: 24)
                    
                    Text(tab.title)
                        .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? .primary : .secondary)
                    
                    Spacer()
                    
                    if badge > 0 {
                        Text("\(badge)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(tab.activeColor)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(isSelected ? tab.activeColor.opacity(0.12) : Color.clear)
                        .padding(.horizontal, 8)
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

#Preview {
    DrawerView(
        selectedTab: .constant(.allMatches),
        isDrawerOpen: .constant(true)
    )
}
