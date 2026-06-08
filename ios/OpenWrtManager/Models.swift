import Foundation

struct Identity: Identifiable, Codable, Equatable {
    var guid: String = UUID().uuidString
    var displayName: String = ""
    var username: String = ""
    var password: String = ""

    var id: String { guid }
    var name: String { displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? username : displayName }
}

struct Device: Identifiable, Codable, Equatable {
    var guid: String = UUID().uuidString
    var displayName: String = ""
    var address: String = ""
    var port: String = ""
    var identityGuid: String = ""
    var tag: String = ""
    var useSecureConnection: Bool = false
    var ignoreBadCertificate: Bool = false
    var pinnedCertificateHash: String?
    var wifiDevices: [String] = []

    var id: String { guid }
    var name: String { displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? address : displayName }

    func baseURLString() -> String {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = trimmed.lowercased()
        let scheme: String
        if lower.hasPrefix("https://") {
            scheme = "https"
        } else if lower.hasPrefix("http://") {
            scheme = "http"
        } else {
            scheme = useSecureConnection ? "https" : "http"
        }

        var host = trimmed
        if let range = host.range(of: #"^https?://"#, options: [.regularExpression, .caseInsensitive]) {
            host.removeSubrange(range)
        }
        host = host.components(separatedBy: "/").first?.trimmingCharacters(in: CharacterSet(charactersIn: "/")) ?? host

        let hasPort = host.split(separator: ":").last.flatMap { Int($0) } != nil
        let suffix = port.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || hasPort ? "" : ":\(port.trimmingCharacters(in: .whitespacesAndNewlines))"
        return "\(scheme)://\(host)\(suffix)"
    }
}

enum OverviewType: String, CaseIterable, Codable, Identifiable {
    case systemInfo = "SystemInfo"
    case networkStatus = "NetworkStatus"
    case networkTraffic = "NetworkTraffic"
    case wifiStatus = "WifiStatus"
    case dhcpLeases = "DhcpLeases"
    case activeConnections = "ActiveConnections"
    case firewall = "Firewall"
    case routes = "Routes"
    case systemLog = "SystemLog"
    case kernelLog = "KernelLog"
    case processes = "Processes"
    case channelAnalysis = "ChannelAnalysis"
    case realtimeLoad = "RealtimeLoad"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .systemInfo: "System"
        case .networkStatus: "Network Status"
        case .networkTraffic: "Network Traffic"
        case .wifiStatus: "WIFI Status"
        case .dhcpLeases: "DHCP Leases"
        case .activeConnections: "Active Connections"
        case .firewall: "Firewall"
        case .routes: "Routes"
        case .systemLog: "System Log"
        case .kernelLog: "Kernel Log"
        case .processes: "Processes"
        case .channelAnalysis: "Channel Analysis"
        case .realtimeLoad: "Load"
        }
    }

    var symbol: String {
        switch self {
        case .systemInfo: "desktopcomputer"
        case .networkStatus: "network"
        case .networkTraffic: "arrow.up.arrow.down"
        case .wifiStatus: "wifi"
        case .dhcpLeases: "list.bullet.rectangle"
        case .activeConnections: "point.3.connected.trianglepath.dotted"
        case .firewall: "flame"
        case .routes: "point.topleft.down.curvedto.point.bottomright.up"
        case .systemLog: "doc.text"
        case .kernelLog: "terminal"
        case .processes: "cpu"
        case .channelAnalysis: "wave.3.right"
        case .realtimeLoad: "gauge.with.dots.needle.67percent"
        }
    }
}

let statusOverviewTypes: [OverviewType] = [
    .systemInfo,
    .realtimeLoad,
    .networkStatus,
    .networkTraffic,
    .wifiStatus,
    .dhcpLeases,
    .activeConnections,
    .routes,
    .firewall,
    .systemLog,
    .kernelLog,
    .processes,
    .channelAnalysis
]

struct OverviewCard: Identifiable, Codable, Equatable {
    var guid: String = UUID().uuidString
    var deviceGuid: String = ""
    var type: OverviewType = .systemInfo

    var id: String { guid }
}

enum ReplyStatus: String, Codable, Equatable {
    case ok = "Ok"
    case forbidden = "Forbidden"
    case timeout = "Timeout"
    case networkError = "NetworkError"
    case error = "Error"
    case handshakeError = "HandshakeError"
    case notFound = "NotFound"

