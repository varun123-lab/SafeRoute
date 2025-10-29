import SwiftUI
import UIKit

struct ContentView: View {
    @State private var selectedTab: TabItem = .home
    @StateObject private var aiAgentService = AIAgentService()
    @State private var appBuildInfo = AppBuildInfo.current
    
    var body: some View {
        ZStack {
            // Tab Content
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .map:
                    MapView()
                case .report:
                    ReportView()
                }
            }
            
            // Bottom Navigation
            VStack {
                Spacer()
                
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack(spacing: 0) {
                ForEach(TabItem.allCases, id: \.self) { tab in
                    tabBarButton(for: tab)
                }
            }
            .frame(height: 68)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.97, green: 0.99, blue: 0.97),
                        Color(red: 0.95, green: 0.98, blue: 0.96)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(alignment: .top) {
                Divider()
            }
        }
    }
    
    private func tabBarButton(for tab: TabItem) -> some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        }) {
            VStack(spacing: 8) {
                ZStack {
                    if selectedTab == tab {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.12))
                    }
                    
                    Image(systemName: tab.iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(
                            selectedTab == tab
                                ? Color(red: 0.2, green: 0.7, blue: 0.3)
                                : Color.gray.opacity(0.6)
                        )
                }
                .frame(width: 50, height: 36)
                
                Text(tab.label)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(
                        selectedTab == tab
                            ? Color(red: 0.2, green: 0.7, blue: 0.3)
                            : Color.gray.opacity(0.6)
                    )
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
    }
}

// MARK: - Tab Item Enum
enum TabItem: String, CaseIterable, Hashable, Identifiable {
    case home
    case map
    case report
    
    var id: String { self.rawValue }
    
    var label: String {
        switch self {
        case .home: return "Home"
        case .map: return "Map"
        case .report: return "Report"
        }
    }
    
    var iconName: String {
        switch self {
        case .home: return "house.fill"
        case .map: return "map.fill"
        case .report: return "exclamationmark.circle.fill"
        }
    }
}

// MARK: - Build Information
struct AppBuildInfo {
    let buildDate: String = "2025-10-28"
    let buildTime: String = "05:32:15"
    let buildTimeZone: String = "UTC"
    let currentUser: String = "varun123-lab"
    let appVersion: String = "1.0.0"
    let buildNumber: String = "1"
    let lastUpdated: String = "2025-10-28 05:32:15 UTC"
    
    var displayVersion: String {
        "v\(appVersion) (Build \(buildNumber))"
    }
    
    var buildInfo: String {
        "Built by: \(currentUser)\nDate: \(buildDate) \(buildTime) \(buildTimeZone)"
    }
    
    static let current = AppBuildInfo()
}

#Preview {
    ContentView()
}
