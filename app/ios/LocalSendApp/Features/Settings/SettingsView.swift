import SwiftUI

struct SettingsView: View {
    var body: some View {
        ContentUnavailableView(
            "Settings",
            systemImage: "gearshape",
            description: Text("App preferences will be implemented in a later step.")
        )
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
    }
}