    var message: String {
        switch self {
        case .ok: "OK"
        case .forbidden: "Authentication failed or permission denied"
        case .timeout: "Connection timed out"
        case .networkError: "Network error"
        case .error: "Request failed"
        case .handshakeError: "TLS certificate validation failed"
        case .notFound: "Endpoint not found"
        }
    }
}

struct AuthResult: Equatable {
    var status: ReplyStatus
    var session: String?
}

struct DeviceConnectivityResult: Equatable {
    var baseURL: String
    var baseStatusCode: Int?
    var baseError: String?
    var luciURL: String?
    var luciStatusCode: Int?
    var luciError: String?
    var status: ReplyStatus
    var luciDetected: Bool
    var message: String
}

struct UbusCommand {
    var objectName: String
    var method: String
    var params: [String: JSONValue] = [:]
}

struct UbusResult {
    var status: ReplyStatus
    var json: [String: JSONValue]?
    var detail: String = ""

    var resultArray: [JSONValue]? { json?["result"]?.arrayValue }
    var resultCode: Int? { resultArray?.first?.intValue }
    var errorCode: Int? { json?["error"]?.objectValue?["code"]?.intValue }
    var isAccessDenied: Bool { status == .forbidden || resultCode == 6 || errorCode == -32002 }
    var isObjectNotFound: Bool { resultCode == 4 || errorCode == -32000 }
    var isTransientNetworkFailure: Bool {
        status == .networkError
            || status == .timeout
            || detail.contains("-1005")
            || detail.localizedCaseInsensitiveContains("network connection was lost")
            || detail.contains("网络连接已中断")
    }
    var isRetryableUbusEndpointFailure: Bool {
        status == .notFound
            || isAccessDenied
            || isObjectNotFound
            || isTransientNetworkFailure
            || detail.contains("HTTP 400 from /cgi-bin/luci/admin/ubus")
    }
    var payload: JSONValue? {
        guard let resultArray, resultArray.count > 1 else { return nil }
        return resultArray[1]
    }
}

struct InfoRow: Identifiable, Equatable {
    var id = UUID().uuidString
    var label: String
    var value: String
}

struct OverviewSection: Identifiable, Equatable {
    var id = UUID().uuidString
    var title: String
    var rows: [InfoRow] = []
    var text: String = ""
    var symbol: String = ""
    var colorName: String = ""
}

struct OverviewDisplay: Identifiable, Equatable {
    var id: String { card.guid }
    var card: OverviewCard
    var deviceName: String
    var title: String
    var status: ReplyStatus
    var text: String
    var sections: [OverviewSection] = []
}

struct RealtimeSeries: Identifiable, Equatable {
    var id: String { label }
    var label: String
    var colorName: String
    var values: [Double]
    var unit: String = ""
}

struct RealtimeGraph: Identifiable, Equatable {
    var id: String
    var title: String
    var description: String
    var series: [RealtimeSeries]
    var intervalSeconds: Int = 3
}

struct RealtimeGraphState: Equatable {
    var graphs: [RealtimeGraph] = []
    var updatedAt: Date?
    var message: String = ""
}

struct ServiceItem: Identifiable, Equatable {
    var id: String { name }
    var name: String
    var running: Bool
    var enabled: Bool
    var startPriority: Int = 100
}

struct ZafiroConfigSection: Identifiable, Equatable {
    var id: String { name }
    var name: String
    var type: String
    var rows: [InfoRow]
}

struct ZafiroNode: Identifiable, Equatable {
    var id: String
    var label: String
    var protocolName: String
    var address: String
    var port: String
    var enabled: Bool
    var selected: Bool
    var remarks: [InfoRow]
}

struct ZafiroRuleListTab: Identifiable, Equatable {
    var group: String
    var key: String
    var title: String
    var detail: String
    var readOnly: Bool

    var id: String { key }
}

struct ZafiroStatusCheck: Identifiable, Equatable {
    var id: String { key }
    var key: String
    var label: String
    var value: String
    var level: String
}

struct ZafiroPendingChange: Identifiable, Equatable {
    var id: String { "\(configName):\(sectionName):\(option)" }
    var configName: String
    var sectionName: String
    var option: String
    var value: String
    var asList: Bool
}

struct SoftwarePackage: Identifiable, Equatable {
    var id: String { name }
    var name: String
    var version: String
    var installedVersion: String
    var size: Int = 0
    var description: String
}

struct LuciMenuItem: Identifiable, Equatable {
    var id: String { path }
    var path: String
    var title: String
    var actionPath: String
    var menuFile: String
    var order: Int
}

