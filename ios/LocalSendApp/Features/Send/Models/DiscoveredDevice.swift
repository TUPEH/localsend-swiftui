import Foundation

struct DiscoveredDevice: Identifiable, Equatable {
    let id: String
    var alias: String
    var ipAddress: String
    var port: Int

    init(
        id: String,
        alias: String,
        ipAddress: String,
        port: Int
    ) {
        self.id = id
        self.alias = alias
        self.ipAddress = ipAddress
        self.port = port
    }
}