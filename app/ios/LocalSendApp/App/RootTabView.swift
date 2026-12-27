import SwiftUI

enum AppTab: Hashable {
    case send
    case receive
    case settings
}

struct RootTabView: View {
    @State private var selectedTab: AppTab = .send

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
    }
}