struct LuciAppEntry: Identifiable, Equatable {
    var id: String { path }
    var category: String
    var slug: String
    var title: String
    var path: String
    var actionPath: String
    var order: Int
    var configName: String
    var serviceName: String
    var hasConfig: Bool
    var hasInitScript: Bool
}

struct DeviceCapabilities: Equatable {
    var loaded: Bool = false
    var luciInstalled: Bool = false
    var menuItems: [LuciMenuItem] = []
    var configFiles: Set<String> = []
    var executablePaths: Set<String> = []
    var filePaths: Set<String> = []
    var directoryPaths: Set<String> = []
    var packageNames: Set<String> = []
    var error: String = ""

    var hasAnyEvidence: Bool {
        !menuItems.isEmpty
            || !configFiles.isEmpty
            || !executablePaths.isEmpty
            || !filePaths.isEmpty
            || !directoryPaths.isEmpty
            || !packageNames.isEmpty
    }

    var hasMenuEvidence: Bool {
        !menuItems.isEmpty
    }

    var hasOnlyLuciDirectoryEvidence: Bool {
        luciInstalled
            && menuItems.isEmpty
            && configFiles.isEmpty
            && executablePaths.isEmpty
            && filePaths.isEmpty
            && directoryPaths.isEmpty
            && packageNames.isEmpty
    }

    func hasMenu(_ path: String) -> Bool {
        menuItems.contains { $0.path == path || $0.path.hasPrefix("\(path)/") }
    }

    func hasAnyMenu(_ paths: [String]) -> Bool {
        paths.contains { hasMenu($0) }
    }

    func hasConfig(_ name: String) -> Bool {
        configFiles.contains(name)
    }

    func hasExecutable(_ path: String) -> Bool {
        executablePaths.contains(path)
    }

    func hasFile(_ path: String) -> Bool {
        filePaths.contains(path)
    }

    func hasDirectory(_ path: String) -> Bool {
        directoryPaths.contains(path)
    }

    func hasPackage(_ name: String) -> Bool {
        packageNames.contains(name)
    }

    func hasExecutablePrefix(_ prefix: String) -> Bool {
        executablePaths.contains { $0.hasPrefix(prefix) }
    }
}

enum SystemPage: String, CaseIterable, Identifiable {
    case system = "System"
    case administration = "Administration"
    case software = "Software"
    case startup = "Startup"
    case scheduledTasks = "Scheduled Tasks"
    case mountPoints = "Mount Points"
    case ledConfiguration = "LED Configuration"
    case attendedSysupgrade = "Attended Sysupgrade"
    case backupFlash = "Backup / Flash Firmware"
    case reboot = "Reboot"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .system: "gearshape.2"
        case .administration: "person.badge.key"
        case .software: "shippingbox"
        case .startup: "play.rectangle"
        case .scheduledTasks: "calendar.badge.clock"
        case .mountPoints: "externaldrive"
        case .ledConfiguration: "lightbulb"
        case .attendedSysupgrade: "arrow.up.circle"
        case .backupFlash: "archivebox"
        case .reboot: "power"
        }
    }
}

struct SystemSettingsState: Equatable {
    var generalRows: [InfoRow] = []
    var loggingRows: [InfoRow] = []
    var timeRows: [InfoRow] = []
    var languageRows: [InfoRow] = []
    var generalValues: [String: String] = [:]
    var loggingValues: [String: String] = [:]
    var timeValues: [String: String] = [:]
    var languageValues: [String: String] = [:]
    var languageOptions: [String: String] = [:]
    var themeOptions: [String: String] = [:]
    var timezoneNames: [String] = []
    var timezoneValues: [String: String] = [:]
    var ntpServers: String = ""
    var rawText: String = ""
}

struct StartupState: Equatable {
    var services: [ServiceItem] = []
    var rcLocal: String = ""
}

struct ScheduledTasksState: Equatable {
    var crontab: String = ""
}

struct AdministrationState: Equatable {
    var passwordRows: [InfoRow] = []
    var passwordPolicyRows: [InfoRow] = []
    var sshRows: [InfoRow] = []
    var httpRows: [InfoRow] = []
    var sshSectionName: String = "@dropbear[0]"
    var sshInstances: [SshAccessInstance] = []
    var sshInterfaceOptions: [String] = []
    var passwordPolicyValues: [String: String] = [:]
    var sshValues: [String: String] = [:]
    var httpValues: [String: String] = [:]
    var sshKeys: String = ""
    var repoKeyDirectory: String = ""
    var repoKeys: [RepoKeyItem] = []
    var pluginRows: [InfoRow] = []
    var pluginItems: [LuciPluginItem] = []
}

