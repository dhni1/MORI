import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case rituals
    case insights

    var id: String { rawValue }

    var label: String {
        switch self {
        case .home: "오늘"
        case .rituals: "루틴"
        case .insights: "기록"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house"
        case .rituals: "checkmark.circle"
        case .insights: "chart.line.uptrend.xyaxis"
        }
    }
}

struct RootView: View {
    @State private var selectedTab: AppTab = .home
    @State private var showingCheckIn = false
    @State private var checkInDate = Date.now

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(showingCheckIn: $showingCheckIn, checkInDate: $checkInDate)
                .tag(AppTab.home)
                .tabItem {
                    Label(AppTab.home.label, systemImage: AppTab.home.symbol)
                }

            RitualsView()
                .tag(AppTab.rituals)
                .tabItem {
                    Label(AppTab.rituals.label, systemImage: AppTab.rituals.symbol)
                }

            InsightsView()
                .tag(AppTab.insights)
                .tabItem {
                    Label(AppTab.insights.label, systemImage: AppTab.insights.symbol)
                }
        }
        .tint(MoriTheme.mint)
        .sheet(isPresented: $showingCheckIn) {
            CheckInView(date: checkInDate)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}
