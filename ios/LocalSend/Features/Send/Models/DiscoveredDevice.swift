import Foundation

enum LocalSendDeviceType: String, Codable {
    case mobile
    case desktop
    case web
    case headless
    case server
}

enum LocalSendProtocolType: String, Codable {
    case http
    case https
}

struct DiscoveredDevice: Identifiable, Equatable {

    let id: String

    var alias: String
    var ipAddress: String
    var port: Int

    var version: String
    var deviceModel: String?
    var deviceType: LocalSendDeviceType?
    var protocolType: LocalSendProtocolType
    var download: Bool

    var lastSeen: Date

    var isSecure: Bool {
        protocolType == .https
    }

    init(
        id: String,
        alias: String,
        ipAddress: String,
        port: Int,
        version: String = "2.2",
        deviceModel: String? = nil,
        deviceType: LocalSendDeviceType? = nil,
        protocolType: LocalSendProtocolType = .https,
        download: Bool = false,
        lastSeen: Date = .now
    ) {
        self.id = id
        self.alias = alias
        self.ipAddress = ipAddress
        self.port = port
        self.version = version
        self.deviceModel = deviceModel
        self.deviceType = deviceType
        self.protocolType = protocolType
        self.download = download
        self.lastSeen = lastSeen
    }
}

/// LocalSend Protocol v2.2 UDP announcement payload.
struct LocalSendDiscoveryMessage: Decodable {

    let alias: String
    let version: String
    let deviceModel: String?
    let deviceType: String?
    let fingerprint: String
    let port: Int
    let protocolType: String
    let download: Bool?
    let announce: Bool

    enum CodingKeys: String, CodingKey {
        case alias
        case version
        case deviceModel
        case deviceType
        case fingerprint
        case port
        case protocolType = "protocol"
        case download
        case announce
    }

    func makeDevice(ipAddress: String) -> DiscoveredDevice? {
        guard announce,
              !fingerprint.isEmpty,
              !alias.isEmpty,
              (1...65535).contains(port),
              let transport = LocalSendProtocolType(
                  rawValue: protocolType
              )
        else {
            return nil
        }

        return DiscoveredDevice(
            id: fingerprint,
            alias: alias,
            ipAddress: ipAddress,
            port: port,
            version: version,
            deviceModel: deviceModel,
            deviceType: deviceType.flatMap {
                LocalSendDeviceType(rawValue: $0)
            },
            protocolType: transport,
            download: download ?? false
        )
    }
}