struct SshAccessInstance: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var title: String
    var enabled: Bool
    var bindToInterface: Bool
    var interfaceName: String
    var directInterfaceName: String
    var port: String
    var passwordAuthentication: Bool
    var rootPasswordAuthentication: Bool
    var gatewayPorts: Bool
}

struct RepoKeyItem: Identifiable, Equatable {
    var id: String { filename }
    var filename: String
    var directory: String
    var key: String
    var protected: Bool
}

struct LuciPluginItem: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var title: String
    var type: String
    var enabled: Bool
    var summary: String
}

struct MountState: Equatable {
    var globalRows: [InfoRow] = []
    var mountedRows: [InfoRow] = []
    var mountedFilesystems: [MountedFilesystemItem] = []
    var mountEntries: [InfoRow] = []
    var swapEntries: [InfoRow] = []
    var globalValues: [String: String] = [:]
    var mountConfigs: [MountConfigEntry] = []
    var swapConfigs: [MountConfigEntry] = []
    var devicesText: String = ""
    var filesystems: String = ""
}

struct MountedFilesystemItem: Identifiable, Equatable {
    var id: String { "\(device)|\(mountPoint)" }
    var device: String
    var mountPoint: String
    var available: String
    var used: String
    var canUnmount: Bool
}

struct MountConfigEntry: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var type: String
    var enabled: Bool
    var uuid: String
    var label: String
    var device: String
    var target: String
    var fstype: String
    var options: String
    var freq: String
    var passno: String
    var rows: [InfoRow]
}

struct FirmwareState: Equatable {
    var rows: [InfoRow] = []
    var backupFileList: String = ""
    var flashInfo: String = ""
    var sysupgradeConfig: String = ""
    var mtdRows: [InfoRow] = []
    var mtdBlocks: [MtdBlockItem] = []
}

struct MtdBlockItem: Identifiable, Equatable {
    var id: String { number }
    var number: String
    var name: String
}

struct AttendedSysupgradeState: Equatable {
    var rows: [InfoRow] = []
    var text: String = ""
    var serverValues: [String: String] = [:]
    var clientValues: [String: String] = [:]
}

struct LedConfigurationState: Equatable {
    var leds: [String] = []
    var triggers: [String] = []
    var entries: [LedConfigEntry] = []
    var rawText: String = ""
}

struct LedConfigEntry: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var name: String
    var sysfs: String
    var trigger: String
    var interval: String
    var rows: [InfoRow]
}

struct InterfaceItem: Identifiable, Equatable {
    var id: String { name }
    var name: String
    var protocolName: String
    var deviceName: String
    var up: Bool
    var uptimeSeconds: Int
    var addresses: String
    var rows: [InfoRow]
}

struct NetworkDeviceItem: Identifiable, Equatable {
    var id: String { name }
    var sectionName: String
    var name: String
    var type: String
    var configured: Bool
    var rows: [InfoRow]
}

struct NetworkDiagnosticsState: Equatable {
    var pingHost: String = "openwrt.org"
    var routeHost: String = "openwrt.org"
    var dnsHost: String = "openwrt.org"
    var hasPing6: Bool = false
    var hasTraceroute6: Bool = false
    var hasArpScan: Bool = false
    var devices: [NetworkDeviceItem] = []
}

struct NetworkRouteItem: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var type: String
    var title: String
    var values: [String: String]
    var rows: [InfoRow]
}

struct NetworkRoutingState: Equatable {
    var routes4: [NetworkRouteItem] = []
    var routes6: [NetworkRouteItem] = []
    var rules4: [NetworkRouteItem] = []
    var rules6: [NetworkRouteItem] = []
    var interfaces: [String] = []
    var routeTables: [InfoRow] = []
}

struct FirewallItem: Identifiable, Equatable {
    var id: String { sectionName.isEmpty ? title : sectionName }
    var sectionName: String
    var type: String
    var title: String
    var values: [String: String]
    var rows: [InfoRow]
}

struct FirewallState: Equatable {
    var defaults: FirewallItem?
    var zones: [FirewallItem] = []
    var portForwards: [FirewallItem] = []
    var trafficRules: [FirewallItem] = []
    var natRules: [FirewallItem] = []
    var ipSets: [FirewallItem] = []
    var customRules: String = ""
    var networks: [String] = []
    var devices: [String] = []
    var zoneNames: [String] = []
    var ipSetNames: [String] = []
}

struct WifiClientItem: Identifiable, Equatable {
    var id: String { "\(interfaceName)-\(mac)" }
    var interfaceName: String
    var mac: String
    var hostname: String
    var signal: String
    var rxRate: String
    var txRate: String
}

