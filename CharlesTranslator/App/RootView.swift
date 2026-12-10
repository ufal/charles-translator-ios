import SwiftUI

/// Top-level `TabView` (Translate / Conversation / History / Settings) — the
/// idiomatic iOS translation of Android's icon-cluster single-screen layout.
///
/// `.sidebarAdaptable` gives the platform-native presentation on each device:
/// a bottom tab bar on iPhone (and in compact-width iPad windows), and a
/// floating top tab bar on iPad that people can expand into a sidebar. With
/// four peer destinations the tab bar stays the default (HIG: start with a tab
/// bar); the sidebar is there for people who prefer it.
struct RootView: View {
    @Environment(AppEnvironment.self) private var environment

    var body: some View {
        @Bindable var environment = environment

        TabView(selection: $environment.selectedTab) {
            ForEach(AppTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.systemImage, value: tab) {
                    NavigationStack {
                        tab.rootView
                    }
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tabBarMinimizeBehavior(.onScrollDown)
        .sheet(isPresented: .constant(!environment.consentStore.hasAnswered)) {
            ConsentSheetView()
                .interactiveDismissDisabled(true)
        }
    }
}

extension AppTab: Identifiable, CaseIterable {
    static let allCases: [AppTab] = [.translate, .conversation, .history, .settings]

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .translate: "Translate"
        case .conversation: "Conversation"
        case .history: "History"
        case .settings: "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .translate: "character.bubble"
        case .conversation: "bubble.left.and.bubble.right"
        case .history: "clock.arrow.circlepath"
        case .settings: "gearshape"
        }
    }

    /// Hardware-keyboard shortcut (⌘1–⌘4), listed in the iPad menu bar's View menu.
    var keyEquivalent: KeyEquivalent {
        switch self {
        case .translate: "1"
        case .conversation: "2"
        case .history: "3"
        case .settings: "4"
        }
    }

    @MainActor @ViewBuilder
    fileprivate var rootView: some View {
        switch self {
        case .translate: TranslateView()
        case .conversation: ConversationView()
        case .history: HistoryView()
        case .settings: SettingsView()
        }
    }
}
