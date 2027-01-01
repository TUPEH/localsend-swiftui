import SwiftUI

struct SettingsView: View {
    // MARK: - General

    @AppStorage("appTheme")
    private var appTheme = "system"

    @AppStorage("appColorStyle")
    private var appColorStyle = "standard"

    @AppStorage("appLanguage")
    private var appLanguage = "system"

    @AppStorage("animationsEnabled")
    private var animationsEnabled = true

    // MARK: - Receiving

    @AppStorage("autoSave")
    private var autoSave = false

    @AppStorage("autoSaveFavorites")
    private var autoSaveFavorites = true

    @AppStorage("requirePIN")
    private var requirePIN = false

    @AppStorage("saveToPhotos")
    private var saveToPhotos = true

    @AppStorage("autoFinishTransfers")
    private var autoFinishTransfers = true

    @AppStorage("saveTransferHistory")
    private var saveTransferHistory = false

    @AppStorage("verifyReceivedFiles")
    private var verifyReceivedFiles = true

    // MARK: - Sending

    @AppStorage("autoAcceptLinks")
    private var autoAcceptLinks = false

    @AppStorage("verifySentFiles")
    private var verifySentFiles = false

    // MARK: - Network

    @AppStorage("deviceName")
    private var deviceName = "iPhone"

    @AppStorage("deviceType")
    private var deviceType = "mobile"

    @AppStorage("deviceModel")
    private var deviceModel = "iPhone"

    @AppStorage("serverPort")
    private var serverPort = "53317"

    @AppStorage("networkMode")
    private var networkMode = "all"

    @AppStorage("discoveryTimeout")
    private var discoveryTimeout = "500"

    @AppStorage("encryptionEnabled")
    private var encryptionEnabled = false

    @AppStorage("multicastAddress")
    private var multicastAddress = "224.0.0.167"

    var body: some View {
        List {
            generalSection
            receivingSection
            sendingSection
            networkSection
            otherSection
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - General

    private var generalSection: some View {
        Section("General") {
            Picker("Theme", selection: $appTheme) {
                Text("System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }

            Picker("Color", selection: $appColorStyle) {
                Text("Standard").tag("standard")
                Text("OLED").tag("oled")
            }

            Picker("Language", selection: $appLanguage) {
                Text("System").tag("system")
                Text("English").tag("en")
                Text("简体中文").tag("zh-Hans")
            }

            Toggle(
                "Animations",
                isOn: $animationsEnabled
            )

            Text("Theme and language preferences are saved locally. App-wide appearance and localization integration is pending.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Receiving

    private var receivingSection: some View {
        Section("Receiving") {
            Toggle("Auto-save", isOn: $autoSave)
                .disabled(true)

            Toggle(
                "Auto-save from favorite devices",
                isOn: $autoSaveFavorites
            )
            .disabled(true)

            Toggle("Require PIN", isOn: $requirePIN)
                .disabled(true)

            Toggle("Save to Photos", isOn: $saveToPhotos)
                .disabled(true)

            Toggle(
                "Automatically finish transfers",
                isOn: $autoFinishTransfers
            )
            .disabled(true)

            Toggle(
                "Save transfer history",
                isOn: $saveTransferHistory
            )
            .disabled(true)

            Toggle(
                "Verify received files",
                isOn: $verifyReceivedFiles
            )
            .disabled(true)

            Text("Receiving preferences will become available after the receiving service is connected.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Sending

    private var sendingSection: some View {
        Section("Sending") {
            Toggle(
                "Automatically accept requests from links",
                isOn: $autoAcceptLinks
            )
            .disabled(true)

            Toggle(
                "Create checksum when sending files",
                isOn: $verifySentFiles
            )
            .disabled(true)

            Text("These options require the transfer engine.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Network

    private var networkSection: some View {
        Section("Network") {
            HStack {
                Text("Server")

                Spacer()

                Button {
                    // Server controls will be connected to Rust Core.
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(true)

                Button {
                    // Server controls will be connected to Rust Core.
                } label: {
                    Image(systemName: "stop.fill")
                }
                .disabled(true)
            }

            TextField("Device name", text: $deviceName)

            Picker("Device type", selection: $deviceType) {
                Text("Phone").tag("mobile")
                Text("Tablet").tag("tablet")
                Text("Desktop").tag("desktop")
            }

            TextField("Device model", text: $deviceModel)

            TextField("Port", text: $serverPort)
                .keyboardType(.numberPad)

            Picker("Network", selection: $networkMode) {
                Text("All").tag("all")
                Text("Wi-Fi").tag("wifi")
                Text("Ethernet").tag("ethernet")
            }

            TextField(
                "Discovery timeout (ms)",
                text: $discoveryTimeout
            )
            .keyboardType(.numberPad)

            Toggle(
                "Encryption",
                isOn: $encryptionEnabled
            )
            .disabled(true)

            TextField(
                "Multicast address",
                text: $multicastAddress
            )
            .disabled(true)

            Text("Network service configuration is saved locally where editable. Actual server behavior will be controlled by Rust Core.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Other

    private var otherSection: some View {
        Section("Other") {
            LabeledContent(
                "Application",
                value: "LocalSend SwiftUI"
            )

            LabeledContent(
                "Platform",
                value: "iOS"
            )

            LabeledContent(
                "Interface",
                value: "SwiftUI"
            )

            Link(
                destination: URL(string: "https://localsend.org")!
            ) {
                Label(
                    "About LocalSend",
                    systemImage: "info.circle"
                )
            }

            Link(
                destination: URL(
                    string: "https://github.com/localsend/localsend"
                )!
            ) {
                Label(
                    "Support LocalSend",
                    systemImage: "heart"
                )
            }
        }
    }
}