struct WirelessRadioItem: Identifiable, Equatable {
    var id: String { name }
    var name: String
    var type: String
    var channel: String
    var band: String
    var htmode: String
    var country: String
    var disabled: Bool
    var up: Bool
    var rows: [InfoRow]
}

struct WirelessNetworkItem: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var radioName: String
    var interfaceName: String
    var ssid: String
    var mode: String
    var network: String
    var encryption: String
    var disabled: Bool
    var hidden: Bool
    var up: Bool
    var signal: String
    var rows: [InfoRow]
}

struct WirelessScanItem: Identifiable, Equatable {
    var id: String { "\(radioName)-\(bssid)-\(ssid)-\(channel)" }
    var radioName: String
    var ssid: String
    var bssid: String
    var mode: String
    var channel: String
    var signal: String
    var quality: String
    var encryption: String
}

struct DhcpInterfaceItem: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var interfaceName: String
    var ignored: Bool
    var start: String
    var limit: String
    var leaseTime: String
    var dhcpv4: String
    var dhcpv6: String
    var ra: String
    var ndp: String
    var rows: [InfoRow]
}

struct DhcpStaticLeaseItem: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var hostname: String
    var mac: String
    var ipv4: String
    var ipv6: String
    var duid: String
    var hostId: String
    var leaseTime: String
    var tag: String
    var dns: Bool
    var rows: [InfoRow]
}

struct DnsRecordItem: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var type: String
    var title: String
    var name: String
    var value: String
    var extra: String
    var values: [String: String] = [:]
    var rows: [InfoRow]
}

struct DnsConfigSection: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var title: String
    var values: [String: String]
    var rows: [InfoRow]
}

struct DnsIpSetItem: Identifiable, Equatable {
    var id: String { sectionName }
    var sectionName: String
    var names: String
    var domains: String
    var table: String
    var tableFamily: String
    var rows: [InfoRow]
}

enum JSONValue: Codable, Equatable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case object([String: JSONValue])
    case array([JSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
        } else {
            self = .object(try container.decode([String: JSONValue].self))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value): try container.encode(value)
        case .number(let value): try container.encode(value)
        case .bool(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .null: try container.encodeNil()
        }
    }

    init(any value: Any?) {
        switch value {
        case nil, is NSNull:
            self = .null
        case let value as String:
            self = .string(value)
        case let value as Bool:
            self = .bool(value)
        case let value as Int:
            self = .number(Double(value))
        case let value as Int64:
            self = .number(Double(value))
        case let value as Double:
            self = .number(value)
        case let value as NSNumber:
            self = .number(value.doubleValue)
        case let value as [Any]:
            self = .array(value.map { JSONValue(any: $0) })
        case let value as [String: Any]:
            self = .object(value.mapValues { JSONValue(any: $0) })
        default:
            self = .string(String(describing: value ?? ""))
        }
    }

    var objectValue: [String: JSONValue]? {
        if case .object(let value) = self { value } else { nil }
    }

    var arrayValue: [JSONValue]? {
        if case .array(let value) = self { value } else { nil }
    }

    var stringValue: String? {
        switch self {
        case .string(let value): value
        case .number(let value):
            value.rounded() == value ? String(Int64(value)) : String(value)
        case .bool(let value): value ? "true" : "false"
        case .null: nil
        case .array, .object: prettyPrinted
        }
    }

    var intValue: Int? {
        switch self {
        case .number(let value): Int(value)
        case .string(let value): Int(value)
        case .bool(let value): value ? 1 : 0
        case .array, .object, .null: nil
        }
    }

    var doubleValue: Double? {
        switch self {
        case .number(let value): value
        case .string(let value): Double(value)
        case .bool(let value): value ? 1 : 0
        case .array, .object, .null: nil
        }
    }

    var boolValue: Bool? {
        switch self {
        case .bool(let value): value
        case .number(let value): value != 0
        case .string(let value):
            ["1", "true", "yes", "on", "enabled"].contains(value.lowercased())
        case .array, .object, .null: nil
        }
    }

    var anyValue: Any {
        switch self {
        case .string(let value): value
        case .number(let value): value
        case .bool(let value): value
        case .object(let value): value.mapValues { $0.anyValue }
        case .array(let value): value.map { $0.anyValue }
        case .null: NSNull()
        }
    }

    var prettyPrinted: String {
        let object = anyValue
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
              let text = String(data: data, encoding: .utf8) else {
            return String(describing: object)
        }
        return text
    }
}
