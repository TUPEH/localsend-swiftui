import SwiftUI

enum AppTab: Hashable {
    case send
    case receive
    case settings
}

struct RootTabView: View {
    @State private var selectedTab: AppTab = .send

    @AppStorage("appTheme")
    private var appTheme = "system"

    private var preferredColorScheme: ColorScheme? {
        switch appTheme {
        case "light":
            return .light
        case "dark":
            return .dark
        default:
            return nil
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Send", systemImage: "paperplane", value: .send) {
                NavigationStack {
                    SendView()
                }
            }

            Tab("Receive", systemImage: "tray.and.arrow.down", value: .receive) {
                NavigationStack {
                    ReceiveView()
                }
            }

            Tab("Settings", systemImage: "gearshape", value: .settings) {
                NavigationStack {
                    SettingsView()
                }
            }
        }
        .preferredColorScheme(preferredColorScheme)
    }
}