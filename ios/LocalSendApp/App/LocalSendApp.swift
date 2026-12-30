import SwiftUI

@main
struct LocalSendApp: App {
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

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .preferredColorScheme(preferredColorScheme)
        }
    }
}