import Foundation

let overviewRefreshSecondOptions = [3, 5, 10, 15, 30, 60]
let defaultAttendedSysupgradeServerURL = "https://sysupgrade.openwrt.org"

enum AppSection: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case system = "System"
    case network = "Network"
    case services = "Services"
    case vpn = "VPN"

    var id: String { rawValue }
}

enum AppSearchTarget: Equatable {
    case status(pageID: String)
    case systemPage(rawValue: String)
    case systemEditor(id: String)
    case servicesPage(rawValue: String)
    case zafiroPage(rawValue: String)
    case networkPage(rawValue: String)
    case networkDnsPage(rawValue: String)
    case networkFirewallPage(rawValue: String)
    case vpnApp(path: String)
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published var selectedSection: AppSection = .overview
    @Published var appSearchTarget: AppSearchTarget?
    @Published var identities: [Identity]
    @Published var devices: [Device]
    @Published var overviewCards: [OverviewCard]
    @Published var overviews: [String: OverviewDisplay] = [:]
    @Published var selectedTag: String?
    @Published var autoRefresh: Bool
    @Published var autoRefreshSeconds: Int
    @Published var darkTheme: Bool
    @Published var appLanguage: String
    @Published var zafiroNodeColumns: Int
    @Published var isLoggedIn = false
    @Published var loginDeviceGuid: String
    @Published var loginIdentityGuid: String
    @Published var loginInProgress = false
    @Published var loginError = ""
    @Published var loading = false
    @Published var message = ""
    @Published var detailTitle = ""
    @Published var detailText = ""
    @Published var services: [String: [ServiceItem]] = [:]
    @Published var serviceAliases: [String: String]
    @Published var zafiroSections: [String: [ZafiroConfigSection]] = [:]
    @Published var zafiroServerSections: [String: [ZafiroConfigSection]] = [:]
    @Published var zafiroNodes: [String: [ZafiroNode]] = [:]
    @Published var zafiroSummaryRows: [String: [InfoRow]] = [:]
    @Published var zafiroStatusRows: [String: [InfoRow]] = [:]
    @Published var zafiroStatusChecks: [String: [ZafiroStatusCheck]] = [:]
    @Published var zafiroCurrentNodeRows: [String: [InfoRow]] = [:]
    @Published var zafiroComponentVersions: [String: [String: String]] = [:]
    @Published var zafiroComponentUpdateStatus: [String: [String: String]] = [:]
    @Published var zafiroRuleListTexts: [String: [String: String]] = [:]
    @Published var zafiroRuntimeLogs: [String: String] = [:]
    @Published var softwarePackages: [String: [SoftwarePackage]] = [:]
    @Published var softwareAvailablePackages: [String: [SoftwarePackage]] = [:]
    @Published var softwareInstalledPackages: [String: [SoftwarePackage]] = [:]
    @Published var softwareDiskSpace: [String: String] = [:]
    @Published var interfaces: [String: [InterfaceItem]] = [:]
    @Published var networkDevices: [String: [NetworkDeviceItem]] = [:]
    @Published var networkGlobalRows: [String: [InfoRow]] = [:]
    @Published var networkGlobalSections: [String: [OverviewSection]] = [:]
    @Published var networkSupportsATMBridge: [String: Bool] = [:]
    @Published var networkDiagnostics: [String: NetworkDiagnosticsState] = [:]
    @Published var networkDiagnosticOutputs: [String: String] = [:]
    @Published var networkRouting: [String: NetworkRoutingState] = [:]
    @Published var firewallStates: [String: FirewallState] = [:]
    @Published var wirelessRadios: [String: [WirelessRadioItem]] = [:]
    @Published var wirelessNetworks: [String: [WirelessNetworkItem]] = [:]
    @Published var wirelessScans: [String: [WirelessScanItem]] = [:]
    @Published var wifiClients: [String: [WifiClientItem]] = [:]
    @Published var dhcpDnsSections: [String: [OverviewSection]] = [:]
    @Published var dhcpInterfaces: [String: [DhcpInterfaceItem]] = [:]
    @Published var dhcpStaticLeases: [String: [DhcpStaticLeaseItem]] = [:]
    @Published var dnsSections: [String: [OverviewSection]] = [:]
    @Published var dnsConfigSections: [String: [DnsConfigSection]] = [:]
    @Published var dnsRecords: [String: [DnsRecordItem]] = [:]
    @Published var dnsIpSets: [String: [DnsIpSetItem]] = [:]
    @Published var systemSettingsStates: [String: SystemSettingsState] = [:]
    @Published var startupStates: [String: StartupState] = [:]
    @Published var scheduledTaskStates: [String: ScheduledTasksState] = [:]
    @Published var administrationStates: [String: AdministrationState] = [:]
    @Published var mountStates: [String: MountState] = [:]
    @Published var firmwareStates: [String: FirmwareState] = [:]
    @Published var attendedSysupgradeStates: [String: AttendedSysupgradeState] = [:]
    @Published var ledConfigurationStates: [String: LedConfigurationState] = [:]
    @Published var deviceCapabilities: [String: DeviceCapabilities] = [:]
    @Published var zafiroPendingChanges: [String: ZafiroPendingChange] = [:]
    @Published var realtimeGraphStates: [String: RealtimeGraphState] = [:]

    private let store = SettingsStore()
    private var autoRefreshTask: Task<Void, Never>?

    init() {
        self.identities = store.identities
        self.devices = store.devices
        self.overviewCards = store.overviewCards
        self.selectedTag = store.selectedTag
        self.autoRefresh = store.autoRefresh
        self.autoRefreshSeconds = normalizedOverviewRefreshSeconds(store.autoRefreshSeconds)
        self.darkTheme = store.darkTheme
        self.appLanguage = store.appLanguage
        self.zafiroNodeColumns = store.zafiroNodeColumns
        self.loginDeviceGuid = store.lastLoginDeviceGuid
        self.loginIdentityGuid = store.lastLoginIdentityGuid
        self.serviceAliases = store.serviceAliases
        normalizeLoginSelection()
        configureAutoRefresh()
    }

    deinit {
        autoRefreshTask?.cancel()
    }

    var visibleDevices: [Device] {
        guard isLoggedIn else { return [] }
        if !loginDeviceGuid.isEmpty {
            return devices.filter { $0.guid == loginDeviceGuid }
        }
        return devices.filter { selectedTag == nil || $0.tag == selectedTag }
    }

    var primaryVisibleDevice: Device? {
        visibleDevices.first
    }

    var normalizedAutoRefreshIntervalSeconds: Int {
        normalizedOverviewRefreshSeconds(autoRefreshSeconds)
    }

    var tags: [String] {
        Array(Set(devices.map(\.tag).filter { !$0.isEmpty })).sorted()
    }

    var selectedLoginDevice: Device? {
        devices.first { $0.guid == loginDeviceGuid }
    }

    var selectedLoginIdentity: Identity? {
        identities.first { $0.guid == loginIdentityGuid }
    }

    func setLoginDevice(_ guid: String) {
        loginDeviceGuid = guid
        if let device = devices.first(where: { $0.guid == guid }),
           identities.contains(where: { $0.guid == device.identityGuid }) {
            loginIdentityGuid = device.identityGuid
        }
        store.lastLoginDeviceGuid = loginDeviceGuid
        store.lastLoginIdentityGuid = loginIdentityGuid
        loginError = ""
    }

    func setLoginIdentity(_ guid: String) {
        loginIdentityGuid = guid
        store.lastLoginIdentityGuid = loginIdentityGuid
        loginError = ""
    }

    func login() {
        normalizeLoginSelection()
        guard var device = selectedLoginDevice else {
            loginError = "Select a device."
            return
        }
        guard let identity = selectedLoginIdentity else {
            loginError = "Select an identity."
            return
        }
        device.identityGuid = identity.guid
        loginInProgress = true
        loginError = ""
        Task {
            let client = clientFor(device, identity: identity)
            let auth = await client.authenticate()
            loginInProgress = false
            guard auth.status == .ok else {
                loginError = auth.status.message
                return
            }
            saveDevice(device)
            loginDeviceGuid = device.guid
            loginIdentityGuid = identity.guid
            store.lastLoginDeviceGuid = device.guid
            store.lastLoginIdentityGuid = identity.guid
            selectedTag = nil
            store.selectedTag = nil
            isLoggedIn = true
            refreshOverview(for: device)
        }
    }

    func logout() {
        isLoggedIn = false
        selectedSection = .overview
        loading = false
        clearDetail()
        clearMessage()
    }

    func normalizeLoginSelection() {
        if !devices.contains(where: { $0.guid == loginDeviceGuid }) {
            loginDeviceGuid = devices.first?.guid ?? ""
        }
        if !identities.contains(where: { $0.guid == loginIdentityGuid }) {
            if let device = devices.first(where: { $0.guid == loginDeviceGuid }),
               identities.contains(where: { $0.guid == device.identityGuid }) {
                loginIdentityGuid = device.identityGuid
            } else {
                loginIdentityGuid = identities.first?.guid ?? ""
            }
        }
        store.lastLoginDeviceGuid = loginDeviceGuid
        store.lastLoginIdentityGuid = loginIdentityGuid
    }

    func selectTag(_ tag: String?) {
        selectedTag = tag
        store.selectedTag = tag
        refreshOverview()
    }

    func saveIdentity(_ identity: Identity) {
        identities.upsert(identity) { $0.guid == $1.guid }
        store.identities = identities
        normalizeLoginSelection()
    }

    func deleteIdentity(_ identity: Identity) {
        identities.removeAll { $0.guid == identity.guid }
        store.identities = identities
        normalizeLoginSelection()
    }

    func saveDevice(_ device: Device) {
        devices.upsert(device) { $0.guid == $1.guid }
        overviews = overviews.filter { !$0.key.hasPrefix("\(device.guid):") }
        store.devices = devices
        normalizeLoginSelection()
    }

    func deleteDevice(_ device: Device) {
        devices.removeAll { $0.guid == device.guid }
        overviewCards.removeAll { $0.deviceGuid == device.guid }
        overviews = overviews.filter { !$0.key.hasPrefix("\(device.guid):") }
        serviceAliases = serviceAliases.filter { !$0.key.hasPrefix("\(device.guid):") }
        store.devices = devices
        store.overviewCards = overviewCards
        store.serviceAliases = serviceAliases
        if loginDeviceGuid == device.guid {
            logout()
        }
        normalizeLoginSelection()
    }

    func setAutoRefresh(_ enabled: Bool, seconds: Int? = nil) {
        autoRefresh = enabled
        if let seconds {
            autoRefreshSeconds = normalizedOverviewRefreshSeconds(seconds)
        }
        store.autoRefresh = autoRefresh
        store.autoRefreshSeconds = normalizedOverviewRefreshSeconds(autoRefreshSeconds)
        configureAutoRefresh()
    }

    func setDarkTheme(_ enabled: Bool) {
        darkTheme = enabled
        store.darkTheme = enabled
    }

    func setAppLanguage(_ language: String) {
        appLanguage = AppLocalization.normalizedLanguageID(language)
        store.appLanguage = appLanguage
    }

    func setZafiroNodeColumns(_ columns: Int) {
        zafiroNodeColumns = min(max(columns, 1), 4)
        store.zafiroNodeColumns = zafiroNodeColumns
    }

    func dismissOnboarding() {
        store.onboardingSeen = true
    }

    func addOverview(deviceGuid: String, type: OverviewType) {
        let card = OverviewCard(deviceGuid: deviceGuid, type: type)
        overviewCards.append(card)
        store.overviewCards = overviewCards
        refreshOverview()
    }

    func deleteOverview(_ card: OverviewCard) {
        overviewCards.removeAll { $0.guid == card.guid }
        overviews.removeValue(forKey: card.guid)
        store.overviewCards = overviewCards
    }

    func setOverviewConfig(card: OverviewCard, selectedOptions: Set<String>) {
        message = "Overview config is represented by default iOS sections; selected options: \(selectedOptions.sorted().joined(separator: ", "))"
        refreshOverview()
    }

    func refreshOverview() {
        let devices = visibleDevices
        refreshOverview(devices: devices, replacingExisting: true)
    }

    func refreshOverview(for device: Device) {
        refreshOverview(devices: [device], replacingExisting: false)
    }

    private func refreshOverview(devices: [Device], replacingExisting: Bool) {
        let identities = identities
        Task {
            loading = true
            message = ""
            var displays: [String: OverviewDisplay] = replacingExisting ? [:] : overviews

            for device in devices {
                let identity = identities.first { $0.guid == device.identityGuid }
                let client = clientFor(device, identity: identity)
                let auth = await client.authenticate()
                if auth.status == .ok, let sessionId = auth.session {
                    deviceCapabilities[device.guid] = await fetchDeviceCapabilities(client: client, sessionId: sessionId)
                } else {
                    deviceCapabilities[device.guid] = DeviceCapabilities(loaded: true, luciInstalled: false, error: auth.status.message)
                }

                for card in defaultOverviewCards(for: device) {
                    guard auth.status == .ok, let sessionId = auth.session else {
                        displays[card.guid] = OverviewDisplay(
                            card: card,
                            deviceName: device.name,
                            title: card.type.title,
                            status: auth.status,
                            text: auth.status.message
                        )
                        continue
                    }

                    let results = await client.callUbus(sessionId, commands: commands(for: card.type, device: device), timeoutSeconds: 15)
                    let formatted = formatOverview(card.type, results: results, device: device)
                    displays[card.guid] = OverviewDisplay(
                        card: card,
                        deviceName: device.name,
                        title: card.type.title,
                        status: results.first?.status ?? .error,
                        text: formatted.text,
                        sections: formatted.sections
                    )
                }
            }

            overviews = displays
            loading = false
        }
    }

    func refreshRealtimeGraphs(_ device: Device) {
        let identity = identities.first { $0.guid == device.identityGuid }
        Task {
            let client = clientFor(device, identity: identity)
            let auth = await client.authenticate()
            guard auth.status == .ok, let sessionId = auth.session else {
                realtimeGraphStates[device.guid] = RealtimeGraphState(message: auth.status.message)
                return
            }

            let devicePayload = await client.callUbus(
                sessionId,
                commands: [
                    UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"),
                    UbusCommand(objectName: "luci-rpc", method: "getWirelessDevices")
                ],
                timeoutSeconds: 8
            )
            let interfaces = realtimeInterfaceNames(devicePayload.first?.payload)
            let wifiInterfaces = realtimeWifiInterfaceNames(devicePayload[safe: 1]?.payload, fallback: device.wifiDevices)

            var commands = [
                UbusCommand(objectName: "luci", method: "getRealtimeStats", params: ["mode": .string("load")]),
                UbusCommand(objectName: "luci", method: "getRealtimeStats", params: ["mode": .string("conntrack")])
            ]
            let selectedInterfaces = Array(interfaces.prefix(4))
            let selectedWifi = Array(wifiInterfaces.prefix(3))
            commands.append(contentsOf: selectedInterfaces.map {
                UbusCommand(objectName: "luci", method: "getRealtimeStats", params: ["mode": .string("interface"), "device": .string($0)])
            })
            commands.append(contentsOf: selectedWifi.map {
                UbusCommand(objectName: "luci", method: "getRealtimeStats", params: ["mode": .string("wireless"), "device": .string($0)])
            })

            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 8)
            var graphs = realtimeLoadGraphs(results[safe: 0]?.payload)
            graphs.append(contentsOf: realtimeConnectionGraphs(results[safe: 1]?.payload))

            var index = 2
            for ifname in selectedInterfaces {
                graphs.append(contentsOf: realtimeBandwidthGraphs(results[safe: index]?.payload, interfaceName: ifname))
                index += 1
            }
            for ifname in selectedWifi {
                graphs.append(contentsOf: realtimeWirelessGraphs(results[safe: index]?.payload, interfaceName: ifname))
                index += 1
            }

            realtimeGraphStates[device.guid] = RealtimeGraphState(
                graphs: graphs.filter { !$0.series.isEmpty },
                updatedAt: Date(),
                message: graphs.isEmpty ? "No realtime graph data returned by LuCI." : ""
            )
        }
    }

    func ensureDeviceCapabilities(_ device: Device) {
        guard deviceCapabilities[device.guid]?.loaded != true else { return }
        loadDeviceCapabilities(device, showDetail: false)
    }

    func refreshDeviceCapabilities(_ device: Device, showDetail: Bool = true, showLoading: Bool = true) {
        loadDeviceCapabilities(device, showDetail: showDetail, showLoading: showLoading)
    }

    func systemPages(for device: Device) -> [SystemPage] {
        availableSystemPages(for: deviceCapabilities[device.guid])
    }

    func isSystemPageAvailable(_ page: SystemPage, for device: Device) -> Bool {
        systemPages(for: device).contains(page)
    }

    func isOverviewTypeAvailable(_ type: OverviewType, for device: Device) -> Bool {
        overviewTypeAvailable(type, capabilities: deviceCapabilities[device.guid], device: device)
    }

    func isNetworkPageAvailable(_ page: String, for device: Device) -> Bool {
        networkPageAvailable(rawValue: page, capabilities: deviceCapabilities[device.guid])
    }

    func hasLuciMenu(_ path: String, for device: Device) -> Bool {
        guard let capabilities = deviceCapabilities[device.guid], capabilities.loaded else { return true }
        guard capabilities.hasAnyEvidence else { return true }
        guard capabilities.hasMenuEvidence else { return true }
        return capabilities.hasMenu(path)
    }

    func hasExecutable(_ path: String, for device: Device) -> Bool {
        guard let capabilities = deviceCapabilities[device.guid], capabilities.loaded else { return true }
        guard capabilities.hasAnyEvidence else { return true }
        return capabilities.hasExecutable(path)
    }

    func hasConfig(_ name: String, for device: Device) -> Bool {
        guard let capabilities = deviceCapabilities[device.guid], capabilities.loaded else { return true }
        guard capabilities.hasAnyEvidence else { return true }
        return capabilities.hasConfig(name) || capabilities.hasFile("/etc/config/\(name)")
    }

    func hasFile(_ path: String, for device: Device) -> Bool {
        guard let capabilities = deviceCapabilities[device.guid], capabilities.loaded else { return true }
        guard capabilities.hasAnyEvidence else { return true }
        return capabilities.hasFile(path)
    }

    func hasDirectory(_ path: String, for device: Device) -> Bool {
        guard let capabilities = deviceCapabilities[device.guid], capabilities.loaded else { return true }
        guard capabilities.hasAnyEvidence else { return true }
        return capabilities.hasDirectory(path)
    }

    func hasPackage(_ name: String, for device: Device) -> Bool {
        guard let capabilities = deviceCapabilities[device.guid], capabilities.loaded else { return true }
        guard capabilities.hasAnyEvidence else { return true }
        return capabilities.hasPackage(name)
    }

    func luciApps(for device: Device, category: String) -> [LuciAppEntry] {
        luciAppEntries(capabilities: deviceCapabilities[device.guid], category: category)
    }

    func hasLuciCategory(_ category: String, for device: Device) -> Bool {
        guard let capabilities = deviceCapabilities[device.guid], capabilities.loaded else { return true }
        return !luciAppEntries(capabilities: capabilities, category: category).isEmpty
    }

    func loadLuciAppConfig(device: Device, app: LuciAppEntry) {
        loadUciConfig(device, title: "\(app.title) UCI", config: app.configName)
    }

    func openLuciAppPath(device: Device, app: LuciAppEntry) {
        runDeviceTask(device, title: app.title) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let path = app.actionPath.ifBlank(app.path)
            return await client.getLuciText(sessionId: sessionId, path: path, timeoutSeconds: 15).ifBlank("No data")
        }
    }

    private func loadDeviceCapabilities(_ device: Device, showDetail: Bool, showLoading: Bool = true) {
        runDeviceTask(device, title: "LuCI Capabilities", showDetail: showDetail, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else {
                let capabilities = DeviceCapabilities(loaded: true, luciInstalled: false, error: auth.status.message)
                self.deviceCapabilities[device.guid] = capabilities
                return auth.status.message
            }
            let capabilities = await fetchDeviceCapabilities(client: client, sessionId: sessionId)
            self.deviceCapabilities[device.guid] = capabilities
            return capabilitiesSummary(capabilities)
        }
    }

    func testDevice(_ device: Device) {
        runDeviceTask(device, title: "Connection Test") { _, auth in
            auth.status == .ok ? "Authentication succeeded" : auth.status.message
        }
    }

    func updateWifiDevices(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Update WIFI Interfaces", showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: wirelessStatusCommands(), timeoutSeconds: 12)
            let statusPayload = results[safe: 0]?.payload
            let configPayload = results[safe: 1]?.payload
            let networkDevicesPayload = results[safe: 2]?.payload
            let state = parseWirelessState(statusPayload: statusPayload, configPayload: configPayload, networkDevicesPayload: networkDevicesPayload)
            self.wirelessRadios[device.guid] = state.radios
            self.wirelessNetworks[device.guid] = state.networks
            let wifi = state.networks
                .map(\.interfaceName)
                .filter { !$0.isEmpty && $0 != "-" }
                .sorted()
            var updated = device
            updated.wifiDevices = wifi
            self.saveDevice(updated)
            return wifi.isEmpty ? "No WIFI interfaces found" : "WIFI interfaces: \(wifi.joined(separator: ", "))"
        }
    }

    func loadBoardInfo(_ device: Device) {
        runDeviceTask(device, title: "Device Info") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "system", method: "board"),
                UbusCommand(objectName: "system", method: "info"),
                UbusCommand(objectName: "luci", method: "getVersion")
            ], timeoutSeconds: 10)
            return results.map { $0.payload?.prettyPrinted ?? $0.status.message }.joined(separator: "\n\n")
        }
    }

    func loadSystemSettings(_ device: Device) {
        runDeviceTask(device, title: "System Settings") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await fetchSystemSettingsRPC(client: client, sessionId: sessionId)
            self.systemSettingsStates[device.guid] = parseSystemSettingsState(results)
            return systemSettingsText(results)
        }
    }

    func loadSystemTabState(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "System", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await fetchSystemSettingsRPC(client: client, sessionId: sessionId)
            self.systemSettingsStates[device.guid] = parseSystemSettingsState(results)
            return "System settings loaded"
        }
    }

    func refreshSystemLocalTime(_ device: Device) {
        runDeviceTask(device, title: "System Local Time", showDetail: false, showLoading: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci", method: "getUnixtime")
            ], timeoutSeconds: 8).first
            guard let localTime = unixTimeValue(result?.payload) else {
                return result?.status.message ?? ReplyStatus.error.message
            }
            var state = self.systemSettingsStates[device.guid] ?? SystemSettingsState()
            state.generalValues["localtime"] = String(localTime)
            if let index = state.generalRows.firstIndex(where: { $0.label == "Local Time" }) {
                state.generalRows[index] = InfoRow(label: "Local Time", value: formatUnixTime(localTime))
            }
            self.systemSettingsStates[device.guid] = state
            return "Local time loaded"
        }
    }

    func loadSystemGeneralSettings(_ device: Device) {
        runDeviceTask(device, title: "System General Settings") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await fetchSystemSettingsRPC(client: client, sessionId: sessionId)
            return ["[system info]", results[safe: 0]?.payload?.prettyPrinted ?? "", "[system uci]", results[safe: 4]?.payload?.prettyPrinted ?? ""].joined(separator: "\n")
        }
    }

    func loadSystemLoggingSettings(_ device: Device) {
        runDeviceTask(device, title: "System Logging Settings") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await fetchSystemSettingsRPC(client: client, sessionId: sessionId)
            return results[safe: 4]?.payload?.prettyPrinted ?? "No system UCI data"
        }
    }

    func loadSystemTimeSettings(_ device: Device) {
        runDeviceTask(device, title: "System Time Settings") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "system", method: "info"),
                UbusCommand(objectName: "luci", method: "getUnixtime"),
                UbusCommand(objectName: "luci", method: "getTimezones"),
                UbusCommand(objectName: "rc", method: "list", params: ["name": .string("sysntpd")]),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("system")])
            ], timeoutSeconds: 8)
            return results.map { $0.payload?.prettyPrinted ?? $0.status.message }.joined(separator: "\n\n")
        }
    }

    func loadSystemLanguageSettings(_ device: Device) {
        runDeviceTask(device, title: "System Language / Style") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("luci")]),
                UbusCommand(objectName: "luci", method: "getLanguages"),
                UbusCommand(objectName: "luci", method: "getThemes")
            ], timeoutSeconds: 8)
            return results.map { $0.payload?.prettyPrinted ?? $0.status.message }.joined(separator: "\n\n")
        }
    }

    func loadSystemSystemRaw(_ device: Device) {
        runDeviceTask(device, title: "System UCI") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("system")]),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("luci")])
            ], timeoutSeconds: 8)
            return ["[system]", results[safe: 0]?.payload?.prettyPrinted ?? "", "[luci]", results[safe: 1]?.payload?.prettyPrinted ?? ""].joined(separator: "\n")
        }
    }

    func syncSystemLocalTime(_ device: Device) {
        setSystemLocalTime(device: device, date: Date())
    }

    func setSystemLocalTime(device: Device, date: Date) {
        runDeviceTask(device, title: "Sync Local Time") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let now = floor(date.timeIntervalSince1970)
            let result = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci", method: "setLocaltime", params: ["localtime": .number(now)])
            ], timeoutSeconds: 8).first
            return result?.resultCode == 0 ? "Local time synced" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func syncSystemLocalTime(device: Device, date: Date, completion: @escaping (String) -> Void) {
        let identity = identities.first { $0.guid == device.identityGuid }
        Task {
            loading = true
            message = ""
            let client = clientFor(device, identity: identity)
            let auth = await client.authenticate()
            guard let sessionId = auth.session else {
                loading = false
                completion(auth.status.message)
                return
            }
            let now = floor(date.timeIntervalSince1970)
            var commands = [
                UbusCommand(objectName: "luci", method: "setLocaltime", params: ["localtime": .number(now)])
            ]
            if let hourCycle = systemHourCycleUciValue(systemSettingsStates[device.guid]?.generalValues["clock_hourcycle"] ?? "default") {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: ["config": .string("system"), "section": .string("@system[0]"), "values": .object(["clock_hourcycle": .string(hourCycle)])]))
                commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("system")]))
            } else {
                commands.append(UbusCommand(objectName: "uci", method: "delete", params: ["config": .string("system"), "section": .string("@system[0]"), "option": .string("clock_hourcycle")]))
                commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("system")]))
            }
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 8)
            let result = results.first
            let message = result?.resultCode == 0 ? "Local time synced" : (result?.status.message ?? ReplyStatus.error.message)
            loading = false
            completion(message)
        }
    }

    func restartSystemNtp(_ device: Device) {
        runDeviceTask(device, title: "Restart NTP") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await callInitAction(client: client, sessionId: sessionId, name: "sysntpd", action: "restart")
            return result?.resultCode == 0 ? "sysntpd restart accepted" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func restartSystemNtp(device: Device, completion: @escaping (String) -> Void) {
        let identity = identities.first { $0.guid == device.identityGuid }
        Task {
            loading = true
            message = ""
            let client = clientFor(device, identity: identity)
            let auth = await client.authenticate()
            guard let sessionId = auth.session else {
                loading = false
                completion(auth.status.message)
                return
            }
            let hourCycleCommands: [UbusCommand]
            if let hourCycle = systemHourCycleUciValue(systemSettingsStates[device.guid]?.generalValues["clock_hourcycle"] ?? "default") {
                hourCycleCommands = [
                    UbusCommand(objectName: "uci", method: "set", params: ["config": .string("system"), "section": .string("@system[0]"), "values": .object(["clock_hourcycle": .string(hourCycle)])]),
                    UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("system")])
                ]
            } else {
                hourCycleCommands = [
                    UbusCommand(objectName: "uci", method: "delete", params: ["config": .string("system"), "section": .string("@system[0]"), "option": .string("clock_hourcycle")]),
                    UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("system")])
                ]
            }
            _ = await client.callUbus(sessionId, commands: hourCycleCommands, timeoutSeconds: 8)
            let result = await callInitAction(client: client, sessionId: sessionId, name: "sysntpd", action: "restart")
            let message = result?.resultCode == 0 ? "sysntpd restart accepted" : (result?.status.message ?? ReplyStatus.error.message)
            loading = false
            completion(message)
        }
    }

    func refreshSystemSettings(_ device: Device) {
        loadSystemSettings(device)
    }

    func setSystemOption(device: Device, configName: String, sectionName: String, option: String, value: String, asList: Bool = false, reloadService: String? = nil) {
        setSystemOptions(device: device, configName: configName, sectionName: sectionName, values: [option: value], listOptions: asList ? Set([option]) : Set(), reloadService: reloadService)
    }

    func setSystemOptions(device: Device, configName: String, sectionName: String, values: [String: String], listOptions: Set<String> = Set(), reloadService: String? = nil) {
        runDeviceTask(device, title: "Set \(configName)") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var jsonValues: [String: JSONValue] = [:]
            for (key, value) in values {
                if listOptions.contains(key) {
                    jsonValues[key] = .array(value.split(separator: "\n")
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                        .map { .string($0) })
                } else {
                    jsonValues[key] = .string(value)
                }
            }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "set", params: ["config": .string(configName), "section": .string(sectionName), "values": .object(jsonValues)]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string(configName)])
            ], timeoutSeconds: 10)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            var messages = ["Saved \(values.keys.joined(separator: ", "))"]
            if let reloadService, !reloadService.isEmpty {
                let reload = await callInitAction(client: client, sessionId: sessionId, name: reloadService, action: "reload")
                messages.append(reload?.resultCode == 0 ? "\(reloadService) reload accepted" : (reload?.status.message ?? ReplyStatus.error.message))
            }
            return messages.joined(separator: "\n")
        }
    }

    func setSystemTimezone(device: Device, zone: String) {
        setSystemOptions(device: device, configName: "system", sectionName: "@system[0]", values: ["zonename": zone, "timezone": zone == "UTC" ? "UTC" : ""])
    }

    func setSystemNtpEnabled(device: Device, enabled: Bool) {
        setSystemOption(device: device, configName: "system", sectionName: "@timeserver[0]", option: "enabled", value: enabled ? "1" : "0")
        if enabled {
            restartSystemNtp(device)
        }
    }

    func setSystemGeneralOptions(device: Device, hostname: String, description: String, notes: String, timezone: String, clockTimeStyle: Bool, hourCycle: String, localTime: Date? = nil) {
        let state = systemSettingsStates[device.guid] ?? SystemSettingsState()
        let timezoneValue = state.timezoneValues[timezone] ?? (timezone == "UTC" ? "UTC" : "")
        let hourCycleValue = systemHourCycleUciValue(hourCycle)
        var values = [
            "hostname": hostname,
            "description": description,
            "notes": notes,
            "zonename": timezone,
            "timezone": timezoneValue,
            "clock_timestyle": clockTimeStyle ? "1" : "0"
        ]
        if let hourCycleValue {
            values["clock_hourcycle"] = hourCycleValue
        }
        setSystemOptions(
            device: device,
            configName: "system",
            sectionName: "@system[0]",
            values: values,
            reloadService: "system"
        )
        if hourCycleValue == nil {
            deleteUciOption(device: device, configName: "system", sectionName: "@system[0]", option: "clock_hourcycle", showDetail: false)
        }
        if let localTime {
            setSystemLocalTime(device: device, date: localTime)
        }
    }

    func setSystemLoggingOptions(device: Device, values: [String: String]) {
        let optionalOptions = ["log_size", "log_ip", "log_port", "log_file"]
        var setValues: [String: String] = [
            "log_proto": normalizedSystemLogProtocol(values["log_proto"] ?? "udp"),
            "conloglevel": normalizedSystemLogOutputLevel(values["conloglevel"] ?? "8"),
            "cronloglevel": normalizedSystemCronLogLevel(values["cronloglevel"] ?? "7")
        ]
        var deleteOptions: [String] = []
        for option in optionalOptions {
            let value = (values[option] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if value.isEmpty {
                deleteOptions.append(option)
            } else {
                setValues[option] = value
            }
        }

        runDeviceTask(device, title: "Set system logging") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var commands = deleteOptions.map {
                UbusCommand(objectName: "uci", method: "delete", params: ["config": .string("system"), "section": .string("@system[0]"), "option": .string($0)])
            }
            commands.append(UbusCommand(objectName: "uci", method: "set", params: ["config": .string("system"), "section": .string("@system[0]"), "values": .object(setValues.mapValues { .string($0) })]))
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("system")]))

            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 10)
            let requiredResults = results.dropFirst(deleteOptions.count)
            guard requiredResults.allSatisfy({ $0.resultCode == 0 }) else {
                return requiredResults.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            let reload = await callInitAction(client: client, sessionId: sessionId, name: "log", action: "reload")
            return [
                "Saved system logging",
                reload?.resultCode == 0 ? "log reload accepted" : (reload?.status.message ?? ReplyStatus.error.message)
            ].joined(separator: "\n")
        }
    }

    func setSystemNtpOptions(device: Device, enabled: Bool, provideServer: Bool, useDhcp: Bool, servers: String) {
        let values: [String: String] = [
            "enabled": enabled ? "1" : "0",
            "enable_server": provideServer ? "1" : "0",
            "use_dhcp": useDhcp ? "1" : "0",
            "server": servers
        ]
        setSystemOptions(device: device, configName: "system", sectionName: "@timeserver[0]", values: values, listOptions: ["server"], reloadService: "sysntpd")
        if enabled {
            restartSystemNtp(device)
        }
    }

    func setLuciLanguageStyle(device: Device, language: String, design: String, tableFilters: Bool) {
        setSystemOptions(
            device: device,
            configName: "luci",
            sectionName: "main",
            values: [
                "lang": language,
                "mediaurlbase": design,
                "tablefilters": tableFilters ? "1" : "0"
            ]
        )
    }

    func runUbusRPC(device: Device, objectName: String, method: String, paramsJSON: String = "{}") {
        runDeviceTask(device, title: "ubus \(objectName) \(method)") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let params = parseJSONObject(paramsJSON) ?? [:]
            let result = await client.callUbus(sessionId, commands: [UbusCommand(objectName: objectName, method: method, params: params)], timeoutSeconds: 20).first
            return result?.json.map { JSONValue.object($0).prettyPrinted } ?? result?.status.message ?? ReplyStatus.error.message
        }
    }

    func runLuciRequest(device: Device, path: String, method: String, paramsJSON: String = "{}") {
        runDeviceTask(device, title: "LuCI \(method.uppercased())") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let params = parseJSONObject(paramsJSON)?.compactMapValues { $0.stringValue } ?? [:]
            if method.lowercased() == "post" {
                return await client.postLuciText(sessionId: sessionId, path: path, params: params, timeoutSeconds: 30).ifBlank("No data")
            }
            return await client.getLuciText(sessionId: sessionId, path: path, params: params, timeoutSeconds: 30).ifBlank("No data")
        }
    }

    func runCgiCommand(device: Device, command: String) {
        runDeviceTask(device, title: "cgi-exec") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: command).ifBlank("No data")
        }
    }

    func deleteUciOption(device: Device, configName: String, sectionName: String, option: String, showDetail: Bool = true) {
        runDeviceTask(device, title: "Delete UCI Option", showDetail: showDetail) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: ["config": .string(configName), "section": .string(sectionName), "option": .string(option)]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string(configName)])
            ], timeoutSeconds: 10)
            return results.allSatisfy { $0.resultCode == 0 } ? "Deleted \(option)" : results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
        }
    }

    func commitUciConfig(device: Device, configName: String) {
        runUbusRPC(device: device, objectName: "uci", method: "commit", paramsJSON: #"{"config":"\#(configName)"}"#)
    }

    func loadSystemLog(_ device: Device) {
        runDeviceTask(device, title: "System Log") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: systemLogCommands(), timeoutSeconds: 30)
            return systemLogText(primary: results[safe: 0]?.payload, fallbacks: Array(results.dropFirst()).map(execText))
        }
    }

    func loadKernelLog(_ device: Device) {
        runDeviceTask(device, title: "Kernel Log") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [fileExecCommand("/bin/dmesg", "-r")], timeoutSeconds: 15).first
            return kernelLogText(execText(result))
        }
    }

    func signalProcess(device: Device, pid: String, signal: Int) {
        runDeviceTask(device, title: "Signal Process") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let trimmedPid = pid.trimmingCharacters(in: .whitespacesAndNewlines)
            guard Int(trimmedPid) != nil else { return "Invalid PID: \(pid)" }
            let result = await client.callUbus(sessionId, commands: [fileExecCommand("/bin/kill", "-\(signal)", trimmedPid)], timeoutSeconds: 8).first
            if result?.resultCode == 0 {
                self.refreshOverview()
                return "Signal \(signal) sent to \(trimmedPid)"
            }
            let error = execText(result)
            return error.isEmpty ? (result?.status.message ?? ReplyStatus.error.message) : error
        }
    }

    func reboot(_ device: Device) {
        runDeviceTask(device, title: "Reboot") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [fileExecCommand("/sbin/reboot")], timeoutSeconds: 8).first
            return result?.resultCode == 0 ? "Reboot command accepted" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func openServices(_ device: Device) {
        runDeviceTask(device, title: "Services") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let items = await loadServiceItems(client: client, sessionId: sessionId)
            self.services[device.guid] = items
            return items.map {
                "\(self.serviceDisplayName(device: device, serviceName: $0.name)): running=\($0.running ? "yes" : "no"), enabled=\($0.enabled ? "yes" : "no")"
            }.joined(separator: "\n")
        }
    }

    func serviceAlias(device: Device, serviceName: String) -> String {
        serviceAliases[serviceAliasKey(device: device, serviceName: serviceName)] ?? ""
    }

    func serviceDisplayName(device: Device, serviceName: String, fallbackName: String? = nil) -> String {
        let fallback = fallbackName?.ifBlank(serviceName) ?? serviceName
        return serviceAlias(device: device, serviceName: serviceName).ifBlank(fallback)
    }

    func setServiceAlias(device: Device, serviceName: String, alias: String) {
        let key = serviceAliasKey(device: device, serviceName: serviceName)
        let trimmed = alias.trimmingCharacters(in: .whitespacesAndNewlines)
        var aliases = serviceAliases
        if trimmed.isEmpty || trimmed == serviceName {
            aliases.removeValue(forKey: key)
        } else {
            aliases[key] = trimmed
        }
        serviceAliases = aliases
        store.serviceAliases = aliases
        message = trimmed.isEmpty || trimmed == serviceName ? "Service rename cleared" : "Service renamed"
    }

    func setServiceAction(device: Device, serviceName: String, action: String) {
        runDeviceTask(device, title: "\(serviceName) \(action)") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await callInitAction(client: client, sessionId: sessionId, name: serviceName, action: action)
            return result?.status == .ok ? "Done" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func setStartupServiceAction(device: Device, serviceName: String, action: String) {
        runDeviceTask(device, title: "\(serviceName) \(action)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await callInitAction(client: client, sessionId: sessionId, name: serviceName, action: action)
            let services = await loadServiceItems(client: client, sessionId: sessionId)
            var state = self.startupStates[device.guid] ?? StartupState()
            state.services = services.filter { !$0.name.isEmpty }
            self.startupStates[device.guid] = state
            self.services[device.guid] = services
            return result?.status == .ok ? "Done" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    private func serviceAliasKey(device: Device, serviceName: String) -> String {
        "\(device.guid):\(serviceName)"
    }

    func closeServices(device: Device? = nil) {
        if let device {
            services[device.guid] = []
        } else {
            services = [:]
        }
    }

    func loadInterfaces(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Interfaces", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: interfaceStatusCommands(), timeoutSeconds: 10)
            let networkConfig = await configPayloadWithFallback(
                primary: results[safe: 2],
                client: client,
                sessionId: sessionId,
                config: "network",
                luciPaths: ["admin/network/network"]
            )
            let interfaceItems = parseInterfaceItems(
                results[safe: 0]?.payload,
                devicesPayload: results[safe: 1]?.payload
            )
            self.interfaces[device.guid] = parseInterfaceItems(
                results[safe: 0]?.payload,
                devicesPayload: results[safe: 1]?.payload
            ).ifEmpty(parseConfiguredInterfaceItems(networkConfig))
            self.networkDevices[device.guid] = parseNetworkDeviceItems(
                runtimePayload: results[safe: 1]?.payload,
                networkConfigPayload: networkConfig
            )
            self.networkGlobalRows[device.guid] = parseNetworkGlobalRows(networkConfig)
            self.networkGlobalSections[device.guid] = parseNetworkGlobalSections(networkConfig)
            self.networkSupportsATMBridge[device.guid] = parseATMBridgeSupport(results[safe: 3])
            return interfaceItems.isEmpty
                ? sectionText(OverviewSection(title: "Configured Interfaces", rows: self.interfaces[device.guid]?.flatMap(\.rows) ?? []))
                : formatNetworkInterfaces(results[safe: 0]?.payload)
        }
    }

    func refreshInterfaces(_ device: Device, showLoading: Bool = true) {
        loadInterfaces(device, showLoading: showLoading)
    }

    func closeInterfaces(device: Device? = nil) {
        if let device {
            interfaces[device.guid] = []
        } else {
            interfaces = [:]
        }
    }

    func restartInterface(device: Device, interfaceName: String) {
        setInterfaceAction(device: device, interfaceName: interfaceName, command: "/sbin/ifup", label: "restart")
    }

    func startInterface(device: Device, interfaceName: String) {
        setInterfaceAction(device: device, interfaceName: interfaceName, command: "/sbin/ifup", label: "start")
    }

    func stopInterface(device: Device, interfaceName: String) {
        setInterfaceAction(device: device, interfaceName: interfaceName, command: "/sbin/ifdown", label: "stop")
    }

    func setInterfaceAction(device: Device, interfaceName: String, command: String, label: String? = nil) {
        runDeviceTask(device, title: "\(interfaceName) \(label ?? command)") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [
                fileExecCommand(command, interfaceName)
            ], timeoutSeconds: 10).first
            let refreshed = await client.callUbus(sessionId, commands: interfaceStatusCommands(), timeoutSeconds: 10)
            let networkConfig = await configPayloadWithFallback(
                primary: refreshed[safe: 2],
                client: client,
                sessionId: sessionId,
                config: "network",
                luciPaths: ["admin/network/network"]
            )
            self.interfaces[device.guid] = parseInterfaceItems(
                refreshed[safe: 0]?.payload,
                devicesPayload: refreshed[safe: 1]?.payload
            ).ifEmpty(parseConfiguredInterfaceItems(networkConfig))
            self.networkDevices[device.guid] = parseNetworkDeviceItems(
                runtimePayload: refreshed[safe: 1]?.payload,
                networkConfigPayload: networkConfig
            )
            self.networkGlobalRows[device.guid] = parseNetworkGlobalRows(networkConfig)
            self.networkGlobalSections[device.guid] = parseNetworkGlobalSections(networkConfig)
            self.networkSupportsATMBridge[device.guid] = parseATMBridgeSupport(refreshed[safe: 3])
            return result?.resultCode == 0 ? "\(interfaceName) \(label ?? command) accepted" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func addNetworkInterface(device: Device, name: String, protocolName: String, deviceName: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            message = "Interface name is required"
            return
        }
        let proto = protocolName.trimmingCharacters(in: .whitespacesAndNewlines).ifBlank("none")
        let netdev = deviceName.trimmingCharacters(in: .whitespacesAndNewlines)
        runDeviceTask(device, title: "Add Interface", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let existing = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("network")])
            ], timeoutSeconds: 8).first?.payload
            if networkConfigValues(existing)[trimmedName] != nil {
                return "Interface name already exists: \(trimmedName)"
            }
            var values: [String: JSONValue] = ["proto": .string(proto)]
            if !netdev.isEmpty {
                values["device"] = .string(netdev)
            }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("network"),
                    "type": .string("interface"),
                    "name": .string(trimmedName),
                    "values": .object(values)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshInterfaces(device)
            return "Interface added: \(trimmedName)"
        }
    }

    func updateNetworkInterface(device: Device, name: String, protocolName: String, deviceName: String, disabled: Bool, autoStart: Bool) {
        let proto = protocolName.trimmingCharacters(in: .whitespacesAndNewlines).ifBlank("none")
        var values: [String: String] = [
            "proto": proto,
            "disabled": disabled ? "1" : "0",
            "auto": autoStart ? "1" : "0"
        ]
        let netdev = deviceName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !netdev.isEmpty {
            values["device"] = netdev
        }
        setNetworkSectionOptions(device: device, sectionName: name, values: values, title: "Edit Interface")
    }

    func deleteNetworkInterface(device: Device, name: String) {
        deleteNetworkSection(device: device, sectionName: name, title: "Delete Interface")
    }

    func updateNetworkGlobalOptions(device: Device, values: [String: String]) {
        let globalKeys: Set<String> = [
            "ula_prefix",
            "dhcp_default_duid",
            "multipath",
            "tcp_l3mdev",
            "udp_l3mdev",
            "packet_steering",
            "steering_flows"
        ]
        let dslKeys: Set<String> = [
            "annex",
            "tone",
            "xfer_mode",
            "line_mode",
            "ds_snr_offset",
            "firmware"
        ]
        let globalValues = values.filter { globalKeys.contains($0.key) }
        let dslValues = values.filter { dslKeys.contains($0.key) }
        runDeviceTask(device, title: "Global Network Options", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var commands: [UbusCommand] = []
            if !globalValues.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("network"),
                    "section": .string("@globals[0]"),
                    "values": .object(globalValues.mapValues { .string($0) })
                ]))
            }
            if !dslValues.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("network"),
                    "section": .string("@dsl[0]"),
                    "values": .object(dslValues.mapValues { .string($0) })
                ]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")]))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshInterfaces(device)
            return "Global network options saved"
        }
    }

    func saveNetworkDeviceConfig(device: Device, sectionName: String, name: String, type: String, mac: String, mtu: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            message = "Device name is required"
            return
        }
        var values: [String: String] = ["name": trimmedName]
        let trimmedType = type.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedType.isEmpty, trimmedType != "ethernet" {
            values["type"] = trimmedType
        }
        let trimmedMac = mac.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedMac.isEmpty {
            values["macaddr"] = trimmedMac
        }
        let trimmedMtu = mtu.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedMtu.isEmpty {
            values["mtu"] = trimmedMtu
        }

        if sectionName.hasPrefix("dev:") || sectionName.isEmpty {
            addNetworkDeviceConfig(device: device, values: values)
        } else {
            setNetworkSectionOptions(device: device, sectionName: sectionName, values: values, title: "Edit Device")
        }
    }

    func deleteNetworkDeviceConfig(device: Device, sectionName: String) {
        guard !sectionName.hasPrefix("dev:") else {
            message = "This device is not configured"
            return
        }
        deleteNetworkSection(device: device, sectionName: sectionName, title: "Unconfigure Device")
    }

    func addATMBridge(device: Device) {
        runDeviceTask(device, title: "Add ATM Bridge", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let existing = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("network")])
            ], timeoutSeconds: 8).first?.payload
            let maxUnit = networkConfigValues(existing)
                .compactMap { _, value -> Int? in
                    guard let object = value.objectValue,
                          (object[".type"]?.stringValue ?? object["type"]?.stringValue) == "atm-bridge" else {
                        return nil
                    }
                    return object["unit"]?.intValue
                }
                .max() ?? -1
            let values: [String: JSONValue] = [
                "unit": .string(String(maxUnit + 1)),
                "atmdev": .string("0"),
                "encaps": .string("llc"),
                "payload": .string("bridged"),
                "vci": .string("35"),
                "vpi": .string("8")
            ]
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("network"),
                    "type": .string("atm-bridge"),
                    "values": .object(values)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshInterfaces(device)
            return "ATM bridge added"
        }
    }

    private func addNetworkDeviceConfig(device: Device, values: [String: String]) {
        runDeviceTask(device, title: "Add Device Configuration", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let jsonValues = values.reduce(into: [String: JSONValue]()) { result, item in
                result[item.key] = .string(item.value)
            }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("network"),
                    "type": .string("device"),
                    "values": .object(jsonValues)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshInterfaces(device)
            return "Device configuration added"
        }
    }

    private func setNetworkSectionOptions(device: Device, sectionName: String, values: [String: String], title: String) {
        runDeviceTask(device, title: title, showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let jsonValues = values.reduce(into: [String: JSONValue]()) { result, item in
                result[item.key] = .string(item.value)
            }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("network"),
                    "section": .string(sectionName),
                    "values": .object(jsonValues)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshInterfaces(device)
            return "Network saved"
        }
    }

    private func deleteNetworkSection(device: Device, sectionName: String, title: String) {
        runDeviceTask(device, title: title, showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("network"),
                    "section": .string(sectionName)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshInterfaces(device)
            return "Network section deleted"
        }
    }

    func openWifiClients(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "WIFI Clients", showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let clients = await loadWifiClientItems(client: client, sessionId: sessionId, device: device)
            self.wifiClients[device.guid] = clients
            return clients.map { "\($0.interfaceName) \($0.mac) \($0.hostname) \($0.signal)" }.joined(separator: "\n")
        }
    }

    func closeWifiClients(device: Device? = nil) {
        if let device {
            wifiClients[device.guid] = []
        } else {
            wifiClients = [:]
        }
    }

    func disconnectWifiClient(device: Device, interfaceName: String, mac: String) {
        runDeviceTask(device, title: "Disconnect WIFI Client") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "hostapd.\(interfaceName)", method: "del_client", params: [
                    "addr": .string(mac),
                    "deauth": .bool(true),
                    "reason": .number(1),
                    "ban_time": .number(3000)
                ])
            ], timeoutSeconds: 8).first
            let clients = await loadWifiClientItems(client: client, sessionId: sessionId, device: device)
            self.wifiClients[device.guid] = clients
            return result?.resultCode == 0 ? "Disconnect accepted: \(mac)" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func refreshWireless(_ device: Device) {
        updateWifiDevices(device)
    }

    func reloadWireless(device: Device) {
        runDeviceTask(device, title: "Reload Wireless", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [fileExecCommand("/sbin/wifi", "reload")], timeoutSeconds: 20).first
            await self.refreshWirelessState(client: client, sessionId: sessionId, device: device)
            return result?.resultCode == 0 ? "Wireless reload accepted" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func restartWirelessRadio(device: Device, radioName: String) {
        runDeviceTask(device, title: "Restart \(radioName)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [fileExecCommand("/sbin/wifi", "up", radioName)], timeoutSeconds: 20).first
            await self.refreshWirelessState(client: client, sessionId: sessionId, device: device)
            return result?.resultCode == 0 ? "\(radioName) restart accepted" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func setWirelessRadioEnabled(device: Device, radioName: String, enabled: Bool) {
        setWirelessSection(device: device, sectionName: radioName, values: ["disabled": .string(enabled ? "0" : "1")], title: enabled ? "Enable Radio" : "Disable Radio")
    }

    func setWirelessNetworkEnabled(device: Device, sectionName: String, enabled: Bool) {
        setWirelessSection(device: device, sectionName: sectionName, values: ["disabled": .string(enabled ? "0" : "1")], title: enabled ? "Enable Wireless Network" : "Disable Wireless Network")
    }

    func saveWirelessNetwork(device: Device, item: WirelessNetworkItem?, radioName: String, ssid: String, mode: String, network: String, encryption: String, key: String, hidden: Bool, disabled: Bool) {
        let trimmedRadio = radioName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSSID = ssid.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedRadio.isEmpty else {
            message = "Radio is required"
            return
        }
        guard !trimmedSSID.isEmpty || mode == "sta" else {
            message = "SSID is required"
            return
        }

        var values: [String: JSONValue] = [
            "device": .string(trimmedRadio),
            "mode": .string(mode),
            "network": .array(network
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .map { .string($0) }),
            "ssid": .string(trimmedSSID),
            "encryption": .string(encryption.isEmpty ? "none" : encryption),
            "hidden": .string(hidden ? "1" : "0"),
            "disabled": .string(disabled ? "1" : "0")
        ]
        let trimmedKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if encryption != "none", !trimmedKey.isEmpty {
            values["key"] = .string(trimmedKey)
        }

        if let item {
            setWirelessSection(device: device, sectionName: item.sectionName, values: values, title: "Edit Wireless Network")
        } else {
            addWirelessNetwork(device: device, values: values)
        }
    }

    func deleteWirelessNetwork(device: Device, sectionName: String) {
        runDeviceTask(device, title: "Delete Wireless Network", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("wireless"),
                    "section": .string(sectionName)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("wireless")]),
                fileExecCommand("/sbin/wifi", "reload")
            ], timeoutSeconds: 20)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshWirelessState(client: client, sessionId: sessionId, device: device)
            return "Wireless network deleted"
        }
    }

    func scanWireless(device: Device, radioName: String? = nil) {
        runDeviceTask(device, title: "Wireless Scan") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var currentDevice = device
            if currentDevice.wifiDevices.isEmpty {
                await self.refreshWirelessState(client: client, sessionId: sessionId, device: device)
                currentDevice.wifiDevices = self.devices.first { $0.guid == device.guid }?.wifiDevices ?? []
            }
            let targets = wirelessScanTargets(device: currentDevice, radioName: radioName, radios: self.wirelessRadios[device.guid] ?? [], networks: self.wirelessNetworks[device.guid] ?? [])
            let commands = targets.isEmpty
                ? [UbusCommand(objectName: "iwinfo", method: "scan")]
                : targets.map { UbusCommand(objectName: "iwinfo", method: "scan", params: ["device": .string($0.interfaceName)]) }
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 25)
            let scans = parseWirelessScanItems(results: results, targets: targets)
            self.wirelessScans[device.guid] = scans
            return scans.isEmpty
                ? "No wireless networks found"
                : scans.map { "\($0.radioName) \($0.ssid.ifBlank("<hidden>")) \($0.bssid) ch \($0.channel) \($0.signal) \($0.encryption)" }.joined(separator: "\n")
        }
    }

    private func addWirelessNetwork(device: Device, values: [String: JSONValue]) {
        runDeviceTask(device, title: "Add Wireless Network", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("wireless"),
                    "type": .string("wifi-iface"),
                    "values": .object(values)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("wireless")]),
                fileExecCommand("/sbin/wifi", "reload")
            ], timeoutSeconds: 20)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshWirelessState(client: client, sessionId: sessionId, device: device)
            return "Wireless network added"
        }
    }

    private func setWirelessSection(device: Device, sectionName: String, values: [String: JSONValue], deleteOptions: [String] = [], title: String) {
        runDeviceTask(device, title: title, showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var commands = deleteOptions.map { option in
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("wireless"),
                    "section": .string(sectionName),
                    "option": .string(option)
                ])
            }
            if !values.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("wireless"),
                    "section": .string(sectionName),
                    "values": .object(values)
                ]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("wireless")]))
            commands.append(fileExecCommand("/sbin/wifi", "reload"))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 20)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshWirelessState(client: client, sessionId: sessionId, device: device)
            return "Wireless saved"
        }
    }

    private func refreshWirelessState(client: OpenWrtClient, sessionId: String, device: Device) async {
        let results = await client.callUbus(sessionId, commands: wirelessStatusCommands(), timeoutSeconds: 12)
        let state = parseWirelessState(
            statusPayload: results[safe: 0]?.payload,
            configPayload: results[safe: 1]?.payload,
            networkDevicesPayload: results[safe: 2]?.payload
        )
        wirelessRadios[device.guid] = state.radios
        wirelessNetworks[device.guid] = state.networks
        var updated = device
        updated.wifiDevices = state.networks.map(\.interfaceName).filter { !$0.isEmpty && $0 != "-" }.sorted()
        saveDevice(updated)
    }

    func runDiagnostics(_ device: Device, host: String = "openwrt.org") {
        runDeviceTask(device, title: "Diagnostics") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: "ping -c 4 \(shellQuote(host)); nslookup \(shellQuote(host)); traceroute \(shellQuote(host))")
        }
    }

    func loadNetworkDiagnostics(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Diagnostics", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: networkDiagnosticsCommands(), timeoutSeconds: 10)
            self.networkDiagnostics[device.guid] = parseNetworkDiagnosticsState(results)
            return "Diagnostics loaded"
        }
    }

    func runNetworkDiagnostic(device: Device, command: NetworkDiagnosticCommand, target: String) {
        let trimmedTarget = target.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTarget.isEmpty else {
            networkDiagnosticOutputs[device.guid] = "No target specified"
            return
        }
        runDeviceTask(device, title: command.title, showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            self.networkDiagnosticOutputs[device.guid] = "Running \(command.title)..."
            let text = await client.executeCgiExecDirectStreaming(
                sessionId: sessionId,
                command: command.executable,
                arguments: command.arguments(target: trimmedTarget),
                includeStderr: true,
                timeoutSeconds: command.timeoutSeconds
            ) { output in
                await MainActor.run {
                    self.networkDiagnosticOutputs[device.guid] = output
                }
            }
            self.networkDiagnosticOutputs[device.guid] = text
            return text
        }
    }

    func loadInstalledSoftware(_ device: Device, query: String = "", showLoading: Bool = true) {
        loadSoftware(device, mode: .installed, showLoading: showLoading)
    }

    func loadAvailableSoftware(_ device: Device, query: String = "", showLoading: Bool = true) {
        loadSoftware(device, mode: .available, showLoading: showLoading)
    }

    func loadSoftwareUpdates(_ device: Device, query: String = "", showLoading: Bool = true) {
        loadSoftware(device, mode: .updates, showLoading: showLoading)
    }

    func updateSoftwareLists(_ device: Device) {
        runDeviceTask(device, title: "Update Package Lists") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let updateOutput = await executePackageManagerCall(
                client: client,
                sessionId: sessionId,
                arguments: ["update"],
                fallbackCommand: "if [ -x /usr/bin/apk ] || [ -x /bin/apk ]; then apk update; else opkg update; fi",
                includeStderr: true,
                timeoutSeconds: 120
            )
            let snapshot = await loadSoftwareSnapshot(client: client, sessionId: sessionId, timeoutSeconds: 120)
            let available = parsePackageList(snapshot.availableOutput, installed: false)
            let installed = parsePackageList(snapshot.installedOutput, installed: true)
            self.softwareAvailablePackages[device.guid] = mergeSoftwareAvailability(available: available, installed: installed)
            self.softwareInstalledPackages[device.guid] = mergeSoftwareInstalled(installed: installed, available: available)
            self.softwarePackages[device.guid] = self.softwareAvailablePackages[device.guid] ?? []
            self.softwareDiskSpace[device.guid] = parseSoftwareDiskSpace(fromMountPoints: snapshot.mounts).ifBlank("unknown")
            return [
                updateOutput,
                "__OPMGR_AVAILABLE__",
                snapshot.availableOutput,
                "__OPMGR_INSTALLED__",
                snapshot.installedOutput
            ].filter { !$0.isEmpty }.joined(separator: "\n")
        }
    }

    func installSoftwarePackage(_ device: Device, packageNameOrURL: String) {
        runDeviceTask(device, title: "Install Package") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: "if [ -x /usr/libexec/package-manager-call ]; then /usr/libexec/package-manager-call install \(shellQuote(packageNameOrURL)); elif [ -x /usr/bin/apk ]; then apk add \(shellQuote(packageNameOrURL)); else opkg install \(shellQuote(packageNameOrURL)); fi", includeStderr: true, timeoutSeconds: 180)
        }
    }

    func upgradeSoftwarePackage(_ device: Device, packageName: String) {
        let trimmed = packageName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        runDeviceTask(device, title: "Upgrade Package") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(
                sessionId: sessionId,
                command: "if [ -x /usr/libexec/package-manager-call ]; then /usr/libexec/package-manager-call upgrade \(shellQuote(trimmed)); elif [ -x /usr/bin/apk ]; then apk upgrade \(shellQuote(trimmed)); else opkg upgrade \(shellQuote(trimmed)); fi",
                includeStderr: true,
                timeoutSeconds: 180
            )
        }
    }

    func installLocalSoftwarePackage(device: Device, fileURL: URL) {
        runDeviceTask(device, title: "Install Local Package") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let accessing = fileURL.startAccessingSecurityScopedResource()
            defer {
                if accessing {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }
            guard let data = try? Data(contentsOf: fileURL) else { return "Unable to read selected package" }
            let filename = fileURL.lastPathComponent.ifBlank("package")
            let remotePath = "/tmp/\(filename)"
            let upload = await client.uploadCgiFile(sessionId: sessionId, remotePath: remotePath, filename: filename, data: data, timeoutSeconds: 180)
            let install = await client.executeCgiExec(
                sessionId: sessionId,
                command: "if [ -x /usr/libexec/package-manager-call ]; then /usr/libexec/package-manager-call install \(shellQuote(remotePath)); elif [ -x /usr/bin/apk ]; then apk add \(shellQuote(remotePath)); else opkg install \(shellQuote(remotePath)); fi",
                includeStderr: true,
                timeoutSeconds: 180
            )
            return [upload, install].filter { !$0.isEmpty }.joined(separator: "\n")
        }
    }

    func removeSoftwarePackage(device: Device, packageName: String) {
        let trimmed = packageName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        runDeviceTask(device, title: "Remove Package") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(
                sessionId: sessionId,
                command: "if [ -x /usr/libexec/package-manager-call ]; then /usr/libexec/package-manager-call remove --force-removal-of-dependent-packages --autoremove \(shellQuote(trimmed)); elif [ -x /usr/bin/apk ]; then apk del \(shellQuote(trimmed)); else opkg remove --autoremove \(shellQuote(trimmed)); fi",
                includeStderr: true,
                timeoutSeconds: 120
            )
        }
    }

    func loadPackageManagerConfig(_ device: Device) {
        runDeviceTask(device, title: "Package Manager Config") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(
                sessionId: sessionId,
                command: "if [ -x /usr/bin/apk ]; then for f in /etc/apk/repositories /etc/apk/repositories.d/distfeeds.list /etc/apk/repositories.d/customfeeds.list; do [ -f \"$f\" ] || continue; echo \"--- $f\"; /bin/cat \"$f\"; done; else for f in /etc/opkg.conf /etc/opkg/*.conf; do [ -f \"$f\" ] || continue; echo \"--- $f\"; /bin/cat \"$f\"; done; fi 2>&1"
            )
        }
    }

    func loadLocalStartup(_ device: Device) {
        readFile(device, title: "Local Startup", path: "/etc/rc.local")
    }

    func loadStartupState(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Startup", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let rcLocal = await readRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/rc.local")
            let services = await loadServiceItems(client: client, sessionId: sessionId)
            self.startupStates[device.guid] = StartupState(services: services.filter { !$0.name.isEmpty }, rcLocal: rcLocal)
            self.services[device.guid] = services
            return "Startup loaded"
        }
    }

    func saveLocalStartup(device: Device, text: String) {
        runDeviceTask(device, title: "Save Local Startup", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let normalized = normalizedScriptText(text)
            let output = await writeRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/rc.local", text: normalized, mode: "0755")
            var state = self.startupStates[device.guid] ?? StartupState()
            state.rcLocal = normalized
            self.startupStates[device.guid] = state
            self.message = output.ifBlank("Local startup saved")
            return output.ifBlank("Local startup saved")
        }
    }

    func loadScheduledTasks(_ device: Device) {
        readFile(device, title: "Scheduled Tasks", path: "/etc/crontabs/root")
    }

    func loadScheduledTasksState(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Scheduled Tasks", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let crontab = await readRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/crontabs/root")
            self.scheduledTaskStates[device.guid] = ScheduledTasksState(crontab: crontab)
            return "Scheduled tasks loaded"
        }
    }

    func saveScheduledTasks(device: Device, text: String) {
        runDeviceTask(device, title: "Save Scheduled Tasks", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let normalized = normalizedScriptText(text)
            let writeOutput = await writeRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/crontabs/root", text: normalized, mode: "0600")
            let reload = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "rc", method: "init", params: ["name": .string("cron"), "action": .string("reload")])
            ], timeoutSeconds: 8).first
            self.scheduledTaskStates[device.guid] = ScheduledTasksState(crontab: normalized)
            let result = reload?.resultCode == 0 ? "cron reload accepted" : (reload?.status.message ?? ReplyStatus.error.message)
            self.message = [writeOutput, result].filter { !$0.isEmpty }.joined(separator: "\n")
            return self.message
        }
    }

    func reloadCron(_ device: Device) {
        runDeviceTask(device, title: "Reload Cron") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "rc", method: "init", params: ["name": .string("cron"), "action": .string("reload")])
            ], timeoutSeconds: 8).first
            return result?.resultCode == 0 ? "cron reload accepted" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func loadLedConfigurationState(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "LED Configuration", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci", method: "getLEDs"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("system")])
            ], timeoutSeconds: 10)
            self.ledConfigurationStates[device.guid] = parseLedConfigurationState(results: results)
            return "LED configuration loaded"
        }
    }

    func saveLedConfiguration(device: Device, sectionName: String, values: [String: String]) {
        let cleanValues = values.filter { !$0.key.isEmpty && !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        runDeviceTask(device, title: "Save LED Configuration", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var commands: [UbusCommand] = []
            let targetSection = sectionName.trimmingCharacters(in: .whitespacesAndNewlines)
            if targetSection.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("system"),
                    "type": .string("led"),
                    "values": .object(cleanValues.mapValues { .string($0) })
                ]))
            } else {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("system"),
                    "section": .string(targetSection),
                    "values": .object(cleanValues.mapValues { .string($0) })
                ]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("system")]))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 12)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.loadLedConfigurationState(device)
            return "LED configuration saved"
        }
    }

    func deleteLedConfiguration(device: Device, sectionName: String) {
        let trimmed = sectionName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        runDeviceTask(device, title: "Delete LED Configuration", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("system"),
                    "section": .string(trimmed)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("system")])
            ], timeoutSeconds: 12)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.loadLedConfigurationState(device)
            return "LED configuration deleted"
        }
    }

    func loadMountPoints(_ device: Device) {
        runDeviceTask(device, title: "Mount Points") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci", method: "getBlockDevices"),
                UbusCommand(objectName: "luci", method: "getMountPoints"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("fstab")])
            ], timeoutSeconds: 8)
            let blockInfo = await client.executeCgiExec(sessionId: sessionId, command: "/sbin/block info 2>&1")
            let filesystems = await client.executeCgiExec(sessionId: sessionId, command: "/bin/cat /proc/filesystems /etc/filesystems 2>/dev/null")
            let df = await client.executeCgiExec(sessionId: sessionId, command: "/bin/df -h / /overlay /tmp 2>&1")
            return [
                "[block devices]", results[safe: 0]?.payload?.prettyPrinted ?? "",
                "[mount points]", results[safe: 1]?.payload?.prettyPrinted ?? "",
                "[fstab]", results[safe: 2]?.payload?.prettyPrinted ?? "",
                "[block info]", blockInfo,
                "[filesystems]", filesystems,
                "[df]", df
            ].joined(separator: "\n")
        }
    }

    func loadMountPointsState(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Mount Points", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci", method: "getBlockDevices"),
                UbusCommand(objectName: "luci", method: "getMountPoints"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("fstab")])
            ], timeoutSeconds: 10)
            let filesystems = await client.executeCgiExec(sessionId: sessionId, command: "/bin/cat /proc/filesystems /etc/filesystems 2>/dev/null")
            self.mountStates[device.guid] = parseMountState(results: results, filesystems: filesystems)
            return "Mount points loaded"
        }
    }

    func detectMountConfiguration(_ device: Device) {
        runDeviceTask(device, title: "Detect Mount Config") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [UbusCommand(objectName: "luci", method: "setBlockDetect")], timeoutSeconds: 20).first
            return result?.resultCode == 0 ? "block detect accepted" : (result?.status.message ?? ReplyStatus.error.message)
        }
    }

    func mountConfiguredFilesystems(_ device: Device) {
        runDeviceTask(device, title: "Mount Filesystems") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [fileExecCommand("/sbin/block", "mount")], timeoutSeconds: 20).first
            let text = execText(result)
            return text.isEmpty ? (result?.status.message ?? ReplyStatus.error.message) : text
        }
    }

    func unmountFilesystem(device: Device, mountPoint: String) {
        runDeviceTask(device, title: "Unmount \(mountPoint)") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: "/bin/umount \(shellQuote(mountPoint)) 2>&1", includeStderr: true, timeoutSeconds: 20).ifBlank("Unmount command completed")
        }
    }

    func setFstabGlobalOptions(device: Device, values: [String: String]) {
        runDeviceTask(device, title: "Set fstab") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let existing = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("fstab")])
            ], timeoutSeconds: 8).first?.payload
            var commands: [UbusCommand] = []
            let sections = uciSections(existing)
            if firstUciSection(sections, type: "global") == nil && sections["@global[0]"] == nil {
                commands.append(UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("fstab"),
                    "type": .string("global"),
                    "values": .object(values.mapValues { .string($0) })
                ]))
            } else {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("fstab"),
                    "section": .string("@global[0]"),
                    "values": .object(values.mapValues { .string($0) })
                ]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("fstab")]))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 12)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.loadMountPointsState(device)
            return "fstab global settings saved"
        }
    }

    func saveFstabEntry(device: Device, sectionName: String, type: String, values: [String: String]) {
            let cleanValues = values.filter {
                !$0.key.isEmpty && ($0.key == "enabled" || !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        runDeviceTask(device, title: "Save \(type.capitalized)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var commands: [UbusCommand] = []
            let targetSection = sectionName.trimmingCharacters(in: .whitespacesAndNewlines)
            if targetSection.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("fstab"),
                    "type": .string(type),
                    "values": .object(cleanValues.mapValues { .string($0) })
                ]))
            } else {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("fstab"),
                    "section": .string(targetSection),
                    "values": .object(cleanValues.mapValues { .string($0) })
                ]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("fstab")]))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.loadMountPointsState(device)
            return "\(type.capitalized) saved"
        }
    }

    func deleteFstabEntry(device: Device, sectionName: String) {
        let trimmed = sectionName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        runDeviceTask(device, title: "Delete Mount Entry", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("fstab"),
                    "section": .string(trimmed)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("fstab")])
            ], timeoutSeconds: 12)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.loadMountPointsState(device)
            return "Entry deleted"
        }
    }

    func loadBackupFileList(_ device: Device, showDetail: Bool = true, showLoading: Bool = true) {
        var state = firmwareStates[device.guid] ?? FirmwareState()
        state.backupFileList = "Loading..."
        firmwareStates[device.guid] = state
        runDeviceTask(device, title: "Backup File List", showDetail: showDetail, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else {
                var state = self.firmwareStates[device.guid] ?? FirmwareState()
                state.backupFileList = auth.status.message
                self.firmwareStates[device.guid] = state
                return auth.status.message
            }
            let backup = await readSysupgradeBackupList(client: client, sessionId: sessionId)
            var state = self.firmwareStates[device.guid] ?? FirmwareState()
            state.backupFileList = backup.ifBlank("No data")
            self.firmwareStates[device.guid] = state
            return [
                "Below is the determined list of files to backup. It consists of changed configuration files marked by opkg, essential base files and the user defined backup patterns.",
                "",
                backup.ifBlank("No data")
            ].joined(separator: "\n")
        }
    }

    func loadFirmwareState(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Backup / Flash Firmware", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let boardPayload = await client.callUbus(sessionId, commands: [UbusCommand(objectName: "system", method: "board")], timeoutSeconds: 8).first?.payload
            let backup = await readSysupgradeBackupList(client: client, sessionId: sessionId)
            let flash = await client.executeCgiExec(sessionId: sessionId, command: "echo '[mounts]'; /bin/grep -E 'rootfs_data|overlayfs:/overlay' /proc/mounts 2>/dev/null; echo '[mtd]'; /bin/cat /proc/mtd 2>/dev/null; echo '[partitions]'; /bin/cat /proc/partitions 2>/dev/null")
            let storage = await client.executeCgiExec(sessionId: sessionId, command: "/bin/df -h / /overlay /tmp 2>&1")
            let config = await readRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/sysupgrade.conf")
            self.firmwareStates[device.guid] = FirmwareState(
                rows: firmwareRows(boardPayload: boardPayload),
                backupFileList: backup,
                flashInfo: ["[flash support]", flash, "[storage]", storage].joined(separator: "\n"),
                sysupgradeConfig: config,
                mtdRows: mtdRows(flash),
                mtdBlocks: parseMtdBlocks(flash)
            )
            return "Backup / flash firmware loaded"
        }
    }

    func createBackupArchive(_ device: Device) {
        runDeviceTask(device, title: "Backup Archive") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            if let data = await client.postLuciData(sessionId: sessionId, path: "cgi-backup", params: ["sessionid": sessionId], timeoutSeconds: 60) {
                let filename = data.filename ?? "backup.tar.gz"
                let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
                let fileURL = directory.appendingPathComponent(filename)
                do {
                    try data.data.write(to: fileURL, options: .atomic)
                    return "Backup archive saved:\n\(fileURL.path) (\(formatBytes(data.data.count)))"
                } catch {
                    return "Backup archive downloaded but could not be saved: \(error.localizedDescription)"
                }
            }
            return "Backup archive request failed"
        }
    }

    func eraseConfigurationAndReboot(_ device: Device) {
        runDeviceTask(device, title: "Erase Configuration") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: "/sbin/firstboot -r -y 2>&1", includeStderr: true, timeoutSeconds: 20).ifBlank("firstboot accepted")
        }
    }

    func saveSysupgradeConfig(device: Device, text: String) {
        runDeviceTask(device, title: "Save Sysupgrade Config", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let normalized = normalizedScriptText(text)
            let output = await writeRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/sysupgrade.conf", text: normalized)
            var state = self.firmwareStates[device.guid] ?? FirmwareState()
            state.sysupgradeConfig = normalized
            self.firmwareStates[device.guid] = state
            self.message = output.ifBlank("Sysupgrade configuration saved")
            return self.message
        }
    }

    func restoreBackupArchive(device: Device, fileURL: URL) {
        runDeviceTask(device, title: "Restore Backup") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let accessing = fileURL.startAccessingSecurityScopedResource()
            defer {
                if accessing {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }
            guard let data = try? Data(contentsOf: fileURL) else { return "Unable to read selected backup archive" }
            let upload = await client.uploadCgiFile(
                sessionId: sessionId,
                remotePath: "/tmp/backup.tar.gz",
                filename: fileURL.lastPathComponent.ifBlank("backup.tar.gz"),
                data: data,
                timeoutSeconds: 120
            )
            let list = await client.executeCgiExec(sessionId: sessionId, command: "/bin/tar -tzf /tmp/backup.tar.gz 2>&1", includeStderr: true, timeoutSeconds: 30)
            if list.localizedCaseInsensitiveContains("tar:") || list.localizedCaseInsensitiveContains("error") {
                _ = await client.executeCgiExec(sessionId: sessionId, command: "/bin/rm -f /tmp/backup.tar.gz")
                return [upload, "Archive validation failed:", list].joined(separator: "\n")
            }
            let restore = await client.executeCgiExec(sessionId: sessionId, command: "/sbin/sysupgrade --restore-backup /tmp/backup.tar.gz 2>&1", includeStderr: true, timeoutSeconds: 60)
            let reboot = await client.executeCgiExec(sessionId: sessionId, command: "/sbin/reboot 2>&1", includeStderr: true, timeoutSeconds: 8)
            return [upload, "[archive]", list, "[restore]", restore.ifBlank("restore command completed"), "[reboot]", reboot.ifBlank("reboot accepted")].joined(separator: "\n")
        }
    }

    func validateFirmwareImage(device: Device, fileURL: URL) {
        uploadAndCheckFirmware(device: device, fileURL: fileURL, flash: false, keepSettings: true, force: false, skipUnchangedBackupFiles: false, backupInstalledPackages: false)
    }

    func flashFirmwareImage(device: Device, fileURL: URL, keepSettings: Bool, force: Bool, skipUnchangedBackupFiles: Bool, backupInstalledPackages: Bool) {
        uploadAndCheckFirmware(
            device: device,
            fileURL: fileURL,
            flash: true,
            keepSettings: keepSettings,
            force: force,
            skipUnchangedBackupFiles: skipUnchangedBackupFiles,
            backupInstalledPackages: backupInstalledPackages
        )
    }

    func downloadMtdBlock(device: Device, number: String, name: String) {
        let trimmed = number.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        runDeviceTask(device, title: "Download mtdblock") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let safeName = name.replacingOccurrences(of: #"[^A-Za-z0-9]+"#, with: "-", options: .regularExpression).trimmingCharacters(in: CharacterSet(charactersIn: "-")).ifBlank("mtd")
            let filename = "\(device.name.ifBlank("openwrt")).mtd\(trimmed).\(safeName).bin"
            if let data = await client.downloadCgiFile(sessionId: sessionId, path: "/dev/mtdblock\(trimmed)", filename: filename, timeoutSeconds: 120) {
                return "mtdblock downloaded: \(data.filename ?? filename) (\(formatBytes(data.data.count)))"
            }
            return "mtdblock download failed"
        }
    }

    private func uploadAndCheckFirmware(device: Device, fileURL: URL, flash: Bool, keepSettings: Bool, force: Bool, skipUnchangedBackupFiles: Bool, backupInstalledPackages: Bool) {
        runDeviceTask(device, title: flash ? "Flash Firmware" : "Validate Firmware") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let accessing = fileURL.startAccessingSecurityScopedResource()
            defer {
                if accessing {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }
            guard let data = try? Data(contentsOf: fileURL) else { return "Unable to read selected firmware image" }
            let upload = await client.uploadCgiFile(
                sessionId: sessionId,
                remotePath: "/tmp/firmware.bin",
                filename: fileURL.lastPathComponent.ifBlank("firmware.bin"),
                data: data,
                timeoutSeconds: 300
            )
            let validate = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "system", method: "validate_firmware_image", params: ["path": .string("/tmp/firmware.bin")])
            ], timeoutSeconds: 60).first
            let test = await client.executeCgiExec(sessionId: sessionId, command: "/sbin/sysupgrade --test /tmp/firmware.bin 2>&1", includeStderr: true, timeoutSeconds: 120)
            guard flash else {
                return [upload, "[validate]", validate?.payload?.prettyPrinted ?? validate?.status.message ?? "", "[sysupgrade --test]", test].joined(separator: "\n")
            }
            var args: [String] = []
            if !keepSettings { args.append("-n") }
            if force { args.append("--force") }
            if keepSettings && skipUnchangedBackupFiles { args.append("-u") }
            if keepSettings && backupInstalledPackages { args.append("-k") }
            args.append("/tmp/firmware.bin")
            let command = "/sbin/sysupgrade \(args.map(shellQuote).joined(separator: " ")) 2>&1"
            let started = await client.executeCgiExec(sessionId: sessionId, command: command, includeStderr: true, timeoutSeconds: 10)
            return [upload, "[validate]", validate?.payload?.prettyPrinted ?? validate?.status.message ?? "", "[sysupgrade --test]", test, "[sysupgrade]", started.ifBlank("sysupgrade started")].joined(separator: "\n")
        }
    }

    func loadAttendedSysupgradeState(_ device: Device, showLoading: Bool = true, completion: ((String) -> Void)? = nil) {
        runDeviceTask(device, title: "Attended Sysupgrade", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else {
                completion?(auth.status.message)
                return auth.status.message
            }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "system", method: "board"),
                UbusCommand(objectName: "luci", method: "getVersion"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("attendedsysupgrade")])
            ], timeoutSeconds: 8)
            let text = attendedCurrentRunningText(results[safe: 0]?.payload)
            let config = attendedSysupgradeConfig(results[safe: 2]?.payload)
            self.attendedSysupgradeStates[device.guid] = AttendedSysupgradeState(
                rows: attendedRows(results),
                text: text,
                serverValues: config.server,
                clientValues: config.client
            )
            completion?(text.ifBlank("No data"))
            return "Attended sysupgrade loaded"
        }
    }

    func checkAttendedSysupgrade(_ device: Device, completion: @escaping (String) -> Void) {
        runDeviceTask(device, title: "Search for firmware upgrade", showDetail: false, showLoading: false) { client, auth in
            guard let sessionId = auth.session else {
                completion(auth.status.message)
                return auth.status.message
            }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "rpc-sys", method: "packagelist"),
                UbusCommand(objectName: "system", method: "board"),
                UbusCommand(objectName: "luci", method: "getVersion"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("attendedsysupgrade")])
            ], timeoutSeconds: 12)
            guard results[safe: 0]?.resultCode == 0, results[safe: 1]?.resultCode == 0 else {
                let text = results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
                completion(text.ifBlank("Unable to load attended sysupgrade data"))
                return "Attended sysupgrade check failed"
            }
            let config = attendedSysupgradeConfig(results[safe: 3]?.payload)
            let check = await attendedSysupgradeCheckResult(
                packagePayload: results[safe: 0]?.payload,
                boardPayload: results[safe: 1]?.payload,
                luciPayload: results[safe: 2]?.payload,
                config: config
            )
            self.attendedSysupgradeStates[device.guid] = AttendedSysupgradeState(
                rows: attendedRows([results[safe: 1], results[safe: 2]].compactMap { $0 }),
                text: check,
                serverValues: config.server,
                clientValues: config.client
            )
            completion(check)
            return "Attended sysupgrade check completed"
        }
    }

    func saveAttendedSysupgradeConfiguration(
        device: Device,
        serverURL: String,
        rebuilders: String,
        loginCheckForUpgrades: Bool,
        autoSearch: Bool,
        advancedMode: Bool
    ) {
        runDeviceTask(device, title: "Save Attended Sysupgrade", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let existing = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("attendedsysupgrade")])
            ], timeoutSeconds: 8).first?.payload
            let sections = uciSections(existing)
            let serverName = firstUciSectionName(sections, type: "server", fallback: "@server[0]")
            let clientName = firstUciSectionName(sections, type: "client", fallback: "@client[0]")
            let hasServer = firstUciSection(sections, type: "server") != nil || sections["@server[0]"] != nil
            let hasClient = firstUciSection(sections, type: "client") != nil || sections["@client[0]"] != nil
            let rebuilderValues = rebuilders.split(separator: "\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .map { JSONValue.string($0) }
            let serverValues: [String: JSONValue] = [
                "url": .string(serverURL.trimmingCharacters(in: .whitespacesAndNewlines)),
                "rebuilder": .array(rebuilderValues)
            ]
            let clientValues: [String: JSONValue] = [
                "login_check_for_upgrades": .string(loginCheckForUpgrades ? "1" : "0"),
                "auto_search": .string(autoSearch ? "1" : "0"),
                "advanced_mode": .string(advancedMode ? "1" : "0")
            ]
            var commands: [UbusCommand] = []
            if hasServer {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: ["config": .string("attendedsysupgrade"), "section": .string(serverName), "values": .object(serverValues)]))
            } else {
                commands.append(UbusCommand(objectName: "uci", method: "add", params: ["config": .string("attendedsysupgrade"), "type": .string("server"), "values": .object(serverValues)]))
            }
            if hasClient {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: ["config": .string("attendedsysupgrade"), "section": .string(clientName), "values": .object(clientValues)]))
            } else {
                commands.append(UbusCommand(objectName: "uci", method: "add", params: ["config": .string("attendedsysupgrade"), "type": .string("client"), "values": .object(clientValues)]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("attendedsysupgrade")]))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 12)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            var state = self.attendedSysupgradeStates[device.guid] ?? AttendedSysupgradeState()
            state.serverValues = [
                "url": serverURL.trimmingCharacters(in: .whitespacesAndNewlines),
                "rebuilder": rebuilderValues.compactMap(\.stringValue).joined(separator: "\n")
            ]
            state.clientValues = [
                "login_check_for_upgrades": loginCheckForUpgrades ? "1" : "0",
                "auto_search": autoSearch ? "1" : "0",
                "advanced_mode": advancedMode ? "1" : "0"
            ]
            self.attendedSysupgradeStates[device.guid] = state
            self.message = "Attended sysupgrade configuration saved"
            return self.message
        }
    }

    func loadRouterPasswordStatus(_ device: Device) {
        runDeviceTask(device, title: "Router Password") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let hash = await client.executeCgiExec(sessionId: sessionId, command: "/bin/grep '^root:' /etc/shadow 2>/dev/null | /bin/cut -d: -f2")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if hash.isEmpty { return "No data" }
            if hash == "!" || hash == "*" || hash.hasPrefix("!") { return "Root password login is disabled" }
            if hash.count < 10 { return "Root password is unset" }
            return "Root password is set"
        }
    }

    func loadAdministrationState(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Administration", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("dropbear")]),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("uhttpd")]),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("rpcd")]),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("luci_plugins")]),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("network")])
            ], timeoutSeconds: 10)
            let hash = await client.executeCgiExec(sessionId: sessionId, command: "/bin/grep '^root:' /etc/shadow 2>/dev/null | /bin/cut -d: -f2")
            let keys = await readRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/dropbear/authorized_keys")
            let repoKeyText = await client.executeCgiExec(sessionId: sessionId, command: repoKeysListCommand(), includeStderr: true, timeoutSeconds: 10)
            let ssh = sshConfig(results[safe: 0]?.payload)
            let http = httpConfig(results[safe: 1]?.payload)
            let policy = passwordPolicyConfig(results[safe: 2]?.payload)
            let repo = parseRepoKeys(repoKeyText)
            let plugins = parseLuciPlugins(results[safe: 3]?.payload)
            self.administrationStates[device.guid] = AdministrationState(
                passwordRows: passwordRows(shadowHash: hash, rpcdPayload: results[safe: 2]?.payload),
                passwordPolicyRows: policy.rows,
                sshRows: ssh.rows,
                httpRows: http.rows,
                sshSectionName: ssh.sectionName,
                sshInstances: ssh.instances,
                sshInterfaceOptions: sshInterfaceOptions(results[safe: 4]?.payload),
                passwordPolicyValues: policy.values,
                sshValues: ssh.values,
                httpValues: http.values,
                sshKeys: keys,
                repoKeyDirectory: repo.directory,
                repoKeys: repo.keys,
                pluginRows: plugins.rows,
                pluginItems: plugins.items
            )
            return "Administration loaded"
        }
    }

    func setRouterPassword(device: Device, username: String, password: String, oldPassword: String = "", rpcd: Bool = false) {
        runDeviceTask(device, title: "Set Password", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci", method: "setPassword", params: [
                    "username": .string(username.ifBlank("root")),
                    "password": .string(password),
                    "oldpassword": .string(oldPassword),
                    "rpcd": .bool(rpcd)
                ])
            ], timeoutSeconds: 12).first
            let ok = result?.payload?.boolValue == true || result?.payload?.intValue == 1 || result?.resultCode == 0
            self.message = ok ? "Password changed" : (result?.json.map { JSONValue.object($0).prettyPrinted } ?? result?.status.message ?? ReplyStatus.error.message)
            return self.message
        }
    }

    func saveSshKeys(device: Device, text: String) {
        runDeviceTask(device, title: "SSH Keys", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let normalized = normalizedScriptText(text)
            let output = await writeRemoteTextFile(client: client, sessionId: sessionId, path: "/etc/dropbear/authorized_keys", text: normalized, mode: "0600")
            var state = self.administrationStates[device.guid] ?? AdministrationState()
            state.sshKeys = normalized
            self.administrationStates[device.guid] = state
            self.message = output.ifBlank("SSH keys saved")
            return self.message
        }
    }

    func setSshOption(device: Device, sectionName: String, values: [String: String]) {
        setSystemOptions(device: device, configName: "dropbear", sectionName: sectionName.ifBlank("@dropbear[0]"), values: values, reloadService: "dropbear")
    }

    func saveSshInstances(device: Device, instances: [SshAccessInstance]) {
        runDeviceTask(device, title: "SSH Access", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var lines = ["set -e"]
            for instance in instances {
                let isNew = instance.sectionName.hasPrefix("__new_")
                if isNew {
                    lines.append("section=$(uci -q add dropbear dropbear)")
                    lines.append("[ -n \"$section\" ]")
                    lines.append(contentsOf: sshInstanceUciCommands(instance, sectionExpression: "$section"))
                } else {
                    let section = instance.sectionName.ifBlank("@dropbear[0]")
                    lines.append(contentsOf: sshInstanceUciCommands(instance, sectionExpression: section))
                }
            }
            lines.append("uci -q commit dropbear")
            lines.append("/etc/init.d/dropbear reload >/dev/null 2>&1 || /etc/init.d/dropbear restart >/dev/null 2>&1 || true")
            let output = await client.executeCgiExec(sessionId: sessionId, command: lines.joined(separator: "\n"), includeStderr: true, timeoutSeconds: 15)
            self.loadAdministrationState(device)
            self.message = output.ifBlank("SSH access saved")
            return self.message
        }
    }

    func setHttpRedirectHttps(device: Device, enabled: Bool) {
        setSystemOption(device: device, configName: "uhttpd", sectionName: "main", option: "redirect_https", value: enabled ? "1" : "0", reloadService: "uhttpd")
    }

    func setPasswordPolicy(device: Device, enabled: Bool, minimumLength: String, requireDigits: Bool, requireCase: Bool, requireSpecial: Bool) {
        setSystemOptions(device: device, configName: "rpcd", sectionName: "policy", values: [
            ".type": "policy",
            "enabled": enabled ? "1" : "0",
            "pw_length": minimumLength,
            "digits": requireDigits ? "1" : "0",
            "uc_lc": requireCase ? "1" : "0",
            "special_characters": requireSpecial ? "1" : "0"
        ])
    }

    func loadSshAccess(_ device: Device) {
        loadUciConfig(device, title: "SSH Access", config: "dropbear")
    }

    func loadSshKeys(_ device: Device) {
        runDeviceTask(device, title: "SSH Keys") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: "/bin/cat /etc/dropbear/authorized_keys 2>&1")
        }
    }

    func loadHttpAccess(_ device: Device) {
        loadUciConfig(device, title: "HTTP Access", config: "uhttpd")
    }

    func loadRepoKeys(_ device: Device) {
        runDeviceTask(device, title: "Repository Keys") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: "for d in /etc/apk/keys /etc/opkg/keys; do [ -d \"$d\" ] || continue; echo \"[$d]\"; for f in \"$d\"/*; do [ -f \"$f\" ] || continue; echo \"--- $(basename \"$f\")\"; /bin/cat \"$f\"; done; done 2>&1")
        }
    }

    func addRepoKey(device: Device, keyText: String, sourceFilename: String? = nil) {
        runDeviceTask(device, title: "Add Repository Key", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let state = self.administrationStates[device.guid] ?? AdministrationState()
            let directory = state.repoKeyDirectory.ifBlank("/etc/opkg/keys")
            let isApk = directory.hasSuffix("/apk/keys")
            var trimmedKey = keyText.trimmingCharacters(in: .whitespacesAndNewlines)
            var filenameHint = sourceFilename
            if filenameHint == nil,
               trimmedKey.range(of: #"^https?://\S+$"#, options: [.regularExpression, .caseInsensitive]) != nil,
               let url = URL(string: trimmedKey) {
                do {
                    let (data, response) = try await URLSession.shared.data(from: url)
                    if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                        return "HTTP error \(http.statusCode)"
                    }
                    guard data.count <= 8192 else { return "Key file too large" }
                    guard let text = String(data: data, encoding: .utf8) else { return "Invalid key file encoding" }
                    trimmedKey = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    let lastPath = url.lastPathComponent
                    if !lastPath.isEmpty {
                        filenameHint = lastPath.replacingOccurrences(of: #"\.[^.]+$"#, with: "", options: .regularExpression)
                    }
                } catch {
                    return "Failed to fetch key: \(error.localizedDescription)"
                }
            }
            guard trimmedKey.count >= 32 else { return "Invalid or empty key" }
            let isPem = trimmedKey.range(of: #"-BEGIN ([A-Z ]+)?PUBLIC KEY-"#, options: .regularExpression) != nil
            if isApk && !isPem {
                return "APK repository keys must be PEM formatted"
            }
            if !isApk && isPem {
                return "OPKG repository keys do not support PEM formatted keys"
            }
            let normalizedNewKey = normalizeRepoKey(trimmedKey)
            if state.repoKeys.contains(where: { normalizeRepoKey($0.key) == normalizedNewKey }) {
                return "The given software repository public key is already present."
            }
            let cleanedName = (filenameHint ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: #"[^A-Za-z0-9._-]+"#, with: "-", options: .regularExpression)
                .trimmingCharacters(in: CharacterSet(charactersIn: ".-"))
            let generatedName = "key_\(Int(Date().timeIntervalSince1970 * 1000))"
            let baseName = cleanedName.ifBlank(generatedName)
            let finalName = isApk && !baseName.hasSuffix(".pem") ? "\(baseName).pem" : baseName.replacingOccurrences(of: #"\.[^.]+$"#, with: "", options: .regularExpression)
            let output = await writeRemoteTextFile(client: client, sessionId: sessionId, path: "\(directory)/\(finalName)", text: normalizedScriptText(trimmedKey), mode: "0600")
            self.loadAdministrationState(device)
            self.message = output.ifBlank("Repository key added")
            return self.message
        }
    }

    func deleteRepoKey(device: Device, key: RepoKeyItem) {
        runDeviceTask(device, title: "Delete Repository Key", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            guard !key.protected else { return "Protected OpenWrt release keys are not removed by the app" }
            let path = "\(key.directory)/\(key.filename)"
            let output = await client.executeCgiExec(sessionId: sessionId, command: "/bin/rm -f \(shellQuote(path)) 2>&1", includeStderr: true, timeoutSeconds: 8)
            self.loadAdministrationState(device)
            self.message = output.ifBlank("Repository key deleted")
            return self.message
        }
    }

    func setLuciPluginEnabled(device: Device, plugin: LuciPluginItem, enabled: Bool) {
        setSystemOption(device: device, configName: "luci_plugins", sectionName: plugin.sectionName, option: "enabled", value: enabled ? "1" : "0")
    }

    func deleteLuciPluginConfig(device: Device, plugin: LuciPluginItem) {
        runDeviceTask(device, title: "Delete Plugin Config", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: ["config": .string("luci_plugins"), "section": .string(plugin.sectionName)]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("luci_plugins")])
            ], timeoutSeconds: 10)
            self.loadAdministrationState(device)
            self.message = results.allSatisfy { $0.resultCode == 0 } ? "Plugin config deleted" : results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            return self.message
        }
    }

    func loadLedConfiguration(_ device: Device) {
        runDeviceTask(device, title: "LEDs") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci", method: "getLEDs"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("system")])
            ], timeoutSeconds: 8)
            return ["[available]", results[safe: 0]?.payload?.prettyPrinted ?? "", "[system config]", results[safe: 1]?.payload?.prettyPrinted ?? ""].joined(separator: "\n")
        }
    }

    func loadDhcpConfig(_ device: Device) {
        runDeviceTask(device, title: "DHCP") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "luci-rpc", method: "getDHCPLeases"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("dhcp")]),
                UbusCommand(objectName: "service", method: "list")
            ], timeoutSeconds: 10)
            return ["[leases]", results[safe: 0]?.payload?.prettyPrinted ?? "", "[dhcp uci]", results[safe: 1]?.payload?.prettyPrinted ?? "", "[services]", results[safe: 2]?.payload?.prettyPrinted ?? ""].joined(separator: "\n")
        }
    }

    func refreshDhcp(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "DHCP", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let state = await loadDhcpState(client: client, sessionId: sessionId)
            self.dhcpDnsSections[device.guid] = state.sections
            self.dhcpInterfaces[device.guid] = state.interfaces
            self.dhcpStaticLeases[device.guid] = state.staticLeases
            return state.sections.map(sectionText).joined(separator: "\n\n")
        }
    }

    func loadDnsConfig(_ device: Device) {
        runDeviceTask(device, title: "DNS") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("dhcp")]),
                UbusCommand(objectName: "luci-rpc", method: "getHostHints"),
                UbusCommand(objectName: "service", method: "list"),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("firewall")])
            ], timeoutSeconds: 10)
            return ["[dns uci]", results[safe: 0]?.payload?.prettyPrinted ?? "", "[host hints]", results[safe: 1]?.payload?.prettyPrinted ?? "", "[services]", results[safe: 2]?.payload?.prettyPrinted ?? "", "[firewall uci]", results[safe: 3]?.payload?.prettyPrinted ?? ""].joined(separator: "\n")
        }
    }

    func refreshDns(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "DNS", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let state = await loadDnsState(client: client, sessionId: sessionId)
            self.dnsSections[device.guid] = state.sections
            self.dnsConfigSections[device.guid] = state.configs
            self.dnsRecords[device.guid] = state.records
            self.dnsIpSets[device.guid] = state.ipSets
            return state.sections.map(sectionText).joined(separator: "\n\n")
        }
    }

    func saveDhcpInterface(device: Device, item: DhcpInterfaceItem) {
        let values: [String: JSONValue] = [
            "interface": .string(item.interfaceName),
            "ignore": .string(item.ignored ? "1" : "0"),
            "start": .string(item.start),
            "limit": .string(item.limit),
            "leasetime": .string(item.leaseTime),
            "dhcpv4": .string(item.dhcpv4),
            "dhcpv6": .string(item.dhcpv6),
            "ra": .string(item.ra),
            "ndp": .string(item.ndp)
        ]
        setDhcpSection(device: device, sectionName: item.sectionName, values: values, title: "DHCP Interface")
    }

    func saveDhcpStaticLease(device: Device, item: DhcpStaticLeaseItem) {
        var values: [String: JSONValue] = [
            "name": .string(item.hostname),
            "mac": .array(item.mac.split(separator: ",").map { .string($0.trimmingCharacters(in: .whitespacesAndNewlines)) }),
            "ip": .string(item.ipv4),
            "ip6": .string(item.ipv6),
            "duid": .array(item.duid.split(separator: ",").map { .string($0.trimmingCharacters(in: .whitespacesAndNewlines)) }),
            "hostid": .string(item.hostId),
            "leasetime": .string(item.leaseTime),
            "tag": .array(item.tag.split(separator: ",").map { .string($0.trimmingCharacters(in: .whitespacesAndNewlines)) }),
            "dns": .string(item.dns ? "1" : "0")
        ]
        values = values.filter { _, value in !jsonText(value).isEmpty }
        if item.sectionName.isEmpty {
            addDhcpSection(device: device, type: "host", values: values, title: "Add Static Lease")
        } else {
            setDhcpSection(device: device, sectionName: item.sectionName, values: values, title: "Static Lease")
        }
    }

    func deleteDhcpStaticLease(device: Device, sectionName: String) {
        deleteDhcpSection(device: device, sectionName: sectionName, title: "Delete Static Lease", refresh: .dhcp)
    }

    func saveDnsRecord(device: Device, item: DnsRecordItem) {
        let values = dnsRecordValues(item)
        if item.sectionName.isEmpty {
            addDhcpSection(device: device, type: item.type, values: values, title: "Add DNS Record", refresh: .dns)
        } else {
            setDhcpSection(device: device, sectionName: item.sectionName, values: values, title: "DNS Record", refresh: .dns)
        }
    }

    func deleteDnsRecord(device: Device, sectionName: String) {
        deleteDhcpSection(device: device, sectionName: sectionName, title: "Delete DNS Record", refresh: .dns)
    }

    func saveDnsConfigSection(device: Device, sectionName: String, values: [String: String], listOptions: Set<String> = Set()) {
        runDeviceTask(device, title: "DNS", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let setValues = dnsJsonValues(values, listOptions: listOptions)
            let deleteCommands = values.keys
                .filter { setValues[$0] == nil }
                .map { key in
                    UbusCommand(objectName: "uci", method: "delete", params: [
                        "config": .string("dhcp"),
                        "section": .string(sectionName),
                        "option": .string(key)
                    ])
                }
            var commands: [UbusCommand] = []
            if !setValues.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("dhcp"),
                    "section": .string(sectionName),
                    "values": .object(setValues)
                ]))
            }
            commands.append(contentsOf: deleteCommands)
            commands.append(contentsOf: [
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("dhcp")]),
                fileExecCommand("/etc/init.d/dnsmasq", "restart")
            ])
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 20)
            let setCount = setValues.isEmpty ? 0 : 1
            let commitIndex = setCount + deleteCommands.count
            let setSucceeded = setCount == 0 || results.prefix(setCount).allSatisfy { $0.resultCode == 0 }
            let commitSucceeded = results[safe: commitIndex]?.resultCode == 0
            guard setSucceeded && commitSucceeded else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshDhcpData(client: client, sessionId: sessionId, device: device, target: .dns)
            return "DNS saved"
        }
    }

    func saveDnsIpSet(device: Device, item: DnsIpSetItem) {
        let values = [
            "name": item.names,
            "domain": item.domains,
            "table": item.table,
            "table_family": item.tableFamily
        ]
        let listOptions: Set<String> = ["name", "domain"]
        if item.sectionName.isEmpty {
            addDhcpSection(device: device, type: "ipset", values: dnsJsonValues(values, listOptions: listOptions), title: "Add IP Set", refresh: .dns)
        } else {
            setDhcpSection(device: device, sectionName: item.sectionName, values: dnsJsonValues(values, listOptions: listOptions), title: "IP Set", refresh: .dns)
        }
    }

    func deleteDnsIpSet(device: Device, sectionName: String) {
        deleteDhcpSection(device: device, sectionName: sectionName, title: "Delete IP Set", refresh: .dns)
    }

    private enum DhcpRefreshTarget {
        case dhcp
        case dns
    }

    private func addDhcpSection(device: Device, type: String, values: [String: JSONValue], title: String, refresh: DhcpRefreshTarget = .dhcp) {
        runDeviceTask(device, title: title, showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("dhcp"),
                    "type": .string(type),
                    "values": .object(values)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("dhcp")]),
                fileExecCommand("/etc/init.d/dnsmasq", "restart"),
                fileExecCommand("/etc/init.d/odhcpd", "restart")
            ], timeoutSeconds: 20)
            guard results.prefix(2).allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshDhcpData(client: client, sessionId: sessionId, device: device, target: refresh)
            return "\(title) saved"
        }
    }

    private func setDhcpSection(device: Device, sectionName: String, values: [String: JSONValue], title: String, refresh: DhcpRefreshTarget = .dhcp) {
        runDeviceTask(device, title: title, showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("dhcp"),
                    "section": .string(sectionName),
                    "values": .object(values)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("dhcp")]),
                fileExecCommand("/etc/init.d/dnsmasq", "restart"),
                fileExecCommand("/etc/init.d/odhcpd", "restart")
            ], timeoutSeconds: 20)
            guard results.prefix(2).allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshDhcpData(client: client, sessionId: sessionId, device: device, target: refresh)
            return "\(title) saved"
        }
    }

    private func deleteDhcpSection(device: Device, sectionName: String, title: String, refresh: DhcpRefreshTarget) {
        runDeviceTask(device, title: title, showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("dhcp"),
                    "section": .string(sectionName)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("dhcp")]),
                fileExecCommand("/etc/init.d/dnsmasq", "restart"),
                fileExecCommand("/etc/init.d/odhcpd", "restart")
            ], timeoutSeconds: 20)
            guard results.prefix(2).allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshDhcpData(client: client, sessionId: sessionId, device: device, target: refresh)
            return "\(title) saved"
        }
    }

    private func refreshDhcpData(client: OpenWrtClient, sessionId: String, device: Device, target: DhcpRefreshTarget) async {
        switch target {
        case .dhcp:
            let state = await loadDhcpState(client: client, sessionId: sessionId)
            dhcpDnsSections[device.guid] = state.sections
            dhcpInterfaces[device.guid] = state.interfaces
            dhcpStaticLeases[device.guid] = state.staticLeases
        case .dns:
            let state = await loadDnsState(client: client, sessionId: sessionId)
            dnsSections[device.guid] = state.sections
            dnsConfigSections[device.guid] = state.configs
            dnsRecords[device.guid] = state.records
            dnsIpSets[device.guid] = state.ipSets
        }
    }

    func loadStaticRoutesConfig(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Static Routes", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            await self.refreshNetworkRoutingData(client: client, sessionId: sessionId, device: device)
            return "Static routes loaded"
        }
    }

    func saveNetworkRoute(device: Device, item: NetworkRouteItem) {
        let values = networkRouteSaveValues(item)
        runDeviceTask(device, title: item.sectionName.isEmpty ? "Add \(item.type)" : "Edit \(item.type)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var commands: [UbusCommand] = []
            if item.sectionName.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("network"),
                    "type": .string(item.type),
                    "values": .object(values)
                ]))
            } else {
                commands.append(contentsOf: item.values.keys
                    .filter { values[$0] == nil }
                    .map { key in
                        UbusCommand(objectName: "uci", method: "delete", params: [
                            "config": .string("network"),
                            "section": .string(item.sectionName),
                            "option": .string(key)
                        ])
                    })
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("network"),
                    "section": .string(item.sectionName),
                    "values": .object(values)
                ]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")]))
            commands.append(fileExecCommand("/etc/init.d/network", "reload"))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 20)
            guard results.dropLast().allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshNetworkRoutingData(client: client, sessionId: sessionId, device: device)
            return "Routing saved"
        }
    }

    func deleteNetworkRoute(device: Device, item: NetworkRouteItem) {
        runDeviceTask(device, title: "Delete \(item.type)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("network"),
                    "section": .string(item.sectionName)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("network")]),
                fileExecCommand("/etc/init.d/network", "reload")
            ], timeoutSeconds: 20)
            guard results.prefix(2).allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshNetworkRoutingData(client: client, sessionId: sessionId, device: device)
            return "Routing deleted"
        }
    }

    private func refreshNetworkRoutingData(client: OpenWrtClient, sessionId: String, device: Device) async {
        let results = await client.callUbus(sessionId, commands: [
            UbusCommand(objectName: "uci", method: "get", params: ["config": .string("network")]),
            UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"),
            fileReadCommand("/etc/iproute2/rt_tables")
        ], timeoutSeconds: 10)
        networkRouting[device.guid] = parseNetworkRoutingState(
            configPayload: results[safe: 0]?.payload,
            devicesPayload: results[safe: 1]?.payload,
            tableText: fileReadText(results[safe: 2])
        )
    }

    func loadFirewallConfig(_ device: Device, showLoading: Bool = true) {
        runDeviceTask(device, title: "Firewall", showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            await self.refreshFirewallData(client: client, sessionId: sessionId, device: device)
            return "Firewall loaded"
        }
    }

    func saveFirewallDefaults(device: Device, item: FirewallItem) {
        saveFirewallItem(device: device, item: item, knownKeys: firewallDefaultKeys, title: "Firewall defaults")
    }

    func saveFirewallItem(device: Device, item: FirewallItem) {
        saveFirewallItem(device: device, item: item, knownKeys: firewallKnownKeys(for: item.type), title: item.title.ifBlank(item.type))
    }

    func deleteFirewallItem(device: Device, item: FirewallItem) {
        guard !item.sectionName.isEmpty else { return }
        runDeviceTask(device, title: "Delete \(item.type)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string("firewall"),
                    "section": .string(item.sectionName)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("firewall")]),
                fileExecCommand("/etc/init.d/firewall", "restart")
            ], timeoutSeconds: 20)
            guard results.prefix(2).allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshFirewallData(client: client, sessionId: sessionId, device: device)
            return "Firewall item deleted"
        }
    }

    func saveFirewallCustomRules(device: Device, text: String) {
        runDeviceTask(device, title: "Custom Firewall Rules", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines) + "\n"
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "file", method: "write", params: [
                    "path": .string("/etc/firewall.user"),
                    "data": .string(normalized)
                ]),
                fileExecCommand("/etc/init.d/firewall", "restart")
            ], timeoutSeconds: 20)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshFirewallData(client: client, sessionId: sessionId, device: device)
            return "Custom firewall rules saved"
        }
    }

    private func saveFirewallItem(device: Device, item: FirewallItem, knownKeys: Set<String>, title: String) {
        let values = firewallSaveValues(item.values, listOptions: firewallListKeys)
        runDeviceTask(device, title: item.sectionName.isEmpty ? "Add \(title)" : "Edit \(title)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var commands: [UbusCommand] = []
            if item.sectionName.isEmpty {
                commands.append(UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string("firewall"),
                    "type": .string(item.type),
                    "values": .object(values)
                ]))
            } else {
                let deleteKeys = item.values.keys.filter { values[$0] == nil }
                commands.append(contentsOf: deleteKeys.map { key in
                    UbusCommand(objectName: "uci", method: "delete", params: [
                        "config": .string("firewall"),
                        "section": .string(item.sectionName),
                        "option": .string(key)
                    ])
                })
                commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string("firewall"),
                    "section": .string(item.sectionName),
                    "values": .object(values)
                ]))
            }
            commands.append(UbusCommand(objectName: "uci", method: "commit", params: ["config": .string("firewall")]))
            commands.append(fileExecCommand("/etc/init.d/firewall", "restart"))
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 20)
            guard results.dropLast().allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            await self.refreshFirewallData(client: client, sessionId: sessionId, device: device)
            return "Firewall saved"
        }
    }

    private func refreshFirewallData(client: OpenWrtClient, sessionId: String, device: Device) async {
        let results = await client.callUbus(sessionId, commands: [
            UbusCommand(objectName: "uci", method: "get", params: ["config": .string("firewall")]),
            UbusCommand(objectName: "uci", method: "get", params: ["config": .string("network")]),
            UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"),
            fileReadCommand("/etc/firewall.user")
        ], timeoutSeconds: 12)
        firewallStates[device.guid] = parseFirewallState(
            firewallPayload: results[safe: 0]?.payload,
            networkPayload: results[safe: 1]?.payload,
            devicesPayload: results[safe: 2]?.payload,
            customRules: fileReadText(results[safe: 3])
        )
    }

    func refreshZafiro(_ device: Device, showDetail: Bool = true, showLoading: Bool = true) {
        runDeviceTask(device, title: "Passwall", showDetail: showDetail, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let serviceList = await loadServiceItems(client: client, sessionId: sessionId)
                .filter { $0.name.localizedCaseInsensitiveContains("passwall") }
            let configName = activeZafiroConfigName(serviceList)
            let luciBase = "admin/services/\(configName)"
            let commands = [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("passwall")]),
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("passwall_server")]),
                UbusCommand(objectName: "file", method: "exec", params: ["command": .string("/bin/sh"), "params": .array([.string("-c"), .string("iptables -t nat -L -n 2>/dev/null | head -80; nft list ruleset 2>/dev/null | head -120")]), "env": .null])
            ]
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 15)
            let status = await loadZafiroIndexStatus(client: client, sessionId: sessionId, preferredConfigName: configName)
            let currentNode = await client.getLuciJSON(sessionId: sessionId, path: "\(luciBase)/get_now_use_node", timeoutSeconds: 8)
            let log = await loadZafiroLog(client: client, sessionId: sessionId, configName: configName)
            let componentVersions = await loadZafiroComponentVersions(client: client, sessionId: sessionId, configName: configName)
            self.services[device.guid] = serviceList
            let sections = zafiroConfigSections(from: results[safe: 0]?.payload?.objectValue)
            let serverSections = zafiroConfigSections(from: results[safe: 1]?.payload?.objectValue)
            let loadedNodes = await loadZafiroNodes(client: client, sessionId: sessionId, configName: configName, sections: sections)
            self.zafiroSections[device.guid] = sections
            self.zafiroServerSections[device.guid] = serverSections
            self.zafiroNodes[device.guid] = loadedNodes.nodes
            self.zafiroComponentVersions[device.guid] = componentVersions
            self.zafiroSummaryRows[device.guid] = makeZafiroSummaryRows(configName: configName, services: serviceList, sections: sections, nodes: self.zafiroNodes[device.guid] ?? [])
            self.zafiroStatusRows[device.guid] = makeZafiroStatusRows(from: status)
            self.zafiroStatusChecks[device.guid] = mergeZafiroStatusChecks(runtime: makeZafiroRuntimeStatusChecks(from: status), existing: self.zafiroStatusChecks[device.guid] ?? zafiroConnectPlaceholderChecks())
            self.zafiroCurrentNodeRows[device.guid] = makeZafiroCurrentNodeRows(from: currentNode)
            return [
                "Config: \(configName)",
                "",
                "Services",
                self.services[device.guid]?.map { "\($0.name): \($0.running ? "running" : "stopped")" }.joined(separator: "\n") ?? "No service data",
                "",
                "Status",
                status?.prettyPrinted ?? "No status data",
                "",
                "Current node",
                currentNode?.prettyPrinted ?? "No current node data",
                "",
                "Nodes",
                "Source: \(loadedNodes.source)",
                "Loaded: \(loadedNodes.nodes.count)",
                loadedNodes.nodes.prefix(30).map(zafiroNodeDiagnosticSummary).joined(separator: "\n").ifBlank("No node summaries"),
                loadedNodes.payload?.prettyPrinted ?? "No node payload",
                "",
                "Node attempts",
                loadedNodes.attempts.joined(separator: "\n").ifBlank("No node attempts"),
                "",
                "Config",
                sections.prefix(20).map { "[\($0.type)] \($0.name)" }.joined(separator: "\n"),
                "",
                "Server config",
                serverSections.prefix(20).map { "[\($0.type)] \($0.name)" }.joined(separator: "\n"),
                "",
                "Runtime",
                execText(results[safe: 2]),
                "",
                "Log",
                log
            ].joined(separator: "\n")
        }
    }

    func refreshZafiroLog(_ device: Device, server: Bool = false) {
        runDeviceTask(device, title: server ? "Passwall Server Log" : "Passwall Log", showDetail: server) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let text: String
            if server {
                text = await loadZafiroLuciLog(client: client, sessionId: sessionId, configName: configName, path: "server_get_log", fallbackFile: "/tmp/log/passwall_server.log")
            } else {
                text = await loadZafiroLuciLog(client: client, sessionId: sessionId, configName: configName, path: "get_log", fallbackFile: "/tmp/log/passwall.log")
                self.zafiroRuntimeLogs[device.guid] = text
            }
            return text
        }
    }

    func refreshZafiroServerLog(_ device: Device) {
        refreshZafiroLog(device, server: true)
    }

    func refreshZafiroComponentCheck(device: Device, key: String) {
        runDeviceTask(device, title: "Check \(key)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            guard let object = await client.getLuciJSON(
                sessionId: sessionId,
                path: "admin/services/\(configName)/check_\(key)",
                params: ["arch": ""],
                timeoutSeconds: 20
            )?.objectValue else {
                self.zafiroComponentUpdateStatus[device.guid, default: [:]][key] = "No component data"
                return "No component data"
            }

            let status: String
            if let code = object["code"]?.intValue, code != 0 {
                status = object["error"]?.stringValue ?? "Check failed"
            } else {
                let remote = object["remote_version"]?.stringValue ?? object["tag_name"]?.stringValue ?? ""
                let hasUpdate = object["has_update"]?.boolValue ?? object["has_update"]?.intValue.map { $0 != 0 } ?? false
                status = hasUpdate
                    ? "Update available\(remote.isEmpty ? "" : ": \(remote)")"
                    : "Up to date\(remote.isEmpty ? "" : ": \(remote)")"
            }
            self.zafiroComponentUpdateStatus[device.guid, default: [:]][key] = status
            self.zafiroComponentVersions[device.guid] = await loadZafiroComponentVersions(client: client, sessionId: sessionId, configName: configName)
            self.message = "\(key): \(status)"
            return status
        }
    }

    func updateZafiroComponent(device: Device, key: String) {
        runDeviceTask(device, title: "Update \(key)") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let base = "admin/services/\(configName)"
            guard let check = await client.getLuciJSON(sessionId: sessionId, path: "\(base)/check_\(key)", params: ["arch": ""], timeoutSeconds: 20)?.objectValue else {
                return "No component data"
            }
            let data = check["data"]?.objectValue ?? [:]
            let url = data["browser_download_url"]?.stringValue ?? check["browser_download_url"]?.stringValue ?? ""
            guard !url.isEmpty else { return check["error"]?.stringValue ?? "No update URL" }
            let size = ((data["size"]?.intValue ?? 0) / 1024).description
            guard let download = await client.getLuciJSON(sessionId: sessionId, path: "\(base)/update_\(key)", params: ["url": url, "size": size], timeoutSeconds: 320)?.objectValue else {
                return "Download failed"
            }
            if let code = download["code"]?.intValue, code != 0 {
                return download["error"]?.stringValue ?? JSONValue.object(download).prettyPrinted
            }
            let downloadedFile = download["file"]?.stringValue ?? ""
            let targetFile: String
            if download["zip"]?.boolValue == true {
                guard let extracted = await client.getLuciJSON(
                    sessionId: sessionId,
                    path: "\(base)/update_\(key)",
                    params: ["task": "extract", "file": downloadedFile, "subfix": check["type"]?.stringValue ?? ""],
                    timeoutSeconds: 120
                )?.objectValue else {
                    return "Extract failed"
                }
                if let code = extracted["code"]?.intValue, code != 0 {
                    return extracted["error"]?.stringValue ?? JSONValue.object(extracted).prettyPrinted
                }
                targetFile = extracted["file"]?.stringValue ?? downloadedFile
            } else {
                targetFile = downloadedFile
            }
            guard let moved = await client.getLuciJSON(
                sessionId: sessionId,
                path: "\(base)/update_\(key)",
                params: ["task": "move", "file": targetFile],
                timeoutSeconds: 60
            ) else {
                return "Move failed"
            }
            return moved.prettyPrinted
        }
    }

    func applyZafiroPendingChanges(_ device: Device) {
        guard !zafiroPendingChanges.isEmpty else {
            applyZafiro(device)
            return
        }
        runDeviceTask(device, title: "Apply Passwall Pending Changes") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let activeConfig = await zafiroConfigName(client: client, sessionId: sessionId)
            var commands: [UbusCommand] = []
            let pending = Array(self.zafiroPendingChanges.values)
            for group in Dictionary(grouping: pending, by: { "\($0.configName):\($0.sectionName)" }).values {
                guard let first = group.first else { continue }
                let config = first.configName == "passwall" ? activeConfig : first.configName
                var values: [String: JSONValue] = [:]
                for change in group {
                    if change.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        commands.append(UbusCommand(objectName: "uci", method: "delete", params: [
                            "config": .string(config),
                            "section": .string(change.sectionName),
                            "option": .string(change.option)
                        ]))
                    } else if change.asList {
                        values[change.option] = .array(change.value.split(separator: "\n").map { .string($0.trimmingCharacters(in: .whitespacesAndNewlines)) })
                    } else {
                        values[change.option] = .string(change.value)
                    }
                }
                if !values.isEmpty {
                    commands.append(UbusCommand(objectName: "uci", method: "set", params: [
                        "config": .string(config),
                        "section": .string(first.sectionName),
                        "values": .object(values)
                    ]))
                }
            }
            let configs = Set(pending.map { $0.configName == "passwall" ? activeConfig : $0.configName })
            commands.append(contentsOf: configs.map { UbusCommand(objectName: "uci", method: "commit", params: ["config": .string($0)]) })
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            let scripts = Set(configs.map { $0 == "passwall_server" ? "passwall_server" : $0 })
            for script in scripts {
                _ = await client.callUbus(sessionId, commands: [
                    fileExecCommand("/bin/sh", "-c", "/etc/init.d/\(script) restart >/dev/null 2>&1 &")
                ], timeoutSeconds: 10)
            }
            self.zafiroPendingChanges = [:]
            self.refreshZafiro(device)
            return "Passwall pending changes applied"
        }
    }

    func refreshZafiroStatusChecks(_ device: Device) {
        runDeviceTask(device, title: "Passwall Status Checks") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let json = await loadZafiroIndexStatus(client: client, sessionId: sessionId, preferredConfigName: configName)
            self.zafiroStatusRows[device.guid] = makeZafiroStatusRows(from: json)
            self.zafiroStatusChecks[device.guid] = mergeZafiroStatusChecks(runtime: makeZafiroRuntimeStatusChecks(from: json), existing: self.zafiroStatusChecks[device.guid] ?? zafiroConnectPlaceholderChecks())
            return json?.prettyPrinted ?? "No data"
        }
    }

    func refreshZafiroConnectCheck(device: Device, key: String) {
        guard let target = zafiroConnectTargets().first(where: { $0.key == key }) else { return }
        zafiroStatusChecks[device.guid] = upsertZafiroStatusCheck(
            ZafiroStatusCheck(key: target.key, label: target.label, value: "Checking", level: "warn"),
            into: zafiroStatusChecks[device.guid] ?? zafiroConnectPlaceholderChecks()
        )
        runDeviceTask(device, title: "Connect Check \(key)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else {
                self.zafiroStatusChecks[device.guid] = upsertZafiroStatusCheck(
                    ZafiroStatusCheck(key: target.key, label: target.label, value: auth.status.message, level: "error"),
                    into: self.zafiroStatusChecks[device.guid] ?? zafiroConnectPlaceholderChecks()
                )
                return auth.status.message
            }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let json = await client.getLuciJSON(
                sessionId: sessionId,
                path: "admin/services/\(configName)/connect_status",
                params: ["type": target.key, "url": target.url],
                timeoutSeconds: 8
            )
            let check = makeZafiroConnectStatusCheck(target: target, payload: json)
            self.zafiroStatusChecks[device.guid] = upsertZafiroStatusCheck(check, into: self.zafiroStatusChecks[device.guid] ?? zafiroConnectPlaceholderChecks())
            return json?.prettyPrinted ?? check.value
        }
    }

    func applyZafiro(_ device: Device) {
        runDeviceTask(device, title: "Apply Passwall") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            return await client.executeCgiExec(sessionId: sessionId, command: "/etc/init.d/passwall restart")
        }
    }

    func clearZafiroLog(_ device: Device, server: Bool = false) {
        if !server {
            zafiroRuntimeLogs[device.guid] = ""
        }
        runDeviceTask(device, title: "Clear Passwall Log", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let path = server ? "server_clear_log" : "clear_log"
            for name in uniqueOrdered([configName, "passwall", "passwall2"]) {
                _ = await client.getLuciText(sessionId: sessionId, path: "admin/services/\(name)/\(path)", timeoutSeconds: 8)
            }
            return "Passwall log cleared"
        }
    }

    func setZafiroNode(device: Device, nodeId: String, protocolName: String) {
        zafiroLuciAction(device, title: "Set Passwall Node", path: "set_node", params: ["protocol": protocolName.lowercased(), "section": nodeId])
    }

    func addZafiroNode(_ device: Device) {
        zafiroLuciAction(device, title: "Add Passwall Node", path: "add_node", params: ["redirect": "0"])
    }

    func addZafiroSocksConfig(_ device: Device) {
        runDeviceTask(device, title: "Add Passwall Socks Config") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let sectionName = "socks_\(UUID().uuidString.prefix(8))"
            var values: [String: JSONValue] = [
                "enabled": .string("1"),
                "bind_local": .string("0"),
                "port": .string(defaultZafiroSocksPort(from: self.zafiroSections[device.guid] ?? [])),
                "log": .string("1"),
                "enable_autoswitch": .string("0")
            ]
            if let node = (self.zafiroNodes[device.guid] ?? []).first?.id {
                values["node"] = .string(node)
            }
            let commands = [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string(configName),
                    "type": .string("socks"),
                    "name": .string(sectionName),
                    "values": .object(values)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string(configName)])
            ]
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshZafiro(device, showDetail: false)
            return "PassWall Socks config added"
        }
    }

    func copyZafiroNode(device: Device, nodeId: String) {
        zafiroLuciAction(device, title: "Copy Passwall Node", path: "copy_node", params: ["section": nodeId])
    }

    func deleteZafiroNode(device: Device, nodeId: String) {
        zafiroLuciAction(device, title: "Delete Passwall Node", path: "delete_select_nodes", params: ["ids": nodeId, "redirect": "0"])
    }

    func clearAllZafiroNodes(_ device: Device) {
        zafiroLuciAction(device, title: "Clear All Passwall Nodes", path: "clear_all_nodes")
    }

    func addZafiroACLRule(device: Device) {
        addZafiroSection(device: device, configName: "passwall", sectionType: "acl_rule", defaults: [
            "enabled": "1",
            "remarks": "ACL",
            "use_global_config": "1",
            "tcp_proxy_mode": "proxy",
            "udp_proxy_mode": "proxy",
            "use_direct_list": "1",
            "use_proxy_list": "1",
            "use_block_list": "1",
            "chn_list": "direct",
            "dns_shunt": "chinadns-ng"
        ])
    }

    func deleteZafiroACLRule(device: Device, sectionName: String) {
        deleteZafiroSection(device: device, configName: "passwall", sectionName: sectionName)
    }

    func addZafiroServerUser(device: Device) {
        addZafiroSection(device: device, configName: "passwall_server", sectionType: "user", defaults: [
            "enable": "1",
            "remarks": "User",
            "type": "Xray",
            "protocol": "vmess",
            "port": "443",
            "log": "1"
        ])
    }

    func deleteZafiroServerUser(device: Device, sectionName: String) {
        deleteZafiroSection(device: device, configName: "passwall_server", sectionName: sectionName)
    }

    func testZafiroNodePing(device: Device, node: ZafiroNode) {
        testZafiroNodePing(device: device, node: node, type: node.port.isEmpty || node.port == "-" ? "icmp" : "tcping")
    }

    func testZafiroNodePing(device: Device, node: ZafiroNode, type: String) {
        zafiroLuciAction(device, title: type == "tcping" ? "TCP Ping Node" : "Ping Node", path: "ping_node", params: [
            "index": node.id,
            "address": node.address,
            "port": node.port,
            "type": type
        ])
    }

    func testZafiroNodeURL(device: Device, nodeId: String) {
        zafiroLuciAction(device, title: "URL Test Node", path: "urltest_node", params: ["index": nodeId, "id": nodeId], timeoutSeconds: 20)
    }

    func updateZafiroRule(device: Device, rule: String) {
        zafiroLuciAction(device, title: "Update Rule \(rule)", path: "update_rules", params: ["update": rule])
    }

    func loadZafiroRuleList(device: Device, key: String) {
        runDeviceTask(device, title: "Load Rule List", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let text = await loadZafiroRuleListText(client: client, sessionId: sessionId, configName: configName, key: key)
            self.zafiroRuleListTexts[device.guid, default: [:]][key] = text
            return "Loaded \(key)"
        }
    }

    func saveZafiroRuleList(device: Device, key: String, text: String) {
        runDeviceTask(device, title: "Save Rule List", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            guard let path = zafiroRuleListPath(key), zafiroReadonlyRuleType(key) == nil else {
                return "This rule list is read-only"
            }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let normalized = text.replacingOccurrences(of: "\r\n", with: "\n")
            let commands = [
                UbusCommand(objectName: "file", method: "write", params: [
                    "path": .string(path),
                    "data": .string(normalized)
                ]),
                UbusCommand(objectName: "uci", method: "set", params: [
                    "config": .string(configName),
                    "section": .string("@global[0]"),
                    "values": .object(["flush_set": .string("1")])
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: [
                    "config": .string(configName)
                ])
            ]
            let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 15)
            self.zafiroRuleListTexts[device.guid, default: [:]][key] = normalized
            return results.allSatisfy { $0.resultCode == 0 } ? "Saved \(key)" : results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
        }
    }

    func updateZafiroSubscribe(device: Device, sectionName: String, url: String) {
        zafiroLuciAction(device, title: "Update Subscribe", path: "subscribe_manual", params: ["section": sectionName, "url": url])
    }

    func addZafiroSubscribe(device: Device, values: [String: String]) {
        addZafiroSection(device: device, configName: "passwall", sectionType: "subscribe_list", defaults: values)
    }

    func flushZafiroSet(_ device: Device) {
        zafiroLuciAction(device, title: "Flush Passwall Set", path: "flush_set", params: ["reload": "1", "redirect": "0"])
    }

    func resetZafiroConfig(_ device: Device) {
        zafiroLuciAction(device, title: "Reset Passwall Config", path: "reset_config", timeoutSeconds: 15)
    }

    func createZafiroBackup(_ device: Device) {
        runDeviceTask(device, title: "Create Passwall Backup") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            guard let backup = await client.postLuciData(sessionId: sessionId, path: "admin/services/\(configName)/create_backup", timeoutSeconds: 20) else {
                return "Backup failed"
            }
            let filename = backup.filename ?? "passwall-backup.tar.gz"
            let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
            let fileURL = directory.appendingPathComponent(filename)
            do {
                try backup.data.write(to: fileURL, options: .atomic)
                return "Backup saved:\n\(fileURL.path)"
            } catch {
                return "Backup downloaded but could not be saved: \(error.localizedDescription)"
            }
        }
    }

    func restoreZafiroBackup(device: Device, fileURL: URL) {
        runDeviceTask(device, title: "Restore Passwall Backup") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let accessed = fileURL.startAccessingSecurityScopedResource()
            defer {
                if accessed {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }

            guard fileURL.lastPathComponent.hasSuffix(".tar.gz") else {
                return "Invalid file type. Please select a .tar.gz backup."
            }

            do {
                let data = try Data(contentsOf: fileURL)
                guard data.count <= 10 * 1024 * 1024 else {
                    return "File size exceeds 10MB limit."
                }

                let configName = await zafiroConfigName(client: client, sessionId: sessionId)
                let base64 = data.base64EncodedString()
                let targetByteSize = 64 * 1024
                var chunkSize = targetByteSize * 4 / 3
                chunkSize += (4 - (chunkSize % 4)) % 4
                let totalChunks = max(1, Int(ceil(Double(base64.count) / Double(chunkSize))))

                for index in 0..<totalChunks {
                    let start = base64.index(base64.startIndex, offsetBy: index * chunkSize)
                    let end = base64.index(start, offsetBy: min(chunkSize, base64.distance(from: start, to: base64.endIndex)))
                    let text = await client.postLuciText(
                        sessionId: sessionId,
                        path: "admin/services/\(configName)/restore_backup",
                        params: [
                            "filename": fileURL.lastPathComponent,
                            "chunk": String(base64[start..<end]),
                            "chunk_index": "\(index)",
                            "total_chunks": "\(totalChunks)"
                        ],
                        timeoutSeconds: 30
                    )
                    let object = parseJSONObject(text)
                    guard object?["status"]?.stringValue == "success" else {
                        return object?["message"]?.stringValue ?? text.ifBlank("Restore failed")
                    }
                }

                self.refreshZafiro(device, showDetail: false)
                return "Backup restored. PassWall restart was requested by the router."
            } catch {
                return "Could not read backup file: \(error.localizedDescription)"
            }
        }
    }

    func setZafiroMenuVisible(device: Device, visible: Bool) {
        zafiroLuciAction(device, title: visible ? "Show Passwall Menu" : "Hide Passwall Menu", path: visible ? "show" : "hide", useGET: true)
    }

    func setZafiroServiceAction(device: Device, serviceName: String, action: String) {
        setServiceAction(device: device, serviceName: serviceName, action: action)
    }

    func setZafiroMainSwitch(device: Device, enabled: Bool) {
        setZafiroGlobalOption(device: device, option: "enabled", value: enabled ? "1" : "0")
    }

    func setZafiroGlobalOption(device: Device, option: String, value: String) {
        setZafiroSectionOption(device: device, configName: "passwall", sectionName: "@global[0]", option: option, value: value)
    }

    func setZafiroGlobalOptions(device: Device, values: [String: String]) {
        setZafiroSectionOptions(device: device, configName: "passwall", sectionName: "@global[0]", values: values)
    }

    func setZafiroSectionOption(device: Device, configName: String = "passwall", sectionName: String, option: String, value: String, asList: Bool = false, restart: Bool = true) {
        setZafiroSectionOptions(device: device, configName: configName, sectionName: sectionName, values: [option: value], listOptions: asList ? Set([option]) : Set(), restart: restart)
    }

    func setZafiroSectionOptions(device: Device, configName: String = "passwall", sectionName: String, values: [String: String], listOptions: Set<String> = Set(), restart: Bool = true) {
        for (key, value) in values {
            let change = ZafiroPendingChange(configName: configName, sectionName: sectionName, option: key, value: value, asList: listOptions.contains(key))
            zafiroPendingChanges[change.id] = change
            if configName == "passwall_server" {
                zafiroServerSections[device.guid] = updateZafiroSectionRows(zafiroServerSections[device.guid] ?? [], sectionName: sectionName, option: key, value: value)
            } else {
                zafiroSections[device.guid] = updateZafiroSectionRows(zafiroSections[device.guid] ?? [], sectionName: sectionName, option: key, value: value)
            }
        }
        message = "Staged \(values.keys.joined(separator: ", ")); tap Apply Pending to commit"
    }

    func addZafiroSection(device: Device, configName: String, sectionType: String, defaults: [String: String]) {
        runDeviceTask(device, title: "Add \(sectionType)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let sectionName = "\(sectionType)_\(UUID().uuidString.prefix(8))"
            let values = defaults.reduce(into: [String: JSONValue]()) { result, item in
                result[item.key] = .string(item.value)
            }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string(configName),
                    "type": .string(sectionType),
                    "name": .string(sectionName),
                    "values": .object(values)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string(configName)])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshZafiro(device, showDetail: false)
            return "Added \(sectionType)"
        }
    }

    func deleteZafiroSection(device: Device, configName: String, sectionName: String) {
        runDeviceTask(device, title: "Delete \(sectionName)", showDetail: false) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "delete", params: [
                    "config": .string(configName),
                    "section": .string(sectionName)
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string(configName)])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            self.refreshZafiro(device, showDetail: false)
            return "Deleted \(sectionName)"
        }
    }

    func setZafiroNodeOptions(device: Device, nodeId: String, values: [String: String]) {
        setZafiroSectionOptions(device: device, sectionName: nodeId, values: values)
        zafiroNodes[device.guid] = (zafiroNodes[device.guid] ?? []).map { node in
            guard node.id == nodeId else { return node }
            var rows = node.remarks
            for (key, value) in values {
                if rows.contains(where: { $0.label == key }) {
                    rows = rows.map { $0.label == key ? InfoRow(label: key, value: value) : $0 }
                } else {
                    rows.append(InfoRow(label: key, value: value))
                }
            }
            let dict = Dictionary(uniqueKeysWithValues: rows.map { ($0.label, $0.value) })
            return ZafiroNode(
                id: node.id,
                label: dict["remarks"] ?? dict["remark"] ?? node.id,
                protocolName: dict["protocol"] ?? dict["type"] ?? "-",
                address: dict["address"] ?? dict["server"] ?? "-",
                port: dict["port"] ?? dict["server_port"] ?? "-",
                enabled: dict["enabled"] != "0",
                selected: node.selected,
                remarks: rows
            )
        }
    }

    func updateZafiroSubscribeAll(device: Device) {
        let sections = zafiroSections[device.guid]?.filter { $0.type.localizedCaseInsensitiveCompare("subscribe_list") == .orderedSame } ?? []
        let ids = sections.map(\.name).joined(separator: ",")
        let urls = sections.map { section in section.rows.first { $0.label == "url" }?.value ?? "" }.joined(separator: ",")
        zafiroLuciAction(device, title: "Update All Subscribes", path: "subscribe_manual_all", params: ["sections": ids, "urls": urls])
    }

    func deleteZafiroSubscribeNodes(device: Device, remark: String) {
        zafiroLuciAction(device, title: "Delete Subscribe Nodes", path: "subscribe_del_node", params: ["remark": remark], useGET: true)
    }

    func deleteAllZafiroSubscribeNodes(_ device: Device) {
        zafiroLuciAction(device, title: "Delete All Subscribe Nodes", path: "subscribe_del_all", useGET: true)
    }

    func addZafiroXrayNoisePacket(_ device: Device) {
        runDeviceTask(device, title: "Add Xray Noise Packet") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let activeConfig = await zafiroConfigName(client: client, sessionId: sessionId)
            let results = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "add", params: [
                    "config": .string(activeConfig),
                    "type": .string("xray_noise_packets"),
                    "values": .object([
                        "enabled": .string("1"),
                        "type": .string("rand"),
                        "packet": .string("10-20"),
                        "delay": .string("10-20")
                    ])
                ]),
                UbusCommand(objectName: "uci", method: "commit", params: ["config": .string(activeConfig)])
            ], timeoutSeconds: 15)
            guard results.allSatisfy({ $0.resultCode == 0 }) else {
                return results.map { $0.json.map { JSONValue.object($0).prettyPrinted } ?? $0.status.message }.joined(separator: "\n")
            }
            _ = await client.callUbus(sessionId, commands: [
                fileExecCommand("/bin/sh", "-c", "/etc/init.d/\(activeConfig) restart >/dev/null 2>&1 &")
            ], timeoutSeconds: 10)
            self.refreshZafiro(device, showDetail: false)
            return "Xray noise packet added"
        }
    }

    func loadZafiroRuleLists(_ device: Device) {
        runDeviceTask(device, title: "Passwall Rule Lists") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            var output: [String] = []
            let files: [(String, String)] = [
                ("direct_host", "/usr/share/passwall/rules/direct_host"),
                ("direct_ip", "/usr/share/passwall/rules/direct_ip"),
                ("proxy_host", "/usr/share/passwall/rules/proxy_host"),
                ("proxy_ip", "/usr/share/passwall/rules/proxy_ip"),
                ("block_host", "/usr/share/passwall/rules/block_host"),
                ("block_ip", "/usr/share/passwall/rules/block_ip"),
                ("lanlist_ipv4", "/usr/share/passwall/rules/lanlist_ipv4"),
                ("lanlist_ipv6", "/usr/share/passwall/rules/lanlist_ipv6"),
                ("route_hosts", "/etc/hosts")
            ]
            for (name, path) in files {
                let text = await loadZafiroRuleFileText(client: client, sessionId: sessionId, path: path)
                if !text.isEmpty {
                    output.append("[\(name)]\n\(text)")
                }
            }
            for type in ["gfw", "chn", "chnroute"] {
                let text = await client.getLuciText(sessionId: sessionId, path: "admin/services/passwall/read_rulelist", params: ["type": type], timeoutSeconds: 12)
                if !text.isEmpty {
                    output.append("[\(type)]\n\(text)")
                }
            }
            return output.joined(separator: "\n\n").ifBlank("No rule list data")
        }
    }

    func loadZafiroServerUserStatuses(_ device: Device) {
        runDeviceTask(device, title: "Passwall Server User Status") { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let config = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string("passwall_server")])
            ], timeoutSeconds: 8).first?.payload?.objectValue
            let users = zafiroConfigSections(from: config).filter { $0.type.localizedCaseInsensitiveCompare("user") == .orderedSame }
            var lines: [String] = []
            for (index, user) in users.enumerated() {
                let status = await client.getLuciJSON(sessionId: sessionId, path: "admin/services/passwall/server_user_status", params: ["index": "\(index)", "id": user.name], timeoutSeconds: 5)
                lines.append("\(user.name): \(status?.prettyPrinted ?? "No data")")
            }
            return lines.joined(separator: "\n").ifBlank("No server users")
        }
    }

    func clearDetail() {
        detailTitle = ""
        detailText = ""
    }

    func clearMessage() {
        message = ""
    }

    private func readFile(_ device: Device, title: String, path: String) {
        runDeviceTask(device, title: title) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [fileReadCommand(path)], timeoutSeconds: 8).first
            return fileReadText(result).ifBlank("No data")
        }
    }

    private func loadUciConfig(_ device: Device, title: String, config: String) {
        runDeviceTask(device, title: title) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let result = await client.callUbus(sessionId, commands: [
                UbusCommand(objectName: "uci", method: "get", params: ["config": .string(config)])
            ], timeoutSeconds: 8).first
            return result?.payload?.prettyPrinted ?? result?.status.message ?? ReplyStatus.error.message
        }
    }

    private func zafiroLuciAction(
        _ device: Device,
        title: String,
        path: String,
        params: [String: String] = [:],
        timeoutSeconds: Int = 10,
        useGET: Bool = false
    ) {
        runDeviceTask(device, title: title) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let luciPath = "admin/services/\(configName)/\(path)"
            let text = if useGET {
                await client.getLuciText(sessionId: sessionId, path: luciPath, params: params, timeoutSeconds: timeoutSeconds)
            } else {
                await client.postLuciText(sessionId: sessionId, path: luciPath, params: params, timeoutSeconds: timeoutSeconds)
            }
            self.refreshZafiro(device)
            return text.ifBlank("\(title) submitted")
        }
    }

    private func zafiroGETAction(
        _ device: Device,
        title: String,
        path: String,
        params: [String: String] = [:],
        timeoutSeconds: Int = 10
    ) {
        runDeviceTask(device, title: title) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let configName = await zafiroConfigName(client: client, sessionId: sessionId)
            let json = await client.getLuciJSON(sessionId: sessionId, path: "admin/services/\(configName)/\(path)", params: params, timeoutSeconds: timeoutSeconds)
            return json?.prettyPrinted ?? "No data"
        }
    }

    private func configureAutoRefresh() {
        autoRefreshTask?.cancel()
        guard autoRefresh else { return }
        let seconds = normalizedOverviewRefreshSeconds(autoRefreshSeconds)
        autoRefreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(seconds))
                guard !Task.isCancelled else { break }
                guard self?.selectedSection == .overview else { continue }
                self?.refreshOverview()
            }
        }
    }

    private func runDeviceTask(_ device: Device, title: String, showDetail: Bool = true, showLoading: Bool = true, block: @escaping (OpenWrtClient, AuthResult) async -> String) {
        let identity = identities.first { $0.guid == device.identityGuid }
        Task {
            if showLoading {
                loading = true
                message = ""
            }
            let client = clientFor(device, identity: identity)
            let auth = await client.authenticate()
            let text = await block(client, auth)
            if showDetail {
                detailTitle = "\(device.name) - \(title)"
                detailText = text.isEmpty ? "No data" : text
            }
            if showLoading {
                loading = false
            }
        }
    }

    private func clientFor(_ device: Device, identity: Identity?) -> OpenWrtClient {
        OpenWrtClient(device: device, identity: identity) { [weak self] hash in
            Task { @MainActor in
                guard let self else { return }
                var updated = device
                updated.pinnedCertificateHash = hash
                self.saveDevice(updated)
            }
        }
    }

    private func defaultOverviewCards(for device: Device) -> [OverviewCard] {
        statusOverviewTypes.map { OverviewCard(guid: "\(device.guid):\($0.rawValue)", deviceGuid: device.guid, type: $0) }
    }

    private func loadSoftware(_ device: Device, mode: SoftwarePackageMode, showLoading: Bool = true) {
        runDeviceTask(device, title: mode.title, showDetail: false, showLoading: showLoading) { client, auth in
            guard let sessionId = auth.session else { return auth.status.message }
            let snapshot = await loadSoftwareSnapshot(client: client, sessionId: sessionId, timeoutSeconds: 120)
            let available = parsePackageList(snapshot.availableOutput, installed: false)
            let installed = parsePackageList(snapshot.installedOutput, installed: true)
            self.softwareDiskSpace[device.guid] = parseSoftwareDiskSpace(fromMountPoints: snapshot.mounts).ifBlank("unknown")
            self.softwareAvailablePackages[device.guid] = mergeSoftwareAvailability(available: available, installed: installed)
            self.softwareInstalledPackages[device.guid] = mergeSoftwareInstalled(installed: installed, available: available)
            self.softwarePackages[device.guid] = softwarePackagesForDisplay(
                mode: mode,
                available: self.softwareAvailablePackages[device.guid] ?? [],
                installed: self.softwareInstalledPackages[device.guid] ?? []
            )
            return [
                "__OPMGR_AVAILABLE__",
                snapshot.availableOutput,
                "__OPMGR_INSTALLED__",
                snapshot.installedOutput
            ].filter { !$0.isEmpty }.joined(separator: "\n")
        }
    }
}

private enum SoftwarePackageMode {
    case available
    case installed
    case updates

    var title: String {
        switch self {
        case .available: "Available Software"
        case .installed: "Installed Software"
        case .updates: "Software Updates"
        }
    }
}

private struct SoftwareSnapshot {
    var mounts: JSONValue?
    var availableOutput: String
    var installedOutput: String
}

private struct RealtimeColumnSpec {
    var label: String
    var colorName: String
    var index: Int
    var unit: String
    var multiplier: Double = 1
    var offset: Double = 0
    var counter: Bool = false
}

func systemHourCyclePickerValue(_ value: String) -> String {
    switch value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "12", "h11", "h12":
        return "12"
    case "24", "h23", "h24":
        return "24"
    default:
        return "default"
    }
}

func systemHourCycleUciValue(_ value: String) -> String? {
    switch value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "12", "h12":
        return "h12"
    case "24", "h23":
        return "h23"
    case "h11":
        return "h11"
    case "h24":
        return "h24"
    default:
        return nil
    }
}

func normalizedSystemLogProtocol(_ value: String) -> String {
    switch value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "tcp":
        return "tcp"
    default:
        return "udp"
    }
}

func normalizedSystemLogOutputLevel(_ value: String) -> String {
    let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return ["1", "2", "3", "4", "5", "6", "7", "8"].contains(normalized) ? normalized : "8"
}

func normalizedSystemCronLogLevel(_ value: String) -> String {
    let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return ["5", "7", "9"].contains(normalized) ? normalized : "7"
}

private func realtimeInterfaceNames(_ payload: JSONValue?) -> [String] {
    let object = payload?.objectValue ?? [:]
    return object.keys
        .filter { $0 != "lo" }
        .filter { name in
            guard let item = object[name]?.objectValue else { return true }
            return item["up"]?.boolValue ?? item["isUp"]?.boolValue ?? true
        }
        .sorted()
}

private func realtimeWifiInterfaceNames(_ payload: JSONValue?, fallback: [String]) -> [String] {
    var names: [String] = []
    if let object = payload?.objectValue {
        for (key, value) in object {
            let item = value.objectValue ?? [:]
            let name = item["ifname"]?.stringValue ?? item["interface"]?.stringValue ?? key
            let disabled = item["disabled"]?.boolValue ?? false
            if !name.isEmpty, !disabled {
                names.append(name)
            }
        }
    }
    if names.isEmpty {
        names = fallback
    }
    return Array(Set(names.filter { !$0.isEmpty })).sorted()
}

private func realtimeRows(_ payload: JSONValue?) -> [[Double]] {
    let array = payload?.arrayValue
        ?? payload?.objectValue?["result"]?.arrayValue
        ?? payload?.objectValue?["data"]?.arrayValue
        ?? []
    return array.compactMap { row in
        row.arrayValue?.compactMap { $0.doubleValue }
    }
    .filter { !$0.isEmpty }
    .sorted { ($0.first ?? 0) < ($1.first ?? 0) }
}

private func realtimeSeries(payload: JSONValue?, specs: [RealtimeColumnSpec]) -> [RealtimeSeries] {
    let rows = realtimeRows(payload)
    guard !rows.isEmpty else { return [] }

    return specs.compactMap { spec in
        var values: [Double] = []
        for index in rows.indices {
            guard rows[index].indices.contains(spec.index) else { continue }
            let raw = rows[index][spec.index] * spec.multiplier
            let normalized: Double
            if spec.counter {
                guard index > 0,
                      rows[index - 1].indices.contains(spec.index),
                      let currentTime = rows[index].first,
                      let previousTime = rows[index - 1].first else { continue }
                let delta = max(currentTime - previousTime, 1)
                normalized = ((raw - rows[index - 1][spec.index] * spec.multiplier) / delta) - min((raw - rows[index - 1][spec.index] * spec.multiplier) / delta, spec.offset)
            } else {
                normalized = raw - min(raw, spec.offset)
            }
            values.append(normalized)
        }
        guard !values.isEmpty else { return nil }
        return RealtimeSeries(label: spec.label, colorName: spec.colorName, values: values, unit: spec.unit)
    }
}

private func realtimeLoadGraphs(_ payload: JSONValue?) -> [RealtimeGraph] {
    let series = realtimeSeries(payload: payload, specs: [
        RealtimeColumnSpec(label: "1 Minute Load", colorName: "red", index: 1, unit: "", multiplier: 0.01),
        RealtimeColumnSpec(label: "5 Minute Load", colorName: "orange", index: 2, unit: "", multiplier: 0.01),
        RealtimeColumnSpec(label: "15 Minute Load", colorName: "yellow", index: 3, unit: "", multiplier: 0.01)
    ])
    return [RealtimeGraph(id: "load", title: "System Load", description: "Load Average tracks Linux system resource pressure over time.", series: series)]
}

private func realtimeBandwidthGraphs(_ payload: JSONValue?, interfaceName: String) -> [RealtimeGraph] {
    let series = realtimeSeries(payload: payload, specs: [
        RealtimeColumnSpec(label: "Inbound", colorName: "blue", index: 1, unit: "B/s", counter: true),
        RealtimeColumnSpec(label: "Outbound", colorName: "green", index: 3, unit: "B/s", counter: true)
    ])
    return [RealtimeGraph(id: "bandwidth:\(interfaceName)", title: "Bandwidth \(interfaceName)", description: "Realtime RX/TX throughput for \(interfaceName), matching LuCI's interface graph counters.", series: series)]
}

private func realtimeConnectionGraphs(_ payload: JSONValue?) -> [RealtimeGraph] {
    let series = realtimeSeries(payload: payload, specs: [
        RealtimeColumnSpec(label: "UDP", colorName: "blue", index: 1, unit: ""),
        RealtimeColumnSpec(label: "TCP", colorName: "green", index: 2, unit: ""),
        RealtimeColumnSpec(label: "Other", colorName: "orange", index: 3, unit: "")
    ])
    return [RealtimeGraph(id: "connections", title: "Connections", description: "Realtime conntrack protocol counts for UDP, TCP, and other protocols.", series: series)]
}

private func realtimeWirelessGraphs(_ payload: JSONValue?, interfaceName: String) -> [RealtimeGraph] {
    let signal = realtimeSeries(payload: payload, specs: [
        RealtimeColumnSpec(label: "Signal", colorName: "green", index: 2, unit: "dBm", multiplier: 1, offset: 255),
        RealtimeColumnSpec(label: "Noise", colorName: "orange", index: 3, unit: "dBm", multiplier: 1, offset: 255)
    ])
    let rate = realtimeSeries(payload: payload, specs: [
        RealtimeColumnSpec(label: "Rate", colorName: "blue", index: 1, unit: "Mbit/s", multiplier: 0.001)
    ])
    return [
        RealtimeGraph(id: "wireless-signal:\(interfaceName)", title: "Wireless Signal \(interfaceName)", description: "Realtime signal and noise levels for \(interfaceName).", series: signal),
        RealtimeGraph(id: "wireless-rate:\(interfaceName)", title: "Wireless Rate \(interfaceName)", description: "Realtime wireless bitrate for \(interfaceName).", series: rate)
    ]
}

private func commands(for type: OverviewType, device: Device) -> [UbusCommand] {
    switch type {
    case .systemInfo:
        return [
            UbusCommand(objectName: "system", method: "info"),
            UbusCommand(objectName: "system", method: "board"),
            UbusCommand(objectName: "luci-rpc", method: "getDHCPLeases"),
            UbusCommand(objectName: "luci", method: "getVersion"),
            UbusCommand(objectName: "luci", method: "getUnixtime"),
            UbusCommand(objectName: "luci", method: "getMountPoints"),
            UbusCommand(objectName: "luci", method: "getBuiltinEthernetPorts"),
            UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"),
            UbusCommand(objectName: "luci-rpc", method: "getWirelessDevices"),
            UbusCommand(objectName: "network.interface", method: "dump"),
            UbusCommand(objectName: "luci", method: "getOdhcp6cStats"),
            fileReadCommand("/proc/sys/net/netfilter/nf_conntrack_count"),
            fileReadCommand("/proc/sys/net/netfilter/nf_conntrack_max"),
            fileExecCommand("/bin/sh", "-c", "for d in /sys/class/net/*; do n=${d##*/}; [ \"$n\" = lo ] && continue; a=$(/bin/cat \"$d/address\" 2>/dev/null); [ -n \"$a\" ] && printf '%s %s\\n' \"$n\" \"$a\"; done"),
            fileReadCommand("/etc/board.json"),
            fileExecCommand("/bin/sh", "-c", "for d in /sys/class/net/*; do n=${d##*/}; [ \"$n\" = lo ] && continue; printf '__PORT__ %s\\n' \"$n\"; for f in address carrier speed duplex operstate statistics/rx_bytes statistics/rx_packets statistics/tx_bytes statistics/tx_packets; do v=$(/bin/cat \"$d/$f\" 2>/dev/null); [ -n \"$v\" ] && printf '%s=%s\\n' \"$f\" \"$v\"; done; done")
        ]
    case .networkStatus:
        return [
            UbusCommand(objectName: "network.interface", method: "dump"),
            UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"),
            UbusCommand(objectName: "luci", method: "getOdhcp6cStats"),
            fileReadCommand("/proc/sys/net/netfilter/nf_conntrack_count"),
            fileReadCommand("/proc/sys/net/netfilter/nf_conntrack_max")
        ]
    case .networkTraffic:
        return [UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"), UbusCommand(objectName: "network.interface", method: "dump")]
    case .wifiStatus:
        var items = [
            UbusCommand(objectName: "luci-rpc", method: "getHostHints"),
            UbusCommand(objectName: "luci-rpc", method: "getWirelessDevices"),
            UbusCommand(objectName: "luci-rpc", method: "getDHCPLeases"),
            UbusCommand(objectName: "uci", method: "get", params: ["config": .string("wireless")]),
            UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices")
        ]
        if device.wifiDevices.isEmpty {
            items.append(UbusCommand(objectName: "iwinfo", method: "assoclist"))
        } else {
            items.append(contentsOf: device.wifiDevices.map { UbusCommand(objectName: "iwinfo", method: "assoclist", params: ["device": .string($0)]) })
        }
        return items
    case .dhcpLeases:
        return [UbusCommand(objectName: "luci-rpc", method: "getDHCPLeases")]
    case .activeConnections:
        return [UbusCommand(objectName: "luci", method: "getConntrackList")]
    case .firewall:
        return [
            UbusCommand(objectName: "uci", method: "get", params: ["config": .string("firewall")]),
            fileExecCommand("/usr/sbin/nft", "--terse", "--json", "list", "ruleset"),
            fileExecCommand("/bin/sh", "-c", firewallIptablesListScript(command: "/usr/sbin/iptables")),
            fileExecCommand("/bin/sh", "-c", firewallIptablesListScript(command: "/usr/sbin/ip6tables")),
            fileExecCommand("/bin/sh", "-c", firewallIptablesSaveScript(command: "/usr/sbin/iptables-save", legacyCommand: "/usr/sbin/iptables-legacy-save")),
            fileExecCommand("/bin/sh", "-c", firewallIptablesSaveScript(command: "/usr/sbin/ip6tables-save", legacyCommand: "/usr/sbin/ip6tables-legacy-save"))
        ]
    case .routes:
        return [
            UbusCommand(objectName: "network.interface", method: "dump"),
            fileExecCommand("/sbin/ip", "-4", "neigh", "show"),
            fileExecCommand("/sbin/ip", "-4", "route", "show", "table", "all"),
            fileExecCommand("/sbin/ip", "-4", "rule", "show"),
            fileExecCommand("/sbin/ip", "-6", "neigh", "show"),
            fileExecCommand("/sbin/ip", "-6", "route", "show", "table", "all"),
            fileExecCommand("/sbin/ip", "-6", "rule", "show")
        ]
    case .systemLog:
        return systemLogCommands()
    case .kernelLog:
        return [fileExecCommand("/bin/dmesg", "-r")]
    case .processes:
        return [
            UbusCommand(objectName: "luci", method: "getProcessList"),
            fileExecCommand("/bin/sh", "-c", processListScript())
        ]
    case .channelAnalysis:
        var items = [UbusCommand(objectName: "luci-rpc", method: "getWirelessDevices")]
        if device.wifiDevices.isEmpty {
            items.append(UbusCommand(objectName: "iwinfo", method: "scan"))
        } else {
            items.append(contentsOf: device.wifiDevices.map { UbusCommand(objectName: "iwinfo", method: "scan", params: ["device": .string($0)]) })
        }
        return items
    case .realtimeLoad:
        return [UbusCommand(objectName: "system", method: "info")]
    }
}

private func formatOverview(_ type: OverviewType, results: [UbusResult], device: Device) -> (text: String, sections: [OverviewSection]) {
    if let legacy = legacyOverviewStatusSections(type: type, results: results) {
        return legacy
    }

    if let html = htmlOverviewSection(type: type, results: results) {
        return (sectionText(html), [html])
    }

    if type != .firewall, type != .systemLog, type != .processes, let failed = overviewPrimaryFailure(type, results: results) {
        return ([failed.status.message, failed.detail].filter { !$0.isEmpty }.joined(separator: "\n"), [])
    }

    let formatted: (text: String, sections: [OverviewSection]) = switch type {
    case .systemInfo:
        formatSystemInfo(results)
    case .networkStatus:
        formatNetworkStatus(results)
    case .networkTraffic:
        formatNetworkTraffic(results)
    case .wifiStatus:
        formatWifiStatus(results, device: device)
    case .dhcpLeases:
        formatDhcpLeases(results.first?.payload)
    case .activeConnections:
        formatConnections(results.first?.payload)
    case .firewall:
        formatFirewall(results)
    case .routes:
        formatRoutes(results)
    case .systemLog:
        sectioned("System Log", systemLogText(primary: results[safe: 0]?.payload, fallbacks: Array(results.dropFirst()).map(execText)))
    case .kernelLog:
        sectioned("Kernel Log", kernelLogText(execText(results.first)))
    case .processes:
        formatProcessSections(results: results)
    case .channelAnalysis:
        sectioned("Channel Analysis", results.map { $0.payload?.prettyPrinted ?? "" }.joined(separator: "\n\n"))
    case .realtimeLoad:
        formatLoad(results.first?.payload)
    }

    if formatted.sections.allSatisfy({ $0.rows.isEmpty && $0.text.isEmpty }),
       let diagnostics = overviewDiagnostics(results), !diagnostics.isEmpty {
        return (diagnostics, [OverviewSection(title: "Diagnostics", text: diagnostics)])
    }

    return formatted
}

private func legacyOverviewStatusSections(type: OverviewType, results: [UbusResult]) -> (text: String, sections: [OverviewSection])? {
    guard let payload = results.first?.payload?.objectValue,
          let status = payload["legacyOverviewStatus"]?.objectValue else {
        return nil
    }
    let hosts = payload["legacyOverviewHosts"]?.objectValue ?? [:]
    let sections: [OverviewSection]

    switch type {
    case .systemInfo, .realtimeLoad:
        sections = legacyOverviewSystemSections(status, htmlText: payload["htmlOverviewText"]?.stringValue)
    case .networkStatus, .activeConnections:
        sections = legacyOverviewNetworkSections(status, htmlText: payload["htmlOverviewText"]?.stringValue)
    case .networkTraffic:
        sections = legacyOverviewTrafficSections(status, htmlText: payload["htmlOverviewText"]?.stringValue)
    case .dhcpLeases:
        let leaseSections = dhcpLeaseSections(from: .object([
            "leases": status["leases"] ?? .array([]),
            "dhcp6_leases": status["leases6"] ?? .array([])
        ]))
        sections = leaseSections.ifEmpty(legacyOverviewHtmlSections(type: type, htmlText: payload["htmlOverviewText"]?.stringValue))
    case .wifiStatus, .channelAnalysis:
        sections = legacyOverviewWifiSections(status, hosts: hosts)
            .ifEmpty(legacyOverviewHtmlSections(type: type, htmlText: payload["htmlOverviewText"]?.stringValue))
    default:
        return nil
    }

    let nonEmptySections = sections.filter { !$0.rows.isEmpty || !$0.text.isEmpty }
    guard !nonEmptySections.isEmpty else { return nil }
    return (nonEmptySections.map(sectionText).joined(separator: "\n\n"), nonEmptySections)
}

private func legacyOverviewSystemSections(_ status: [String: JSONValue], htmlText: String?) -> [OverviewSection] {
    let memory = status["memory"]?.objectValue ?? [:]
    let swap = status["swap"]?.objectValue ?? [:]
    let load = status["loadavg"]?.arrayValue ?? status["load"]?.arrayValue ?? []
    let loadText = load.compactMap { value -> String? in
        guard let raw = value.doubleValue else { return nil }
        return String(format: "%.2f", raw / 65535.0)
    }.joined(separator: ", ")
    let total = memory["total"]?.intValue ?? 0
    let free = memory["free"]?.intValue ?? 0
    let buffered = memory["buffered"]?.intValue ?? 0
    let cached = (status["memcached"]?.intValue ?? 0) * 1024
    let available = min(total, max(0, free + buffered + cached))

    let staticRows = legacyOverviewStaticSystemRows(htmlText)
    let dynamicRows = [
        InfoRow(label: "CPU", value: legacyOverviewCleanText(status["cpuinfo"])),
        InfoRow(label: "CPU Usage", value: jsonText(status["cpuusage"])),
        InfoRow(label: "Uptime", value: formatDuration(status["uptime"]?.intValue ?? 0)),
        InfoRow(label: "Local Time", value: jsonText(status["localtime"])),
        InfoRow(label: "Load", value: loadText)
    ].filter { !$0.value.isEmpty && $0.value != "-" }
    let systemRows = mergeRows(staticRows, dynamicRows)

    var memoryRows = [
        InfoRow(label: "Available", value: usageText(used: available, total: total)),
        InfoRow(label: "Used", value: usageText(used: max(total - free, 0), total: total)),
        InfoRow(label: "Buffered", value: usageText(used: buffered, total: total)),
        InfoRow(label: "Cached", value: usageText(used: cached, total: total))
    ].filter { !$0.value.isEmpty && $0.value != "-" }
    if (swap["total"]?.intValue ?? 0) > 0 {
        let swapTotal = swap["total"]?.intValue ?? 0
        let swapFree = swap["free"]?.intValue ?? 0
        memoryRows.append(InfoRow(label: "Swap", value: usageText(used: max(swapTotal - swapFree, 0), total: swapTotal)))
    }

    return [
        OverviewSection(title: "System", rows: systemRows, symbol: "desktopcomputer", colorName: "blue"),
        OverviewSection(title: "Memory", rows: memoryRows, symbol: "memorychip", colorName: "purple")
    ]
}

private func legacyOverviewNetworkSections(_ status: [String: JSONValue], htmlText: String?) -> [OverviewSection] {
    let staticRows = legacyOverviewHtmlSectionRows(type: .networkStatus, htmlText: htmlText)
        .filter { !["IPv4 WAN 状态", "IPv6 WAN 状态", "IPv4 WAN Status", "IPv6 WAN Status"].contains($0.label) }
    let summaryRows = mergeRows(staticRows, [
        InfoRow(label: "Active Connections", value: legacyOverviewConnectionText(status)),
        InfoRow(label: "Online Users", value: jsonText(status["userinfo"]))
    ].filter { !$0.value.isEmpty && $0.value != "-" })

    var sections = [OverviewSection(title: "Network", rows: summaryRows, symbol: "network", colorName: "teal")]
    if let wan = status["wan"]?.objectValue {
        sections.append(legacyOverviewWanSection(title: "IPv4 WAN", wan))
    }
    if let wan6 = status["wan6"]?.objectValue {
        sections.append(legacyOverviewWan6Section(title: "IPv6 WAN", wan6))
    }
    return sections
}

private func legacyOverviewTrafficSections(_ status: [String: JSONValue], htmlText: String?) -> [OverviewSection] {
    let portRows = legacyOverviewPortRows(status["ethinfo"])
    if !portRows.isEmpty {
        return [OverviewSection(title: "Ports", rows: portRows, symbol: "cable.connector", colorName: "orange")]
    }
    return legacyOverviewNetworkSections(status, htmlText: htmlText)
}

private func legacyOverviewWanSection(title: String, _ wan: [String: JSONValue]) -> OverviewSection {
    let rows = [
        InfoRow(label: "Protocol", value: protocolText(jsonText(wan["proto"]))),
        InfoRow(label: "Interface", value: jsonText(wan["ifname"])),
        InfoRow(label: "Link", value: legacyOverviewLinkText(wan["link"])),
        InfoRow(label: "Uptime", value: wan["uptime"]?.intValue.map(formatDuration) ?? ""),
        InfoRow(label: "IPv4", value: jsonText(wan["ipaddr"])),
        InfoRow(label: "Netmask", value: jsonText(wan["netmask"])),
        InfoRow(label: "Gateway", value: jsonText(wan["gwaddr"])),
        InfoRow(label: "DNS", value: jsonText(wan["dns"])),
        InfoRow(label: "Lease", value: leaseExpiryText(wan["expires"]))
    ].filter { !$0.value.isEmpty && $0.value != "-" }
    return OverviewSection(title: title, rows: rows)
}

private func legacyOverviewWan6Section(title: String, _ wan: [String: JSONValue]) -> OverviewSection {
    let rows = [
        InfoRow(label: "Protocol", value: protocolText(jsonText(wan["proto"]))),
        InfoRow(label: "Interface", value: jsonText(wan["ifname"])),
        InfoRow(label: "Link", value: legacyOverviewLinkText(wan["link"])),
        InfoRow(label: "Uptime", value: wan["uptime"]?.intValue.map(formatDuration) ?? ""),
        InfoRow(label: "IPv6", value: jsonText(wan["ip6addr"])),
        InfoRow(label: "IPv6 Prefix", value: jsonText(wan["ip6prefix"])),
        InfoRow(label: "Gateway", value: jsonText(wan["gw6addr"])),
        InfoRow(label: "DNS", value: jsonText(wan["dns"]))
    ].filter { !$0.value.isEmpty && $0.value != "-" }
    return OverviewSection(title: title, rows: rows)
}

private func legacyOverviewWifiSections(_ status: [String: JSONValue], hosts: [String: JSONValue]) -> [OverviewSection] {
    let devices = status["wifinets"]?.arrayValue ?? []
    var sections: [OverviewSection] = []
    var associatedRows: [InfoRow] = []

    for device in devices {
        guard let object = device.objectValue else { continue }
        let deviceName = jsonText(object["name"]).ifBlank("Wireless")
        var rows: [InfoRow] = []
        for network in object["networks"]?.arrayValue ?? [] {
            guard let net = network.objectValue else { continue }
            let ssid = jsonText(net["ssid"]).ifBlank(jsonText(net["name"])).ifBlank("?")
            let detail = [
                jsonText(net["ifname"]),
                protocolText(jsonText(net["mode"])),
                legacyOverviewWifiChannelText(net),
                legacyOverviewWifiSignalText(net),
                legacyOverviewWifiBitrateText(net),
                jsonText(net["encryption"]),
                jsonText(net["bssid"])
            ].filter { !$0.isEmpty && $0 != "-" }.joined(separator: " / ")
            rows.append(InfoRow(label: ssid, value: detail.ifBlank("No information available")))

            for (bssid, value) in net["assoclist"]?.objectValue ?? [:] {
                guard let assoc = value.objectValue else { continue }
                let host = legacyOverviewHostText(hosts[bssid.uppercased()] ?? hosts[bssid.lowercased()])
                let label = host.ifBlank(bssid)
                let assocDetail = [
                    ssid,
                    jsonText(net["ifname"]),
                    legacyOverviewWifiSignalText(assoc),
                    legacyOverviewWifiAssocRateText(assoc)
                ].filter { !$0.isEmpty && $0 != "-" }.joined(separator: " / ")
                associatedRows.append(InfoRow(label: label, value: assocDetail.ifBlank(bssid)))
            }
        }
        sections.append(OverviewSection(title: deviceName, rows: rows, text: rows.isEmpty ? "No information available" : ""))
    }

    sections.append(OverviewSection(title: "Associated Stations", rows: associatedRows, text: associatedRows.isEmpty ? "No information available" : ""))
    return sections
}

private func legacyOverviewPortRows(_ value: JSONValue?) -> [InfoRow] {
    let text = jsonText(value).trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else { return [] }
    guard let ports = parseJSONObject(text)?["ports"]?.arrayValue ?? parseJSONArray(text) else {
        return [InfoRow(label: "Ethernet", value: text)]
    }
    return ports.compactMap { port -> InfoRow? in
        guard let object = port.objectValue else { return nil }
        let name = jsonText(object["name"]).ifBlank(jsonText(object["port"])).ifBlank("Port")
        let status = legacyOverviewLinkText(object["status"] ?? object["link"] ?? object["up"])
        let speed = jsonText(object["speed"])
        let duplex = object["duplex"]?.boolValue == true ? "full-duplex" : object["duplex"]?.boolValue == false ? "half-duplex" : jsonText(object["duplex"])
        let detail = [status, speed, duplex].filter { !$0.isEmpty && $0 != "-" }.joined(separator: " / ")
        return InfoRow(label: name, value: detail.ifBlank("No status"))
    }
}

private func legacyOverviewConnectionText(_ status: [String: JSONValue]) -> String {
    let count = jsonText(status["conncount"])
    let max = jsonText(status["connmax"])
    if !count.isEmpty, !max.isEmpty {
        return "\(count) / \(max)"
    }
    return count
}

private func legacyOverviewLinkText(_ value: JSONValue?) -> String {
    guard let value else { return "" }
    if let bool = value.boolValue {
        return bool ? "Up" : "Down"
    }
    return jsonText(value)
}

private func legacyOverviewWifiChannelText(_ net: [String: JSONValue]) -> String {
    let channel = jsonText(net["channel"])
    let frequency = net["frequency"]?.doubleValue.map { String(format: "%.3f GHz", $0) } ?? ""
    return [channel.isEmpty ? "" : "Channel \(channel)", frequency].filter { !$0.isEmpty }.joined(separator: " ")
}

private func legacyOverviewWifiSignalText(_ net: [String: JSONValue]) -> String {
    let signal = jsonText(net["signal"])
    let noise = jsonText(net["noise"])
    if !signal.isEmpty, !noise.isEmpty {
        return "Signal \(signal) / Noise \(noise) dBm"
    }
    return signal.isEmpty ? "" : "Signal \(signal) dBm"
}

private func legacyOverviewWifiBitrateText(_ net: [String: JSONValue]) -> String {
    let bitrate = jsonText(net["bitrate"])
    return bitrate.isEmpty ? "" : "Bitrate \(bitrate) Mbit/s"
}

private func legacyOverviewWifiAssocRateText(_ assoc: [String: JSONValue]) -> String {
    let rx = assoc["rx_rate"]?.doubleValue.map { String(format: "RX %.1f Mbit/s", $0 / 1000.0) } ?? ""
    let tx = assoc["tx_rate"]?.doubleValue.map { String(format: "TX %.1f Mbit/s", $0 / 1000.0) } ?? ""
    return [rx, tx].filter { !$0.isEmpty }.joined(separator: " / ")
}

private func legacyOverviewHostText(_ value: JSONValue?) -> String {
    guard let object = value?.objectValue else { return "" }
    let name = jsonText(object["name"])
    let address = jsonText(object["ipv4"]).ifBlank(jsonText(object["ipv6"]))
    if !name.isEmpty, !address.isEmpty {
        return "\(name) (\(address))"
    }
    return name.ifBlank(address)
}

private func legacyOverviewCleanText(_ value: JSONValue?) -> String {
    jsonText(value)
        .replacingOccurrences(of: #"<[^>]+>"#, with: " ", options: .regularExpression)
        .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func legacyOverviewStaticSystemRows(_ htmlText: String?) -> [InfoRow] {
    legacyOverviewHtmlSectionRows(type: .systemInfo, htmlText: htmlText)
}

private func legacyOverviewHtmlSectionRows(type: OverviewType, htmlText: String?) -> [InfoRow] {
    guard let htmlText,
          !htmlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
        return []
    }
    let text = htmlOverviewText(type: type, text: htmlText).trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else { return [] }
    return legacyOverviewRows(type: type, text: text)
}

private func legacyOverviewHtmlSections(type: OverviewType, htmlText: String?) -> [OverviewSection] {
    guard let htmlText,
          !htmlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
        return []
    }

    let title = htmlOverviewTitle(type: type, fallback: nil)
    let rows = legacyOverviewHtmlSectionRows(type: type, htmlText: htmlText)
    if !rows.isEmpty {
        return [
            OverviewSection(
                title: title,
                rows: rows,
                symbol: type.symbol,
                colorName: legacyOverviewSectionColor(type)
            )
        ]
    }

    let text = htmlOverviewText(type: type, text: htmlText).trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else { return [] }
    return [
        OverviewSection(
            title: title,
            text: text,
            symbol: type.symbol,
            colorName: legacyOverviewSectionColor(type)
        )
    ]
}

private func mergeRows(_ staticRows: [InfoRow], _ dynamicRows: [InfoRow]) -> [InfoRow] {
    var rows: [InfoRow] = []
    var indexes: [String: Int] = [:]

    for row in staticRows {
        let canonical = legacyOverviewCanonicalLabel(row.label)
        guard indexes[canonical] == nil else { continue }
        indexes[canonical] = rows.count
        rows.append(row)
    }

    for row in dynamicRows where !legacyOverviewIsPlaceholder(row.value) {
        let canonical = legacyOverviewCanonicalLabel(row.label)
        if let index = indexes[canonical] {
            let label = rows[index].label.isEmpty ? row.label : rows[index].label
            rows[index] = InfoRow(label: label, value: row.value)
        } else {
            indexes[canonical] = rows.count
            rows.append(row)
        }
    }

    return rows.filter { !$0.label.isEmpty && !legacyOverviewIsPlaceholder($0.value) }
}

private func legacyOverviewRows(type: OverviewType, text: String) -> [InfoRow] {
    let labels = legacyOverviewLabels(type: type)
    guard !labels.isEmpty else { return [] }

    let lines = text.components(separatedBy: .newlines)
        .map { legacyOverviewNormalizedLine($0) }
        .filter { !$0.isEmpty }

    var rows: [InfoRow] = []
    var index = 0
    while index < lines.count {
        let line = lines[index]
        if legacyOverviewShouldSkipLine(line) {
            index += 1
            continue
        }

        if let label = legacyOverviewExactLabel(line, labels: labels) {
            var values: [String] = []
            var valueIndex = index + 1
            while valueIndex < lines.count {
                let next = lines[valueIndex]
                if legacyOverviewExactLabel(next, labels: labels) != nil
                    || legacyOverviewLabelAndValue(next, labels: labels) != nil {
                    break
                }
                if !legacyOverviewShouldSkipLine(next) {
                    values.append(next)
                }
                valueIndex += 1
            }
            rows.append(InfoRow(label: label, value: values.joined(separator: "\n").ifBlank("-")))
            index = max(valueIndex, index + 1)
            continue
        }

        if let (label, value) = legacyOverviewLabelAndValue(line, labels: labels) {
            rows.append(InfoRow(label: label, value: value.ifBlank("-")))
        }
        index += 1
    }

    var seen = Set<String>()
    return rows.filter { row in
        let key = legacyOverviewCanonicalLabel(row.label)
        return seen.insert(key).inserted
    }
}

private func legacyOverviewLabels(type: OverviewType) -> [String] {
    let system = [
        "CPU 使用率（%）",
        "CPU 使用率 (%)",
        "CPU usage (%)",
        "Firmware Version",
        "Kernel Version",
        "Load Average",
        "Local Time",
        "CPU Info",
        "CPU 信息",
        "固件版本",
        "内核版本",
        "平均负载",
        "本地时间",
        "运行时间",
        "Hostname",
        "主机名",
        "Uptime",
        "Model",
        "型号",
        "CPU"
    ]
    let network = [
        "IPv4 WAN Status",
        "IPv6 WAN Status",
        "IPv4 WAN 状态",
        "IPv6 WAN 状态",
        "Active Connections",
        "Online Users",
        "活动连接",
        "在线用户数"
    ]

    switch type {
    case .systemInfo, .realtimeLoad:
        return system.sorted { $0.count > $1.count }
    case .networkStatus, .networkTraffic, .activeConnections:
        return network.sorted { $0.count > $1.count }
    default:
        return []
    }
}

private func legacyOverviewExactLabel(_ line: String, labels: [String]) -> String? {
    labels.first { line.caseInsensitiveCompare($0) == .orderedSame }
}

private func legacyOverviewLabelAndValue(_ line: String, labels: [String]) -> (String, String)? {
    for label in labels {
        guard line.count > label.count,
              line.range(of: label, options: [.caseInsensitive, .anchored]) != nil else {
            continue
        }
        let suffixIndex = line.index(line.startIndex, offsetBy: label.count)
        let suffix = String(line[suffixIndex...])
            .trimmingCharacters(in: CharacterSet(charactersIn: " \t:-："))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !suffix.isEmpty {
            return (label, suffix)
        }
    }
    return nil
}

private func legacyOverviewNormalizedLine(_ line: String) -> String {
    htmlDecoded(line)
        .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func legacyOverviewShouldSkipLine(_ line: String) -> Bool {
    let headings = [
        "BAiYE - 概览 - LuCI",
        "Powered by LuCI",
        "状态",
        "系统",
        "接口",
        "网络",
        "内存",
        "DHCP 分配",
        "DHCPv6 分配",
        "主机",
        "IPv4 地址",
        "IPv6 地址",
        "MAC 地址",
        "DUID",
        "剩余租期",
        "System",
        "Network",
        "Memory",
        "DHCP Leases"
    ]
    return headings.contains { heading in
        line.caseInsensitiveCompare(heading) == .orderedSame
    }
}

private func legacyOverviewCanonicalLabel(_ label: String) -> String {
    let value = label.lowercased()
        .replacingOccurrences(of: "（", with: "(")
        .replacingOccurrences(of: "）", with: ")")
        .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)

    if value.contains("主机名") || value == "hostname" { return "hostname" }
    if value.contains("型号") || value == "model" { return "model" }
    if value.contains("固件") || value.contains("firmware") { return "firmware" }
    if value.contains("内核") || value.contains("kernel") { return "kernel" }
    if value.contains("本地时间") || value == "local time" { return "localtime" }
    if value.contains("运行时间") || value == "uptime" { return "uptime" }
    if value.contains("平均负载") || value == "load" || value == "load average" { return "load" }
    if value.contains("使用率") || value.contains("usage") { return "cpuusage" }
    if value.contains("cpu 信息") || value == "cpu info" || value == "cpu" { return "cpu" }
    if value.contains("在线用户") || value == "online users" { return "onlineusers" }
    if value.contains("活动连接") || value == "active connections" { return "activeconnections" }
    if value.contains("ipv4 wan") { return "ipv4wan" }
    if value.contains("ipv6 wan") { return "ipv6wan" }
    return value
}

private func legacyOverviewIsPlaceholder(_ value: String) -> Bool {
    let parts = value.components(separatedBy: .newlines)
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
    guard !parts.isEmpty else { return true }
    return parts.allSatisfy { part in
        part == "-"
            || part == "?"
            || part.localizedCaseInsensitiveContains("正在收集数据")
            || part.localizedCaseInsensitiveContains("no information available")
    }
}

private func legacyOverviewSectionColor(_ type: OverviewType) -> String {
    switch type {
    case .systemInfo, .realtimeLoad:
        return "blue"
    case .networkStatus, .activeConnections:
        return "teal"
    case .networkTraffic:
        return "orange"
    case .wifiStatus, .channelAnalysis:
        return "indigo"
    case .dhcpLeases:
        return "green"
    default:
        return "blue"
    }
}

private func htmlOverviewSection(type: OverviewType, results: [UbusResult]) -> OverviewSection? {
    guard let payload = results.first?.payload?.objectValue,
          let text = payload["htmlOverviewText"]?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines),
          !text.isEmpty else {
        return nil
    }
    let title = htmlOverviewTitle(type: type, fallback: payload["htmlTitle"]?.stringValue)
    let filteredText = htmlOverviewText(type: type, text: text).trimmingCharacters(in: .whitespacesAndNewlines)
    guard !filteredText.isEmpty else {
        return nil
    }
    return OverviewSection(
        title: title,
        text: filteredText,
        symbol: "doc.text.magnifyingglass",
        colorName: "blue"
    )
}

private func htmlOverviewTitle(type: OverviewType, fallback: String?) -> String {
    switch type {
    case .systemInfo, .realtimeLoad:
        return "System"
    case .networkStatus, .networkTraffic, .activeConnections:
        return "Network"
    case .dhcpLeases:
        return "DHCP Leases"
    case .wifiStatus, .channelAnalysis:
        return "WIFI Status"
    default:
        return fallback?.ifBlank("LuCI Overview") ?? "LuCI Overview"
    }
}

private func htmlOverviewText(type: OverviewType, text: String) -> String {
    let lines = text.components(separatedBy: .newlines)
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }

    switch type {
    case .systemInfo, .realtimeLoad:
        return htmlLines(lines, from: "系统", untilAnyOf: ["接口", "网络", "DHCP 分配", "DHCPv6 分配", "Powered by"])
    case .networkStatus, .networkTraffic, .activeConnections:
        return htmlLines(lines, from: "接口", untilAnyOf: ["DHCP 分配", "DHCPv6 分配", "Powered by"])
            .ifBlank(htmlLines(lines, from: "网络", untilAnyOf: ["DHCP 分配", "DHCPv6 分配", "Powered by"]))
    case .dhcpLeases:
        let v4 = htmlLines(lines, from: "DHCP 分配", untilAnyOf: ["DHCPv6 分配", "Powered by"])
        let v6 = htmlLines(lines, from: "DHCPv6 分配", untilAnyOf: ["Powered by"])
        return [v4, v6].filter { !$0.isEmpty }.joined(separator: "\n\n")
    case .wifiStatus, .channelAnalysis:
        return htmlLines(lines, fromAnyOf: ["无线", "WIFI", "Wi-Fi", "Associated Stations", "关联"], untilAnyOf: ["DHCP 分配", "DHCPv6 分配", "Powered by"])
    default:
        return text
    }
}

private func htmlLines(_ lines: [String], from marker: String, untilAnyOf endMarkers: [String]) -> String {
    htmlLines(lines, fromAnyOf: [marker], untilAnyOf: endMarkers)
}

private func htmlLines(_ lines: [String], fromAnyOf startMarkers: [String], untilAnyOf endMarkers: [String]) -> String {
    guard let start = lines.firstIndex(where: { line in
        startMarkers.contains { marker in line.localizedCaseInsensitiveContains(marker) }
    }) else {
        return ""
    }
    let tail = lines[start...]
    let end = tail.dropFirst().firstIndex { line in
        endMarkers.contains { marker in line.localizedCaseInsensitiveContains(marker) }
    } ?? lines.endIndex
    return lines[start..<end].joined(separator: "\n")
}

private func overviewPrimaryFailure(_ type: OverviewType, results: [UbusResult]) -> UbusResult? {
    switch type {
    case .systemInfo:
        return [results[safe: 0], results[safe: 1]].compactMap { $0 }.first { $0.status != .ok }
    case .networkStatus, .networkTraffic, .dhcpLeases, .activeConnections, .routes, .systemLog, .kernelLog, .processes, .channelAnalysis, .realtimeLoad:
        return results.first { $0.status != .ok }
    case .wifiStatus:
        return results[safe: 1]?.status != .ok ? results[safe: 1] : nil
    case .firewall:
        return nil
    }
}

private func overviewDiagnostics(_ results: [UbusResult]) -> String? {
    let details = results.enumerated().compactMap { index, result -> String? in
        guard result.status != .ok || !result.detail.isEmpty else { return nil }
        return "Command \(index + 1): " + [result.status.message, result.detail].filter { !$0.isEmpty }.joined(separator: "\n")
    }
    return details.isEmpty ? nil : details.joined(separator: "\n\n")
}

private func formatSystemInfo(_ results: [UbusResult]) -> (text: String, sections: [OverviewSection]) {
    let info = results[safe: 0]?.payload?.objectValue ?? [:]
    let board = results[safe: 1]?.payload?.objectValue ?? [:]
    let version = results[safe: 3]?.payload?.objectValue ?? [:]
    let memory = info["memory"]?.objectValue ?? [:]
    let swap = info["swap"]?.objectValue ?? [:]
    let loadText = formatLoadAverageText(info["load"])

    let rows = [
        InfoRow(label: "Hostname", value: board["hostname"]?.stringValue ?? "-"),
        InfoRow(label: "Model", value: board["model"]?.stringValue ?? "-"),
        InfoRow(label: "Architecture", value: board["system"]?.stringValue ?? "-"),
        InfoRow(label: "Target Platform", value: board["release"]?.objectValue?["target"]?.stringValue ?? "-"),
        InfoRow(label: "OpenWrt", value: board["release"]?.objectValue?["description"]?.stringValue ?? "-"),
        InfoRow(label: "LuCI", value: [version["branch"]?.stringValue, version["revision"]?.stringValue].compactMap { $0 }.joined(separator: " ")),
        InfoRow(label: "Kernel", value: board["kernel"]?.stringValue ?? "-"),
        InfoRow(label: "Local Time", value: formatUnixTime(info["localtime"]?.intValue)),
        InfoRow(label: "Uptime", value: formatDuration(info["uptime"]?.intValue ?? 0)),
        InfoRow(label: "Load", value: loadText.isEmpty ? "-" : loadText),
        InfoRow(label: "Memory", value: usageText(used: (memory["total"]?.intValue ?? 0) - (memory["free"]?.intValue ?? 0), total: memory["total"]?.intValue ?? 0)),
        InfoRow(label: "Swap", value: usageText(used: (swap["total"]?.intValue ?? 0) - (swap["free"]?.intValue ?? 0), total: swap["total"]?.intValue ?? 0)),
        InfoRow(label: "Conntrack", value: "\(fileReadText(results[safe: 11]).trimmingCharacters(in: .whitespacesAndNewlines))/\(fileReadText(results[safe: 12]).trimmingCharacters(in: .whitespacesAndNewlines))")
    ]
    var sections = [OverviewSection(title: "System", rows: rows, symbol: "desktopcomputer", colorName: "blue")]
    sections.append(memoryOverviewSection(info: info))
    sections.append(storageOverviewSection(info: info, mounts: results[safe: 5]?.payload))
    let portRows = portStatusRows(
        builtinPorts: results[safe: 6]?.payload,
        networkDevices: results[safe: 7]?.payload,
        boardJSONText: fileReadText(results[safe: 14]),
        sysfsText: execText(results[safe: 15])
    )
    if !portRows.isEmpty {
        sections.append(OverviewSection(title: "Port status", rows: portRows, symbol: "link.circle", colorName: "teal"))
    }
    return (sections.map(sectionText).joined(separator: "\n\n"), sections)
}

private func memoryOverviewSection(info: [String: JSONValue]) -> OverviewSection {
    let memory = info["memory"]?.objectValue ?? [:]
    let swap = info["swap"]?.objectValue ?? [:]
    let total = memory["total"]?.intValue ?? 0
    var rows = [
        InfoRow(label: "Total Available", value: usageText(used: memory["available"]?.intValue ?? ((memory["free"]?.intValue ?? 0) + (memory["buffered"]?.intValue ?? 0)), total: total)),
        InfoRow(label: "Used", value: usageText(used: total - (memory["free"]?.intValue ?? 0), total: total))
    ]
    if let buffered = memory["buffered"]?.intValue, buffered > 0 {
        rows.append(InfoRow(label: "Buffered", value: usageText(used: buffered, total: total)))
    }
    if let cached = memory["cached"]?.intValue, cached > 0 {
        rows.append(InfoRow(label: "Cached", value: usageText(used: cached, total: total)))
    }
    if (swap["total"]?.intValue ?? 0) > 0 {
        rows.append(InfoRow(label: "Swap free", value: usageText(used: swap["free"]?.intValue ?? 0, total: swap["total"]?.intValue ?? 0)))
    }
    return OverviewSection(title: "Memory", rows: rows.filter { $0.value != "-" }, symbol: "memorychip", colorName: "purple")
}

private func storageOverviewSection(info: [String: JSONValue], mounts: JSONValue?) -> OverviewSection {
    let root = info["root"]?.objectValue ?? [:]
    let tmp = info["tmp"]?.objectValue ?? [:]
    var rows: [InfoRow] = []

    if let total = root["total"]?.intValue, total > 0 {
        rows.append(InfoRow(label: "Disk space", value: usageText(used: (root["used"]?.intValue ?? 0) * 1024, total: total * 1024)))
    }
    if let total = tmp["total"]?.intValue, total > 0 {
        rows.append(InfoRow(label: "Temp space", value: usageText(used: (tmp["used"]?.intValue ?? 0) * 1024, total: total * 1024)))
    }

    var seenTargets = Set<String>()
    for value in mounts?.arrayValue ?? mounts?.objectValue?["result"]?.arrayValue ?? [] {
        guard let mount = value.objectValue else { continue }
        let target = jsonText(mount["mount"] ?? mount["target"])
        guard !shouldSkipStorageMountTarget(target) else { continue }
        guard seenTargets.insert(target).inserted else { continue }
        let device = jsonText(mount["device"]).ifBlank(jsonText(mount["filesystem"]))
        let size = mount["size"]?.intValue ?? 0
        let free = mount["free"]?.intValue ?? mount["avail"]?.intValue ?? 0
        guard size > 0 else { continue }
        rows.append(InfoRow(label: "\(device.ifBlank("Filesystem")) (\(target.ifBlank("-")))", value: usageText(used: max(size - free, 0), total: size)))
    }

    return OverviewSection(title: "Storage", rows: rows, text: rows.isEmpty ? "No storage data" : "", symbol: "externaldrive", colorName: "orange")
}

private func shouldSkipStorageMountTarget(_ target: String) -> Bool {
    var normalized = target.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    while normalized.count > 1, normalized.hasSuffix("/") {
        normalized.removeLast()
    }

    let hiddenTargets = Set(["/", "/rom", "/tmp", "/dev", "/overlay", "/boot"])
    if hiddenTargets.contains(normalized) {
        return true
    }

    return normalized.hasPrefix("/tmp/")
        || normalized.hasPrefix("/dev/")
        || normalized.hasPrefix("/boot/")
}

private func portStatusRows(builtinPorts: JSONValue?, networkDevices: JSONValue?, boardJSONText: String, sysfsText: String) -> [InfoRow] {
    var names = Set<String>()
    for value in builtinPortValues(builtinPorts) {
        let device = jsonText(value.objectValue?["device"])
        if !device.isEmpty { names.insert(device) }
    }
    if let board = parseJSONObject(boardJSONText), let network = board["network"]?.objectValue {
        for role in ["lan", "wan"] {
            guard let object = network[role]?.objectValue else { continue }
            for port in object["ports"]?.arrayValue ?? [] {
                let name = jsonText(port)
                if !name.isEmpty { names.insert(name) }
            }
            let device = jsonText(object["device"])
            if !device.isEmpty { names.insert(device) }
        }
    }

    let runtime = networkDevices?.objectValue ?? [:]
    let sysfs = parsePortSysfsText(sysfsText)
    for name in sysfs.keys where shouldIncludeSysfsPort(name, existingNames: names) {
        names.insert(name)
    }

    return names.sorted { $0.localizedStandardCompare($1) == .orderedAscending }.map { name in
        let device = runtime[name]?.objectValue
        let stats = device?["stats"]?.objectValue
        let port = sysfs[name] ?? [:]
        let carrier = carrierText(device).ifBlank((port["carrier"] == "1" || port["operstate"] == "up") ? "Present" : "Absent")
        let speed = (port["speed"] ?? "").ifBlank(jsonText(device?["speed"]))
        let duplex = (port["duplex"] ?? "").ifBlank(jsonText(device?["duplex"]))
        let rx = trafficText(bytes: stats?["rx_bytes"] ?? portIntJSON(port, "statistics/rx_bytes"), packets: stats?["rx_packets"] ?? portIntJSON(port, "statistics/rx_packets"))
        let tx = trafficText(bytes: stats?["tx_bytes"] ?? portIntJSON(port, "statistics/tx_bytes"), packets: stats?["tx_packets"] ?? portIntJSON(port, "statistics/tx_packets"))
        let link = speed.isEmpty || speed == "-1" ? carrier : "\(carrier), \(speed) Mbit/s\(duplex.isEmpty ? "" : " \(duplex)")"
        let mac = (port["address"] ?? "").ifBlank(jsonText(device?["macaddr"] ?? device?["mac"]))
        let detail = [link, rx.isEmpty ? "" : "RX \(rx)", tx.isEmpty ? "" : "TX \(tx)", mac].filter { !$0.isEmpty }.joined(separator: " / ")
        return InfoRow(label: name, value: detail.ifBlank("No status"))
    }
}

private func builtinPortValues(_ value: JSONValue?) -> [JSONValue] {
    if let array = value?.arrayValue {
        return array
    }
    if let array = value?.objectValue?["result"]?.arrayValue {
        return array
    }
    return []
}

private func shouldIncludeSysfsPort(_ name: String, existingNames: Set<String>) -> Bool {
    if existingNames.contains(name) { return false }
    if name == "lo" || name.hasPrefix("br-") || name.hasPrefix("ifb") || name.hasPrefix("ppp") || name.hasPrefix("wg") || name.hasPrefix("tun") || name.hasPrefix("tap") {
        return false
    }
    if name.contains(".") || name.contains("@") {
        return false
    }
    return name.range(of: #"^(eth\d+|lan\d+|wan\d*|en[a-z0-9]+|eno\d+|ens\d+|enp[0-9a-z]+s[0-9a-z]+.*)$"#, options: .regularExpression) != nil
}

private func parsePortSysfsText(_ text: String) -> [String: [String: String]] {
    var result: [String: [String: String]] = [:]
    var current = ""
    for line in text.components(separatedBy: .newlines) {
        if line.hasPrefix("__PORT__ ") {
            current = String(line.dropFirst("__PORT__ ".count)).trimmingCharacters(in: .whitespacesAndNewlines)
            if !current.isEmpty { result[current] = result[current] ?? [:] }
            continue
        }
        guard !current.isEmpty, let separator = line.firstIndex(of: "=") else { continue }
        let key = String(line[..<separator])
        let value = String(line[line.index(after: separator)...])
        result[current]?[key] = value
    }
    return result
}

private func portIntJSON(_ values: [String: String], _ key: String) -> JSONValue? {
    guard let value = values[key], let int = Int(value.trimmingCharacters(in: .whitespacesAndNewlines)) else { return nil }
    return .number(Double(int))
}

private func formatLoad(_ payload: JSONValue?) -> (text: String, sections: [OverviewSection]) {
    let info = payload?.objectValue ?? [:]
    let load = formatLoadAverageText(info["load"]).ifBlank("-")
    let memory = info["memory"]?.objectValue ?? [:]
    let swap = info["swap"]?.objectValue ?? [:]
    let rows = [
        InfoRow(label: "Load", value: load),
        InfoRow(label: "Uptime", value: formatDuration(info["uptime"]?.intValue ?? 0)),
        InfoRow(label: "Local Time", value: formatUnixTime(info["localtime"]?.intValue))
    ]
    var memoryRows = [
        InfoRow(label: "Total Available", value: usageText(used: memory["available"]?.intValue ?? ((memory["free"]?.intValue ?? 0) + (memory["buffered"]?.intValue ?? 0)), total: memory["total"]?.intValue ?? 0)),
        InfoRow(label: "Used", value: usageText(used: (memory["total"]?.intValue ?? 0) - (memory["free"]?.intValue ?? 0), total: memory["total"]?.intValue ?? 0)),
        InfoRow(label: "Buffered", value: usageText(used: memory["buffered"]?.intValue ?? 0, total: memory["total"]?.intValue ?? 0)),
        InfoRow(label: "Cached", value: usageText(used: memory["cached"]?.intValue ?? 0, total: memory["total"]?.intValue ?? 0))
    ].filter { !$0.value.isEmpty && $0.value != "-" }
    if (swap["total"]?.intValue ?? 0) > 0 {
        memoryRows.append(InfoRow(label: "Swap free", value: usageText(used: swap["free"]?.intValue ?? 0, total: swap["total"]?.intValue ?? 0)))
    }
    let sections = [
        OverviewSection(title: "Load", rows: rows),
        OverviewSection(title: "Memory", rows: memoryRows)
    ]
    return (sections.map(sectionText).joined(separator: "\n\n"), sections)
}

private func formatNetworkStatus(_ results: [UbusResult]) -> (text: String, sections: [OverviewSection]) {
    let interfacePayload = results[safe: 0]?.payload
    let devicesPayload = results[safe: 1]?.payload
    let conntrackCount = fileReadText(results[safe: 3]).trimmingCharacters(in: .whitespacesAndNewlines)
    let conntrackMax = fileReadText(results[safe: 4]).trimmingCharacters(in: .whitespacesAndNewlines)
    let interfaces = parseInterfaceItems(interfacePayload, devicesPayload: devicesPayload)
    let upstreams = interfaces.filter { item in
        let lower = item.name.lowercased()
        return lower.contains("wan") || item.rows.contains { $0.label == "Default gateway" && !$0.value.isEmpty }
    }.ifEmpty(interfaces.filter { $0.up }.prefix(4).map { $0 })
    let rows = [
        InfoRow(label: "Active Connections", value: conntrackMax.isEmpty ? conntrackCount : "\(conntrackCount) / \(conntrackMax)")
    ].filter { !$0.value.isEmpty }
    var sections = [OverviewSection(title: "Network", rows: rows)]
    for item in upstreams {
        sections.append(OverviewSection(title: "\(item.name) \(item.up ? "Upstream" : "Interface")", rows: item.rows))
    }
    if sections.count == 1 {
        sections.append(OverviewSection(title: "Interfaces", text: formatNetworkInterfaces(interfacePayload)))
    }
    return (sections.map(sectionText).joined(separator: "\n\n"), sections)
}

private func formatNetworkTraffic(_ results: [UbusResult]) -> (text: String, sections: [OverviewSection]) {
    let devices = results[safe: 0]?.payload?.objectValue ?? [:]
    let rows = devices.sorted { $0.key < $1.key }.compactMap { name, value -> InfoRow? in
        guard let object = value.objectValue else { return nil }
        let stats = object["stats"]?.objectValue ?? object
        let rx = trafficText(bytes: stats["rx_bytes"], packets: stats["rx_packets"])
        let tx = trafficText(bytes: stats["tx_bytes"], packets: stats["tx_packets"])
        let value = ["RX \(rx)", "TX \(tx)"].filter { !$0.hasSuffix(" ") }.joined(separator: " / ")
        return value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : InfoRow(label: name, value: value)
    }
    let section = OverviewSection(title: "Traffic", rows: rows, text: rows.isEmpty ? formatNetworkInterfaces(results[safe: 1]?.payload) : "")
    return (sectionText(section), [section])
}

private func formatFirewall(_ results: [UbusResult]) -> (text: String, sections: [OverviewSection]) {
    let nftText = execText(results[safe: 1])
    let iptablesText = execText(results[safe: 2])
    let ip6tablesText = execText(results[safe: 3])
    let iptablesSaveText = execText(results[safe: 4])
    let ip6tablesSaveText = execText(results[safe: 5])

    let nftSections = nftFirewallSections(nftText)
    var sections = nftSections
    let legacySections = iptablesFirewallSections(iptablesText, familyTitle: "IPv4 Firewall") +
        iptablesFirewallSections(ip6tablesText, familyTitle: "IPv6 Firewall")
    let hasLegacyRules = iptablesSaveText.contains("\n-A ") ||
        ip6tablesSaveText.contains("\n-A ") ||
        legacySections.contains { section in
            section.rows.contains { $0.label.hasPrefix("Rule ") }
        }
    let shouldShowLegacySections = hasLegacyRules || (sections.isEmpty && !legacySections.isEmpty)

    if !shouldShowLegacySections, sections.isEmpty {
        return sectioned("Firewall", "No firewall ruleset loaded.")
    }

    if !shouldShowLegacySections {
        return (sections.map(sectionText).joined(separator: "\n\n"), sections)
    }

    if !sections.isEmpty {
        sections.insert(
            OverviewSection(
                title: "Legacy rules detected",
                text: "There are legacy iptables rules present on the system. Mixing iptables and nftables rules is discouraged and may lead to incomplete traffic filtering."
            ),
            at: 0
        )
    }

    sections.append(contentsOf: legacySections)

    if sections.isEmpty {
        return sectioned("Firewall", "No firewall ruleset loaded.")
    }
    return (sections.map(sectionText).joined(separator: "\n\n"), sections)
}

private func nftFirewallSections(_ text: String) -> [OverviewSection] {
    guard let nftables = parseJSONObject(text)?["nftables"]?.arrayValue else { return [] }
    let tables = nftables.compactMap { $0.objectValue?["table"]?.objectValue }
    guard !tables.isEmpty else { return [] }

    return tables.flatMap { table -> [OverviewSection] in
        let family = jsonText(table["family"])
        let tableName = jsonText(table["name"])
        let tableTitle = nftTableTitle(family: family, name: tableName)
        let chains = nftables.compactMap { item -> [String: JSONValue]? in
            guard let chain = item.objectValue?["chain"]?.objectValue,
                  jsonText(chain["family"]) == family,
                  jsonText(chain["table"]) == tableName else {
                return nil
            }
            return chain
        }

        if chains.isEmpty {
            return [OverviewSection(title: tableTitle, text: "No chains in this table.")]
        }

        let rows = chains.flatMap { chain -> [InfoRow] in
            let chainName = jsonText(chain["name"])
            var rows: [InfoRow] = []
            rows.append(InfoRow(label: "__firewall_chain__", value: nftChainTitle(chain)))

            var meta: [String] = []
            if let hook = chain["hook"]?.stringValue, !hook.isEmpty {
                meta.append("Hook: \(hook) (\(nftHookDescription(hook))), Priority: \(jsonText(chain["prio"]).ifBlank("0"))")
            }
            if let policy = chain["policy"]?.stringValue, !policy.isEmpty {
                meta.append("Policy: \(policy) (\(nftPolicyDescription(policy)))")
            }
            if !meta.isEmpty {
                rows.append(InfoRow(label: "__firewall_meta__", value: meta.joined(separator: "\n")))
            }

            let rules = nftables.compactMap { item -> [String: JSONValue]? in
                guard let rule = item.objectValue?["rule"]?.objectValue,
                      jsonText(rule["family"]) == family,
                      jsonText(rule["table"]) == tableName,
                      jsonText(rule["chain"]) == chainName else {
                    return nil
                }
                return rule
            }

            if rules.isEmpty {
                rows.append(InfoRow(label: "__firewall_empty__", value: "No rules in this chain"))
            } else {
                rows.append(contentsOf: rules.map { rule in
                    InfoRow(label: "__firewall_rule__", value: nftRuleSummary(rule))
                })
            }
            return rows
        }
        return [OverviewSection(title: tableTitle, rows: rows)]
    }
}

private func nftTableTitle(family: String, name: String) -> String {
    switch family {
    case "ip": return "IPv4 traffic table \"\(name)\""
    case "ip6": return "IPv6 traffic table \"\(name)\""
    case "inet": return "IPv4/IPv6 traffic table \"\(name)\""
    case "arp": return "ARP traffic table \"\(name)\""
    case "bridge": return "Bridge traffic table \"\(name)\""
    case "netdev": return "Network device table \"\(name)\""
    default: return "\(family) table \"\(name)\""
    }
}

private func nftChainTitle(_ chain: [String: JSONValue]) -> String {
    let name = jsonText(chain["name"])
    switch jsonText(chain["type"]) {
    case "filter": return "Traffic filter chain \"\(name)\""
    case "route": return "Route action chain \"\(name)\""
    case "nat": return "NAT action chain \"\(name)\""
    default: return "Rule container chain \"\(name)\""
    }
}

private func nftHookDescription(_ hook: String) -> String {
    switch hook {
    case "prerouting": return "Capture incoming packets before routing"
    case "input": return "Capture incoming packets routed to the local system"
    case "forward": return "Capture packets routed through the local system"
    case "output": return "Capture packets originated by the local system"
    case "postrouting": return "Capture outgoing packets after routing"
    default: return "Capture packets at the \(hook) hook"
    }
}

private func nftPolicyDescription(_ policy: String) -> String {
    switch policy {
    case "accept": return "Accept unmatched packets"
    case "drop": return "Drop unmatched packets"
    default: return "\(policy.capitalized) unmatched packets"
    }
}

private func nftRuleSummary(_ rule: [String: JSONValue]) -> String {
    var matches: [String] = []
    var actions: [String] = []
    if let comment = rule["comment"]?.stringValue, !comment.isEmpty {
        matches.append("# \(comment.replacingOccurrences(of: "!fw4: ", with: ""))")
    }

    for expr in rule["expr"]?.arrayValue ?? [] {
        if let vmap = expr.objectValue?["vmap"]?.objectValue {
            let summary = nftVMapSummary(vmap)
            if !summary.match.isEmpty {
                matches.append(summary.match)
            }
            actions.append(contentsOf: summary.actions)
            continue
        }

        let text = nftExpressionSummary(expr)
        guard !text.isEmpty else { continue }
        if nftExpressionIsAction(expr) {
            actions.append(text)
        } else {
            matches.append(text)
        }
    }

    let matchText = matches.isEmpty ? "Any packet" : matches.joined(separator: ", ")
    let actionText = actions.isEmpty ? "No action" : actions.joined(separator: ", ")
    return "Rule matches: \(matchText)\nRule actions: \(actionText)"
}

private func nftExpressionIsAction(_ expr: JSONValue) -> Bool {
    guard let object = expr.objectValue, let key = object.keys.first else { return false }
    return ["accept", "drop", "reject", "return", "jump", "goto", "snat", "dnat", "masquerade", "redirect", "mangle", "limit", "flow", "log", "notrack"].contains(key)
}

private func nftExpressionSummary(_ expr: JSONValue) -> String {
    guard let object = expr.objectValue, let key = object.keys.first else {
        return compactFirewallText(expr)
    }
    let value = object[key]
    switch key {
    case "counter":
        return ""
    case "accept", "drop", "return", "notrack":
        return nftActionText(key, value: value)
    case "reject":
        return nftActionText(key, value: value)
    case "jump", "goto":
        return nftActionText(key, value: value)
    case "snat", "dnat", "masquerade", "redirect":
        return nftActionText(key, value: value)
    case "log":
        return nftActionText(key, value: value)
    case "match":
        return nftMatchSummary(value?.objectValue ?? [:])
    case "meta", "payload", "ct", "rt", "ip", "ip6", "tcp", "udp", "icmp", "icmpv6", "ether":
        return nftExpressionText(expr)
    default:
        return nftExpressionText(expr).ifBlank("\(key) \(compactFirewallText(value))")
    }
}

private func nftMatchSummary(_ object: [String: JSONValue]) -> String {
    let left = nftExpressionText(object["left"])
    let op = jsonText(object["op"]).ifBlank("==")
    let right = nftExpressionText(object["right"], hint: nftExpressionKey(object["left"]))
    switch op {
    case "==": return "\(left) is \(right)"
    case "!=": return "\(left) not \(right)"
    case ">=": return "\(left) greater than or equal to \(right)"
    case "<=": return "\(left) lower than or equal to \(right)"
    case ">": return "\(left) greater than \(right)"
    case "<": return "\(left) lower than \(right)"
    case "in": return "\(left) is one of \(right)"
    default:
        if op == "in_set" || (op == "==" && jsonText(object["right"]).hasPrefix("@")) {
            return "\(left) in set \(right)"
        }
        if op == "not_in_set" {
            return "\(left) not in set \(right)"
        }
        return [left, op, right].filter { !$0.isEmpty }.joined(separator: " ")
    }
}

private func nftVMapSummary(_ object: [String: JSONValue]) -> (match: String, actions: [String]) {
    let key = nftExpressionText(object["key"])
    let entries = object["data"]?.objectValue?["set"]?.arrayValue ?? []
    var keys: [String] = []
    var actions: [String] = []

    for entry in entries {
        guard let pair = entry.arrayValue, pair.count >= 2 else { continue }
        let matchText = nftExpressionText(pair[0], hint: nftExpressionKey(object["key"]))
        keys.append(matchText)
        let actionText = nftExpressionSummary(pair[1])
        if !actionText.isEmpty {
            actions.append("\(matchText): \(actionText)")
        }
    }

    let match = keys.isEmpty ? "" : "Verdict map: \(key) is \(keys.joined(separator: " or "))"
    return (match, actions)
}

private func nftExpressionKey(_ value: JSONValue?) -> String? {
    guard let object = value?.objectValue, let key = object.keys.first else { return nil }
    let spec = object[key]?.objectValue ?? [:]
    switch key {
    case "meta", "ct", "rt":
        return "\(key).\(jsonText(spec["key"]))"
    case "payload":
        let protocolName = jsonText(spec["protocol"])
        let field = jsonText(spec["field"])
        return protocolName.isEmpty || field.isEmpty ? nil : "\(protocolName).\(field)"
    default:
        return nil
    }
}

private func nftExpressionText(_ value: JSONValue?, hint: String? = nil) -> String {
    guard let value else { return "" }
    if let array = value.arrayValue {
        return array.map { nftExpressionText($0, hint: hint) }.filter { !$0.isEmpty }.joined(separator: " or ")
    }
    if let text = value.stringValue, value.objectValue == nil, value.arrayValue == nil {
        return nftTranslated("\(hint ?? "").\(text)").ifBlank(nftTranslated(text)).ifBlank(text)
    }
    guard let object = value.objectValue, let key = object.keys.first else {
        return compactFirewallText(value)
    }
    let spec = object[key]
    switch key {
    case "prefix":
        let data = spec?.objectValue ?? [:]
        return "\(nftExpressionText(data["addr"], hint: hint))/\(jsonText(data["len"]))"
    case "set", "list":
        return (spec?.arrayValue ?? []).map { nftExpressionText($0, hint: hint) }.filter { !$0.isEmpty }.joined(separator: " or ")
    case "concat":
        return (spec?.arrayValue ?? []).map { nftExpressionText($0, hint: hint) }.filter { !$0.isEmpty }.joined(separator: "+")
    case "range":
        let values = spec?.arrayValue ?? []
        guard values.count >= 2 else { return compactFirewallText(value) }
        return "\(nftExpressionText(values[0], hint: hint))-\(nftExpressionText(values[1], hint: hint))"
    case "meta", "ct", "rt":
        let data = spec?.objectValue ?? [:]
        return nftTranslated("\(key).\(jsonText(data["key"]))").ifBlank("\(key).\(jsonText(data["key"]))")
    case "payload":
        let data = spec?.objectValue ?? [:]
        let protocolName = jsonText(data["protocol"])
        let field = jsonText(data["field"])
        if !protocolName.isEmpty, !field.isEmpty {
            return nftTranslated("\(protocolName).\(field)").ifBlank("\(protocolName).\(field)")
        }
        return compactFirewallText(value)
    case "&", "|", "^":
        let values = spec?.arrayValue ?? []
        guard values.count >= 2 else { return compactFirewallText(value) }
        return "\(nftExpressionText(values[0], hint: hint)) \(key) \(nftExpressionText(values[1], hint: hint))"
    default:
        return nftTranslated(nftExpressionKey(value) ?? "").ifBlank(compactFirewallText(value))
    }
}

private func nftActionText(_ key: String, value: JSONValue?) -> String {
    switch key {
    case "accept": return "Accept packet"
    case "notrack": return "Do not track"
    case "drop": return "Drop packet"
    case "return": return "Continue in calling chain"
    case "jump": return "Continue in \(jsonText(value?.objectValue?["target"] ?? value))"
    case "goto": return "Goto chain \(jsonText(value?.objectValue?["target"] ?? value))"
    case "reject": return "Reject packet"
    case "log":
        let prefix = value?.objectValue?["prefix"].map(jsonText)?.ifBlank("")
        return prefix?.isEmpty == false ? "Log event \"\(prefix ?? "")\"" : "Log event"
    case "snat": return "Rewrite source \(compactFirewallText(value))"
    case "dnat": return "Rewrite destination \(compactFirewallText(value))"
    case "redirect": return "Redirect to local system \(compactFirewallText(value))".trimmingCharacters(in: .whitespacesAndNewlines)
    case "masquerade": return "Rewrite to egress device address"
    default: return key
    }
}

private func nftTranslated(_ key: String) -> String {
    switch key {
    case "meta.iifname": return "Ingress device name"
    case "meta.oifname": return "Egress device name"
    case "meta.iif": return "Ingress device id"
    case "meta.oif": return "Egress device id"
    case "meta.l4proto", "ip.protocol": return "IP protocol"
    case "meta.l4proto.tcp", "ip.protocol.tcp": return "TCP"
    case "meta.l4proto.udp", "ip.protocol.udp": return "UDP"
    case "meta.l4proto.icmp", "ip.protocol.icmp": return "ICMP"
    case "meta.l4proto.icmpv6", "meta.l4proto.ipv6-icmp", "ip.protocol.icmpv6", "ip.protocol.ipv6-icmp": return "ICMPv6"
    case "meta.nfproto": return "Address family"
    case "meta.nfproto.ipv4": return "IPv4"
    case "meta.nfproto.ipv6": return "IPv6"
    case "meta.mark": return "Packet mark"
    case "ct.state": return "Conntrack state"
    case "ct.status": return "Conntrack status"
    case "ct.status.dnat": return "DNAT"
    case "ether.saddr": return "Source MAC address"
    case "ether.daddr": return "Destination MAC address"
    case "ip.saddr": return "Source IP"
    case "ip.daddr": return "Destination IP"
    case "ip.sport": return "Source port"
    case "ip.dport": return "Destination port"
    case "ip6.saddr": return "Source IPv6"
    case "ip6.daddr": return "Destination IPv6"
    case "tcp.sport": return "TCP source port"
    case "tcp.dport": return "TCP destination port"
    case "udp.sport": return "UDP source port"
    case "udp.dport": return "UDP destination port"
    case "tcp.flags": return "TCP flags"
    default: return ""
    }
}

private func compactFirewallText(_ value: JSONValue?) -> String {
    guard let value else { return "" }
    let text = value.stringValue ?? value.prettyPrinted
    return text
        .replacingOccurrences(of: "\n", with: " ")
        .replacingOccurrences(of: "  ", with: " ")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func iptablesFirewallSections(_ text: String, familyTitle: String) -> [OverviewSection] {
    let tables = parseIptablesList(text)
    return tables.flatMap { table in
        table.chains.map { chain in
            var rows: [InfoRow] = []
            if let policy = chain.policy {
                rows.append(InfoRow(label: "Policy", value: "\(policy) / \(formatCount(chain.packets)) packets / \(formatBytes(chain.bytes))"))
            } else {
                rows.append(InfoRow(label: "References", value: "\(chain.references ?? 0)"))
            }
            rows.append(contentsOf: chain.rules.map { rule in
                InfoRow(label: "Rule \(rule.number)", value: iptablesListRuleSummary(rule))
            })
            if chain.rules.isEmpty {
                rows.append(InfoRow(label: "Rules", value: "No rules in this chain."))
            }
            return OverviewSection(title: "\(familyTitle) - Table: \(table.name) - Chain \(chain.name)", rows: rows)
        }
    }
}

private struct IptablesListRule {
    var number: Int
    var packets: Int
    var bytes: Int
    var target: String
    var protocolName: String
    var input: String
    var output: String
    var source: String
    var destination: String
    var options: String
    var comment: String
}

private struct ZafiroNodeLoadResult {
    var nodes: [ZafiroNode]
    var source: String
    var payload: JSONValue?
    var attempts: [String]
}

private func parseIptablesList(_ text: String) -> [(name: String, chains: [(name: String, policy: String?, packets: Int, bytes: Int, references: Int?, rules: [IptablesListRule])])] {
    var tables: [(name: String, chains: [(name: String, policy: String?, packets: Int, bytes: Int, references: Int?, rules: [IptablesListRule])])] = []
    var currentTable: String?
    var chains: [(name: String, policy: String?, packets: Int, bytes: Int, references: Int?, rules: [IptablesListRule])] = []
    let chainPolicyRegex = try? NSRegularExpression(pattern: #"^Chain\s+(.+?)\s+\(policy\s+(\S+)\s+(\d+)\s+packets,\s+(\d+)\s+bytes\)$"#)
    let chainReferencesRegex = try? NSRegularExpression(pattern: #"^Chain\s+(.+?)\s+\((\d+)\s+references\)$"#)

    func flush() {
        if let currentTable {
            tables.append((currentTable, chains))
        }
        currentTable = nil
        chains = []
    }

    for line in text.components(separatedBy: .newlines) {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("__TABLE__ ") {
            flush()
            currentTable = String(trimmed.dropFirst("__TABLE__ ".count))
            continue
        }
        guard currentTable != nil, !trimmed.isEmpty else { continue }
        if trimmed.hasPrefix("num ") { continue }

        if let match = chainPolicyRegex?.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..<trimmed.endIndex, in: trimmed)),
           let nameRange = Range(match.range(at: 1), in: trimmed),
           let policyRange = Range(match.range(at: 2), in: trimmed),
           let packetsRange = Range(match.range(at: 3), in: trimmed),
           let bytesRange = Range(match.range(at: 4), in: trimmed) {
            chains.append((
                String(trimmed[nameRange]),
                String(trimmed[policyRange]),
                Int(trimmed[packetsRange]) ?? 0,
                Int(trimmed[bytesRange]) ?? 0,
                nil,
                []
            ))
            continue
        }

        if let match = chainReferencesRegex?.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..<trimmed.endIndex, in: trimmed)),
           let nameRange = Range(match.range(at: 1), in: trimmed),
           let referencesRange = Range(match.range(at: 2), in: trimmed) {
            chains.append((
                String(trimmed[nameRange]),
                nil,
                0,
                0,
                Int(trimmed[referencesRange]) ?? 0,
                []
            ))
            continue
        }

        guard let index = chains.indices.last, let rule = parseIptablesListRule(trimmed) else { continue }
        chains[index].rules.append(rule)
    }
    flush()
    return tables
}

private func parseIptablesListRule(_ line: String) -> IptablesListRule? {
    let tokens = routeTokens(line)
    guard tokens.count >= 10,
          let number = Int(tokens[0]),
          let packets = Int(tokens[1]),
          let bytes = Int(tokens[2]) else {
        return nil
    }
    let extracted = extractFirewallComment(Array(tokens.dropFirst(10)).joined(separator: " "))
    return IptablesListRule(
        number: number,
        packets: packets,
        bytes: bytes,
        target: tokens[3],
        protocolName: tokens[4],
        input: tokens[6],
        output: tokens[7],
        source: tokens[8],
        destination: tokens[9],
        options: extracted.options.ifBlank("-"),
        comment: extracted.comment.ifBlank("-")
    )
}

private func extractFirewallComment(_ text: String) -> (options: String, comment: String) {
    let pattern = #"/\*\s*(.*?)\s*\*/"#
    guard let regex = try? NSRegularExpression(pattern: pattern),
          let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..<text.endIndex, in: text)),
          let range = Range(match.range(at: 1), in: text),
          let fullRange = Range(match.range(at: 0), in: text) else {
        return (text.trimmingCharacters(in: .whitespacesAndNewlines), "")
    }
    let comment = String(text[range])
        .replacingOccurrences(of: #"^!fw[34](:\s*|$)"#, with: "", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
    let options = text.replacingCharacters(in: fullRange, with: "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
    return (options, comment)
}

private func iptablesListRuleSummary(_ rule: IptablesListRule) -> String {
    [
        ("Pkts.", formatCount(rule.packets)),
        ("Traffic", formatBytes(rule.bytes)),
        ("Target", rule.target.ifBlank("-")),
        ("Prot.", rule.protocolName.ifBlank("all")),
        ("In", rule.input),
        ("Out", rule.output),
        ("Source", rule.source),
        ("Destination", rule.destination),
        ("Options", rule.options),
        ("Comment", rule.comment)
    ].map { "\($0.0): \($0.1)" }.joined(separator: "\n")
}

private func firewallIptablesListScript(command: String) -> String {
    let quoted = shellQuote(command)
    return """
if [ -x \(quoted) ]; then
  for table in filter nat mangle raw; do
    title=$(printf '%s' "$table" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')
    printf '__TABLE__ %s\\n' "$title"
    \(quoted) --line-numbers -w -nvxL -t "$table" 2>/dev/null
  done
fi
"""
}

private func firewallIptablesSaveScript(command: String, legacyCommand: String) -> String {
    let quoted = shellQuote(command)
    let quotedLegacy = shellQuote(legacyCommand)
    return """
if [ -x \(quotedLegacy) ]; then
  \(quotedLegacy) 2>/dev/null
elif [ -x \(quoted) ]; then
  \(quoted) 2>/dev/null
fi
"""
}

private func formatCount(_ value: Int) -> String {
    if value >= 1_000_000 {
        return String(format: "%.2fM", Double(value) / 1_000_000)
    }
    if value >= 1_000 {
        return String(format: "%.2fK", Double(value) / 1_000)
    }
    return "\(value)"
}

private func parseIptablesSave(_ text: String) -> [(name: String, chains: [(name: String, policy: String?, rules: [String])])] {
    var tables: [(name: String, chains: [(name: String, policy: String?, rules: [String])])] = []
    var currentTable: String?
    var chains: [(name: String, policy: String?, rules: [String])] = []

    func flush() {
        if let currentTable {
            tables.append((currentTable, chains))
        }
        currentTable = nil
        chains = []
    }

    for line in text.components(separatedBy: .newlines) {
        if line.hasPrefix("*") {
            flush()
            currentTable = String(line.dropFirst()).capitalized
        } else if line.hasPrefix(":") {
            let tokens = routeTokens(String(line.dropFirst()))
            guard let name = tokens.first else { continue }
            let policy = tokens[safe: 1].flatMap { $0 == "-" ? nil : $0 }
            chains.append((name, policy, []))
        } else if line.hasPrefix("-A ") {
            let tokens = routeTokens(line)
            guard tokens.count >= 3 else { continue }
            let chainName = tokens[1]
            let rule = iptablesRuleSummary(Array(tokens.dropFirst(2)))
            if let index = chains.firstIndex(where: { $0.name == chainName }) {
                chains[index].rules.append(rule)
            } else {
                chains.append((chainName, nil, [rule]))
            }
        } else if line == "COMMIT" {
            flush()
        }
    }
    flush()
    return tables
}

private func iptablesRuleSummary(_ tokens: [String]) -> String {
    let flags = iptablesFlagMap(tokens)
    let target = flags["-j"] ?? flags["--jump"] ?? flags["-g"] ?? flags["--goto"] ?? "-"
    let proto = flags["-p"] ?? flags["--protocol"] ?? "all"
    let input = flags["-i"] ?? flags["--in-interface"] ?? "*"
    let output = flags["-o"] ?? flags["--out-interface"] ?? "*"
    let source = flags["-s"] ?? flags["--source"] ?? "0.0.0.0/0"
    let destination = flags["-d"] ?? flags["--destination"] ?? "0.0.0.0/0"
    let comment = flags["--comment"]?.replacingOccurrences(of: "\"", with: "")
    let options = tokens.joined(separator: " ")
    return [
        "Target \(target)",
        "Protocol \(proto)",
        "In \(input)",
        "Out \(output)",
        "Source \(source)",
        "Destination \(destination)",
        comment.map { "Comment \($0)" } ?? "",
        "Options \(options)"
    ].filter { !$0.isEmpty }.joined(separator: " / ")
}

private func iptablesFlagMap(_ tokens: [String]) -> [String: String] {
    var flags: [String: String] = [:]
    var index = 0
    while index < tokens.count {
        let key = tokens[index]
        if key.hasPrefix("-"), tokens.indices.contains(index + 1), !tokens[index + 1].hasPrefix("-") {
            flags[key] = tokens[index + 1]
            index += 2
        } else {
            index += 1
        }
    }
    return flags
}

private func formatRoutes(_ results: [UbusResult]) -> (text: String, sections: [OverviewSection]) {
    let networks = routeNetworkLabels(from: results[safe: 0]?.payload)
    let sections = [
        routeSection(title: "IPv4 Neighbours", rows: parseRouteNeighbours(execText(results[safe: 1]), networks: networks)),
        routeSection(title: "Active IPv4 Routes", rows: parseActiveRoutes(execText(results[safe: 2]), networks: networks, ipv6: false)),
        routeSection(title: "Active IPv4 Rules", rows: parseRouteRules(execText(results[safe: 3]))),
        routeSection(title: "IPv6 Neighbours", rows: parseRouteNeighbours(execText(results[safe: 4]), networks: networks)),
        routeSection(title: "Active IPv6 Routes", rows: parseActiveRoutes(execText(results[safe: 5]), networks: networks, ipv6: true)),
        routeSection(title: "Active IPv6 Rules", rows: parseRouteRules(execText(results[safe: 6])))
    ]
    return (sections.map(sectionText).joined(separator: "\n\n"), sections)
}

private func routeSection(title: String, rows: [InfoRow]) -> OverviewSection {
    OverviewSection(title: title, rows: rows, text: rows.isEmpty ? "No entries available" : "")
}

private func routeNetworkLabels(from payload: JSONValue?) -> [String: String] {
    guard let interfaces = payload?.objectValue?["interface"]?.arrayValue else { return [:] }
    var labels: [String: String] = [:]

    for item in interfaces {
        guard let object = item.objectValue else { continue }
        let name = jsonText(object["interface"] ?? object["name"])
        guard !name.isEmpty else { continue }

        for key in ["l3_device", "device", "ifname"] {
            let value = object[key]
            if let text = value?.stringValue, !text.isEmpty {
                labels[text] = name
            }
            for entry in value?.arrayValue ?? [] {
                let text = jsonText(entry)
                if !text.isEmpty {
                    labels[text] = name
                }
            }
        }
    }

    return labels
}

private func routeInterfaceLabel(_ device: String, networks: [String: String]) -> String {
    guard !device.isEmpty else { return "-" }
    return networks[device] ?? "(\(device))"
}

private func parseRouteNeighbours(_ text: String, networks: [String: String]) -> [InfoRow] {
    text.components(separatedBy: .newlines).compactMap { line -> InfoRow? in
        let tokens = routeTokens(line)
        guard let address = tokens.first, !address.isEmpty else { return nil }
        let device = routeTokenValue(tokens, key: "dev")
        let mac = routeTokenValue(tokens, key: "lladdr").uppercased().ifBlank("-")
        let interface = routeInterfaceLabel(device, networks: networks)
        return InfoRow(label: address, value: "\(mac) / \(interface)")
    }
}

private func parseActiveRoutes(_ text: String, networks: [String: String], ipv6: Bool) -> [InfoRow] {
    text.components(separatedBy: .newlines).compactMap { line -> InfoRow? in
        let tokens = routeTokens(line)
        guard !tokens.isEmpty else { return nil }

        let parsed: (type: String, destination: String, flagStart: Int)
        if tokens[0] == "default" || isRouteDestination(tokens[0]) {
            parsed = ("unicast", tokens[0], 1)
        } else if tokens.count > 1 {
            parsed = (tokens[0], tokens[1], 2)
        } else {
            return nil
        }

        let destination = parsed.destination == "default" ? (ipv6 ? "::/0" : "0.0.0.0/0") : parsed.destination
        guard destination != "fe80::/64", destination != "ff00::/8" else { return nil }

        let flags = routeFlagMap(Array(tokens.dropFirst(parsed.flagStart)))
        let device = routeInterfaceLabel(flags["dev"] ?? "", networks: networks)
        let gateway = flags["via"] ?? "-"
        let source = flags["src"] ?? flags["from"] ?? "-"
        let metric = flags["metric"] ?? "-"
        let table = flags["table"] ?? "main"
        let proto = flags["proto"] ?? "-"
        let value = [
            "Device \(device)",
            "Gateway \(gateway)",
            "Source \(source)",
            "Metric \(metric)",
            "Table \(table)",
            "Protocol \(proto)"
        ].joined(separator: " / ")
        return InfoRow(label: destination, value: value)
    }
}

private func parseRouteRules(_ text: String) -> [InfoRow] {
    text.components(separatedBy: .newlines).compactMap { line -> InfoRow? in
        guard let separator = line.firstIndex(of: ":") else { return nil }
        let priority = String(line[..<separator]).trimmingCharacters(in: .whitespacesAndNewlines)
        let rule = String(line[line.index(after: separator)...]).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !priority.isEmpty, !rule.isEmpty else { return nil }
        return InfoRow(label: priority, value: rule)
    }
}

private func routeTokens(_ line: String) -> [String] {
    line.trimmingCharacters(in: .whitespacesAndNewlines)
        .split { $0 == " " || $0 == "\t" }
        .map(String.init)
}

private func routeTokenValue(_ tokens: [String], key: String) -> String {
    guard let index = tokens.firstIndex(of: key), tokens.indices.contains(index + 1) else { return "" }
    return tokens[index + 1]
}

private func routeFlagMap(_ tokens: [String]) -> [String: String] {
    var flags: [String: String] = [:]
    var index = 0
    while index < tokens.count {
        let key = tokens[index]
        if tokens.indices.contains(index + 1) {
            flags[key] = tokens[index + 1]
            index += 2
        } else {
            flags[key] = "1"
            index += 1
        }
    }
    return flags
}

private func isRouteDestination(_ token: String) -> Bool {
    token.contains(".") || token.contains(":") || token.contains("/")
}

private func formatDhcpLeases(_ payload: JSONValue?) -> (text: String, sections: [OverviewSection]) {
    let sections = dhcpLeaseSections(from: payload)
    if sections.isEmpty {
        return sectioned("DHCP Leases", "No active leases found")
    }
    return (sections.map(sectionText).joined(separator: "\n\n"), sections)
}

private func formatWifiStatus(_ results: [UbusResult], device: Device) -> (text: String, sections: [OverviewSection]) {
    let hostHints = results[safe: 0]?.payload
    let wirelessRuntime = results[safe: 1]?.payload
    let leases = results[safe: 2]?.payload
    let wirelessConfig = results[safe: 3]?.payload
    let networkDevices = results[safe: 4]?.payload
    let state = parseWirelessState(statusPayload: wirelessRuntime, configPayload: wirelessConfig, networkDevicesPayload: networkDevices)
    var sections: [OverviewSection] = []
    sections.append(contentsOf: state.radios.map { OverviewSection(title: $0.name, rows: $0.rows) })
    sections.append(contentsOf: state.networks.map { OverviewSection(title: $0.ssid.ifBlank($0.interfaceName), rows: $0.rows) })
    let clients = wifiClientRows(results: Array(results.dropFirst(5)), device: device, hostHints: hostHints, leases: leases)
    sections.append(OverviewSection(title: "Associated Stations", rows: clients, text: clients.isEmpty ? "No information available" : ""))
    return (sections.map(sectionText).joined(separator: "\n\n"), sections)
}

private func formatConnections(_ payload: JSONValue?) -> (text: String, sections: [OverviewSection]) {
    let rows = connectionRows(payload).prefix(120).map { $0 }
    let section = OverviewSection(title: "Active Connections", rows: rows, text: rows.isEmpty ? "No information available" : "")
    return (sectionText(section), [section])
}

private func formatProcessSections(results: [UbusResult]) -> (text: String, sections: [OverviewSection]) {
    let rows = processRows(results.first?.payload).ifEmpty(processRowsFromPS(execText(results[safe: 1])))
    let text = rows.isEmpty ? formatProcesses(results.first?.payload).ifBlank(fallbackText(results[safe: 1])) : ""
    let section = OverviewSection(title: "Processes", rows: rows, text: text.ifBlank(rows.isEmpty ? "No information available" : ""))
    return (sectionText(section), [section])
}

private func formatNetworkInterfaces(_ payload: JSONValue?) -> String {
    guard let interfaces = payload?.objectValue?["interface"]?.arrayValue else {
        return payload?.prettyPrinted ?? "No interface data"
    }
    return interfaces.compactMap { item -> String? in
        guard let object = item.objectValue else { return nil }
        let name = object["interface"]?.stringValue ?? object["l3_device"]?.stringValue ?? "-"
        let proto = object["proto"]?.stringValue ?? "-"
        let up = object["up"]?.boolValue == true ? "up" : "down"
        let addresses = object["ipv4-address"]?.arrayValue?.compactMap { $0.objectValue?["address"]?.stringValue }.joined(separator: ", ") ?? ""
        let routes = object["route"]?.arrayValue?.compactMap { route -> String? in
            guard route.objectValue?["target"]?.stringValue == "0.0.0.0" else { return nil }
            return route.objectValue?["nexthop"]?.stringValue
        }.joined(separator: ", ") ?? ""
        return [name, proto, up, addresses.isEmpty ? nil : addresses, routes.isEmpty ? nil : "gw \(routes)"].compactMap { $0 }.joined(separator: " | ")
    }.joined(separator: "\n")
}

private func formatProcesses(_ payload: JSONValue?) -> String {
    let rows = processRows(payload)
    if !rows.isEmpty {
        return rows.map { row in
            [
                row.label,
                processField("Owner", in: row),
                processField("CPU usage (%)", in: row),
                processField("Memory usage (%)", in: row),
                processField("Command", in: row)
            ].joined(separator: "\t")
        }.joined(separator: "\n")
    }
    guard let array = processArray(payload) else {
        return payload?.prettyPrinted ?? ""
    }
    return array.prefix(200).map { item in
        let object = item.objectValue ?? [:]
        let pid = object["PID"]?.stringValue ?? object["pid"]?.stringValue ?? "-"
        let user = object["USER"]?.stringValue ?? object["user"]?.stringValue ?? "-"
        let command = object["COMMAND"]?.stringValue ?? object["command"]?.stringValue ?? object["cmd"]?.stringValue ?? "-"
        return "\(pid) \(user) \(command)"
    }.joined(separator: "\n")
}

private func processRows(_ payload: JSONValue?) -> [InfoRow] {
    guard let array = processArray(payload) else { return [] }
    return array
        .compactMap { item -> (pid: Int, row: InfoRow)? in
            let object = item.objectValue ?? [:]
            let pidText = jsonText(object["PID"] ?? object["pid"]).ifBlank("-")
            let pid = Int(pidText) ?? 0
            let user = jsonText(object["USER"] ?? object["user"]).ifBlank("-")
            let command = jsonText(object["COMMAND"] ?? object["command"] ?? object["cmd"]).ifBlank("-")
            let cpu = processPercentText(jsonText(object["%CPU"] ?? object["cpu"]))
            let mem = processPercentText(jsonText(object["%MEM"] ?? object["mem"]))
            let value = [
                "Owner: \(user)",
                "Command: \(command)",
                "CPU usage (%): \(cpu.ifBlank("-"))",
                "Memory usage (%): \(mem.ifBlank("-"))"
            ].joined(separator: "\n")
            return (pid, InfoRow(label: pidText, value: value))
        }
        .sorted { $0.pid < $1.pid }
        .map(\.row)
}

private func processArray(_ payload: JSONValue?) -> [JSONValue]? {
    processArray(payload, depth: 0)
}

private func processArray(_ payload: JSONValue?, depth: Int) -> [JSONValue]? {
    guard let payload, depth < 5 else { return nil }
    if let array = payload.arrayValue {
        return array
    }

    guard let object = payload.objectValue else { return nil }
    for key in ["result", "process", "processes", "data", "list", "rows"] {
        if let array = processArray(object[key], depth: depth + 1) {
            return array
        }
    }

    let processObjects = object.sorted { lhs, rhs in
        let leftPID = Int(lhs.key)
        let rightPID = Int(rhs.key)
        if let leftPID, let rightPID {
            return leftPID < rightPID
        }
        if leftPID != nil {
            return true
        }
        if rightPID != nil {
            return false
        }
        return lhs.key < rhs.key
    }
    .compactMap { key, value -> JSONValue? in
        guard var process = value.objectValue else { return nil }
        if process["PID"] == nil, process["pid"] == nil, Int(key) != nil {
            process["PID"] = .string(key)
        }
        return isProcessObject(process) ? .object(process) : nil
    }

    return processObjects.isEmpty ? nil : processObjects
}

private func isProcessObject(_ object: [String: JSONValue]) -> Bool {
    let keys = Set(object.keys.map { $0.lowercased() })
    return keys.contains("pid")
        || keys.contains("command")
        || keys.contains("cmd")
        || keys.contains("user")
        || keys.contains("%cpu")
        || keys.contains("%mem")
}

private func processRowsFromPS(_ text: String) -> [InfoRow] {
    text.components(separatedBy: .newlines).compactMap { line -> (pid: Int, row: InfoRow)? in
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.localizedCaseInsensitiveContains("PID") else { return nil }
        let parts = trimmed.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard let parsed = parsePSLine(parts) else { return nil }
        let value = [
            "Owner: \(parsed.user)",
            "Command: \(parsed.command)",
            "CPU usage (%): -",
            "Memory usage (%): -"
        ].joined(separator: "\n")
        return (parsed.pid, InfoRow(label: String(parsed.pid), value: value))
    }
    .sorted { $0.pid < $1.pid }
    .map(\.row)
}

private func parsePSLine(_ parts: [String]) -> (pid: Int, user: String, command: String)? {
    guard !parts.isEmpty else { return nil }
    if let pid = Int(parts[0]) {
        let user = parts.count > 1 ? parts[1] : "-"
        let commandStart = min(parts.count, 4)
        let command = parts.dropFirst(commandStart).joined(separator: " ").ifBlank(parts.last ?? "-")
        return (pid, user, command)
    }
    if parts.count >= 2, let pid = Int(parts[1]) {
        let user = parts[0]
        let commandStart = min(parts.count, 4)
        let command = parts.dropFirst(commandStart).joined(separator: " ").ifBlank(parts.last ?? "-")
        return (pid, user, command)
    }
    return nil
}

private func processListScript() -> String {
    """
for cmd in "/bin/ps w" "/bin/ps" "/usr/bin/ps w" "/usr/bin/ps"; do
  set -- $cmd
  if [ -x "$1" ]; then
    "$@" 2>/dev/null && exit 0
  fi
done
ps 2>/dev/null
"""
}

private func processField(_ label: String, in row: InfoRow) -> String {
    for line in row.value.components(separatedBy: .newlines) {
        let prefix = "\(label): "
        if line.hasPrefix(prefix) {
            return String(line.dropFirst(prefix.count)).ifBlank("-")
        }
    }
    return "-"
}

private func processPercentText(_ value: String) -> String {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasSuffix("%") {
        return String(trimmed.dropLast())
    }
    return trimmed
}

private func connectionRows(_ payload: JSONValue?) -> [InfoRow] {
    let connections = payload?.arrayValue
        ?? payload?.objectValue?["connections"]?.arrayValue
        ?? payload?.objectValue?["result"]?.arrayValue
        ?? []
    return connections
        .compactMap { value -> (bytes: Int, row: InfoRow)? in
            guard let object = value.objectValue else { return nil }
            let layer3 = jsonText(object["layer3"]).uppercased().ifBlank("IP")
            let layer4 = jsonText(object["layer4"]).uppercased().ifBlank(jsonText(object["proto"]).uppercased())
            let src = endpointText(address: object["src"], port: object["sport"], layer3: layer3)
            let dst = endpointText(address: object["dst"], port: object["dport"], layer3: layer3)
            let bytes = object["bytes"]?.intValue ?? 0
            let packets = object["packets"]?.intValue ?? 0
            let transfer = bytes > 0 ? "\(formatBytes(bytes))\(packets > 0 ? " (\(packets) pkts)" : "")" : ""
            return (bytes, InfoRow(label: "\(layer3) \(layer4)", value: [src, dst.isEmpty ? "" : "-> \(dst)", transfer].filter { !$0.isEmpty }.joined(separator: " ")))
        }
        .sorted { $0.bytes > $1.bytes }
        .map(\.row)
}

private func endpointText(address: JSONValue?, port: JSONValue?, layer3: String) -> String {
    let addr = jsonText(address)
    guard !addr.isEmpty else { return "" }
    let wrapped = layer3.lowercased() == "ipv6" && !addr.hasPrefix("[") ? "[\(addr)]" : addr
    let portText = jsonText(port)
    return portText.isEmpty ? wrapped : "\(wrapped):\(portText)"
}

private func wifiClientRows(results: [UbusResult], device: Device, hostHints: JSONValue?, leases: JSONValue?) -> [InfoRow] {
    let hints = hostHints?.objectValue ?? [:]
    let leaseNames = hostnamesFromLeases(leases)
    var rows: [InfoRow] = []
    for (offset, result) in results.enumerated() {
        let interfaceName = device.wifiDevices[safe: offset] ?? "wifi"
        if let object = result.payload?.objectValue {
            for (mac, value) in object.sorted(by: { $0.key < $1.key }) {
                let client = value.objectValue ?? [:]
                let normalized = mac.uppercased()
                let hostname = leaseNames[normalized]
                    ?? hints[mac]?.objectValue?["name"]?.stringValue
                    ?? hints[normalized]?.objectValue?["name"]?.stringValue
                    ?? "-"
                let signal = signalText(client["signal"] ?? client["rssi"])
                let noise = signalText(client["noise"])
                let rx = rateText(client["rx_rate"] ?? client["rx"])
                let tx = rateText(client["tx_rate"] ?? client["tx"])
                rows.append(InfoRow(label: mac, value: [interfaceName, hostname, signalNoiseText(signal: signal, noise: noise), "RX \(rx)", "TX \(tx)"].filter { !$0.isEmpty && !$0.hasSuffix(" ") }.joined(separator: " / ")))
            }
        } else if let array = result.payload?.arrayValue {
            for value in array {
                let object = value.objectValue ?? [:]
                let mac = jsonText(object["mac"] ?? object["addr"]).ifBlank("-")
                let normalized = mac.uppercased()
                let hostname = leaseNames[normalized] ?? "-"
                let signal = signalText(object["signal"])
                let noise = signalText(object["noise"])
                let rx = rateText(object["rx_rate"] ?? object["rx"])
                let tx = rateText(object["tx_rate"] ?? object["tx"])
                rows.append(InfoRow(label: mac, value: [interfaceName, hostname, signalNoiseText(signal: signal, noise: noise), "RX \(rx)", "TX \(tx)"].filter { !$0.isEmpty && !$0.hasSuffix(" ") }.joined(separator: " / ")))
            }
        }
    }
    return rows.sorted { $0.label < $1.label }
}

private func signalNoiseText(signal: String, noise: String) -> String {
    if !signal.isEmpty, !noise.isEmpty {
        return "\(signal) / \(noise)"
    }
    return signal.ifBlank(noise)
}

private func serviceItems(from payload: [String: JSONValue]?) -> [ServiceItem] {
    guard let payload else { return [] }
    return payload.map { name, value in
        let object = value.objectValue ?? [:]
        return ServiceItem(
            name: name,
            running: object["running"]?.boolValue ?? object["running"]?.intValue.map { $0 != 0 } ?? false,
            enabled: object["enabled"]?.boolValue ?? object["enabled"]?.intValue.map { $0 != 0 } ?? false,
            startPriority: object["start"]?.intValue ?? 100
        )
    }.sorted { $0.name < $1.name }
}

private func loadServiceItems(client: OpenWrtClient, sessionId: String) async -> [ServiceItem] {
    let results = await client.callUbus(sessionId, commands: [
        UbusCommand(objectName: "luci", method: "getInitList"),
        UbusCommand(objectName: "rc", method: "list")
    ], timeoutSeconds: 8)
    let luci = serviceItems(from: results[safe: 0]?.payload?.objectValue)
    let rc = serviceItems(from: results[safe: 1]?.payload?.objectValue)
    var merged = rc
    for item in luci {
        if let index = merged.firstIndex(where: { $0.name == item.name }) {
            merged[index].running = item.running
            merged[index].enabled = item.enabled
        } else {
            merged.append(item)
        }
    }
    return merged.sorted { $0.name < $1.name }
}

private func fetchSystemSettingsRPC(client: OpenWrtClient, sessionId: String) async -> [UbusResult] {
    await client.callUbus(sessionId, commands: [
        UbusCommand(objectName: "system", method: "info"),
        UbusCommand(objectName: "luci", method: "getUnixtime"),
        UbusCommand(objectName: "luci", method: "getTimezones"),
        UbusCommand(objectName: "rc", method: "list", params: ["name": .string("sysntpd")]),
        UbusCommand(objectName: "uci", method: "get", params: ["config": .string("system")]),
        UbusCommand(objectName: "uci", method: "get", params: ["config": .string("luci")])
    ], timeoutSeconds: 10)
}

private func loadDhcpDnsSections(client: OpenWrtClient, sessionId: String) async -> [OverviewSection] {
    await loadDhcpState(client: client, sessionId: sessionId).sections
}

private func loadDhcpState(client: OpenWrtClient, sessionId: String) async -> (sections: [OverviewSection], interfaces: [DhcpInterfaceItem], staticLeases: [DhcpStaticLeaseItem]) {
    let results = await client.callUbus(sessionId, commands: [
        UbusCommand(objectName: "luci-rpc", method: "getDHCPLeases"),
        UbusCommand(objectName: "uci", method: "get", params: ["config": .string("dhcp")]),
        UbusCommand(objectName: "service", method: "list")
    ], timeoutSeconds: 10)
    let config = results[safe: 1]?.payload
    var sections: [OverviewSection] = []
    sections.append(contentsOf: dhcpLeaseSections(from: results[safe: 0]?.payload))
    sections.append(contentsOf: dhcpConfigSections(from: config, services: results[safe: 2]?.payload))
    return (sections, parseDhcpInterfaceItems(config), parseDhcpStaticLeaseItems(config))
}

private func loadDnsState(client: OpenWrtClient, sessionId: String) async -> (sections: [OverviewSection], configs: [DnsConfigSection], records: [DnsRecordItem], ipSets: [DnsIpSetItem]) {
    let results = await client.callUbus(sessionId, commands: [
        UbusCommand(objectName: "uci", method: "get", params: ["config": .string("dhcp")]),
        UbusCommand(objectName: "luci-rpc", method: "getHostHints"),
        UbusCommand(objectName: "service", method: "list")
    ], timeoutSeconds: 10)
    let config = results[safe: 0]?.payload
    var sections = dnsConfigSections(from: config, services: results[safe: 2]?.payload)
    let hostHints = dnsHostHintSection(from: results[safe: 1]?.payload)
    if !hostHints.rows.isEmpty {
        sections.append(hostHints)
    }
    return (sections, parseDnsConfigSections(config), parseDnsRecordItems(config), parseDnsIpSetItems(config))
}

private func dhcpLeaseSections(from payload: JSONValue?) -> [OverviewSection] {
    var sections: [OverviewSection] = []
    let v4 = leaseArray(payload, keys: ["dhcp_leases", "leases", "ipv4", "dhcpv4", "v4"])
    let v6 = leaseArray(payload, keys: ["dhcp6_leases", "dhcpv6_leases", "ipv6", "dhcpv6", "v6"])
    let shouldShowLeaseTables = !v4.isEmpty || !v6.isEmpty

    let v4Rows = v4.compactMap { lease -> InfoRow? in
        guard let item = lease.objectValue else { return nil }
        let hostname = jsonText(item["hostname"] ?? item["name"] ?? item["host"]).ifBlank("-")
        let ip = jsonText(item["ipaddr"] ?? item["ip"] ?? item["address"] ?? item["ipv4"])
        let mac = jsonText(item["macaddr"] ?? item["mac"] ?? item["mac_address"] ?? item["hwaddr"])
        let iface = jsonText(item["interface"] ?? item["iface"] ?? item["network"])
        let expires = leaseExpiryText(item["expires"] ?? item["expiry"] ?? item["valid_until"] ?? item["valid"])
        let label = hostname == "-" ? ip.ifBlank(mac.ifBlank("Lease")) : hostname
        let value = [ip, mac, iface, expires].filter { !$0.isEmpty }.joined(separator: " / ")
        return value.isEmpty ? nil : InfoRow(label: label, value: value)
    }
    if shouldShowLeaseTables {
        sections.append(OverviewSection(title: "Active DHCPv4 Leases", rows: v4Rows, text: v4Rows.isEmpty ? "No active leases found" : ""))
    }

    let v6Rows = v6.compactMap { lease -> InfoRow? in
        guard let item = lease.objectValue else { return nil }
        let hostname = jsonText(item["hostname"] ?? item["name"] ?? item["host"]).ifBlank("-")
        let addresses = jsonText(item["ip6addrs"] ?? item["ip6addr"] ?? item["addresses"] ?? item["address"] ?? item["ipv6"])
        let duid = jsonText(item["duid"] ?? item["iaid"])
        let iface = jsonText(item["interface"] ?? item["iface"] ?? item["network"])
        let expires = leaseExpiryText(item["expires"] ?? item["expiry"] ?? item["valid_until"] ?? item["valid"])
        let label = hostname == "-" ? addresses.ifBlank(duid.ifBlank("Lease")) : hostname
        let value = [addresses, iface, duid.isEmpty ? "" : "DUID \(duid)", expires].filter { !$0.isEmpty }.joined(separator: " / ")
        return value.isEmpty ? nil : InfoRow(label: label, value: value)
    }
    if shouldShowLeaseTables {
        sections.append(OverviewSection(title: "Active DHCPv6 Leases", rows: v6Rows, text: v6Rows.isEmpty ? "No active leases found" : ""))
    }
    return sections
}

private func leaseArray(_ payload: JSONValue?, keys: [String]) -> [JSONValue] {
    if let array = payload?.arrayValue {
        return array
    }
    let object = payload?.objectValue ?? [:]
    for key in keys {
        if let array = object[key]?.arrayValue {
            return array
        }
    }
    for value in object.values {
        guard let nested = value.objectValue else { continue }
        for key in keys {
            if let array = nested[key]?.arrayValue {
                return array
            }
        }
    }
    return []
}

private func dhcpConfigSections(from payload: JSONValue?, services: JSONValue?) -> [OverviewSection] {
    let values = payload?.objectValue?["values"]?.objectValue ?? payload?.objectValue ?? [:]
    var sections: [OverviewSection] = []
    for (name, value) in values.sorted(by: { $0.key < $1.key }) {
        guard let section = value.objectValue else { continue }
        let type = jsonText(section[".type"] ?? section["type"])
        switch type {
        case "dnsmasq":
            let rows = [
                InfoRow(label: "Status", value: serviceStatusText(services, name: "dnsmasq")),
                InfoRow(label: "Resolve local hostnames", value: jsonText(section["local"]).ifBlank("/lan/")),
                InfoRow(label: "Local domain", value: jsonText(section["domain"]).ifBlank("lan")),
                InfoRow(label: "Expand hosts", value: enabledText(section["expandhosts"])),
                InfoRow(label: "Authoritative", value: enabledText(section["authoritative"])),
                InfoRow(label: "Read /etc/ethers", value: enabledText(section["readethers"])),
                InfoRow(label: "DNS forwardings", value: jsonText(section["server"])),
                InfoRow(label: "Lease file", value: jsonText(section["leasefile"])),
                InfoRow(label: "Resolv file", value: jsonText(section["resolvfile"])),
                InfoRow(label: "Ignore resolv file", value: enabledText(section["noresolv"])),
                InfoRow(label: "DNS cache size", value: jsonText(section["cachesize"]))
            ].filter { !$0.value.isEmpty }
            sections.append(OverviewSection(title: name == "dnsmasq" ? "dnsmasq" : "dnsmasq \(name)", rows: rows))
        case "dhcp":
            let iface = jsonText(section["interface"]).ifBlank(name)
            let rows = [
                InfoRow(label: "Interface", value: iface),
                InfoRow(label: "Status", value: section["ignore"]?.boolValue == true ? "Disabled" : "Enabled"),
                InfoRow(label: "Start", value: jsonText(section["start"])),
                InfoRow(label: "Limit", value: jsonText(section["limit"])),
                InfoRow(label: "Lease time", value: jsonText(section["leasetime"])),
                InfoRow(label: "DHCPv4", value: jsonText(section["dhcpv4"])),
                InfoRow(label: "DHCPv6", value: jsonText(section["dhcpv6"])),
                InfoRow(label: "RA", value: jsonText(section["ra"])),
                InfoRow(label: "NDP", value: jsonText(section["ndp"])),
                InfoRow(label: "DHCP options", value: jsonText(section["dhcp_option"]))
            ].filter { !$0.value.isEmpty }
            sections.append(OverviewSection(title: "DHCP \(iface)", rows: rows))
        case "host":
            let host = jsonText(section["name"]).ifBlank(name)
            let rows = [
                InfoRow(label: "Hostname", value: jsonText(section["name"])),
                InfoRow(label: "MAC", value: jsonText(section["mac"])),
                InfoRow(label: "IPv4", value: jsonText(section["ip"])),
                InfoRow(label: "IPv6", value: jsonText(section["ip6"])),
                InfoRow(label: "DUID", value: jsonText(section["duid"])),
                InfoRow(label: "Tag", value: jsonText(section["tag"]))
            ].filter { !$0.value.isEmpty }
            if !rows.isEmpty {
                sections.append(OverviewSection(title: "Static lease \(host)", rows: rows))
            }
        default:
            continue
        }
    }
    if !sections.contains(where: { $0.title.hasPrefix("dnsmasq") }) {
        sections.append(OverviewSection(title: "dnsmasq", rows: [InfoRow(label: "Status", value: serviceStatusText(services, name: "dnsmasq"))]))
    }
    let odhcpd = serviceStatusText(services, name: "odhcpd")
    if !odhcpd.isEmpty {
        sections.append(OverviewSection(title: "odhcpd", rows: [InfoRow(label: "Status", value: odhcpd)]))
    }
    return sections
}

private func parseDhcpInterfaceItems(_ payload: JSONValue?) -> [DhcpInterfaceItem] {
    networkConfigValues(payload).compactMap { sectionName, value -> DhcpInterfaceItem? in
        guard let section = value.objectValue,
              jsonText(section[".type"] ?? section["type"]) == "dhcp" else {
            return nil
        }
        let iface = jsonText(section["interface"]).ifBlank(sectionName)
        let item = DhcpInterfaceItem(
            sectionName: sectionName,
            interfaceName: iface,
            ignored: boolOption(section["ignore"]),
            start: jsonText(section["start"]).ifBlank("100"),
            limit: jsonText(section["limit"]).ifBlank("150"),
            leaseTime: jsonText(section["leasetime"]).ifBlank("12h"),
            dhcpv4: jsonText(section["dhcpv4"]).ifBlank("server"),
            dhcpv6: jsonText(section["dhcpv6"]).ifBlank("server"),
            ra: jsonText(section["ra"]).ifBlank("server"),
            ndp: jsonText(section["ndp"]).ifBlank("disabled"),
            rows: dhcpInterfaceRows(sectionName: sectionName, section: section)
        )
        return item
    }
    .sorted { $0.interfaceName < $1.interfaceName }
}

private func dhcpInterfaceRows(sectionName: String, section: [String: JSONValue]) -> [InfoRow] {
    let iface = jsonText(section["interface"]).ifBlank(sectionName)
    var rows = [
        InfoRow(label: "Interface", value: iface),
        InfoRow(label: "Status", value: boolOption(section["ignore"]) ? "Disabled" : "Enabled"),
        InfoRow(label: "Start", value: jsonText(section["start"])),
        InfoRow(label: "Limit", value: jsonText(section["limit"])),
        InfoRow(label: "Lease time", value: jsonText(section["leasetime"])),
        InfoRow(label: "DHCPv4", value: jsonText(section["dhcpv4"])),
        InfoRow(label: "DHCPv6", value: jsonText(section["dhcpv6"])),
        InfoRow(label: "RA", value: jsonText(section["ra"])),
        InfoRow(label: "NDP", value: jsonText(section["ndp"])),
        InfoRow(label: "DHCP options", value: jsonText(section["dhcp_option"]))
    ].filter { !$0.value.isEmpty }
    rows.append(contentsOf: networkOptionRows(section, preferred: []).filter { row in
        !["Interface", "Status", "Start", "Limit", "Lease time", "DHCPv4", "DHCPv6", "RA", "NDP", "DHCP options"].contains(row.label)
    })
    return rows
}

private func parseDhcpStaticLeaseItems(_ payload: JSONValue?) -> [DhcpStaticLeaseItem] {
    networkConfigValues(payload).compactMap { sectionName, value -> DhcpStaticLeaseItem? in
        guard let section = value.objectValue,
              jsonText(section[".type"] ?? section["type"]) == "host" else {
            return nil
        }
        let item = DhcpStaticLeaseItem(
            sectionName: sectionName,
            hostname: jsonText(section["name"]),
            mac: jsonText(section["mac"]),
            ipv4: jsonText(section["ip"]),
            ipv6: jsonText(section["ip6"]),
            duid: jsonText(section["duid"]),
            hostId: jsonText(section["hostid"]),
            leaseTime: jsonText(section["leasetime"]),
            tag: jsonText(section["tag"]),
            dns: section["dns"] == nil ? true : boolOption(section["dns"]),
            rows: dhcpStaticLeaseRows(section)
        )
        return item.hostname.isEmpty && item.mac.isEmpty && item.ipv4.isEmpty ? nil : item
    }
    .sorted { lhs, rhs in
        lhs.hostname.ifBlank(lhs.ipv4.ifBlank(lhs.mac)) < rhs.hostname.ifBlank(rhs.ipv4.ifBlank(rhs.mac))
    }
}

private func dhcpStaticLeaseRows(_ section: [String: JSONValue]) -> [InfoRow] {
    [
        InfoRow(label: "Hostname", value: jsonText(section["name"])),
        InfoRow(label: "MAC", value: jsonText(section["mac"])),
        InfoRow(label: "IPv4", value: jsonText(section["ip"])),
        InfoRow(label: "IPv6", value: jsonText(section["ip6"])),
        InfoRow(label: "DUID", value: jsonText(section["duid"])),
        InfoRow(label: "Host ID", value: jsonText(section["hostid"])),
        InfoRow(label: "Lease time", value: jsonText(section["leasetime"])),
        InfoRow(label: "Tag", value: jsonText(section["tag"])),
        InfoRow(label: "DNS records", value: boolOption(section["dns"]) ? "Enabled" : "Disabled")
    ].filter { !$0.value.isEmpty }
}

private func dnsConfigSections(from payload: JSONValue?, services: JSONValue?) -> [OverviewSection] {
    let values = networkConfigValues(payload)
    var sections: [OverviewSection] = []
    for (name, value) in values.sorted(by: { $0.key < $1.key }) {
        guard let section = value.objectValue,
              jsonText(section[".type"] ?? section["type"]) == "dnsmasq" else {
            continue
        }
        let rows = [
            InfoRow(label: "Status", value: serviceStatusText(services, name: "dnsmasq")),
            InfoRow(label: "Local domain", value: jsonText(section["domain"]).ifBlank("lan")),
            InfoRow(label: "Expand hosts", value: enabledText(section["expandhosts"])),
            InfoRow(label: "Local service only", value: enabledText(section["localservice"])),
            InfoRow(label: "Domain needed", value: enabledText(section["domainneeded"])),
            InfoRow(label: "Authoritative", value: enabledText(section["authoritative"])),
            InfoRow(label: "Filter private reverse lookups", value: enabledText(section["boguspriv"])),
            InfoRow(label: "Rebind protection", value: enabledText(section["rebind_protection"])),
            InfoRow(label: "DNS forwardings", value: jsonText(section["server"])),
            InfoRow(label: "Address records", value: jsonText(section["address"])),
            InfoRow(label: "Additional hosts files", value: jsonText(section["addnhosts"])),
            InfoRow(label: "DNS cache size", value: jsonText(section["cachesize"])),
            InfoRow(label: "DNSSEC", value: enabledText(section["dnssec"]))
        ].filter { !$0.value.isEmpty }
        sections.append(OverviewSection(title: name == "dnsmasq" ? "dnsmasq" : "dnsmasq \(name)", rows: rows))
    }
    if sections.isEmpty {
        sections.append(OverviewSection(title: "dnsmasq", rows: [InfoRow(label: "Status", value: serviceStatusText(services, name: "dnsmasq"))].filter { !$0.value.isEmpty }))
    }
    return sections
}

private func dnsHostHintSection(from payload: JSONValue?) -> OverviewSection {
    let rows = (payload?.objectValue ?? [:]).sorted { $0.key < $1.key }.compactMap { mac, value -> InfoRow? in
        let object = value.objectValue ?? [:]
        let name = jsonText(object["name"] ?? object["hostname"])
        let ipv4 = jsonText(object["ipaddrs"] ?? object["ipv4"])
        let ipv6 = jsonText(object["ip6addrs"] ?? object["ipv6"])
        let text = [name, ipv4, ipv6].filter { !$0.isEmpty }.joined(separator: " / ")
        return text.isEmpty ? nil : InfoRow(label: mac, value: text)
    }
    return OverviewSection(title: "Host hints", rows: rows)
}

private func parseDnsConfigSections(_ payload: JSONValue?) -> [DnsConfigSection] {
    networkConfigValues(payload).compactMap { sectionName, value -> DnsConfigSection? in
        guard let section = value.objectValue,
              jsonText(section[".type"] ?? section["type"]) == "dnsmasq" else {
            return nil
        }
        let title = sectionName == "dnsmasq" ? "Default instance" : "Instance \(sectionName)"
        return DnsConfigSection(
            sectionName: sectionName,
            title: title,
            values: dnsStringValues(section),
            rows: dnsSectionRows(section)
        )
    }
    .sorted { $0.sectionName < $1.sectionName }
}

private func dnsSectionRows(_ section: [String: JSONValue]) -> [InfoRow] {
    section
        .filter { key, _ in !key.hasPrefix(".") && key != "type" }
        .sorted { $0.key < $1.key }
        .compactMap { key, value in
            let text = jsonText(value)
            return text.isEmpty ? nil : InfoRow(label: key, value: text)
        }
}

private func dnsStringValues(_ section: [String: JSONValue]) -> [String: String] {
    section.reduce(into: [String: String]()) { result, item in
        guard !item.key.hasPrefix("."), item.key != "type" else { return }
        result[item.key] = jsonText(item.value)
    }
}

private func parseDnsRecordItems(_ payload: JSONValue?) -> [DnsRecordItem] {
    networkConfigValues(payload).compactMap { sectionName, value -> DnsRecordItem? in
        guard let section = value.objectValue else { return nil }
        let type = jsonText(section[".type"] ?? section["type"])
        switch type {
        case "domain":
            let name = jsonText(section["name"])
            let ip = jsonText(section["ip"])
            return DnsRecordItem(sectionName: sectionName, type: type, title: name.ifBlank("Hostname"), name: name, value: ip, extra: "", values: dnsStringValues(section), rows: dnsRecordRows(section))
        case "cname":
            let cname = jsonText(section["cname"])
            let target = jsonText(section["target"])
            return DnsRecordItem(sectionName: sectionName, type: type, title: cname.ifBlank("CNAME"), name: cname, value: target, extra: "", values: dnsStringValues(section), rows: dnsRecordRows(section))
        case "mxhost":
            let domain = jsonText(section["domain"])
            let relay = jsonText(section["relay"])
            let pref = jsonText(section["pref"])
            return DnsRecordItem(sectionName: sectionName, type: type, title: domain.ifBlank("MX"), name: domain, value: relay, extra: pref, values: dnsStringValues(section), rows: dnsRecordRows(section))
        case "srvhost":
            let srv = jsonText(section["srv"])
            let target = jsonText(section["target"])
            let extra = [jsonText(section["port"]), jsonText(section["class"]), jsonText(section["weight"])].filter { !$0.isEmpty }.joined(separator: " / ")
            return DnsRecordItem(sectionName: sectionName, type: type, title: srv.ifBlank("SRV"), name: srv, value: target, extra: extra, values: dnsStringValues(section), rows: dnsRecordRows(section))
        case "dnsrr":
            let rrname = jsonText(section["rrname"])
            let rrnumber = jsonText(section["rrnumber"])
            let hexdata = jsonText(section["hexdata"])
            return DnsRecordItem(sectionName: sectionName, type: type, title: rrname.ifBlank("DNS-RR"), name: rrname, value: rrnumber, extra: hexdata, values: dnsStringValues(section), rows: dnsRecordRows(section))
        default:
            return nil
        }
    }
    .sorted { $0.type == $1.type ? $0.title < $1.title : $0.type < $1.type }
}

private func parseDnsIpSetItems(_ payload: JSONValue?) -> [DnsIpSetItem] {
    networkConfigValues(payload).compactMap { sectionName, value -> DnsIpSetItem? in
        guard let section = value.objectValue,
              jsonText(section[".type"] ?? section["type"]) == "ipset" else {
            return nil
        }
        let names = jsonText(section["name"])
        let domains = jsonText(section["domain"])
        return DnsIpSetItem(
            sectionName: sectionName,
            names: names,
            domains: domains,
            table: jsonText(section["table"]),
            tableFamily: jsonText(section["table_family"]),
            rows: dnsRecordRows(section)
        )
    }
    .sorted { $0.domains.ifBlank($0.names) < $1.domains.ifBlank($1.names) }
}

private func dnsRecordRows(_ section: [String: JSONValue]) -> [InfoRow] {
    section
        .filter { key, _ in !key.hasPrefix(".") && key != "type" }
        .sorted { $0.key < $1.key }
        .compactMap { key, value in
            let text = jsonText(value)
            return text.isEmpty ? nil : InfoRow(label: key, value: text)
        }
}

private func dnsRecordValues(_ item: DnsRecordItem) -> [String: JSONValue] {
    if !item.values.isEmpty {
        return dnsJsonValues(item.values, listOptions: [])
    }
    switch item.type {
    case "domain":
        return ["name": .string(item.name), "ip": .string(item.value)].filter { _, value in !jsonText(value).isEmpty }
    case "cname":
        return ["cname": .string(item.name), "target": .string(item.value)].filter { _, value in !jsonText(value).isEmpty }
    case "mxhost":
        return ["domain": .string(item.name), "relay": .string(item.value), "pref": .string(item.extra)].filter { _, value in !jsonText(value).isEmpty }
    case "srvhost":
        let parts = item.extra.split { $0 == "," || $0 == "/" }.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return [
            "srv": .string(item.name),
            "target": .string(item.value),
            "port": .string(parts[safe: 0] ?? ""),
            "class": .string(parts[safe: 1] ?? ""),
            "weight": .string(parts[safe: 2] ?? "")
        ].filter { _, value in !jsonText(value).isEmpty }
    case "dnsrr":
        return ["rrname": .string(item.name), "rrnumber": .string(item.value), "hexdata": .string(item.extra)].filter { _, value in !jsonText(value).isEmpty }
    default:
        return [:]
    }
}

private func dnsJsonValues(_ values: [String: String], listOptions: Set<String>) -> [String: JSONValue] {
    values.reduce(into: [String: JSONValue]()) { result, item in
        let value = item.value.trimmingCharacters(in: .whitespacesAndNewlines)
        if listOptions.contains(item.key) {
            let parts = value
                .split { $0 == "\n" || $0 == "," }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            if !parts.isEmpty {
                result[item.key] = .array(parts.map { .string($0) })
            }
        } else if !value.isEmpty {
            result[item.key] = .string(value)
        }
    }
}

private func serviceStatusText(_ payload: JSONValue?, name: String) -> String {
    guard let service = payload?.objectValue?[name]?.objectValue else { return "" }
    let running = service["running"]?.boolValue == true
    let enabled = service["enabled"]?.boolValue == true
    return "\(running ? "Running" : "Stopped") / \(enabled ? "Enabled" : "Disabled")"
}

private func enabledText(_ value: JSONValue?) -> String {
    guard let bool = value?.boolValue else { return "" }
    return bool ? "Enabled" : "Disabled"
}

private func jsonText(_ value: JSONValue?) -> String {
    guard let value else { return "" }
    if let array = value.arrayValue {
        return array.compactMap { $0.stringValue }.filter { !$0.isEmpty }.joined(separator: ", ")
    }
    return value.stringValue ?? value.prettyPrinted
}

private func formatLoadAverageText(_ value: JSONValue?) -> String {
    (value?.arrayValue ?? []).compactMap { item -> String? in
        guard let raw = item.doubleValue else { return nil }
        return String(format: "%.2f", raw / 65536.0)
    }
    .joined(separator: ", ")
}

private func leaseExpiryText(_ value: JSONValue?) -> String {
    guard let seconds = value?.intValue, seconds > 0 else { return "" }
    return "expires in \(formatDuration(seconds))"
}

private func systemSettingsText(_ results: [UbusResult]) -> String {
    [
        "[system info]",
        results[safe: 0]?.payload?.prettyPrinted ?? "",
        "[unix time]",
        results[safe: 1]?.payload?.prettyPrinted ?? "",
        "[timezones]",
        results[safe: 2]?.payload?.prettyPrinted ?? "",
        "[sysntpd]",
        results[safe: 3]?.payload?.prettyPrinted ?? "",
        "[system uci]",
        results[safe: 4]?.payload?.prettyPrinted ?? "",
        "[luci uci]",
        results[safe: 5]?.payload?.prettyPrinted ?? ""
    ].joined(separator: "\n")
}

private func parseSystemSettingsState(_ results: [UbusResult]) -> SystemSettingsState {
    let info = results[safe: 0]?.payload?.objectValue ?? [:]
    let systemSections = uciSections(results[safe: 4]?.payload)
    let luciSections = uciSections(results[safe: 5]?.payload)
    let luciValues = results[safe: 5]?.payload?.objectValue?["values"]?.objectValue ?? results[safe: 5]?.payload?.objectValue ?? [:]
    let system = firstUciSection(systemSections, type: "system") ?? systemSections["@system[0]"] ?? [:]
    let ntp = firstUciSection(systemSections, type: "timeserver") ?? systemSections["ntp"] ?? systemSections["@timeserver[0]"] ?? [:]
    let luciMain = luciSections["main"] ?? firstUciSection(luciSections, type: "core") ?? [:]
    let timezones = results[safe: 2]?.payload?.objectValue ?? [:]
    let localTime = unixTimeValue(results[safe: 1]?.payload) ?? unixTimeValue(info["localtime"])
    let ntpServers = jsonText(ntp["server"]).replacingOccurrences(of: ", ", with: "\n")
    let generalValues: [String: String] = [
        "localtime": localTime.map(String.init) ?? "",
        "hostname": jsonText(system["hostname"]),
        "description": jsonText(system["description"]),
        "notes": jsonText(system["notes"]),
        "zonename": jsonText(system["zonename"]).ifBlank("UTC"),
        "clock_timestyle": boolOption(system["clock_timestyle"]) ? "1" : "0",
        "clock_hourcycle": jsonText(system["clock_hourcycle"]).ifBlank("default")
    ]
    let loggingValues: [String: String] = [
        "log_size": jsonText(system["log_size"]),
        "log_ip": jsonText(system["log_ip"]),
        "log_port": jsonText(system["log_port"]),
        "log_proto": normalizedSystemLogProtocol(jsonText(system["log_proto"])),
        "log_file": jsonText(system["log_file"]),
        "conloglevel": normalizedSystemLogOutputLevel(jsonText(system["conloglevel"])),
        "cronloglevel": normalizedSystemCronLogLevel(jsonText(system["cronloglevel"]))
    ]
    let timeValues: [String: String] = [
        "enabled": boolOption(ntp["enabled"], defaultValue: true) ? "1" : "0",
        "enable_server": boolOption(ntp["enable_server"]) ? "1" : "0",
        "use_dhcp": boolOption(ntp["use_dhcp"], defaultValue: true) ? "1" : "0",
        "server": ntpServers
    ]
    let languageValues: [String: String] = [
        "lang": jsonText(luciMain["lang"]).ifBlank("auto"),
        "mediaurlbase": jsonText(luciMain["mediaurlbase"]),
        "tablefilters": boolOption(luciMain["tablefilters"]) ? "1" : "0"
    ]
    var languageOptions = ["auto": "auto", "en": "English"]
    if let languages = luciValues["languages"]?.objectValue {
        for (key, value) in languages where !key.hasPrefix(".") {
            languageOptions[key] = jsonText(value).ifBlank(key)
        }
    }
    var themeOptions: [String: String] = [:]
    if let themes = luciValues["themes"]?.objectValue {
        for (key, value) in themes where !key.hasPrefix(".") {
            let themePath = jsonText(value)
            if !themePath.isEmpty {
                themeOptions[themePath] = key
            }
        }
    }
    let timezoneValues = timezones.reduce(into: [String: String]()) { result, item in
        if let text = item.value.stringValue {
            result[item.key] = text
        } else if let object = item.value.objectValue {
            result[item.key] = jsonText(object["tzstring"] ?? object["timezone"] ?? object["value"])
        }
    }

    return SystemSettingsState(
        generalRows: [
            InfoRow(label: "Local Time", value: formatUnixTime(localTime)),
            InfoRow(label: "Hostname", value: jsonText(system["hostname"])),
            InfoRow(label: "Description", value: jsonText(system["description"])),
            InfoRow(label: "Notes", value: jsonText(system["notes"])),
            InfoRow(label: "Timezone", value: jsonText(system["zonename"]).ifBlank("UTC")),
            InfoRow(label: "Time Format", value: jsonText(system["clock_hourcycle"]).ifBlank("Default"))
        ],
        loggingRows: [
            InfoRow(label: "System log buffer size", value: jsonText(system["log_size"]).ifBlank("128")),
            InfoRow(label: "External system log server", value: jsonText(system["log_ip"])),
            InfoRow(label: "External system log server port", value: jsonText(system["log_port"]).ifBlank("514")),
            InfoRow(label: "External system log server protocol", value: jsonText(system["log_proto"]).ifBlank("udp")),
            InfoRow(label: "Write system log to file", value: jsonText(system["log_file"])),
            InfoRow(label: "Log output level", value: jsonText(system["conloglevel"])),
            InfoRow(label: "Cron Log Level", value: jsonText(system["cronloglevel"]).ifBlank("7"))
        ],
        timeRows: [
            InfoRow(label: "Enable NTP client", value: enabledText(ntp["enabled"]).ifBlank("Enabled")),
            InfoRow(label: "Provide NTP server", value: enabledText(ntp["enable_server"]).ifBlank("Disabled")),
            InfoRow(label: "Use DHCP advertised servers", value: enabledText(ntp["use_dhcp"]).ifBlank("Enabled")),
            InfoRow(label: "NTP server candidates", value: jsonText(ntp["server"]))
        ],
        languageRows: [
            InfoRow(label: "Language", value: jsonText(luciMain["lang"]).ifBlank("auto")),
            InfoRow(label: "Design", value: jsonText(luciMain["mediaurlbase"])),
            InfoRow(label: "Table Filters", value: enabledText(luciMain["tablefilters"]).ifBlank("Disabled"))
        ],
        generalValues: generalValues,
        loggingValues: loggingValues,
        timeValues: timeValues,
        languageValues: languageValues,
        languageOptions: languageOptions,
        themeOptions: themeOptions,
        timezoneNames: ["UTC"] + timezones.keys.filter { $0 != "UTC" }.sorted(),
        timezoneValues: timezoneValues,
        ntpServers: ntpServers,
        rawText: systemSettingsText(results)
    )
}

private func uciSections(_ payload: JSONValue?) -> [String: [String: JSONValue]] {
    let values = payload?.objectValue?["values"]?.objectValue ?? payload?.objectValue ?? [:]
    var sections: [String: [String: JSONValue]] = [:]
    for (key, value) in values {
        if let object = value.objectValue {
            sections[key] = object
        }
    }
    return sections
}

private func firstUciSection(_ sections: [String: [String: JSONValue]], type: String) -> [String: JSONValue]? {
    sections.sorted { $0.key < $1.key }.first {
        jsonText($0.value[".type"] ?? $0.value["type"]) == type
    }?.value
}

private func firstUciSectionName(_ sections: [String: [String: JSONValue]], type: String, fallback: String) -> String {
    sections.sorted { $0.key < $1.key }.first {
        jsonText($0.value[".type"] ?? $0.value["type"]) == type
    }?.key ?? fallback
}

private func passwordRows(shadowHash: String, rpcdPayload: JSONValue?) -> [InfoRow] {
    let trimmed = shadowHash.trimmingCharacters(in: .whitespacesAndNewlines)
    let rpcd = uciSections(rpcdPayload)
    let logins = rpcd.values.compactMap { section -> String? in
        guard jsonText(section[".type"] ?? section["type"]) == "login" else { return nil }
        return jsonText(section["username"])
    }.filter { !$0.isEmpty }.sorted()
    return [
        InfoRow(label: "Router password", value: trimmed.isEmpty || trimmed == "!" || trimmed == "*" ? "Not set" : "Set"),
        InfoRow(label: "rpcd users", value: logins.joined(separator: ", ").ifBlank("none"))
    ]
}

private func passwordPolicyConfig(_ payload: JSONValue?) -> (values: [String: String], rows: [InfoRow]) {
    let sections = uciSections(payload)
    let policy = sections["policy"] ?? firstUciSection(sections, type: "policy") ?? [:]
    let values: [String: String] = [
        "enabled": boolOption(policy["enabled"]) ? "1" : "0",
        "pw_length": jsonText(policy["pw_length"]),
        "digits": boolOption(policy["digits"]) ? "1" : "0",
        "uc_lc": boolOption(policy["uc_lc"]) ? "1" : "0",
        "special_characters": boolOption(policy["special_characters"]) ? "1" : "0"
    ]
    let rows = [
        InfoRow(label: "Enabled", value: enabledText(policy["enabled"]).ifBlank("Disabled")),
        InfoRow(label: "Minimum length", value: jsonText(policy["pw_length"]).ifBlank("Not required")),
        InfoRow(label: "Require digits", value: enabledText(policy["digits"]).ifBlank("Disabled")),
        InfoRow(label: "Require upper/lower case", value: enabledText(policy["uc_lc"]).ifBlank("Disabled")),
        InfoRow(label: "Require special characters", value: enabledText(policy["special_characters"]).ifBlank("Disabled"))
    ]
    return (values, rows)
}

private func sshConfig(_ payload: JSONValue?) -> (sectionName: String, values: [String: String], rows: [InfoRow], instances: [SshAccessInstance]) {
    let sections = uciSections(payload)
    let name = firstUciSectionName(sections, type: "dropbear", fallback: "@dropbear[0]")
    let ssh = sections[name] ?? firstUciSection(sections, type: "dropbear") ?? [:]
    let values: [String: String] = [
        "enable": boolOption(ssh["enable"], defaultValue: true) ? "1" : "0",
        "Interface": jsonText(ssh["Interface"]),
        "DirectInterface": jsonText(ssh["DirectInterface"]),
        "Port": jsonText(ssh["Port"]).ifBlank("22"),
        "PasswordAuth": boolOption(ssh["PasswordAuth"], defaultValue: true) ? "1" : "0",
        "RootPasswordAuth": boolOption(ssh["RootPasswordAuth"], defaultValue: true) ? "1" : "0",
        "GatewayPorts": boolOption(ssh["GatewayPorts"]) ? "1" : "0"
    ]
    let rows = [
        InfoRow(label: "Section", value: name),
        InfoRow(label: "Enable Instance", value: enabledText(ssh["enable"]).ifBlank("Enabled")),
        InfoRow(label: "Interface", value: jsonText(ssh["Interface"] ?? ssh["DirectInterface"]).ifBlank("All")),
        InfoRow(label: "Port", value: jsonText(ssh["Port"]).ifBlank("22")),
        InfoRow(label: "Password authentication", value: onOffText(ssh["PasswordAuth"], defaultOn: true)),
        InfoRow(label: "Root password authentication", value: onOffText(ssh["RootPasswordAuth"], defaultOn: true)),
        InfoRow(label: "Gateway Ports", value: onOffText(ssh["GatewayPorts"], defaultOn: false))
    ]
    let instances = sections
        .sorted { $0.key < $1.key }
        .filter { jsonText($0.value[".type"] ?? $0.value["type"]) == "dropbear" }
        .enumerated()
        .map { index, item in
            sshAccessInstance(sectionName: item.key, section: item.value, index: index)
        }
    return (name, values, rows, instances.ifEmpty([sshAccessInstance(sectionName: name, section: ssh, index: 0)]))
}

private func sshRows(_ payload: JSONValue?) -> [InfoRow] {
    sshConfig(payload).rows
}

private func sshAccessInstance(sectionName: String, section: [String: JSONValue], index: Int) -> SshAccessInstance {
    let directInterface = jsonText(section["DirectInterface"])
    let interfaceName = jsonText(section["Interface"])
    return SshAccessInstance(
        sectionName: sectionName,
        title: "Dropbear Instance \(index + 1)",
        enabled: boolOption(section["enable"], defaultValue: true),
        bindToInterface: boolOption(section["_direct"], defaultValue: !directInterface.isEmpty),
        interfaceName: interfaceName,
        directInterfaceName: directInterface,
        port: jsonText(section["Port"]).ifBlank("22"),
        passwordAuthentication: boolOption(section["PasswordAuth"], defaultValue: true),
        rootPasswordAuthentication: boolOption(section["RootPasswordAuth"], defaultValue: true),
        gatewayPorts: boolOption(section["GatewayPorts"], defaultValue: false)
    )
}

private func sshInterfaceOptions(_ payload: JSONValue?) -> [String] {
    networkConfigValues(payload)
        .compactMap { name, value -> String? in
            guard let object = value.objectValue else { return nil }
            let type = jsonText(object[".type"] ?? object["type"])
            return type == "interface" ? name : nil
        }
        .sorted()
}

private func sshInstanceUciCommands(_ instance: SshAccessInstance, sectionExpression: String) -> [String] {
    let activeInterface = instance.bindToInterface ? instance.directInterfaceName : instance.interfaceName
    func optionPath(_ option: String) -> String {
        "\"dropbear.\(sectionExpression).\(option)\""
    }
    var commands = [
        "uci -q set \(optionPath("enable"))=\(shellQuote(instance.enabled ? "1" : "0"))",
        "uci -q set \(optionPath("_direct"))=\(shellQuote(instance.bindToInterface ? "1" : "0"))",
        "uci -q set \(optionPath("Port"))=\(shellQuote(instance.port.trimmingCharacters(in: .whitespacesAndNewlines).ifBlank("22")))",
        "uci -q set \(optionPath("PasswordAuth"))=\(shellQuote(instance.passwordAuthentication ? "on" : "off"))",
        "uci -q set \(optionPath("RootPasswordAuth"))=\(shellQuote(instance.rootPasswordAuthentication ? "on" : "off"))",
        "uci -q set \(optionPath("GatewayPorts"))=\(shellQuote(instance.gatewayPorts ? "on" : "off"))"
    ]
    if instance.bindToInterface {
        commands.append("uci -q delete \(optionPath("Interface")) >/dev/null 2>&1 || true")
        if activeInterface.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            commands.append("uci -q delete \(optionPath("DirectInterface")) >/dev/null 2>&1 || true")
        } else {
            commands.append("uci -q set \(optionPath("DirectInterface"))=\(shellQuote(activeInterface.trimmingCharacters(in: .whitespacesAndNewlines)))")
        }
    } else {
        commands.append("uci -q delete \(optionPath("DirectInterface")) >/dev/null 2>&1 || true")
        if activeInterface.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            commands.append("uci -q delete \(optionPath("Interface")) >/dev/null 2>&1 || true")
        } else {
            commands.append("uci -q set \(optionPath("Interface"))=\(shellQuote(activeInterface.trimmingCharacters(in: .whitespacesAndNewlines)))")
        }
    }
    return commands
}

private func httpConfig(_ payload: JSONValue?) -> (values: [String: String], rows: [InfoRow]) {
    let sections = uciSections(payload)
    let main = sections["main"] ?? firstUciSection(sections, type: "uhttpd") ?? [:]
    let values = ["redirect_https": boolOption(main["redirect_https"]) ? "1" : "0"]
    let rows = [InfoRow(label: "Redirect to HTTPS", value: enabledText(main["redirect_https"]).ifBlank("Disabled"))]
    return (values, rows)
}

private func httpRows(_ payload: JSONValue?) -> [InfoRow] {
    httpConfig(payload).rows
}

private func onOffText(_ value: JSONValue?, defaultOn: Bool) -> String {
    guard let text = value?.stringValue?.lowercased(), !text.isEmpty else {
        return defaultOn ? "Enabled" : "Disabled"
    }
    return ["1", "true", "yes", "on", "enabled"].contains(text) ? "Enabled" : "Disabled"
}

private func repoKeysListCommand() -> String {
    #"""
    keydir='';
    if [ -d /etc/apk/keys ]; then keydir=/etc/apk/keys; elif [ -d /etc/opkg/keys ]; then keydir=/etc/opkg/keys; fi;
    printf '__OPMGR_KEYDIR__:%s\n' "$keydir";
    [ -n "$keydir" ] || exit 0;
    for f in "$keydir"/*; do
      [ -f "$f" ] || continue;
      printf '__OPMGR_KEY__:%s\n' "$(basename "$f")";
      cat "$f";
      printf '\n__OPMGR_KEY_END__\n';
    done
    """#
}

private func parseRepoKeys(_ text: String) -> (directory: String, keys: [RepoKeyItem]) {
    var directory = ""
    var filename = ""
    var buffer: [String] = []
    var keys: [RepoKeyItem] = []

    func flush() {
        guard !filename.isEmpty else { return }
        let key = buffer.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        keys.append(RepoKeyItem(filename: filename, directory: directory, key: key, protected: isProtectedRepoKey(filename)))
        filename = ""
        buffer.removeAll()
    }

    for line in text.components(separatedBy: .newlines) {
        if line.hasPrefix("__OPMGR_KEYDIR__:") {
            directory = String(line.dropFirst("__OPMGR_KEYDIR__:".count))
        } else if line.hasPrefix("__OPMGR_KEY__:") {
            flush()
            filename = String(line.dropFirst("__OPMGR_KEY__:".count))
        } else if line == "__OPMGR_KEY_END__" {
            flush()
        } else if !filename.isEmpty {
            buffer.append(line)
        }
    }
    flush()
    return (directory, keys.sorted { $0.filename < $1.filename })
}

private func normalizeRepoKey(_ text: String) -> String {
    text.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func isProtectedRepoKey(_ filename: String) -> Bool {
    let lower = filename.lowercased()
    return lower == "d310c6f2833e97f7"
        || lower == "openwrt-snapshots.pem"
        || lower.hasPrefix("openwrt-snapshots")
        || lower.range(of: #"^openwrt-[0-9]+\.[0-9]+"#, options: .regularExpression) != nil
}

private func parseLuciPlugins(_ payload: JSONValue?) -> (rows: [InfoRow], items: [LuciPluginItem]) {
    let sections = uciSections(payload)
    let global = sections["global"] ?? [:]
    let pluginSections = sections
        .filter { key, section in
            key != "global" && jsonText(section[".type"] ?? section["type"]) != "global"
        }
        .map { name, section in
            let title = jsonText(section["name"]).ifBlank(name)
            let type = jsonText(section[".type"] ?? section["type"]).ifBlank("plugin")
            let enabled = boolOption(section["enabled"])
            let summary = section
                .filter { !$0.key.hasPrefix(".") && $0.key != "name" && $0.key != "enabled" }
                .map { "\($0.key)=\(jsonText($0.value))" }
                .sorted()
                .joined(separator: ", ")
            return LuciPluginItem(sectionName: name, title: title, type: type, enabled: enabled, summary: summary.ifBlank(enabled ? "Enabled" : "Disabled"))
        }
        .sorted { $0.title < $1.title }
    let rows = [
        InfoRow(label: "Global enabled", value: enabledText(global["enabled"]).ifBlank("Disabled")),
        InfoRow(label: "Configured plugins", value: String(pluginSections.count))
    ]
    return (rows, pluginSections)
}

private func zafiroConfigSections(from payload: [String: JSONValue]?) -> [ZafiroConfigSection] {
    let values = payload?["values"]?.objectValue ?? payload ?? [:]
    return values.map { name, value in
        let object = value.objectValue ?? [:]
        let type = object[".type"]?.stringValue ?? object["type"]?.stringValue ?? "section"
        let rows = object
            .filter { !$0.key.hasPrefix(".") || $0.key == ".name" }
            .sorted { $0.key < $1.key }
            .map { InfoRow(label: $0.key, value: $0.value.stringValue ?? $0.value.prettyPrinted) }
        return ZafiroConfigSection(name: name, type: type, rows: rows)
    }.sorted { lhs, rhs in
        if lhs.type == rhs.type { return lhs.name < rhs.name }
        return lhs.type < rhs.type
    }
}

private func loadZafiroComponentVersions(client: OpenWrtClient, sessionId: String, configName: String) async -> [String: String] {
    let html = await client.getLuciText(sessionId: sessionId, path: "admin/services/\(configName)/app_update", timeoutSeconds: 20)
    let componentLabels = [
        ("passwall", "Passwall"),
        ("geoview", "Geoview"),
        ("chinadns-ng", "ChinaDNS-NG"),
        ("xray", "Xray"),
        ("sing-box", "Sing-Box"),
        ("hysteria", "Hysteria")
    ]
    return componentLabels.reduce(into: [:]) { result, item in
        if let version = zafiroComponentVersion(from: html, label: item.1), !version.isEmpty, version != "Null" {
            result[item.0] = version
        }
    }
}

private func zafiroComponentVersion(from html: String, label: String) -> String? {
    let pattern = #"<label[^>]*>\s*"# + NSRegularExpression.escapedPattern(for: label) + #"\s*(?:<[^>]+>\s*)*(?:Version|版本)\s*(?:<[^>]+>\s*)*</label>[\s\S]*?<span>\s*【\s*([^】]+?)\s*】\s*</span>"#
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
          let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
          let range = Range(match.range(at: 1), in: html) else {
        return nil
    }
    return String(html[range]).trimmingCharacters(in: .whitespacesAndNewlines)
}

private func zafiroRuleListPath(_ key: String) -> String? {
    switch key {
    case "direct_host": return "/usr/share/passwall/rules/direct_host"
    case "direct_ip": return "/usr/share/passwall/rules/direct_ip"
    case "proxy_host": return "/usr/share/passwall/rules/proxy_host"
    case "proxy_ip": return "/usr/share/passwall/rules/proxy_ip"
    case "block_host": return "/usr/share/passwall/rules/block_host"
    case "block_ip": return "/usr/share/passwall/rules/block_ip"
    case "lanlist_ipv4": return "/usr/share/passwall/rules/lanlist_ipv4"
    case "lanlist_ipv6": return "/usr/share/passwall/rules/lanlist_ipv6"
    case "route_hosts": return "/etc/hosts"
    default: return nil
    }
}

private func zafiroReadonlyRuleType(_ key: String) -> String? {
    switch key {
    case "gfwlist": return "gfw"
    case "chnlist": return "chn"
    case "chnroute": return "chnroute"
    default: return nil
    }
}

private func updateZafiroSectionRows(_ sections: [ZafiroConfigSection], sectionName: String, option: String, value: String) -> [ZafiroConfigSection] {
    sections.map { section in
        guard zafiroSection(section, matches: sectionName) else { return section }
        let rows: [InfoRow]
        if section.rows.contains(where: { $0.label == option }) {
            rows = section.rows.map { row in
                row.label == option ? InfoRow(label: row.label, value: value) : row
            }
        } else {
            rows = section.rows + [InfoRow(label: option, value: value)]
        }
        return ZafiroConfigSection(name: section.name, type: section.type, rows: rows)
    }
}

private func zafiroSection(_ section: ZafiroConfigSection, matches sectionName: String) -> Bool {
    if section.name == sectionName { return true }
    let normalized = sectionName
        .replacingOccurrences(of: "@", with: "")
        .split(separator: "[", maxSplits: 1)
        .first
        .map(String.init) ?? ""
    return !normalized.isEmpty && section.type.localizedCaseInsensitiveCompare(normalized) == .orderedSame
}

private func defaultZafiroSocksPort(from sections: [ZafiroConfigSection]) -> String {
    let usedPorts = Set(sections
        .filter { $0.type.localizedCaseInsensitiveCompare("socks") == .orderedSame }
        .compactMap { section in section.rows.first { $0.label == "port" }?.value })
    var port = 1081
    while usedPorts.contains(String(port)) {
        port += 1
    }
    return String(port)
}

private func parseZafiroNodes(from sections: [ZafiroConfigSection]) -> [ZafiroNode] {
    sections.filter { section in
        section.type.localizedCaseInsensitiveCompare("nodes") == .orderedSame
            || section.type.localizedCaseInsensitiveCompare("node") == .orderedSame
            || section.rows.contains { $0.label == "protocol" && !rowValueIsPlaceholder($0.value) }
    }
        .map { section in
            let dict = Dictionary(uniqueKeysWithValues: section.rows.map { ($0.label, $0.value) })
            return zafiroNode(id: section.name, values: dict)
        }
}

private func loadZafiroNodes(
    client: OpenWrtClient,
    sessionId: String,
    configName: String,
    sections: [ZafiroConfigSection]
) async -> ZafiroNodeLoadResult {
    var attempts: [String] = []
    let paths = [
        "get_node",
        "node_list",
        "nodes",
        "node",
        "client_node",
        "server_node",
        "basic",
        "index"
    ]
    for name in uniqueOrdered([configName, "passwall", "passwall2"]) {
        for path in paths {
            let luciPath = "admin/services/\(name)/\(path)"
            let text = await client.getLuciText(sessionId: sessionId, path: luciPath, timeoutSeconds: 15)
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            let nodes = parseZafiroNodesFromLuciText(text)
            let payload = parseZafiroJSONPayload(trimmed)
            let summary = zafiroNodeAttemptSummary(path: luciPath, text: trimmed, nodes: nodes)
            attempts.append(summary)
            if !nodes.isEmpty {
                let enriched = await enrichZafiroNodes(
                    nodes,
                    client: client,
                    sessionId: sessionId,
                    configNames: uniqueOrdered([name, configName, "passwall", "passwall2"]),
                    sections: sections,
                    attempts: &attempts
                )
                return ZafiroNodeLoadResult(nodes: enriched, source: luciPath, payload: payload ?? .string(trimmed), attempts: attempts)
            }
        }
    }

    let sectionNodes = await enrichZafiroNodes(
        parseZafiroNodes(from: sections),
        client: client,
        sessionId: sessionId,
        configNames: uniqueOrdered([configName, "passwall", "passwall2"]),
        sections: sections,
        attempts: &attempts
    )
    if !sectionNodes.isEmpty {
        attempts.append("uci: \(sectionNodes.count) nodes from UCI config fallback")
    }
    return ZafiroNodeLoadResult(
        nodes: sectionNodes,
        source: sectionNodes.isEmpty ? "none" : "uci",
        payload: nil,
        attempts: attempts
    )
}

private func parseZafiroJSONPayload(_ text: String) -> JSONValue? {
    guard text.hasPrefix("{") || text.hasPrefix("[") else { return nil }
    return parseJSONObject(text).map(JSONValue.object) ?? parseJSONArray(text).map(JSONValue.array)
}

private func enrichZafiroNodes(
    _ nodes: [ZafiroNode],
    client: OpenWrtClient,
    sessionId: String,
    configNames: [String],
    sections: [ZafiroConfigSection],
    attempts: inout [String]
) async -> [ZafiroNode] {
    guard !nodes.isEmpty else { return nodes }
    let sectionByID = Dictionary(uniqueKeysWithValues: sections.map { ($0.name, $0) })
    var enriched = nodes.map { node -> ZafiroNode in
        guard let section = sectionByID[node.id],
              section.type.localizedCaseInsensitiveCompare("nodes") == .orderedSame
                || section.type.localizedCaseInsensitiveCompare("node") == .orderedSame else {
            return node
        }
        let values = Dictionary(uniqueKeysWithValues: section.rows.map { ($0.label, $0.value) })
        return mergeZafiroNode(node, with: zafiroNode(id: section.name, values: values))
    }

    var detailHits = 0
    for index in enriched.indices where zafiroNodeNeedsDetail(enriched[index]) {
        let id = enriched[index].id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty else { continue }
        for name in configNames {
            let path = "admin/services/\(name)/get_node"
            guard let payload = await client.getLuciJSON(sessionId: sessionId, path: path, params: ["id": id], timeoutSeconds: 10) else {
                continue
            }
            let detailNodes = parseZafiroNodesFromPayload(payload)
            attempts.append("\(path)?id=\(id): parsed \(detailNodes.count) detail nodes")
            guard let detail = detailNodes.first else { continue }
            enriched[index] = mergeZafiroNode(enriched[index], with: detail)
            detailHits += 1
            break
        }
    }
    if detailHits > 0 {
        attempts.append("node detail enrichment: \(detailHits) nodes updated by get_node?id=...")
    }
    return zafiroDeduplicatedNodes(enriched)
}

private func zafiroNodeNeedsDetail(_ node: ZafiroNode) -> Bool {
    rowValueIsPlaceholder(node.protocolName) || rowValueIsPlaceholder(node.address) || rowValueIsPlaceholder(node.port)
}

private func mergeZafiroNode(_ base: ZafiroNode, with detail: ZafiroNode) -> ZafiroNode {
    let mergedRows = mergeInfoRows(base.remarks, detail.remarks)
    return zafiroNodeNormalized(ZafiroNode(
        id: rowValueIsPlaceholder(base.id) ? detail.id : base.id,
        label: rowValueIsPlaceholder(base.label) ? detail.label : base.label,
        protocolName: rowValueIsPlaceholder(base.protocolName) ? detail.protocolName : base.protocolName,
        address: rowValueIsPlaceholder(base.address) ? detail.address : base.address,
        port: rowValueIsPlaceholder(base.port) ? detail.port : base.port,
        enabled: base.enabled && detail.enabled,
        selected: base.selected || detail.selected,
        remarks: mergedRows
    ))
}

private func mergeInfoRows(_ base: [InfoRow], _ detail: [InfoRow]) -> [InfoRow] {
    var rows = base
    var indexes = Dictionary(uniqueKeysWithValues: rows.enumerated().map { ($0.element.label, $0.offset) })
    for row in detail {
        if let index = indexes[row.label] {
            if rowValueIsPlaceholder(rows[index].value), !rowValueIsPlaceholder(row.value) {
                rows[index] = row
            }
        } else {
            indexes[row.label] = rows.count
            rows.append(row)
        }
    }
    return rows
}

private func rowValueIsPlaceholder(_ value: String) -> Bool {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty || trimmed == "-" || trimmed == "---" || trimmed.localizedCaseInsensitiveCompare("unknown") == .orderedSame
}

private func zafiroNodeAttemptSummary(path: String, text: String, nodes: [ZafiroNode]) -> String {
    if text.isEmpty {
        return "\(path): empty response"
    }
    let type: String
    if text.hasPrefix("{") || text.hasPrefix("[") {
        type = "JSON"
    } else if text.localizedCaseInsensitiveContains("<html") || text.localizedCaseInsensitiveContains("<table") {
        type = "HTML"
    } else {
        type = "text"
    }
    return "\(path): \(type), \(text.count) chars, parsed \(nodes.count) nodes, body=\(text.zafiroDiagnosticSnippet)"
}

private func zafiroNodeDiagnosticSummary(_ node: ZafiroNode) -> String {
    let keys = node.remarks.map(\.label).prefix(12).joined(separator: ",")
    return "\(node.id): \(node.label) | \(node.protocolName) | \(node.address):\(node.port) | keys=\(keys)"
}

private func parseZafiroNodesFromPayload(_ payload: JSONValue?) -> [ZafiroNode] {
    let candidates: [JSONValue]
    if let array = payload?.arrayValue {
        candidates = array
    } else if let object = payload?.objectValue {
        if zafiroLooksLikeNodeObject(object) {
            candidates = [.object(object)]
        } else if let nodes = object["nodes"]?.arrayValue {
            candidates = nodes
        } else if let data = object["data"]?.arrayValue {
            candidates = data
        } else if let result = object["result"]?.arrayValue {
            candidates = result
        } else if let data = object["data"]?.objectValue {
            if zafiroLooksLikeNodeObject(data) {
                candidates = [.object(data)]
            } else {
                candidates = zafiroNodeCandidates(from: data)
            }
        } else if let result = object["result"]?.objectValue {
            if zafiroLooksLikeNodeObject(result) {
                candidates = [.object(result)]
            } else {
                candidates = zafiroNodeCandidates(from: result)
            }
        } else {
            candidates = zafiroNodeCandidates(from: object)
        }
    } else {
        candidates = []
    }

    return candidates.compactMap { value in
        guard let object = value.objectValue else { return nil }
        guard zafiroLooksLikeNodeObject(object) else { return nil }
        let id = zafiroJSONText(object[".name"] ?? object["id"] ?? object["section"] ?? object["name"] ?? object["uuid"]).ifBlank(UUID().uuidString)
        let label = zafiroJSONText(object["remarks"] ?? object["remark"] ?? object["label"] ?? object["alias"] ?? object["ps"]).ifBlank(id)
        let protocolName = zafiroNodeProtocolText(object).ifBlank("-")
        let address = zafiroJSONText(object["full_address"] ?? object["address"] ?? object["server"] ?? object["host"] ?? object["server_address"] ?? object["hostname"]).ifBlank("-")
        let port = zafiroJSONText(object["port"] ?? object["server_port"] ?? object["hysteria_hop"] ?? object["hysteria2_hop"] ?? object["listen_port"]).ifBlank("-")
        let rows = object.sorted { $0.key < $1.key }.map { InfoRow(label: $0.key, value: $0.value.stringValue ?? $0.value.prettyPrinted) }
        return zafiroNodeNormalized(ZafiroNode(
            id: id,
            label: label,
            protocolName: protocolName,
            address: address,
            port: port,
            enabled: object["enabled"]?.boolValue ?? object["enabled"]?.intValue.map { $0 != 0 } ?? true,
            selected: object["selected"]?.boolValue ?? object["use"]?.boolValue ?? false,
            remarks: rows
        ))
    }
}

private func zafiroNodeCandidates(from object: [String: JSONValue]) -> [JSONValue] {
    object.compactMap { key, value in
        guard var node = value.objectValue else { return nil }
        node["id"] = node["id"] ?? .string(key)
        node["section"] = node["section"] ?? .string(key)
        return .object(node)
    }
}

private func zafiroLooksLikeNodeObject(_ object: [String: JSONValue]) -> Bool {
    let sectionType = jsonText(object[".type"] ?? object["section_type"]).lowercased()
    if sectionType == "nodes" || jsonText(object["node_type"]).lowercased() == "normal" {
        return true
    }
    if !sectionType.isEmpty,
       !["node", "nodes", "normal"].contains(sectionType),
       object[".type"] != nil || object["section_type"] != nil {
        return false
    }
    return [
        "remarks", "remark", "protocol", "address", "server", "server_address",
        "hostname", "port", "server_port", "hysteria_hop", "hysteria2_hop",
        "listen_port", "uuid", "password", "method", "encryption", "transport",
        "tls", "security", "flow", "alter_id", "peer", "public_key", "private_key"
    ].contains { key in
        object[key] != nil
    }
}

private func zafiroJSONText(_ value: JSONValue?) -> String {
    jsonText(value).trimmingCharacters(in: .whitespacesAndNewlines)
}

private func zafiroNodeProtocolText(_ object: [String: JSONValue]) -> String {
    let protocolName = zafiroJSONText(object["protocol"])
    let type = zafiroJSONText(object["type"])
    let nodeType = zafiroJSONText(object["node_type"])
    let transport = zafiroJSONText(object["transport"] ?? object["network"])
    if !type.isEmpty, !protocolName.isEmpty, type.caseInsensitiveCompare(protocolName) != .orderedSame {
        return [type, protocolName, transport].filter { !$0.isEmpty }.joined(separator: " ")
    }
    return protocolName.ifBlank(type).ifBlank(nodeType).ifBlank(transport)
}

private func parseZafiroNodesFromLuciText(_ text: String) -> [ZafiroNode] {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return [] }
    if trimmed.hasPrefix("{") || trimmed.hasPrefix("[") {
        let json = parseJSONObject(trimmed).map(JSONValue.object) ?? parseJSONArray(trimmed).map(JSONValue.array)
        let nodes = parseZafiroNodesFromPayload(json)
        if !nodes.isEmpty {
            return nodes
        }
    }
    guard trimmed.localizedCaseInsensitiveContains("<html")
            || trimmed.localizedCaseInsensitiveContains("<table")
            || trimmed.localizedCaseInsensitiveContains("delete_select_nodes")
            || trimmed.localizedCaseInsensitiveContains("copy_node")
            || trimmed.localizedCaseInsensitiveContains("ping_node") else {
        return []
    }
    return parseZafiroNodesFromHTML(trimmed)
}

private func parseZafiroNodesFromHTML(_ html: String) -> [ZafiroNode] {
    let rows = htmlTableRows(html)
    let nodes = rows.compactMap(parseZafiroNodeTableRow)
    if !nodes.isEmpty {
        return zafiroDeduplicatedNodes(nodes)
    }

    let sections = zafiroNodeSectionIds(from: html)
    return zafiroDeduplicatedNodes(sections.map { id in
        let values = zafiroNodeFormValues(sectionId: id, html: html)
        return zafiroNode(id: id, values: values)
    })
}

private func parseZafiroNodeTableRow(_ rowHTML: String) -> ZafiroNode? {
    let sectionId = zafiroNodeSectionIds(from: rowHTML).first
        ?? htmlAttribute("data-index", in: rowHTML)
        ?? htmlAttribute("data-section", in: rowHTML)
        ?? htmlInputValue(named: "ids", in: rowHTML)
    let cells = htmlTableCells(rowHTML)
    let textCells = cells.map { htmlVisibleText($0) }.filter { !$0.isEmpty }
    let normalizedSectionId = sectionId?.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let id = (normalizedSectionId?.isEmpty == false ? normalizedSectionId : nil) ?? zafiroLikelySectionId(from: textCells),
          !id.isEmpty,
          zafiroLooksLikeNodeRow(rowHTML, cells: textCells) else {
        return nil
    }

    var values = zafiroNodeFormValues(sectionId: id, html: rowHTML)
    let label = values["remarks"] ?? values["remark"] ?? textCells.first { !$0.localizedCaseInsensitiveContains(id) } ?? id
    values["remarks"] = values["remarks"] ?? label

    let protocolCandidate = textCells.first { cell in
        zafiroKnownNodeTypes().contains(cell.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
    }
    if values["protocol"] == nil, values["type"] == nil, let protocolCandidate {
        values["protocol"] = protocolCandidate
    }

    if values["address"] == nil, values["server"] == nil {
        let address = textCells.first { $0.range(of: #"^[A-Za-z0-9._:-]+$"#, options: .regularExpression) != nil && !$0.contains("[") && !$0.contains("]") && $0 != id }
        if let address {
            values["address"] = address
        }
    }

    if values["port"] == nil {
        let port = textCells.first { $0.range(of: #"^\d{2,5}$"#, options: .regularExpression) != nil }
        if let port {
            values["port"] = port
        }
    }

    values["enabled"] = values["enabled"] ?? (rowHTML.localizedCaseInsensitiveContains("disabled") ? "0" : "1")
    return zafiroNode(id: id, values: values)
}

private func zafiroNode(id: String, values: [String: String]) -> ZafiroNode {
    let rows = values
        .sorted { $0.key < $1.key }
        .map { InfoRow(label: $0.key, value: $0.value) }
    return zafiroNodeNormalized(ZafiroNode(
        id: id,
        label: (values["remarks"] ?? values["remark"] ?? values["label"] ?? values["alias"] ?? values["ps"] ?? id).ifBlank(id),
        protocolName: ([values["type"], values["protocol"], values["transport"] ?? values["network"]].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")).ifBlank(values["node_type"] ?? "-"),
        address: (values["full_address"] ?? values["address"] ?? values["server"] ?? values["host"] ?? values["server_address"] ?? values["hostname"] ?? "-").ifBlank("-"),
        port: (values["port"] ?? values["server_port"] ?? values["hysteria_hop"] ?? values["hysteria2_hop"] ?? values["listen_port"] ?? "-").ifBlank("-"),
        enabled: values["enabled"] != "0",
        selected: ["1", "true", "yes", "on"].contains((values["selected"] ?? values["use"] ?? "").lowercased()),
        remarks: rows
    ))
}

private func zafiroNodeNormalized(_ node: ZafiroNode) -> ZafiroNode {
    let rowValue = { (keys: [String]) -> String in
        keys.compactMap { key in
            node.remarks.first { $0.label.localizedCaseInsensitiveCompare(key) == .orderedSame }?.value
        }
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .first { !rowValueIsPlaceholder($0) } ?? ""
    }

    let textCandidates = [
        node.label,
        rowValue(["remarks", "remark", "node_remarks", "label", "alias", "ps"]),
        node.remarks.map { $0.value }.joined(separator: " ")
    ]
    let parsed = textCandidates.compactMap(zafiroNodeDetailsFromRemarkText).first

    let protocolName = zafiroFirstNodeValue([
        node.protocolName,
        rowValue(["type", "protocol", "node_type", "transport", "network"]),
        parsed?.protocolName ?? ""
    ], fallback: "-")
    let address = zafiroFirstNodeValue([
        node.address,
        rowValue(["full_address", "address", "server", "host", "server_address", "hostname"]),
        parsed?.address ?? ""
    ], fallback: "-")
    let port = zafiroFirstNodeValue([
        node.port,
        rowValue(["port", "server_port", "hysteria_hop", "hysteria2_hop", "listen_port"]),
        parsed?.port ?? ""
    ], fallback: "-")

    return ZafiroNode(
        id: node.id,
        label: node.label,
        protocolName: rowValueIsPlaceholder(protocolName) ? "-" : protocolName,
        address: rowValueIsPlaceholder(address) ? "-" : address,
        port: rowValueIsPlaceholder(port) ? "-" : port,
        enabled: node.enabled,
        selected: node.selected,
        remarks: node.remarks
    )
}

private func zafiroFirstNodeValue(_ values: [String], fallback: String) -> String {
    values
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .first { !rowValueIsPlaceholder($0) } ?? fallback
}

private func zafiroNodeDetailsFromRemarkText(_ text: String) -> (protocolName: String, address: String, port: String)? {
    let cleaned = htmlVisibleText(text)
        .replacingOccurrences(of: "\u{00a0}", with: " ")
        .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
    guard !cleaned.isEmpty else { return nil }

    var protocolName = ""
    if let range = cleaned.range(of: #"^([^：:\[]+)[：:]"#, options: .regularExpression) {
        protocolName = String(cleaned[range])
            .replacingOccurrences(of: "：", with: ":")
            .trimmingCharacters(in: CharacterSet(charactersIn: ": "))
        if protocolName.contains(".") || protocolName.range(of: #"\d$"#, options: .regularExpression) != nil {
            protocolName = ""
        }
    }

    let endpointPatterns = [
        #"((?:\[[0-9A-Fa-f:.]+\])|(?:[A-Za-z0-9_.-]+\.[A-Za-z0-9_.-]+)|(?:\d{1,3}(?:\.\d{1,3}){3})):(\d{2,5})"#,
        #"([A-Za-z0-9_.-]{3,}):(\d{2,5})"#
    ]
    for pattern in endpointPatterns {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: cleaned, range: NSRange(cleaned.startIndex..., in: cleaned)),
              let addressRange = Range(match.range(at: 1), in: cleaned),
              let portRange = Range(match.range(at: 2), in: cleaned) else {
            continue
        }
        let address = String(cleaned[addressRange]).trimmingCharacters(in: CharacterSet(charactersIn: "[] "))
        let port = String(cleaned[portRange])
        return (protocolName, address, port)
    }
    return protocolName.isEmpty ? nil : (protocolName, "", "")
}

private func zafiroDeduplicatedNodes(_ nodes: [ZafiroNode]) -> [ZafiroNode] {
    var seen: Set<String> = []
    return nodes.filter { node in
        guard !node.id.isEmpty else { return false }
        return seen.insert(node.id).inserted
    }
}

private func zafiroLooksLikeNodeRow(_ rowHTML: String, cells: [String]) -> Bool {
    let lower = rowHTML.lowercased()
    if lower.contains("copy_node") || lower.contains("delete_select_nodes") || lower.contains("ping_node") || lower.contains("urltest_node") {
        return true
    }
    return cells.contains { zafiroKnownNodeTypes().contains($0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) }
}

private func zafiroKnownNodeTypes() -> Set<String> {
    [
        "ss", "ssr", "socks", "socks5", "trojan", "vmess", "vless", "hysteria", "hysteria2",
        "tuic", "sing-box", "xray", "brook", "naiveproxy", "wireguard", "shadowsocks"
    ]
}

private func zafiroNodeSectionIds(from html: String) -> [String] {
    let patterns = [
        #"[?&](?:section|id|index)=([A-Za-z0-9_.@-]+)"#,
        #"(?:section|id|index)\s*[:=]\s*['"]([A-Za-z0-9_.@-]+)['"]"#,
        #"\b(?:node|nodes|servers)\.([A-Za-z0-9_.@-]+)\."#
    ]
    return uniqueOrdered(patterns.flatMap { pattern in
        regexCaptures(pattern, in: html)
    })
    .filter { !$0.isEmpty && !$0.hasPrefix("@") && !$0.localizedCaseInsensitiveContains("button") }
}

private func zafiroNodeFormValues(sectionId: String, html: String) -> [String: String] {
    let escaped = NSRegularExpression.escapedPattern(for: sectionId)
    let inputPattern = #"<(?:input|select|textarea)\b[^>]*(?:name|id)\s*=\s*['"][^'"]*"# + escaped + #"\.([A-Za-z0-9_:-]+)[^'"]*['"][^>]*?(?:>([\s\S]*?)</(?:select|textarea)>)?"#
    var values: [String: String] = [:]
    guard let regex = try? NSRegularExpression(pattern: inputPattern, options: [.caseInsensitive]) else { return values }
    for match in regex.matches(in: html, range: NSRange(html.startIndex..., in: html)) {
        guard let fullRange = Range(match.range(at: 0), in: html),
              let keyRange = Range(match.range(at: 1), in: html) else {
            continue
        }
        let tag = String(html[fullRange])
        let key = String(html[keyRange])
        let value = htmlAttribute("value", in: tag)
            ?? selectedOptionText(in: tag)
            ?? Range(match.range(at: 2), in: html).map { htmlVisibleText(String(html[$0])) }
            ?? ""
        if !value.isEmpty {
            values[key] = value
        }
    }
    return values
}

private func zafiroLikelySectionId(from cells: [String]) -> String? {
    cells.first { cell in
        cell.range(of: #"^[A-Za-z0-9_-]{3,}$"#, options: .regularExpression) != nil
            && !zafiroKnownNodeTypes().contains(cell.lowercased())
    }
}

private func htmlTableRows(_ html: String) -> [String] {
    regexCaptures(#"(?is)<tr\b[^>]*>(.*?)</tr>"#, in: html)
}

private func htmlTableCells(_ rowHTML: String) -> [String] {
    regexCaptures(#"(?is)<t[dh]\b[^>]*>(.*?)</t[dh]>"#, in: rowHTML)
}

private func htmlInputValue(named name: String, in html: String) -> String? {
    let escaped = NSRegularExpression.escapedPattern(for: name)
    let pattern = #"<input\b(?=[^>]*\bname\s*=\s*['"]"# + escaped + #"['"])[^>]*>"#
    guard let tag = regexCaptures(#"(?is)("# + pattern + #")"#, in: html).first else { return nil }
    return htmlAttribute("value", in: tag)
}

private func htmlAttribute(_ name: String, in html: String) -> String? {
    let pattern = #"\b"# + NSRegularExpression.escapedPattern(for: name) + #"\s*=\s*(['"])(.*?)\1"#
    return regexCaptures(pattern, in: html).first.map(htmlDecoded)
}

private func selectedOptionText(in html: String) -> String? {
    guard let option = regexCaptures(#"(?is)<option\b[^>]*selected[^>]*>(.*?)</option>"#, in: html).first else {
        return nil
    }
    return htmlVisibleText(option)
}

private func htmlVisibleText(_ html: String) -> String {
    htmlDecoded(html)
        .replacingOccurrences(of: #"(?is)<script\b[^>]*>.*?</script>"#, with: " ", options: .regularExpression)
        .replacingOccurrences(of: #"(?is)<style\b[^>]*>.*?</style>"#, with: " ", options: .regularExpression)
        .replacingOccurrences(of: #"(?is)<[^>]+>"#, with: " ", options: .regularExpression)
        .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func regexCaptures(_ pattern: String, in text: String, group: Int = 1) -> [String] {
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return [] }
    return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { match in
        guard match.numberOfRanges > group,
              let range = Range(match.range(at: group), in: text) else {
            return nil
        }
        return String(text[range])
    }
}

private func makeZafiroSummaryRows(configName: String, services: [ServiceItem], sections: [ZafiroConfigSection], nodes: [ZafiroNode]) -> [InfoRow] {
    let globalRows = sections.first { $0.type.localizedCaseInsensitiveCompare("global") == .orderedSame }?.rows ?? []
    let values = Dictionary(uniqueKeysWithValues: globalRows.map { ($0.label, $0.value) })
    let enabledServices = services.filter(\.enabled).count
    let runningServices = services.filter(\.running).count
    let enabled = zafiroEnabledText(values["enabled"])
    let tcpNode = zafiroNodeLabel(values["tcp_node"], nodes: nodes)
    let udpNode = zafiroNodeLabel(values["udp_node"], nodes: nodes)
    let socksPort = values["tcp_node_socks_port"]?.ifBlank("-") ?? "-"

    return [
        InfoRow(label: "Config", value: configName),
        InfoRow(label: "Main switch", value: enabled),
        InfoRow(label: "Services", value: "\(services.count) total, \(runningServices) running, \(enabledServices) enabled"),
        InfoRow(label: "Nodes", value: "\(nodes.count) loaded"),
        InfoRow(label: "TCP node", value: tcpNode),
        InfoRow(label: "UDP node", value: udpNode),
        InfoRow(label: "Socks port", value: socksPort)
    ]
}

private func makeZafiroStatusRows(from payload: JSONValue?) -> [InfoRow] {
    guard let object = payload?.objectValue else {
        return payload.map { [InfoRow(label: "Status", value: $0.stringValue ?? $0.prettyPrinted)] } ?? []
    }

    var rows: [InfoRow] = []
    for key in ["tcp", "udp", "dns", "haproxy", "chinadns", "dns2socks", "xray", "sing-box", "status"] {
        if let value = object[key] {
            rows.append(InfoRow(label: zafiroStatusLabel(key), value: zafiroStatusText(key: key, value: value)))
        }
    }
    if rows.isEmpty {
        rows = object.sorted { $0.key < $1.key }.map { key, value in
            InfoRow(label: zafiroStatusLabel(key), value: value.stringValue ?? value.prettyPrinted)
        }
    }
    return rows
}

private func makeZafiroRuntimeStatusChecks(from payload: JSONValue?) -> [ZafiroStatusCheck] {
    guard let object = payload?.objectValue else {
        return [
            ZafiroStatusCheck(key: "tcp", label: "TCP", value: "Checking", level: "warn"),
            ZafiroStatusCheck(key: "udp", label: "UDP", value: "Checking", level: "warn"),
            ZafiroStatusCheck(key: "dns", label: "DNS", value: "Checking", level: "warn"),
            ZafiroStatusCheck(key: "haproxy", label: "HAPROXY", value: "Checking", level: "warn")
        ]
    }

    let haproxy = object["haproxy_status"]?.stringValue ?? ""
    let haproxyCheck: ZafiroStatusCheck
    switch haproxy {
    case "-1":
        haproxyCheck = ZafiroStatusCheck(key: "haproxy", label: "HAPROXY", value: "Uninstalled", level: "error")
    case "0", "1", "true":
        haproxyCheck = ZafiroStatusCheck(key: "haproxy", label: "HAPROXY", value: "Running", level: "ok")
    default:
        haproxyCheck = ZafiroStatusCheck(key: "haproxy", label: "HAPROXY", value: "Not running", level: "error")
    }

    return [
        runningZafiroStatusCheck(key: "tcp", label: "TCP", running: object["tcp_node_status"]?.boolValue == true),
        runningZafiroStatusCheck(key: "udp", label: "UDP", running: object["udp_node_status"]?.boolValue == true),
        runningZafiroStatusCheck(key: "dns", label: "DNS", running: object["dns_mode_status"]?.boolValue == true),
        haproxyCheck
    ]
}

private func runningZafiroStatusCheck(key: String, label: String, running: Bool) -> ZafiroStatusCheck {
    ZafiroStatusCheck(key: key, label: label, value: running ? "Running" : "Not running", level: running ? "ok" : "error")
}

private func zafiroConnectTargets() -> [(key: String, label: String, url: String)] {
    [
        ("aliyun", "AliCloud Conn.", "https://www.aliyun.com"),
        ("google", "Google Conn.", "https://www.google.com/generate_204"),
        ("github", "GitHub Conn.", "https://github.com"),
        ("youtube", "YouTube Conn.", "https://www.youtube.com")
    ]
}

private func zafiroConnectPlaceholderChecks() -> [ZafiroStatusCheck] {
    zafiroConnectTargets().map {
        ZafiroStatusCheck(key: $0.key, label: $0.label, value: "Tap to check", level: "error")
    }
}

private func makeZafiroConnectStatusCheck(target: (key: String, label: String, url: String), payload: JSONValue?) -> ZafiroStatusCheck {
    let object = payload?.objectValue ?? [:]
    if let useTime = object["use_time"]?.doubleValue {
        return ZafiroStatusCheck(
            key: target.key,
            label: target.label,
            value: String(format: "%.2f ms", useTime),
            level: useTime < 1000 ? "ok" : (useTime < 2000 ? "warn" : "error")
        )
    }
    if object["status"]?.boolValue == true {
        return ZafiroStatusCheck(key: target.key, label: target.label, value: "Running", level: "ok")
    }
    return ZafiroStatusCheck(key: target.key, label: target.label, value: "Problem", level: "error")
}

private func mergeZafiroStatusChecks(runtime: [ZafiroStatusCheck], existing: [ZafiroStatusCheck]) -> [ZafiroStatusCheck] {
    let runtimeKeys = Set(runtime.map(\.key))
    return runtime + existing.filter { !runtimeKeys.contains($0.key) }
}

private func upsertZafiroStatusCheck(_ check: ZafiroStatusCheck, into checks: [ZafiroStatusCheck]) -> [ZafiroStatusCheck] {
    var updated = checks
    if let index = updated.firstIndex(where: { $0.key == check.key }) {
        updated[index] = check
    } else {
        updated.append(check)
    }
    return updated
}

private func makeZafiroCurrentNodeRows(from payload: JSONValue?) -> [InfoRow] {
    guard let object = payload?.objectValue else {
        return payload.map { [InfoRow(label: "Current node", value: $0.stringValue ?? $0.prettyPrinted)] } ?? []
    }

    let data = object["data"]?.objectValue ?? object
    let preferred = ["tcp", "udp", "tcp_node", "udp_node", "tcp_node_remark", "udp_node_remark", "socks", "socks_node"]
    var rows = preferred.compactMap { key -> InfoRow? in
        guard let value = data[key]?.stringValue, !value.isEmpty else { return nil }
        return InfoRow(label: zafiroStatusLabel(key), value: value)
    }
    if rows.isEmpty {
        rows = data.sorted { $0.key < $1.key }.map { key, value in
            InfoRow(label: zafiroStatusLabel(key), value: value.stringValue ?? value.prettyPrinted)
        }
    }
    return rows
}

private func zafiroNodeLabel(_ id: String?, nodes: [ZafiroNode]) -> String {
    guard let id = id?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty else { return "-" }
    if id == "nil" || id == "default" || id == "same" {
        return id
    }
    guard let node = nodes.first(where: { node in
        node.id == id || node.label == id || node.remarks.contains { $0.label == ".name" && $0.value == id }
    }) else { return id }
    return node.label == id ? id : "\(node.label) (\(id))"
}

private func zafiroEnabledText(_ value: String?) -> String {
    guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return "-" }
    return ["1", "true", "yes", "on", "enabled"].contains(value.lowercased()) ? "enabled" : "disabled"
}

private func zafiroStatusText(key: String, value: JSONValue) -> String {
    let text = value.stringValue ?? value.prettyPrinted
    switch text.lowercased() {
    case "true", "yes", "on", "enabled":
        return "running"
    case "false", "no", "off", "disabled":
        return "not running"
    case "1": return "running"
    case "0": return "not running"
    case "-1": return key == "haproxy" ? "not installed" : text
    default: return text
    }
}

private func zafiroStatusLabel(_ key: String) -> String {
    switch key {
    case "tcp": return "TCP"
    case "udp": return "UDP"
    case "dns": return "DNS"
    case "haproxy": return "HAPROXY"
    case "tcp_node": return "TCP node"
    case "udp_node": return "UDP node"
    case "tcp_node_remark": return "TCP remark"
    case "udp_node_remark": return "UDP remark"
    case "socks_node": return "Socks node"
    default:
        return key.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

private func parsePackageList(_ text: String, installed: Bool) -> [SoftwarePackage] {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, !trimmed.hasPrefix("Error running command") else { return [] }
    if trimmed.hasPrefix("[") {
        return parseApkPackageJSON(trimmed, installed: installed)
    }
    if trimmed.contains("\nPackage:") || trimmed.hasPrefix("Package:") {
        return parseOpkgPackageParagraphs(trimmed, installed: installed)
    }
    return []
}

private func isPackageListOutput(_ text: String) -> Bool {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, !trimmed.hasPrefix("Error running command") else { return false }
    return trimmed.hasPrefix("[") || trimmed.hasPrefix("Package:") || trimmed.contains("\nPackage:")
}

private func loadSoftwareSnapshot(client: OpenWrtClient, sessionId: String, timeoutSeconds: Int) async -> SoftwareSnapshot {
    let mounts = await client.callUbus(
        sessionId,
        commands: [UbusCommand(objectName: "luci", method: "getMountPoints")],
        timeoutSeconds: timeoutSeconds
    ).first?.payload
    var availableOutput = await executePackageManagerDirect(
        client: client,
        sessionId: sessionId,
        arguments: ["list-available"],
        timeoutSeconds: timeoutSeconds
    )
    var installedOutput = await executePackageManagerDirect(
        client: client,
        sessionId: sessionId,
        arguments: ["list-installed"],
        timeoutSeconds: timeoutSeconds
    )

    if !isPackageListOutput(availableOutput) {
        availableOutput = await executePackageFallback(
            client: client,
            sessionId: sessionId,
            command: softwareAvailablePackagesCommand(),
            timeoutSeconds: timeoutSeconds
        )
    }

    if !isPackageListOutput(installedOutput) {
        installedOutput = await executePackageFallback(
            client: client,
            sessionId: sessionId,
            command: softwareInstalledPackagesCommand(),
            timeoutSeconds: timeoutSeconds
        )
    }

    return SoftwareSnapshot(mounts: mounts, availableOutput: availableOutput, installedOutput: installedOutput)
}

private func executePackageManagerCall(
    client: OpenWrtClient,
    sessionId: String,
    arguments: [String],
    fallbackCommand: String,
    includeStderr: Bool,
    timeoutSeconds: Int
) async -> String {
    let text = await executePackageManagerDirect(
        client: client,
        sessionId: sessionId,
        arguments: arguments,
        includeStderr: includeStderr,
        timeoutSeconds: timeoutSeconds
    )
    if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return text
    }
    return await executePackageFallback(
        client: client,
        sessionId: sessionId,
        command: fallbackCommand,
        includeStderr: includeStderr,
        timeoutSeconds: timeoutSeconds
    )
}

private func executePackageManagerDirect(
    client: OpenWrtClient,
    sessionId: String,
    arguments: [String],
    includeStderr: Bool = false,
    timeoutSeconds: Int
) async -> String {
    let text = await client.executeCgiExecDirect(
        sessionId: sessionId,
        command: "/usr/libexec/package-manager-call",
        arguments: arguments,
        includeStderr: includeStderr,
        timeoutSeconds: timeoutSeconds
    )
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("Error running command") {
        return ""
    }
    return text
}

private func executePackageFallback(
    client: OpenWrtClient,
    sessionId: String,
    command: String,
    includeStderr: Bool = false,
    timeoutSeconds: Int
) async -> String {
    let result = await client.callUbus(
        sessionId,
        commands: [fileExecCommand("/bin/sh", "-c", command)],
        timeoutSeconds: timeoutSeconds
    ).first
    let text = packageManagerExecText(result, includeStderr: includeStderr)
    if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return text
    }
    return await client.executeCgiExec(
        sessionId: sessionId,
        command: command,
        includeStderr: includeStderr,
        timeoutSeconds: timeoutSeconds
    )
}

private func packageManagerExecText(_ result: UbusResult?, includeStderr: Bool = false) -> String {
    guard let payload = result?.payload else { return "" }
    guard let object = payload.objectValue else {
        return payload.stringValue ?? payload.prettyPrinted
    }
    let stdout = object["stdout"]?.stringValue ?? object["data"]?.stringValue ?? ""
    let stderr = object["stderr"]?.stringValue ?? ""
    if includeStderr {
        return [stdout, stderr].filter { !$0.isEmpty }.joined(separator: "\n")
    }
    return stdout
}

private func softwareAvailablePackagesCommand() -> String {
    #"""
    out="";
    if [ -x /usr/libexec/package-manager-call ]; then
      out="$(/usr/libexec/package-manager-call list-available 2>/dev/null)";
    fi;
    if [ -n "$out" ]; then
      printf '%s\n' "$out";
    elif [ -x /usr/bin/apk ] || [ -x /bin/apk ]; then
      apk query --fields all --format json --available '*' 2>/dev/null;
    elif [ -x /usr/bin/opkg ] || [ -x /bin/opkg ]; then
      lists_dir="$(sed -rne 's#^lists_dir \S+ (\S+)#\1#p' /etc/opkg.conf /etc/opkg/*.conf 2>/dev/null | tail -n 1)";
      find "${lists_dir:-/usr/lib/opkg/lists}" -type f '!' -name '*.sig' 2>/dev/null | xargs -r gzip -cd 2>/dev/null;
    fi
    """#
}

private func softwareInstalledPackagesCommand() -> String {
    #"""
    out="";
    if [ -x /usr/libexec/package-manager-call ]; then
      out="$(/usr/libexec/package-manager-call list-installed 2>/dev/null)";
    fi;
    if [ -n "$out" ]; then
      printf '%s\n' "$out";
    elif [ -x /usr/bin/apk ] || [ -x /bin/apk ]; then
      apk query --fields all --format json --installed --from system '*' 2>/dev/null;
    elif [ -x /usr/bin/opkg ] || [ -x /bin/opkg ]; then
      cat /usr/lib/opkg/status 2>/dev/null;
    else
      cat /usr/lib/opkg/status 2>/dev/null;
    fi
    """#
}

private func parseSoftwareDiskSpace(fromMountPoints payload: JSONValue?) -> String {
    let mounts = payload?.arrayValue
        ?? payload?.objectValue?["result"]?.arrayValue
        ?? payload?.objectValue?["mounts"]?.arrayValue
        ?? []
    let mount = mounts.compactMap { value -> [String: JSONValue]? in
        guard let object = value.objectValue else { return nil }
        let target = jsonText(object["mount"])
        guard target == "/" || target == "/overlay" else { return nil }
        return object
    }
    .sorted { jsonText($0["mount"]) < jsonText($1["mount"]) }
    .first
    guard let mount else { return "" }
    let size = mount["size"]?.intValue ?? 0
    let free = mount["free"]?.intValue ?? mount["avail"]?.intValue ?? 0
    guard size > 0 else { return "" }
    let used = max(size - free, 0)
    let percent = Double(used) / Double(size) * 100
    return "\(String(format: "%.0f", percent))% used (\(formatBytes(used)) of \(formatBytes(size)), \(formatBytes(free)) free)"
}

private func parseSoftwareDiskSpace(_ text: String) -> String {
    let lines = text.split(separator: "\n").map(String.init)
    guard let marker = lines.firstIndex(of: "__OPMGR_DISK__") else {
        return "unknown"
    }
    let end = lines[(marker + 1)...].firstIndex { $0.hasPrefix("__OPMGR_") } ?? lines.endIndex
    let values = lines[(marker + 1)..<end]
        .lazy
        .map { $0.split(separator: " ").compactMap { Int($0) } }
        .first { $0.count >= 2 }
    guard let values else { return "unknown" }
    return usageText(used: values[0] * 1024, total: values[1] * 1024)
}

private func mergeSoftwareAvailability(available: [SoftwarePackage], installed: [SoftwarePackage]) -> [SoftwarePackage] {
    let installedByName = softwarePackageDictionary(installed)
    return available.map { package in
        guard let installedPackage = installedByName[package.name] else { return package }
        var merged = package
        merged.installedVersion = installedPackage.version
        if merged.description.isEmpty {
            merged.description = installedPackage.description
        }
        return merged
    }
    .sorted { $0.name < $1.name }
}

private func mergeSoftwareInstalled(installed: [SoftwarePackage], available: [SoftwarePackage]) -> [SoftwarePackage] {
    let availableByName = softwarePackageDictionary(available)
    return installed.map { package in
        guard let availablePackage = availableByName[package.name] else { return package }
        var merged = package
        if merged.size <= 0 {
            merged.size = availablePackage.size
        }
        if merged.description.isEmpty {
            merged.description = availablePackage.description
        }
        return merged
    }
    .sorted { $0.name < $1.name }
}

private func softwarePackagesForDisplay(mode: SoftwarePackageMode, available: [SoftwarePackage], installed: [SoftwarePackage]) -> [SoftwarePackage] {
    switch mode {
    case .available:
        return available
    case .installed:
        return installed
    case .updates:
        let availableByName = softwarePackageDictionary(available)
        return installed.compactMap { installedPackage in
            guard let candidate = availableByName[installedPackage.name],
                  softwareVersion(candidate.version, isNewerThan: installedPackage.version) else {
                return nil
            }
            return SoftwarePackage(
                name: installedPackage.name,
                version: "\(installedPackage.version.ifBlank("-")) -> \(candidate.version.ifBlank("-"))",
                installedVersion: installedPackage.version,
                size: candidate.size,
                description: candidate.description.ifBlank(installedPackage.description)
            )
        }
        .sorted { $0.name < $1.name }
    }
}

private func softwarePackageDictionary(_ packages: [SoftwarePackage]) -> [String: SoftwarePackage] {
    packages.reduce(into: [:]) { result, package in
        guard !package.name.isEmpty else { return }
        result[package.name] = package
    }
}

private func softwareSection(_ text: String, marker: String, until nextMarker: String?) -> String {
    guard let start = text.range(of: marker) else { return "" }
    let tail = String(text[start.upperBound...])
    if let nextMarker, let end = tail.range(of: nextMarker) {
        return String(tail[..<end.lowerBound])
    }
    return tail
}

private func parseOpkgPackageParagraphs(_ text: String, installed: Bool) -> [SoftwarePackage] {
    var packages: [SoftwarePackage] = []
    var fields: [String: String] = [:]
    var currentKey = ""

    func flush() {
        guard let package = softwarePackage(fromOpkgFields: fields, installed: installed) else {
            fields.removeAll()
            currentKey = ""
            return
        }
        packages.append(package)
        fields.removeAll()
        currentKey = ""
    }

    for line in text.components(separatedBy: .newlines) {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            flush()
            continue
        }
        if line.hasPrefix(" ") {
            if !currentKey.isEmpty {
                fields[currentKey, default: ""] += "\n" + line.trimmingCharacters(in: .whitespaces)
            }
            continue
        }
        guard let separator = line.firstIndex(of: ":") else {
            flush()
            continue
        }
        let key = String(line[..<separator]).trimmingCharacters(in: .whitespaces).lowercased()
        guard key.range(of: #"^[a-z0-9_-]+$"#, options: .regularExpression) != nil else {
            flush()
            continue
        }
        if key == "package", !fields.isEmpty {
            flush()
        }
        currentKey = key
        fields[key] = String(line[line.index(after: separator)...]).trimmingCharacters(in: .whitespaces)
    }
    flush()
    return softwarePackageDictionary(packages).values.sorted { $0.name < $1.name }
}

private func softwarePackage(fromOpkgFields fields: [String: String], installed: Bool) -> SoftwarePackage? {
    guard let name = fields["package"], !name.isEmpty else { return nil }
    let statusParts = (fields["status"] ?? "").split(separator: " ").map(String.init)
    let statusInstalled = statusParts.contains("installed")
    if installed, !statusInstalled { return nil }
    let version = fields["version"] ?? ""
    return SoftwarePackage(
        name: name,
        version: version,
        installedVersion: installed ? version : "",
        size: Int(fields["size"] ?? "") ?? Int(fields["installed-size"] ?? "") ?? 0,
        description: fields["description"] ?? ""
    )
}

private func parseApkPackageJSON(_ text: String, installed: Bool) -> [SoftwarePackage] {
    guard let data = text.data(using: .utf8),
          let objects = apkPackageObjects(from: data) else {
        return []
    }
    return objects.compactMap { object -> SoftwarePackage? in
        guard let name = object["name"] as? String, !name.isEmpty else { return nil }
        let version = (object["version"] as? String) ?? ""
        let status = apkStringArray(object["status"])
        if installed, !status.isEmpty, !status.contains("installed") { return nil }
        return SoftwarePackage(
            name: name,
            version: version,
            installedVersion: installed ? version : "",
            size: intValue(object["file-size"]) ?? intValue(object["size"]) ?? 0,
            description: (object["description"] as? String) ?? ""
        )
    }.sorted { $0.name < $1.name }
}

private func apkPackageObjects(from data: Data) -> [[String: Any]]? {
    guard let json = try? JSONSerialization.jsonObject(with: data) else { return nil }
    if let objects = json as? [[String: Any]] {
        return objects
    }
    if let object = json as? [String: Any] {
        for key in ["packages", "results", "data"] {
            if let objects = object[key] as? [[String: Any]] {
                return objects
            }
        }
    }
    return nil
}

private func apkStringArray(_ value: Any?) -> [String] {
    if let array = value as? [String] {
        return array
    }
    if let text = value as? String {
        return text.split(separator: " ").map(String.init)
    }
    return []
}

private func intValue(_ value: Any?) -> Int? {
    if let value = value as? Int {
        return value
    }
    if let value = value as? NSNumber {
        return value.intValue
    }
    if let value = value as? String {
        return Int(value)
    }
    return nil
}

private func softwareVersion(_ candidate: String, isNewerThan current: String) -> Bool {
    candidate.localizedStandardCompare(current) == .orderedDescending
}

private func parseJSONObject(_ text: String) -> [String: JSONValue]? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, trimmed != "{}" else { return [:] }
    guard let data = trimmed.data(using: .utf8),
          let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
        return nil
    }
    return object.mapValues { JSONValue(any: $0) }
}

private func parseJSONArray(_ text: String) -> [JSONValue]? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, trimmed != "[]" else { return [] }
    guard let data = trimmed.data(using: .utf8),
          let array = try? JSONSerialization.jsonObject(with: data) as? [Any] else {
        return nil
    }
    return array.map { JSONValue(any: $0) }
}

private func fetchDeviceCapabilities(client: OpenWrtClient, sessionId: String) async -> DeviceCapabilities {
    let result = await client.callUbus(
        sessionId,
        commands: [fileExecCommand("/bin/sh", "-c", luciCapabilitiesCommand())],
        timeoutSeconds: 15
    ).first
    let text = execText(result)
    if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        var capabilities = parseDeviceCapabilities(text)
        if let resultCode = result?.resultCode, resultCode != 0, capabilities.error.isEmpty {
            capabilities.error = "LuCI capability command returned \(resultCode)."
        }
        return capabilities
    }
    if let status = result?.status, status != .ok {
        return DeviceCapabilities(loaded: true, luciInstalled: false, error: status.message)
    }
    return DeviceCapabilities(loaded: true, luciInstalled: false, error: "No capability data returned.")
}

private func luciCapabilitiesCommand() -> String {
    #"""
    printf '__OPMGR_LUCI__:%s\n' "$([ -d /usr/share/luci/menu.d ] && echo 1 || echo 0)";
    if [ -d /usr/share/luci/menu.d ]; then
      for f in /usr/share/luci/menu.d/*.json; do
        [ -f "$f" ] || continue;
        printf '__OPMGR_MENU_FILE__:%s\n' "$f";
        cat "$f";
        printf '\n__OPMGR_MENU_END__\n';
      done;
    fi;
    printf '__OPMGR_CONFIGS__\n';
    ls -1 /etc/config 2>/dev/null;
    printf '__OPMGR_PACKAGES__\n';
    if [ -x /usr/libexec/package-manager-call ]; then
      /usr/libexec/package-manager-call list-installed 2>/dev/null;
    elif [ -x /usr/bin/apk ] || [ -x /bin/apk ]; then
      apk query --fields all --format json --installed --from system '*' 2>/dev/null;
    elif [ -x /usr/bin/opkg ] || [ -x /bin/opkg ] || [ -f /usr/lib/opkg/status ]; then
      cat /usr/lib/opkg/status 2>/dev/null;
    fi;
    printf '\n__OPMGR_PACKAGES_END__\n';
    printf '__OPMGR_PATHS__\n';
    for p in /usr/bin/opkg /bin/opkg /usr/bin/apk /bin/apk /usr/sbin/dropbear /usr/sbin/uhttpd /sbin/block /sbin/swconfig /sbin/sysupgrade /sbin/reboot /usr/sbin/dnsmasq /usr/sbin/odhcpd /usr/sbin/nft /usr/sbin/iptables /usr/sbin/ip6tables /usr/libexec/ip-tiny /usr/libexec/ip-full /etc/init.d/* /etc/rc.local /etc/crontabs/root /etc/opkg/keys /etc/apk/keys /etc/config/dropbear /etc/config/uhttpd /etc/config/rpcd /etc/config/luci_plugins /etc/config/passwall /etc/config/passwall2 /etc/config/firewall /etc/config/dhcp /etc/config/wireless /etc/config/network /etc/config/system /etc/config/luci /etc/config/fstab /etc/config/attendedsysupgrade /sys/class/leds; do
      if [ -d "$p" ]; then printf 'dir:%s\n' "$p";
      elif [ -x "$p" ]; then printf 'exe:%s\n' "$p";
      elif [ -f "$p" ]; then printf 'file:%s\n' "$p";
      fi;
    done
    """#
}

private func parseDeviceCapabilities(_ text: String) -> DeviceCapabilities {
    var capabilities = DeviceCapabilities(loaded: true)
    var section = ""
    var menuFile = ""
    var menuBuffer: [String] = []
    var packageBuffer: [String] = []

    func flushMenu() {
        guard !menuFile.isEmpty else { return }
        let jsonText = menuBuffer.joined(separator: "\n")
        capabilities.menuItems.append(contentsOf: parseLuciMenuItems(jsonText, menuFile: menuFile))
        menuFile = ""
        menuBuffer.removeAll()
    }

    func flushPackages() {
        guard !packageBuffer.isEmpty else { return }
        let packages = parsePackageList(packageBuffer.joined(separator: "\n"), installed: true)
        for package in packages {
            capabilities.packageNames.insert(package.name)
        }
        packageBuffer.removeAll()
    }

    for line in text.components(separatedBy: .newlines) {
        if line.hasPrefix("__OPMGR_LUCI__:") {
            capabilities.luciInstalled = line.hasSuffix(":1")
            continue
        }
        if line.hasPrefix("__OPMGR_MENU_FILE__:") {
            flushMenu()
            menuFile = String(line.dropFirst("__OPMGR_MENU_FILE__:".count))
            section = "menu"
            continue
        }
        if line == "__OPMGR_MENU_END__" {
            flushMenu()
            section = ""
            continue
        }
        if line == "__OPMGR_PACKAGES_END__" {
            flushPackages()
            section = ""
            continue
        }
        if line == "__OPMGR_CONFIGS__" || line == "__OPMGR_PACKAGES__" || line == "__OPMGR_PATHS__" {
            flushMenu()
            flushPackages()
            section = line
            continue
        }

        switch section {
        case "menu":
            menuBuffer.append(line)
        case "__OPMGR_CONFIGS__":
            let name = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty { capabilities.configFiles.insert(name) }
        case "__OPMGR_PACKAGES__":
            packageBuffer.append(line)
        case "__OPMGR_PATHS__":
            let parts = line.split(separator: ":", maxSplits: 1).map(String.init)
            guard parts.count == 2 else { continue }
            switch parts[0] {
            case "exe": capabilities.executablePaths.insert(parts[1])
            case "file": capabilities.filePaths.insert(parts[1])
            case "dir": capabilities.directoryPaths.insert(parts[1])
            default: break
            }
        default:
            if line.hasPrefix("Error running command") {
                capabilities.error = line
            }
        }
    }

    flushMenu()
    flushPackages()
    capabilities.menuItems.sort {
        if $0.order == $1.order { return $0.path < $1.path }
        return $0.order < $1.order
    }
    if !capabilities.menuItems.isEmpty {
        capabilities.luciInstalled = true
    }
    return capabilities
}

private func parseLuciMenuItems(_ text: String, menuFile: String) -> [LuciMenuItem] {
    guard let object = parseJSONObject(text) else { return [] }
    return object.compactMap { path, value -> LuciMenuItem? in
        guard let entry = value.objectValue else { return nil }
        let title = entry["title"]?.stringValue ?? path.split(separator: "/").last.map(String.init) ?? path
        let order = entry["order"]?.intValue ?? Int.max
        let action = entry["action"]?.objectValue
        let actionPath = action?["path"]?.stringValue ?? ""
        return LuciMenuItem(path: path, title: title, actionPath: actionPath, menuFile: menuFile, order: order)
    }
}

private func capabilitiesSummary(_ capabilities: DeviceCapabilities) -> String {
    if !capabilities.error.isEmpty {
        return capabilities.error
    }
    let menus = capabilities.menuItems.map(\.path).sorted().joined(separator: "\n")
    let configs = capabilities.configFiles.sorted().joined(separator: ", ")
    let packages = capabilities.packageNames.sorted().prefix(80).joined(separator: ", ")
    let paths = (capabilities.executablePaths.map { "exe:\($0)" } + capabilities.filePaths.map { "file:\($0)" } + capabilities.directoryPaths.map { "dir:\($0)" }).sorted().joined(separator: "\n")
    return [
        "LuCI installed: \(capabilities.luciInstalled ? "yes" : "no")",
        "",
        "[menu]",
        menus.ifBlank("none"),
        "",
        "[configs]",
        configs.ifBlank("none"),
        "",
        "[packages]",
        packages.ifBlank("none"),
        "",
        "[paths]",
        paths.ifBlank("none")
    ].joined(separator: "\n")
}

private func availableSystemPages(for capabilities: DeviceCapabilities?) -> [SystemPage] {
    guard let capabilities, capabilities.loaded else { return SystemPage.allCases }
    guard capabilities.hasAnyEvidence else { return SystemPage.allCases }
    return SystemPage.allCases.filter { page in
        switch page {
        case .system:
            return capabilities.hasMenu("admin/system/system")
                || capabilities.hasConfig("system")
                || capabilities.hasFile("/etc/config/system")
        case .administration:
            return capabilities.hasMenu("admin/system/admin")
                || capabilities.hasAnyMenu(["admin/system/admin/password", "admin/system/admin/dropbear", "admin/system/admin/sshkeys", "admin/system/admin/uhttpd", "admin/system/admin/repokeys"])
                || capabilities.hasConfig("rpcd")
                || capabilities.hasConfig("dropbear")
                || capabilities.hasConfig("uhttpd")
                || capabilities.hasFile("/etc/config/rpcd")
                || capabilities.hasFile("/etc/config/dropbear")
                || capabilities.hasFile("/etc/config/uhttpd")
                || capabilities.hasExecutable("/usr/sbin/dropbear")
                || capabilities.hasExecutable("/usr/sbin/uhttpd")
        case .software:
            return capabilities.hasMenu("admin/system/package-manager")
                || capabilities.hasPackage("luci-app-package-manager")
                || capabilities.hasExecutable("/usr/bin/opkg")
                || capabilities.hasExecutable("/bin/opkg")
                || capabilities.hasExecutable("/usr/bin/apk")
                || capabilities.hasExecutable("/bin/apk")
        case .startup:
            return capabilities.hasMenu("admin/system/startup")
                || capabilities.hasExecutablePrefix("/etc/init.d/")
                || capabilities.hasFile("/etc/rc.local")
        case .scheduledTasks:
            return capabilities.hasMenu("admin/system/crontab")
                || capabilities.hasFile("/etc/crontabs/root")
        case .mountPoints:
            return capabilities.hasMenu("admin/system/mounts")
                || capabilities.hasExecutable("/sbin/block")
                || capabilities.hasConfig("fstab")
                || capabilities.hasFile("/etc/config/fstab")
        case .ledConfiguration:
            return capabilities.hasMenu("admin/system/leds")
                || capabilities.hasDirectory("/sys/class/leds")
        case .attendedSysupgrade:
            return capabilities.hasMenu("admin/system/attendedsysupgrade")
                || (capabilities.hasPackage("luci-app-attendedsysupgrade") && capabilities.hasConfig("attendedsysupgrade"))
                || capabilities.hasConfig("attendedsysupgrade")
                || capabilities.hasFile("/etc/config/attendedsysupgrade")
        case .backupFlash:
            return capabilities.hasMenu("admin/system/flash")
                || capabilities.hasExecutable("/sbin/sysupgrade")
        case .reboot:
            return capabilities.hasMenu("admin/system/reboot")
                || capabilities.hasExecutable("/sbin/reboot")
        }
    }
}

private func overviewTypeAvailable(_ type: OverviewType, capabilities: DeviceCapabilities?, device: Device) -> Bool {
    guard let capabilities, capabilities.loaded else { return true }
    guard capabilities.hasAnyEvidence else { return true }
    switch type {
    case .systemInfo, .networkStatus, .dhcpLeases:
        return capabilities.hasMenu("admin/status/overview") || capabilities.hasConfig("network")
    case .routes:
        return capabilities.hasAnyMenu(["admin/status/routes", "admin/status/routesj"])
    case .firewall:
        return capabilities.hasAnyMenu(["admin/status/iptables", "admin/status/nftables"])
            || capabilities.hasExecutable("/usr/sbin/nft")
            || capabilities.hasExecutable("/usr/sbin/iptables")
    case .systemLog:
        return capabilities.hasAnyMenu(["admin/status/logs", "admin/status/logs/syslog"])
    case .kernelLog:
        return capabilities.hasAnyMenu(["admin/status/logs", "admin/status/logs/dmesg"])
    case .processes:
        return capabilities.hasMenu("admin/status/processes")
    case .realtimeLoad, .networkTraffic, .activeConnections:
        return capabilities.hasMenu("admin/status/realtime")
    case .wifiStatus:
        return capabilities.hasMenu("admin/status/realtime/wireless")
            || capabilities.hasConfig("wireless")
            || !device.wifiDevices.isEmpty
    case .channelAnalysis:
        return capabilities.hasMenu("admin/status/channel_analysis")
            && (capabilities.hasConfig("wireless") || !device.wifiDevices.isEmpty)
    }
}

private func networkPageAvailable(rawValue: String, capabilities: DeviceCapabilities?) -> Bool {
    guard let capabilities, capabilities.loaded else { return true }
    guard capabilities.hasAnyEvidence else { return true }
    switch rawValue {
    case "接口":
        return capabilities.hasMenu("admin/network/network") || capabilities.hasConfig("network")
    case "无线":
        return capabilities.hasMenu("admin/network/wireless") || capabilities.hasConfig("wireless")
    case "DHCP":
        return capabilities.hasMenu("admin/network/dhcp") || capabilities.hasConfig("dhcp")
    case "DNS":
        return capabilities.hasMenu("admin/network/dns") || capabilities.hasConfig("dhcp")
    case "静态路由":
        return capabilities.hasMenu("admin/network/routes") || capabilities.hasConfig("network")
    case "防火墙":
        return capabilities.hasMenu("admin/network/firewall") || capabilities.hasConfig("firewall")
    case "诊断":
        return capabilities.hasMenu("admin/network/diagnostics")
    case "PassWall":
        return capabilities.hasAnyMenu(["admin/services/passwall", "admin/services/passwall2"])
            || capabilities.hasConfig("passwall")
            || capabilities.hasConfig("passwall2")
            || capabilities.hasFile("/etc/config/passwall")
            || capabilities.hasFile("/etc/config/passwall2")
            || capabilities.hasExecutable("/etc/init.d/passwall")
            || capabilities.hasExecutable("/etc/init.d/passwall2")
    default:
        return true
    }
}

private func luciAppEntries(capabilities: DeviceCapabilities?, category: String) -> [LuciAppEntry] {
    guard let capabilities, capabilities.loaded else { return [] }
    guard capabilities.luciInstalled else { return [] }
    let prefix = "admin/\(category)/"
    var roots: [String: LuciMenuItem] = [:]

    for item in capabilities.menuItems where item.path.hasPrefix(prefix) {
        let rest = String(item.path.dropFirst(prefix.count))
        guard !rest.isEmpty, !rest.contains("*") else { continue }
        let slug = rest.split(separator: "/").first.map(String.init) ?? rest
        guard !slug.isEmpty else { continue }
        let rootPath = "\(prefix)\(slug)"
        guard !excludedLuciAppRoots(category: category).contains(rootPath) else { continue }
        let candidate = item.path == rootPath
            ? item
            : LuciMenuItem(path: rootPath, title: slug.replacingOccurrences(of: "-", with: " ").capitalized, actionPath: item.actionPath, menuFile: item.menuFile, order: item.order)
        if let existing = roots[rootPath] {
            if item.path == rootPath || candidate.order < existing.order {
                roots[rootPath] = candidate
            }
        } else {
            roots[rootPath] = candidate
        }
    }

    return roots.values.map { item in
        let slug = item.path.split(separator: "/").last.map(String.init) ?? item.path
        let configName = luciConfigName(for: slug)
        let serviceName = luciServiceName(for: slug)
        return LuciAppEntry(
            category: category,
            slug: slug,
            title: item.title.ifBlank(slug.replacingOccurrences(of: "-", with: " ").capitalized),
            path: item.path,
            actionPath: item.actionPath,
            order: item.order,
            configName: configName,
            serviceName: serviceName,
            hasConfig: capabilities.hasConfig(configName),
            hasInitScript: capabilities.hasExecutable("/etc/init.d/\(serviceName)")
        )
    }
    .sorted {
        if $0.order == $1.order { return $0.title < $1.title }
        return $0.order < $1.order
    }
}

private func excludedLuciAppRoots(category: String) -> Set<String> {
    guard category == "system" else { return [] }
    return [
        "admin/system/system",
        "admin/system/admin",
        "admin/system/package-manager",
        "admin/system/plugins",
        "admin/system/startup",
        "admin/system/crontab",
        "admin/system/mounts",
        "admin/system/leds",
        "admin/system/attendedsysupgrade",
        "admin/system/flash",
        "admin/system/reboot"
    ]
}

private func luciConfigName(for slug: String) -> String {
    switch slug {
    case "upnp": return "upnpd"
    case "samba4": return "samba4"
    case "ksmbd": return "ksmbd"
    case "https-dns-proxy": return "https-dns-proxy"
    case "adblock-fast": return "adblock-fast"
    case "tailscale": return "tailscale"
    case "strongswan-swanctl": return "strongswan"
    default: return slug
    }
}

private func luciServiceName(for slug: String) -> String {
    switch slug {
    case "upnp": return "miniupnpd"
    case "samba4": return "samba4"
    case "ksmbd": return "ksmbd"
    case "adguardhome": return "AdGuardHome"
    case "https-dns-proxy": return "https-dns-proxy"
    case "adblock-fast": return "adblock-fast"
    case "strongswan-swanctl": return "swanctl"
    default: return slug
    }
}

private func interfaceStatusCommands() -> [UbusCommand] {
    [
        UbusCommand(objectName: "network.interface", method: "dump"),
        UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"),
        UbusCommand(objectName: "uci", method: "get", params: ["config": .string("network")]),
        fileExecCommand("/bin/sh", "-c", "if [ -x /usr/sbin/br2684ctl ] || [ -x /sbin/br2684ctl ]; then echo 1; else echo 0; fi")
    ]
}

private func networkDiagnosticsCommands() -> [UbusCommand] {
    [
        fileExecCommand("/bin/sh", "-c", "[ -x /bin/ping6 ] || [ -x /usr/bin/ping6 ]; echo $?"),
        fileExecCommand("/bin/sh", "-c", "[ -x /bin/traceroute6 ] || [ -x /usr/bin/traceroute6 ]; echo $?"),
        fileExecCommand("/bin/sh", "-c", "[ -x /usr/bin/arp-scan ]; echo $?"),
        UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices"),
        UbusCommand(objectName: "uci", method: "get", params: ["config": .string("luci")])
    ]
}

enum NetworkDiagnosticCommand {
    case ping4
    case ping6
    case traceroute4
    case traceroute6
    case nslookup
    case arpScan

    var title: String {
        switch self {
        case .ping4: "IPv4 Ping"
        case .ping6: "IPv6 Ping"
        case .traceroute4: "IPv4 Traceroute"
        case .traceroute6: "IPv6 Traceroute"
        case .nslookup: "Nslookup"
        case .arpScan: "Arp-scan"
        }
    }

    var executable: String {
        switch self {
        case .ping4: "ping"
        case .ping6: "ping6"
        case .traceroute4: "traceroute"
        case .traceroute6: "traceroute6"
        case .nslookup: "nslookup"
        case .arpScan: "arp-scan"
        }
    }

    var timeoutSeconds: Int {
        switch self {
        case .traceroute4, .traceroute6: 60
        default: 10
        }
    }

    func arguments(target: String) -> [String] {
        switch self {
        case .ping4:
            ["-4", "-c", "5", "-W", "1", target]
        case .ping6:
            ["-6", "-c", "5", target]
        case .traceroute4:
            ["-4", "-q", "1", "-w", "1", "-n", "-m", "20", target]
        case .traceroute6:
            ["-q", "1", "-w", "2", "-n", target]
        case .nslookup:
            [target]
        case .arpScan:
            ["-l", "-I", target]
        }
    }

    func commandLine(target: String) -> String {
        ([executable] + arguments(target: target).map(shellQuote)).joined(separator: " ")
    }
}

private func wirelessStatusCommands() -> [UbusCommand] {
    [
        UbusCommand(objectName: "luci-rpc", method: "getWirelessDevices"),
        UbusCommand(objectName: "uci", method: "get", params: ["config": .string("wireless")]),
        UbusCommand(objectName: "luci-rpc", method: "getNetworkDevices")
    ]
}

private func networkConfigValues(_ payload: JSONValue?) -> [String: JSONValue] {
    payload?.objectValue?["values"]?.objectValue ?? payload?.objectValue ?? [:]
}

private func configPayloadWithFallback(
    primary: UbusResult?,
    client: OpenWrtClient,
    sessionId: String,
    config: String,
    luciPaths: [String]
) async -> JSONValue? {
    if let payload = primary?.payload, !networkConfigValues(payload).isEmpty {
        return payload
    }
    if let primary, primary.status == .ok, primary.payload != nil, primary.isRetryableUbusEndpointFailure == false {
        return primary.payload
    }

    for path in luciPaths {
        let text = await client.getLuciText(sessionId: sessionId, path: path, timeoutSeconds: 12)
        if let payload = cbiConfigPayload(config: config, html: text), !networkConfigValues(payload).isEmpty {
            return payload
        }
    }
    return primary?.payload
}

private func cbiConfigPayload(config: String, html: String) -> JSONValue? {
    let values = cbiConfigSections(config: config, html: html)
    guard !values.isEmpty else { return nil }
    return .object(["values": .object(values)])
}

private func cbiConfigSections(config: String, html: String) -> [String: JSONValue] {
    let escapedConfig = NSRegularExpression.escapedPattern(for: config)
    let controlPattern = #"(?is)<(input|select|textarea)\b[^>]*(?:name|id)\s*=\s*['"][^'"]*cbid\."# + escapedConfig + #"\.([^.'"]+)\.([^'"]+)['"][^>]*(?:>([\s\S]*?)</\1>)?"#
    guard let regex = try? NSRegularExpression(pattern: controlPattern, options: [.caseInsensitive]) else { return [:] }

    var sections: [String: [String: JSONValue]] = [:]
    for match in regex.matches(in: html, range: NSRange(html.startIndex..., in: html)) {
        guard let fullRange = Range(match.range(at: 0), in: html),
              let sectionRange = Range(match.range(at: 2), in: html),
              let optionRange = Range(match.range(at: 3), in: html) else {
            continue
        }
        let tag = String(html[fullRange])
        let section = htmlDecoded(String(html[sectionRange]))
        let option = htmlDecoded(String(html[optionRange]))
        guard !section.isEmpty, !option.isEmpty else { continue }

        let value = cbiControlValue(tag)
        guard !value.isEmpty else { continue }
        sections[section, default: [:]][option] = .string(value)
    }

    for section in Array(sections.keys) {
        if sections[section]?[".name"] == nil {
            sections[section]?[".name"] = .string(section)
        }
        if sections[section]?[".type"] == nil {
            let inferredType = cbiInferredSectionType(sectionName: section, values: sections[section] ?? [:])
            sections[section]?[".type"] = .string(inferredType)
        }
    }
    return sections.mapValues { .object($0) }
}

private func cbiControlValue(_ tag: String) -> String {
    let lower = tag.lowercased()
    if lower.hasPrefix("<input"), lower.contains(#"type="checkbox"#), !lower.contains("checked") {
        return "0"
    }
    if lower.hasPrefix("<select") {
        if let selected = regexCaptures(#"(?is)<option\b[^>]*selected[^>]*>"#, in: tag).first,
           let value = htmlAttribute("value", in: selected) {
            return value.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let selectedValue = regexCaptures(#"(?is)<option\b(?=[^>]*selected)[^>]*\bvalue\s*=\s*['"]([^'"]*)['"]"#, in: tag).first {
            return htmlDecoded(selectedValue).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let selectedText = selectedOptionText(in: tag) {
            return selectedText.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return ""
    }
    if lower.hasPrefix("<textarea") {
        return htmlVisibleText(tag).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return htmlAttribute("value", in: tag)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
}

private func cbiInferredSectionType(sectionName: String, values: [String: JSONValue]) -> String {
    if jsonText(values["proto"]).isEmpty == false { return "interface" }
    if jsonText(values["ifname"]).isEmpty == false || jsonText(values["ports"]).isEmpty == false { return "device" }
    let normalized = sectionName
        .replacingOccurrences(of: "@", with: "")
        .split(separator: "[", maxSplits: 1)
        .first
        .map(String.init) ?? ""
    return normalized.ifBlank("section")
}

private func parseConfiguredInterfaceItems(_ payload: JSONValue?) -> [InterfaceItem] {
    networkConfigValues(payload).compactMap { sectionName, value -> InterfaceItem? in
        guard let object = value.objectValue else { return nil }
        let type = jsonText(object[".type"] ?? object["type"])
        guard type == "interface" || jsonText(object["proto"]).isEmpty == false else { return nil }
        let proto = jsonText(object["proto"]).ifBlank("-")
        let deviceName = jsonText(object["device"] ?? object["ifname"]).ifBlank("-")
        let ipaddr = jsonText(object["ipaddr"])
        let netmask = jsonText(object["netmask"])
        let gateway = jsonText(object["gateway"])
        var rows = [
            InfoRow(label: "Protocol", value: protocolText(proto)),
            InfoRow(label: "Device", value: deviceName),
            InfoRow(label: "IPv4", value: [ipaddr, netmask].filter { !$0.isEmpty }.joined(separator: " / ")),
            InfoRow(label: "Gateway", value: gateway),
            InfoRow(label: "Status", value: "Configured")
        ]
        rows.append(contentsOf: object
            .filter { !$0.key.hasPrefix(".") && !["proto", "device", "ifname", "ipaddr", "netmask", "gateway"].contains($0.key) }
            .sorted { $0.key < $1.key }
            .map { InfoRow(label: $0.key, value: jsonText($0.value)) })
        rows = rows.filter { !$0.value.isEmpty && $0.value != "-" }
        return InterfaceItem(
            name: sectionName,
            protocolName: proto,
            deviceName: deviceName,
            up: false,
            uptimeSeconds: 0,
            addresses: ipaddr,
            rows: rows
        )
    }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
}

private func parseNetworkDiagnosticsState(_ results: [UbusResult]) -> NetworkDiagnosticsState {
    let luciConfig = networkConfigValues(results[safe: 4]?.payload)
    let diag = luciConfig["diag"]?.objectValue ?? luciConfig.first { key, value in
        key == "diag" || jsonText(value.objectValue?[".type"] ?? value.objectValue?["type"]) == "diag"
    }?.value.objectValue ?? [:]
    let runtimeDevices = results[safe: 3]?.payload?.objectValue ?? [:]

    return NetworkDiagnosticsState(
        pingHost: jsonText(diag["ping"]).ifBlank("openwrt.org"),
        routeHost: jsonText(diag["route"]).ifBlank("openwrt.org"),
        dnsHost: jsonText(diag["dns"]).ifBlank("openwrt.org"),
        hasPing6: commandAvailable(results[safe: 0]),
        hasTraceroute6: commandAvailable(results[safe: 1]),
        hasArpScan: commandAvailable(results[safe: 2]),
        devices: diagnosticNetworkDevices(runtimeDevices)
    )
}

private func commandAvailable(_ result: UbusResult?) -> Bool {
    execText(result).trimmingCharacters(in: .whitespacesAndNewlines) == "0"
}

private func diagnosticNetworkDevices(_ runtime: [String: JSONValue]) -> [NetworkDeviceItem] {
    runtime.compactMap { name, value -> NetworkDeviceItem? in
        guard let object = value.objectValue else { return nil }
        if object["isUp"]?.boolValue == false || object["up"]?.boolValue == false {
            return nil
        }
        return networkDeviceItem(sectionName: "diag:\(name)", name: name, config: nil, runtime: object, configured: false)
    }
    .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
}

private func parseNetworkRoutingState(configPayload: JSONValue?, devicesPayload: JSONValue?, tableText: String) -> NetworkRoutingState {
    let values = networkConfigValues(configPayload)
    let runtimeDevices = devicesPayload?.objectValue ?? [:]
    let interfaceNames = values.compactMap { sectionName, value -> String? in
        guard let object = value.objectValue,
              jsonText(object[".type"] ?? object["type"]) == "interface" else {
            return nil
        }
        return sectionName
    }.sorted()

    let deviceInterfaces = runtimeDevices.keys.sorted()
    let allInterfaces = (["loopback"] + interfaceNames + deviceInterfaces).uniquedSorted()
    let routeTables = parseRouteTables(tableText)

    let items = values.compactMap { sectionName, value -> NetworkRouteItem? in
        guard let object = value.objectValue else { return nil }
        let type = jsonText(object[".type"] ?? object["type"])
        guard ["route", "route6", "rule", "rule6"].contains(type) else { return nil }
        let itemValues = object.reduce(into: [String: String]()) { result, entry in
            guard !entry.key.hasPrefix("."), entry.key != "type" else { return }
            result[entry.key] = jsonText(entry.value)
        }
        return NetworkRouteItem(
            sectionName: sectionName,
            type: type,
            title: networkRouteTitle(type: type, values: itemValues),
            values: itemValues,
            rows: networkRouteRows(type: type, values: itemValues)
        )
    }

    return NetworkRoutingState(
        routes4: items.filter { $0.type == "route" }.sorted { $0.title < $1.title },
        routes6: items.filter { $0.type == "route6" }.sorted { $0.title < $1.title },
        rules4: items.filter { $0.type == "rule" }.sorted { $0.title < $1.title },
        rules6: items.filter { $0.type == "rule6" }.sorted { $0.title < $1.title },
        interfaces: allInterfaces,
        routeTables: routeTables
    )
}

private func parseRouteTables(_ text: String) -> [InfoRow] {
    text.split(separator: "\n").compactMap { line -> InfoRow? in
        let parts = line.trimmingCharacters(in: .whitespacesAndNewlines).split { $0 == " " || $0 == "\t" }.map(String.init)
        guard parts.count >= 2, let number = Int(parts[0]), number > 0 else { return nil }
        return InfoRow(label: parts[1], value: String(number))
    }
}

private func networkRouteTitle(type: String, values: [String: String]) -> String {
    switch type {
    case "route", "route6":
        return [
            values["target"]?.ifBlank(type == "route6" ? "::/0" : "0.0.0.0/0"),
            values["gateway"].map { "via \($0)" },
            values["interface"].map { "dev \($0)" }
        ].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
            .ifBlank(type == "route6" ? "IPv6 Route" : "IPv4 Route")
    case "rule", "rule6":
        return [
            values["priority"].map { "prio \($0)" },
            values["src"].map { "from \($0)" },
            values["dest"].map { "to \($0)" },
            values["lookup"].map { "lookup \($0)" },
            values["action"]?.ifBlank("unicast")
        ].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
            .ifBlank(type == "rule6" ? "IPv6 Rule" : "IPv4 Rule")
    default:
        return type
    }
}

private func networkRouteRows(type: String, values: [String: String]) -> [InfoRow] {
    let preferred = type.hasPrefix("route")
        ? ["interface", "type", "target", "gateway", "metric", "mtu", "table", "source", "onlink", "disabled"]
        : ["priority", "action", "in", "src", "ipproto", "out", "dest", "lookup", "goto", "mark", "sport", "dport", "tos", "uidrange", "suppress_prefixlength", "invert", "disabled"]
    return preferred.compactMap { key in
        guard let value = values[key], !value.isEmpty else { return nil }
        return InfoRow(label: key, value: value)
    } + values
        .filter { key, value in !preferred.contains(key) && !value.isEmpty }
        .sorted { $0.key < $1.key }
        .map { InfoRow(label: $0.key, value: $0.value) }
}

private func networkRouteSaveValues(_ item: NetworkRouteItem) -> [String: JSONValue] {
    item.values.reduce(into: [String: JSONValue]()) { result, entry in
        let value = entry.value.trimmingCharacters(in: .whitespacesAndNewlines)
        if !value.isEmpty {
            result[entry.key] = .string(value)
        }
    }
}

private let firewallDefaultKeys: Set<String> = [
    "synflood_protect", "syn_flood", "drop_invalid", "input", "output", "forward", "flow_offloading", "flow_offloading_hw"
]

private let firewallListKeys: Set<String> = [
    "network", "device", "subnet", "masq_src", "masq_dest", "helper", "log", "out", "in", "reflection_zone",
    "proto", "src_mac", "src_ip", "src_port", "src_dport", "dest_ip", "dest_port", "icmp_type", "ipset",
    "weekdays", "monthdays", "match", "entry"
]

private func firewallKnownKeys(for type: String) -> Set<String> {
    switch type {
    case "defaults":
        return firewallDefaultKeys
    case "zone":
        return [
            "name", "input", "output", "forward", "masq", "mtu_fix", "network", "device", "subnet", "masq6", "family",
            "masq_src", "masq_dest", "masq_allow_invalid", "auto_helper", "helper", "log", "log_limit", "extra_src",
            "extra_dest", "out", "in"
        ]
    case "redirect":
        return [
            "name", "enabled", "family", "proto", "src", "ipset", "src_mac", "src_ip", "src_port", "src_dip",
            "src_dport", "dest", "dest_ip", "dest_port", "target", "reflection", "reflection_src", "reflection_zone",
            "helper", "mark", "limit", "limit_burst", "log", "log_limit", "extra"
        ]
    case "rule":
        return [
            "name", "enabled", "direction", "device", "family", "proto", "icmp_type", "src", "ipset", "src_mac",
            "src_ip", "src_port", "dest", "dest_ip", "dest_port", "target", "set_helper", "set_mark", "set_xmark",
            "set_dscp", "helper", "mark", "dscp", "limit", "limit_burst", "log", "log_limit", "extra", "weekdays",
            "monthdays", "start_time", "stop_time", "start_date", "stop_date", "utc_time"
        ]
    case "nat":
        return [
            "name", "enabled", "family", "proto", "src", "src_ip", "src_port", "dest_ip", "dest_port", "target",
            "snat_ip", "snat_port", "ipset", "device", "mark", "limit", "limit_burst", "log", "extra", "weekdays",
            "monthdays", "start_time", "stop_time", "start_date", "stop_date", "utc_time"
        ]
    case "ipset":
        return [
            "name", "comment", "family", "match", "entry", "maxelem", "external", "storage", "iprange", "portrange",
            "netmask", "hashsize", "loadfile", "timeout", "counters", "enabled"
        ]
    default:
        return []
    }
}

private func parseFirewallState(firewallPayload: JSONValue?, networkPayload: JSONValue?, devicesPayload: JSONValue?, customRules: String) -> FirewallState {
    let firewall = networkConfigValues(firewallPayload)
    let network = networkConfigValues(networkPayload)
    let networks = network.compactMap { name, value -> String? in
        guard let object = value.objectValue,
              jsonText(object[".type"] ?? object["type"]) == "interface" else { return nil }
        return name
    }.sorted()
    let devices = devicesPayload?.objectValue?.keys.sorted() ?? []

    var defaults: FirewallItem?
    var zones: [FirewallItem] = []
    var forwards: [FirewallItem] = []
    var rules: [FirewallItem] = []
    var nats: [FirewallItem] = []
    var ipSets: [FirewallItem] = []

    for (sectionName, value) in firewall.sorted(by: { $0.key < $1.key }) {
        guard let object = value.objectValue else { continue }
        let type = jsonText(object[".type"] ?? object["type"])
        let values = firewallStringValues(object)
        let item = FirewallItem(
            sectionName: sectionName,
            type: type,
            title: firewallTitle(type: type, values: values),
            values: values,
            rows: firewallRows(type: type, values: values)
        )
        switch type {
        case "defaults":
            defaults = item
        case "zone":
            zones.append(item)
        case "redirect":
            if values["target"] == "SNAT" {
                nats.append(FirewallItem(sectionName: sectionName, type: "nat", title: firewallTitle(type: "nat", values: values), values: values.merging(["target": "SNAT"]) { first, _ in first }, rows: firewallRows(type: "nat", values: values)))
            } else {
                forwards.append(item)
            }
        case "rule":
            if values["target"] != "SNAT" {
                rules.append(item)
            }
        case "nat":
            nats.append(item)
        case "ipset":
            ipSets.append(item)
        default:
            continue
        }
    }

    let zoneNames = zones.compactMap { $0.values["name"] }.filter { !$0.isEmpty }.sorted()
    let ipSetNames = ipSets.compactMap { $0.values["name"] }.filter { !$0.isEmpty }.sorted()
    return FirewallState(
        defaults: defaults ?? FirewallItem(sectionName: "@defaults[0]", type: "defaults", title: "General Settings", values: [:], rows: []),
        zones: zones.sorted { $0.title < $1.title },
        portForwards: forwards.sorted { $0.title < $1.title },
        trafficRules: rules.sorted { $0.title < $1.title },
        natRules: nats.sorted { $0.title < $1.title },
        ipSets: ipSets.sorted { $0.title < $1.title },
        customRules: customRules,
        networks: networks,
        devices: devices,
        zoneNames: zoneNames,
        ipSetNames: ipSetNames
    )
}

private func firewallStringValues(_ object: [String: JSONValue]) -> [String: String] {
    object.reduce(into: [String: String]()) { result, entry in
        guard !entry.key.hasPrefix("."), entry.key != "type" else { return }
        result[entry.key] = jsonText(entry.value)
    }
}

private func firewallSaveValues(_ values: [String: String], listOptions: Set<String>) -> [String: JSONValue] {
    values.reduce(into: [String: JSONValue]()) { result, entry in
        let value = entry.value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        if listOptions.contains(entry.key) {
            let items = value
                .components(separatedBy: CharacterSet(charactersIn: ",\n"))
                .flatMap { $0.split(separator: " ").map(String.init) }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            result[entry.key] = items.count > 1 ? .array(items.map { .string($0) }) : .string(items.first ?? value)
        } else {
            result[entry.key] = .string(value)
        }
    }
}

private func firewallTitle(type: String, values: [String: String]) -> String {
    switch type {
    case "defaults":
        return "General Settings"
    case "zone":
        return values["name"]?.ifBlank("Unnamed zone") ?? "Unnamed zone"
    case "redirect":
        return values["name"]?.ifBlank("Unnamed forward") ?? "Unnamed forward"
    case "rule":
        return values["name"]?.ifBlank("Unnamed rule") ?? "Unnamed rule"
    case "nat":
        return values["name"]?.ifBlank("Unnamed NAT") ?? "Unnamed NAT"
    case "ipset":
        return values["name"]?.ifBlank("Unnamed set") ?? "Unnamed set"
    default:
        return type
    }
}

private func firewallRows(type: String, values: [String: String]) -> [InfoRow] {
    let preferred: [String]
    switch type {
    case "defaults":
        preferred = ["synflood_protect", "drop_invalid", "input", "output", "forward", "flow_offloading", "flow_offloading_hw"]
    case "zone":
        preferred = ["name", "network", "input", "output", "forward", "masq", "mtu_fix", "family", "device", "subnet", "out", "in"]
    case "redirect":
        preferred = ["name", "enabled", "proto", "src", "src_dport", "dest", "dest_ip", "dest_port", "target"]
    case "rule":
        preferred = ["name", "enabled", "proto", "src", "src_ip", "src_port", "dest", "dest_ip", "dest_port", "target"]
    case "nat":
        preferred = ["name", "enabled", "proto", "src", "src_ip", "dest_ip", "target", "snat_ip", "snat_port", "device"]
    case "ipset":
        preferred = ["name", "comment", "family", "match", "entry", "loadfile", "timeout", "enabled"]
    default:
        preferred = values.keys.sorted()
    }
    return preferred.compactMap { key in
        guard let value = values[key], !value.isEmpty else { return nil }
        return InfoRow(label: firewallLabel(key), value: firewallDisplayValue(key: key, value: value))
    } + values
        .filter { key, value in !preferred.contains(key) && !value.isEmpty }
        .sorted { $0.key < $1.key }
        .map { InfoRow(label: firewallLabel($0.key), value: firewallDisplayValue(key: $0.key, value: $0.value)) }
}

private func firewallDisplayValue(key: String, value: String) -> String {
    if ["enabled", "synflood_protect", "drop_invalid", "flow_offloading", "flow_offloading_hw", "masq", "mtu_fix", "masq6", "reflection", "log", "utc_time", "counters"].contains(key) {
        return boolOption(.string(value)) ? "enabled" : "disabled"
    }
    return value
}

private func firewallLabel(_ key: String) -> String {
    switch key {
    case "synflood_protect": return "Enable SYN-flood protection"
    case "drop_invalid": return "Drop invalid packets"
    case "flow_offloading": return "Software flow offloading"
    case "flow_offloading_hw": return "Hardware flow offloading"
    case "input": return "Input"
    case "output": return "Output"
    case "forward": return "Forward"
    case "name": return "Name"
    case "masq": return "IPv4 Masquerading"
    case "masq6": return "IPv6 Masquerading"
    case "mtu_fix": return "MSS clamping"
    case "network": return "Covered networks"
    case "device": return "Device"
    case "subnet": return "Covered subnets"
    case "family": return "Address family"
    case "src": return "Source zone"
    case "dest": return "Destination zone"
    case "proto": return "Protocol"
    case "src_ip": return "Source address"
    case "src_port": return "Source port"
    case "src_dip": return "External IP address"
    case "src_dport": return "External port"
    case "dest_ip": return "Destination address"
    case "dest_port": return "Destination port"
    case "snat_ip": return "Rewrite IP address"
    case "snat_port": return "Rewrite port"
    case "target": return "Action"
    case "ipset": return "Use ipset"
    case "match": return "Packet field match"
    case "entry": return "Entries"
    default:
        return key.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

private func parseWirelessState(statusPayload: JSONValue?, configPayload: JSONValue?, networkDevicesPayload: JSONValue?) -> (radios: [WirelessRadioItem], networks: [WirelessNetworkItem]) {
    let status = statusPayload?.objectValue ?? [:]
    let config = networkConfigValues(configPayload)
    let networkDevices = networkDevicesPayload?.objectValue ?? [:]

    let radios = config.compactMap { sectionName, value -> WirelessRadioItem? in
        guard let object = value.objectValue,
              (object[".type"]?.stringValue ?? object["type"]?.stringValue) == "wifi-device" else {
            return nil
        }
        let runtime = status[sectionName]?.objectValue ?? [:]
        return wirelessRadioItem(name: sectionName, config: object, runtime: runtime)
    }
    .sorted { $0.name < $1.name }

    let runtimeRadios = status.compactMap { name, value -> WirelessRadioItem? in
        guard !radios.contains(where: { $0.name == name }),
              let runtime = value.objectValue else {
            return nil
        }
        return wirelessRadioItem(name: name, config: [:], runtime: runtime)
    }
    .sorted { $0.name < $1.name }

    let runtimeIfaces = wirelessRuntimeInterfaces(status)
    let networks = config.compactMap { sectionName, value -> WirelessNetworkItem? in
        guard let object = value.objectValue,
              (object[".type"]?.stringValue ?? object["type"]?.stringValue) == "wifi-iface" else {
            return nil
        }
        let runtime = runtimeIfaces[sectionName] ?? [:]
        return wirelessNetworkItem(sectionName: sectionName, config: object, runtime: runtime, networkDevices: networkDevices)
    }
    .sorted { lhs, rhs in
        lhs.radioName == rhs.radioName ? lhs.sectionName < rhs.sectionName : lhs.radioName < rhs.radioName
    }

    let runtimeOnlyNetworks = runtimeIfaces.compactMap { sectionName, runtime -> WirelessNetworkItem? in
        guard !networks.contains(where: { $0.sectionName == sectionName }) else { return nil }
        return wirelessNetworkItem(sectionName: sectionName, config: [:], runtime: runtime, networkDevices: networkDevices)
    }
    .sorted { lhs, rhs in
        lhs.radioName == rhs.radioName ? lhs.sectionName < rhs.sectionName : lhs.radioName < rhs.radioName
    }

    return (radios + runtimeRadios, networks + runtimeOnlyNetworks)
}

private func wirelessRadioItem(name: String, config: [String: JSONValue], runtime: [String: JSONValue]) -> WirelessRadioItem {
    let runtimeConfig = runtime["config"]?.objectValue ?? [:]
    let iwinfo = runtime["iwinfo"]?.objectValue ?? [:]
    let mergedConfig = runtimeConfig.merging(config) { _, configured in configured }
    let disabled = boolOption(mergedConfig["disabled"]) || boolOption(runtime["disabled"])
    let up = boolOption(runtime["up"]) && !disabled
    let channel = jsonText(mergedConfig["channel"] ?? iwinfo["channel"]).ifBlank("auto")
    let band = jsonText(mergedConfig["band"]).ifBlank(wifiBandText(hwmode: jsonText(mergedConfig["hwmode"]), channel: channel))
    let htmode = jsonText(mergedConfig["htmode"]).ifBlank("auto")
    let country = jsonText(mergedConfig["country"] ?? iwinfo["country"]).ifBlank("-")
    let txPower = jsonText(mergedConfig["txpower"] ?? iwinfo["txpower"])
    let frequency = frequencyText(iwinfo["frequency"])
    var rows = [
        InfoRow(label: "Status", value: up ? "Up" : "Disabled/Down"),
        InfoRow(label: "Type", value: jsonText(mergedConfig["type"]).ifBlank("-")),
        InfoRow(label: "Channel", value: channel),
        InfoRow(label: "Band", value: band.ifBlank("-")),
        InfoRow(label: "HT mode", value: htmode),
        InfoRow(label: "Country", value: country),
        InfoRow(label: "TX power", value: txPower.isEmpty ? "" : "\(txPower) dBm"),
        InfoRow(label: "Frequency", value: frequency)
    ].filter { !$0.value.isEmpty }
    rows.append(contentsOf: wirelessExtraRows(config: mergedConfig, excluding: ["type", "channel", "band", "hwmode", "htmode", "country", "txpower", "disabled"]))
    return WirelessRadioItem(
        name: name,
        type: jsonText(mergedConfig["type"]).ifBlank("radio"),
        channel: channel,
        band: band,
        htmode: htmode,
        country: country,
        disabled: disabled,
        up: up,
        rows: rows
    )
}

private func wirelessRuntimeInterfaces(_ status: [String: JSONValue]) -> [String: [String: JSONValue]] {
    var result: [String: [String: JSONValue]] = [:]
    for (radioName, value) in status {
        let radio = value.objectValue ?? [:]
        let interfaces = radio["interfaces"]?.arrayValue ?? []
        for (index, item) in interfaces.enumerated() {
            var object = item.objectValue ?? [:]
            let sectionName = object["section"]?.stringValue
                ?? object["config"]?.objectValue?[".name"]?.stringValue
                ?? object["config"]?.objectValue?["name"]?.stringValue
                ?? "\(radioName).network\(index + 1)"
            object["_radio"] = .string(radioName)
            result[sectionName] = object
        }
    }
    return result
}

private func wirelessNetworkItem(sectionName: String, config: [String: JSONValue], runtime: [String: JSONValue], networkDevices: [String: JSONValue]) -> WirelessNetworkItem {
    let runtimeConfig = runtime["config"]?.objectValue ?? [:]
    let iwinfo = runtime["iwinfo"]?.objectValue ?? [:]
    let mergedConfig = runtimeConfig.merging(config) { _, configured in configured }
    let radioName = jsonText(mergedConfig["device"] ?? runtime["_radio"]).ifBlank("-")
    let interfaceName = jsonText(runtime["ifname"] ?? mergedConfig["ifname"]).ifBlank("-")
    let networkDevice = networkDevices[interfaceName]?.objectValue ?? [:]
    let disabled = boolOption(mergedConfig["disabled"])
    let up = (boolOption(runtime["up"]) || boolOption(networkDevice["isUp"])) && !disabled
    let ssid = jsonText(mergedConfig["ssid"] ?? iwinfo["ssid"]).ifBlank("-")
    let mode = jsonText(mergedConfig["mode"] ?? iwinfo["mode"]).ifBlank("-")
    let encryption = wirelessEncryptionText(configValue: mergedConfig["encryption"], iwinfoValue: iwinfo["encryption"])
    let network = jsonText(mergedConfig["network"]).ifBlank("-")
    let signal = signalText(iwinfo["signal"])
    var rows = [
        InfoRow(label: "Status", value: up ? "Up" : (disabled ? "Disabled" : "Down")),
        InfoRow(label: "SSID", value: ssid),
        InfoRow(label: "Mode", value: wirelessModeTitle(mode)),
        InfoRow(label: "Network", value: network),
        InfoRow(label: "Interface", value: interfaceName),
        InfoRow(label: "BSSID", value: jsonText(mergedConfig["bssid"] ?? iwinfo["bssid"])),
        InfoRow(label: "Encryption", value: encryption),
        InfoRow(label: "Channel", value: jsonText(iwinfo["channel"])),
        InfoRow(label: "Signal", value: signal),
        InfoRow(label: "Bitrate", value: bitrateText(iwinfo["bitrate"])),
        InfoRow(label: "Hidden", value: boolOption(mergedConfig["hidden"]) ? "Yes" : "No")
    ].filter { !$0.value.isEmpty && $0.value != "-" }
    rows.append(contentsOf: wirelessExtraRows(config: mergedConfig, excluding: ["device", "mode", "network", "ifname", "ssid", "bssid", "encryption", "key", "disabled", "hidden"]))
    return WirelessNetworkItem(
        sectionName: sectionName,
        radioName: radioName,
        interfaceName: interfaceName,
        ssid: ssid,
        mode: mode,
        network: network,
        encryption: encryption,
        disabled: disabled,
        hidden: boolOption(mergedConfig["hidden"]),
        up: up,
        signal: signal.ifBlank("-"),
        rows: rows
    )
}

private func wirelessExtraRows(config: [String: JSONValue], excluding keys: Set<String>) -> [InfoRow] {
    config
        .filter { key, _ in !key.hasPrefix(".") && !keys.contains(key) }
        .sorted { $0.key < $1.key }
        .compactMap { key, value -> InfoRow? in
            let text = key == "key" ? "••••••••" : jsonText(value)
            return text.isEmpty ? nil : InfoRow(label: key, value: text)
        }
}

private func wirelessScanTargets(device: Device, radioName: String?, radios: [WirelessRadioItem], networks: [WirelessNetworkItem]) -> [(radioName: String, interfaceName: String)] {
    let radioFilter = radioName?.trimmingCharacters(in: .whitespacesAndNewlines)
    let activeNetworks = networks.filter { network in
        network.interfaceName != "-" && network.up && (radioFilter == nil || network.radioName == radioFilter)
    }
    if !activeNetworks.isEmpty {
        return activeNetworks.map { ($0.radioName, $0.interfaceName) }
    }
    let devices = device.wifiDevices.filter { !$0.isEmpty }
    if !devices.isEmpty {
        return devices.map { interfaceName in
            let radio = networks.first { $0.interfaceName == interfaceName }?.radioName
                ?? radios.first(where: { radioFilter == nil || $0.name == radioFilter })?.name
                ?? radioFilter
                ?? "wifi"
            return (radio, interfaceName)
        }
    }
    return []
}

private func parseWirelessScanItems(results: [UbusResult], targets: [(radioName: String, interfaceName: String)]) -> [WirelessScanItem] {
    var items: [WirelessScanItem] = []
    for (index, result) in results.enumerated() {
        let radioName = targets[safe: index]?.radioName ?? "wifi"
        let entries = result.payload?.arrayValue
            ?? result.payload?.objectValue?["results"]?.arrayValue
            ?? result.payload?.objectValue?["scan"]?.arrayValue
            ?? []
        for entry in entries {
            let object = entry.objectValue ?? [:]
            items.append(WirelessScanItem(
                radioName: radioName,
                ssid: jsonText(object["ssid"]).ifBlank("<hidden>"),
                bssid: jsonText(object["bssid"] ?? object["mac"]).ifBlank("-"),
                mode: jsonText(object["mode"]).ifBlank("-"),
                channel: jsonText(object["channel"]).ifBlank("-"),
                signal: signalText(object["signal"]),
                quality: qualityText(quality: object["quality"], max: object["quality_max"]),
                encryption: wirelessEncryptionText(configValue: nil, iwinfoValue: object["encryption"])
            ))
        }
    }
    return items.sorted { lhs, rhs in
        if lhs.radioName != rhs.radioName { return lhs.radioName < rhs.radioName }
        let leftSignal = Int(lhs.signal.replacingOccurrences(of: " dBm", with: "")) ?? -999
        let rightSignal = Int(rhs.signal.replacingOccurrences(of: " dBm", with: "")) ?? -999
        return leftSignal > rightSignal
    }
}

private func boolOption(_ value: JSONValue?) -> Bool {
    value?.boolValue ?? value?.intValue.map { $0 != 0 } ?? false
}

private func boolOption(_ value: JSONValue?, defaultValue: Bool) -> Bool {
    guard let value else { return defaultValue }
    return value.boolValue ?? value.intValue.map { $0 != 0 } ?? defaultValue
}

private func wifiBandText(hwmode: String, channel: String) -> String {
    if hwmode.contains("11g") || hwmode == "2g" { return "2.4 GHz" }
    if hwmode.contains("11a") || hwmode == "5g" { return "5 GHz" }
    if let channel = Int(channel) {
        if channel <= 14 { return "2.4 GHz" }
        if channel >= 180 { return "6 GHz" }
        return "5 GHz"
    }
    return ""
}

private func wirelessModeTitle(_ mode: String) -> String {
    switch mode.lowercased() {
    case "ap", "master": return "Access Point"
    case "sta", "client": return "Client"
    case "adhoc": return "Ad-Hoc"
    case "mesh": return "Mesh"
    case "monitor": return "Monitor"
    default: return mode.ifBlank("-")
    }
}

private func wirelessEncryptionText(configValue: JSONValue?, iwinfoValue: JSONValue?) -> String {
    let config = jsonText(configValue)
    if !config.isEmpty, config != "none" {
        return config.uppercased()
    }
    if config == "none" {
        return "None"
    }
    guard let object = iwinfoValue?.objectValue else {
        return jsonText(iwinfoValue).ifBlank("None")
    }
    if boolOption(object["enabled"]) == false {
        return "None"
    }
    let wpa = jsonText(object["wpa"])
    let auth = jsonText(object["authentication"])
    let ciphers = jsonText(object["ciphers"])
    return [wpa.isEmpty ? "WPA" : "WPA\(wpa)", auth, ciphers]
        .filter { !$0.isEmpty }
        .joined(separator: " ")
        .ifBlank("Encrypted")
}

private func signalText(_ value: JSONValue?) -> String {
    guard let text = value?.stringValue, !text.isEmpty else { return "" }
    return text.contains("dBm") ? text : "\(text) dBm"
}

private func bitrateText(_ value: JSONValue?) -> String {
    guard let rate = value?.doubleValue else { return jsonText(value) }
    let mbps = rate > 10000 ? rate / 1000.0 : rate
    return "\(String(format: "%.1f", mbps)) Mbit/s"
}

private func frequencyText(_ value: JSONValue?) -> String {
    guard let freq = value?.doubleValue, freq > 0 else { return "" }
    let ghz = freq > 1000 ? freq / 1000.0 : freq
    return "\(String(format: "%.3f", ghz)) GHz"
}

private func qualityText(quality: JSONValue?, max: JSONValue?) -> String {
    guard let quality = quality?.doubleValue else { return "" }
    guard let max = max?.doubleValue, max > 0 else { return String(format: "%.0f", quality) }
    return "\(String(format: "%.0f", quality))/\(String(format: "%.0f", max))"
}

private func parseATMBridgeSupport(_ result: UbusResult?) -> Bool {
    execText(result).trimmingCharacters(in: .whitespacesAndNewlines) == "1"
}

private func parseInterfaceItems(_ payload: JSONValue?, devicesPayload: JSONValue? = nil) -> [InterfaceItem] {
    guard let interfaces = payload?.objectValue?["interface"]?.arrayValue else { return [] }
    let devices = devicesPayload?.objectValue ?? [:]
    return interfaces.compactMap { item in
        guard let object = item.objectValue else { return nil }
        let name = object["interface"]?.stringValue ?? object["l3_device"]?.stringValue ?? "-"
        let deviceName = object["l3_device"]?.stringValue ?? object["device"]?.stringValue ?? "-"
        let device = devices[deviceName]?.objectValue
        let stats = device?["stats"]?.objectValue
        let ipv4 = addressListText(object["ipv4-address"])
        let ipv6 = addressListText(object["ipv6-address"])
        let ipv6pd = addressListText(object["ipv6-prefix"]).ifBlank(addressListText(object["ipv6-prefix-assignment"]))
        let dns = jsonText(object["dns-server"])
        let gateway = defaultGatewayText(object["route"])
        var rows: [InfoRow] = [
            InfoRow(label: "Protocol", value: protocolText(object["proto"]?.stringValue ?? "")),
            InfoRow(label: "Device", value: deviceName),
            InfoRow(label: "Carrier", value: carrierText(device)),
            InfoRow(label: "MAC", value: deviceMacAddress(deviceName: deviceName, interface: object, device: device))
        ]
        if let uptime = object["uptime"]?.intValue, uptime > 0 {
            rows.append(InfoRow(label: "Uptime", value: formatDuration(uptime)))
        }
        if let stats {
            rows.append(InfoRow(label: "Received", value: trafficText(bytes: stats["rx_bytes"], packets: stats["rx_packets"])))
            rows.append(InfoRow(label: "Sent", value: trafficText(bytes: stats["tx_bytes"], packets: stats["tx_packets"])))
        }
        rows.append(contentsOf: [
            InfoRow(label: "IPv4", value: ipv4),
            InfoRow(label: "IPv6", value: ipv6),
            InfoRow(label: "IPv6-PD", value: ipv6pd),
            InfoRow(label: "DNS", value: dns),
            InfoRow(label: "Gateway", value: gateway)
        ])
        if object["dynamic"]?.boolValue == true {
            rows.append(InfoRow(label: "Information", value: "Virtual dynamic interface"))
        }
        if object["disabled"]?.boolValue == true {
            rows.append(InfoRow(label: "Information", value: "Interface is disabled"))
        }
        rows = rows.filter { !$0.value.isEmpty && $0.value != "-" && $0.value != "0" }
        return InterfaceItem(
            name: name,
            protocolName: object["proto"]?.stringValue ?? "-",
            deviceName: deviceName,
            up: object["up"]?.boolValue == true,
            uptimeSeconds: object["uptime"]?.intValue ?? 0,
            addresses: ipv4,
            rows: rows
        )
    }.sorted { $0.name < $1.name }
}

private func addressListText(_ value: JSONValue?) -> String {
    guard let array = value?.arrayValue else { return "" }
    return array.compactMap { entry -> String? in
        guard let object = entry.objectValue else { return entry.stringValue }
        let address = object["address"]?.stringValue ?? object["addr"]?.stringValue ?? ""
        guard !address.isEmpty else { return nil }
        if let mask = object["mask"]?.intValue ?? object["prefix"]?.intValue {
            return "\(address)/\(mask)"
        }
        return address
    }.joined(separator: "\n")
}

private func defaultGatewayText(_ value: JSONValue?) -> String {
    guard let routes = value?.arrayValue else { return "" }
    return routes.compactMap { route -> String? in
        guard let object = route.objectValue else { return nil }
        let target = object["target"]?.stringValue ?? ""
        let mask = object["mask"]?.intValue
        guard target == "0.0.0.0" || target == "::" || mask == 0 else { return nil }
        return object["nexthop"]?.stringValue ?? object["gateway"]?.stringValue
    }.joined(separator: "\n")
}

private func protocolText(_ proto: String) -> String {
    switch proto.lowercased() {
    case "static": return "Static address"
    case "dhcp": return "DHCP client"
    case "dhcpv6": return "DHCPv6 client"
    case "pppoe": return "PPPoE"
    case "none": return "Unmanaged"
    case "": return "-"
    default: return proto.uppercased()
    }
}

private func carrierText(_ device: [String: JSONValue]?) -> String {
    guard let carrier = device?["carrier"]?.boolValue else { return "" }
    return carrier ? "Present" : "Absent"
}

private func deviceMacAddress(deviceName: String, interface: [String: JSONValue], device: [String: JSONValue]?) -> String {
    [
        device?["macaddr"]?.stringValue,
        device?["mac"]?.stringValue,
        interface["macaddr"]?.stringValue,
        interface["mac"]?.stringValue,
        deviceName.contains(":") ? deviceName : nil
    ]
    .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
    .first { !$0.isEmpty } ?? ""
}

private func trafficText(bytes: JSONValue?, packets: JSONValue?) -> String {
    guard let byteCount = bytes?.intValue else { return "" }
    let packetText = packets?.intValue.map { " (\($0) packets)" } ?? ""
    return "\(formatBytes(byteCount))\(packetText)"
}

private func parseNetworkDeviceItems(runtimePayload: JSONValue?, networkConfigPayload: JSONValue?) -> [NetworkDeviceItem] {
    let runtime = runtimePayload?.objectValue ?? [:]
    let values = networkConfigValues(networkConfigPayload)
    let configured = values.compactMap { sectionName, value -> NetworkDeviceItem? in
        guard let object = value.objectValue,
              (object[".type"]?.stringValue ?? object["type"]?.stringValue) == "device" else {
            return nil
        }
        let name = jsonText(object["name"]).ifBlank(sectionName)
        let runtimeDevice = runtime[name]?.objectValue
        return networkDeviceItem(
            sectionName: sectionName,
            name: name,
            config: object,
            runtime: runtimeDevice,
            configured: true
        )
    }

    let configuredNames = Set(configured.map(\.name))
    let runtimeOnly = runtime.compactMap { name, value -> NetworkDeviceItem? in
        guard !configuredNames.contains(name), let object = value.objectValue else { return nil }
        if object["type"]?.stringValue == "wifi", object["isUp"]?.boolValue != true {
            return nil
        }
        return networkDeviceItem(sectionName: "dev:\(name)", name: name, config: nil, runtime: object, configured: false)
    }
    return (configured + runtimeOnly).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
}

private func networkDeviceItem(sectionName: String, name: String, config: [String: JSONValue]?, runtime: [String: JSONValue]?, configured: Bool) -> NetworkDeviceItem {
    let stats = runtime?["stats"]?.objectValue
    let type = jsonText(config?["type"] ?? runtime?["type"]).ifBlank("ethernet")
    var rows = [
        InfoRow(label: "Device", value: name),
        InfoRow(label: "Type", value: networkDeviceTypeText(type)),
        InfoRow(label: "Configured", value: configured ? "Yes" : "No"),
        InfoRow(label: "MAC", value: jsonText(config?["macaddr"] ?? runtime?["macaddr"] ?? runtime?["mac"])),
        InfoRow(label: "MTU", value: jsonText(config?["mtu"] ?? runtime?["mtu"])),
        InfoRow(label: "Carrier", value: carrierText(runtime))
    ]
    if let stats {
        rows.append(InfoRow(label: "Received", value: trafficText(bytes: stats["rx_bytes"], packets: stats["rx_packets"])))
        rows.append(InfoRow(label: "Sent", value: trafficText(bytes: stats["tx_bytes"], packets: stats["tx_packets"])))
    }
    rows.append(contentsOf: (config ?? [:])
        .filter { !$0.key.hasPrefix(".") && !["name", "type", "macaddr", "mtu"].contains($0.key) }
        .sorted { $0.key < $1.key }
        .map { InfoRow(label: $0.key, value: jsonText($0.value)) })
    rows = rows.filter { !$0.value.isEmpty && $0.value != "-" }
    return NetworkDeviceItem(sectionName: sectionName, name: name, type: type, configured: configured, rows: rows)
}

private func networkDeviceTypeText(_ type: String) -> String {
    switch type.lowercased() {
    case "bridge": return "Bridge device"
    case "8021q", "vlan": return "VLAN (802.1q)"
    case "8021ad": return "VLAN (802.1ad)"
    case "bonding": return "Aggregation device"
    case "tunnel": return "Tunnel device"
    case "macvlan": return "MAC VLAN"
    case "veth": return "Virtual Ethernet"
    case "vrf": return "VRF"
    case "wifi": return "Wireless device"
    default: return "Network device"
    }
}

private func parseNetworkGlobalRows(_ payload: JSONValue?) -> [InfoRow] {
    let globals = networkConfigValues(payload)
        .compactMap { name, value -> [String: JSONValue]? in
            guard let object = value.objectValue,
                  (object[".type"]?.stringValue ?? object["type"]?.stringValue) == "globals" else {
                return nil
            }
            var copy = object
            copy[".section"] = .string(name)
            return copy
        }
        .first ?? [:]
    let preferred: [(key: String, label: String, defaultValue: String)] = [
        ("ula_prefix", "IPv6 ULA-Prefix", ""),
        ("dhcp_default_duid", "Default DUID", ""),
        ("multipath", "Multi-Path TCP", "0"),
        ("tcp_l3mdev", "TCP Layer 3 Master Device (tcp_l3mdev) accept", "0"),
        ("udp_l3mdev", "UDP Layer 3 Master Device (udp_l3mdev) accept", "0"),
        ("packet_steering", "Packet Steering", "1"),
        ("steering_flows", "Steering flows (RPS)", "")
    ]
    var rows = preferred.map { key, label, defaultValue in
        InfoRow(label: label, value: jsonText(globals[key]).ifBlank(defaultValue))
    }
    rows.append(contentsOf: globals
        .filter { key, _ in !key.hasPrefix(".") && !preferred.contains(where: { $0.key == key }) }
        .sorted { $0.key < $1.key }
        .compactMap { key, value -> InfoRow? in
            let text = jsonText(value)
            return text.isEmpty ? nil : InfoRow(label: key, value: text)
        })
    return rows
}

private func parseNetworkGlobalSections(_ payload: JSONValue?) -> [OverviewSection] {
    let values = networkConfigValues(payload)
    var sections: [OverviewSection] = []

    let globalRows = parseNetworkGlobalRows(payload)
    if !globalRows.isEmpty {
        sections.append(OverviewSection(title: "Global network options", rows: globalRows))
    }

    let sortedSections = values.sorted {
        $0.key.localizedStandardCompare($1.key) == .orderedAscending
    }
    for (sectionName, value) in sortedSections {
        guard let object = value.objectValue else { continue }
        let type = object[".type"]?.stringValue ?? object["type"]?.stringValue ?? ""
        switch type {
        case "dsl":
            let rows = networkOptionRows(
                object,
                preferred: [
                    ("annex", "Annex"),
                    ("tone", "Tone"),
                    ("xfer_mode", "Encapsulation mode"),
                    ("line_mode", "DSL line mode"),
                    ("ds_snr_offset", "Downstream SNR offset"),
                    ("firmware", "Firmware File")
                ]
            )
            if !rows.isEmpty {
                let title = sectionName.hasPrefix("@") ? "DSL" : "DSL \(sectionName)"
                sections.append(OverviewSection(title: title, rows: rows))
            }

        case "atm-bridge":
            let rows = networkOptionRows(
                object,
                preferred: [
                    ("vci", "ATM Virtual Channel Identifier (VCI)"),
                    ("vpi", "ATM Virtual Path Identifier (VPI)"),
                    ("encaps", "Encapsulation mode"),
                    ("atmdev", "ATM device number"),
                    ("unit", "Bridge unit number"),
                    ("payload", "Forwarding mode")
                ]
            )
            if !rows.isEmpty {
                let unit = jsonText(object["unit"])
                let suffix = unit.isEmpty ? sectionName : "nas\(unit)"
                sections.append(OverviewSection(title: "ATM Bridge \(suffix)", rows: rows))
            }

        default:
            continue
        }
    }

    return sections
}

private func networkOptionRows(_ object: [String: JSONValue], preferred: [(key: String, label: String)]) -> [InfoRow] {
    var rows = preferred.compactMap { key, label -> InfoRow? in
        let value = jsonText(object[key])
        return value.isEmpty ? nil : InfoRow(label: label, value: value)
    }
    rows.append(contentsOf: object
        .filter { key, _ in !key.hasPrefix(".") && key != "type" && !preferred.contains(where: { $0.key == key }) }
        .sorted { $0.key < $1.key }
        .compactMap { key, value -> InfoRow? in
            let text = jsonText(value)
            return text.isEmpty ? nil : InfoRow(label: key, value: text)
        })
    return rows
}

private func loadWifiClientItems(client: OpenWrtClient, sessionId: String, device: Device) async -> [WifiClientItem] {
    var commands = [
        UbusCommand(objectName: "luci-rpc", method: "getHostHints"),
        UbusCommand(objectName: "luci-rpc", method: "getDHCPLeases")
    ]
    if device.wifiDevices.isEmpty {
        commands.append(UbusCommand(objectName: "iwinfo", method: "assoclist"))
    } else {
        commands.append(contentsOf: device.wifiDevices.map { UbusCommand(objectName: "iwinfo", method: "assoclist", params: ["device": .string($0)]) })
    }
    let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 10)
    let hostHints = results[safe: 0]?.payload?.objectValue ?? [:]
    let leases = results[safe: 1]?.payload
    let leaseNames = hostnamesFromLeases(leases)
    let assocResults = results.dropFirst(2)
    var items: [WifiClientItem] = []
    for (offset, result) in assocResults.enumerated() {
        let interfaceName = device.wifiDevices[safe: offset] ?? "wifi"
        if let object = result.payload?.objectValue {
            for (mac, value) in object {
                let clientObject = value.objectValue ?? [:]
                let normalized = mac.uppercased()
                let hostname = leaseNames[normalized]
                    ?? hostHints[mac]?.objectValue?["name"]?.stringValue
                    ?? hostHints[normalized]?.objectValue?["name"]?.stringValue
                    ?? "-"
                items.append(WifiClientItem(
                    interfaceName: interfaceName,
                    mac: mac,
                    hostname: hostname,
                    signal: clientObject["signal"]?.stringValue ?? clientObject["rssi"]?.stringValue ?? "-",
                    rxRate: rateText(clientObject["rx_rate"]),
                    txRate: rateText(clientObject["tx_rate"])
                ))
            }
        } else if let array = result.payload?.arrayValue {
            for value in array {
                let object = value.objectValue ?? [:]
                let mac = object["mac"]?.stringValue ?? object["addr"]?.stringValue ?? "-"
                let normalized = mac.uppercased()
                items.append(WifiClientItem(
                    interfaceName: interfaceName,
                    mac: mac,
                    hostname: leaseNames[normalized] ?? "-",
                    signal: object["signal"]?.stringValue ?? "-",
                    rxRate: rateText(object["rx_rate"]),
                    txRate: rateText(object["tx_rate"])
                ))
            }
        }
    }
    return items.sorted { $0.interfaceName == $1.interfaceName ? $0.mac < $1.mac : $0.interfaceName < $1.interfaceName }
}

private func hostnamesFromLeases(_ value: JSONValue?) -> [String: String] {
    let arrays = [
        value?.arrayValue,
        value?.objectValue?["leases"]?.arrayValue,
        value?.objectValue?["dhcp_leases"]?.arrayValue
    ].compactMap { $0 }
    var result: [String: String] = [:]
    for array in arrays {
        for item in array {
            let object = item.objectValue ?? [:]
            let mac = (object["macaddr"]?.stringValue ?? object["mac"]?.stringValue ?? "").uppercased()
            let hostname = object["hostname"]?.stringValue ?? object["name"]?.stringValue ?? ""
            if !mac.isEmpty, !hostname.isEmpty {
                result[mac] = hostname
            }
        }
    }
    return result
}

private func rateText(_ value: JSONValue?) -> String {
    if let object = value?.objectValue {
        if let rate = object["rate"]?.doubleValue {
            return "\(String(format: "%.1f", rate / 1000.0)) Mbit/s"
        }
        return object.map { "\($0.key)=\($0.value.stringValue ?? "-")" }.joined(separator: " ")
    }
    return value?.stringValue ?? "-"
}

private func activeZafiroConfigName(_ services: [ServiceItem]) -> String {
    if services.contains(where: { $0.name.localizedCaseInsensitiveContains("passwall2") }) {
        return "passwall2"
    }
    return "passwall"
}

private func zafiroConfigName(client: OpenWrtClient, sessionId: String) async -> String {
    let services = await loadServiceItems(client: client, sessionId: sessionId)
    return activeZafiroConfigName(services)
}

private func loadZafiroIndexStatus(client: OpenWrtClient, sessionId: String, preferredConfigName: String) async -> JSONValue? {
    for name in uniqueOrdered(["passwall", preferredConfigName, "passwall2"]) {
        let payload = await client.getLuciJSON(sessionId: sessionId, path: "admin/services/\(name)/index_status", timeoutSeconds: 5)
        if let object = payload?.objectValue, !object.isEmpty {
            return payload
        }
    }
    return nil
}

private func uniqueOrdered(_ values: [String]) -> [String] {
    var seen: Set<String> = []
    return values.filter { seen.insert($0).inserted }
}

private func callInitAction(client: OpenWrtClient, sessionId: String, name: String, action: String) async -> UbusResult? {
    await client.callUbus(sessionId, commands: [
        UbusCommand(objectName: "rc", method: "init", params: ["name": .string(name), "action": .string(action)])
    ], timeoutSeconds: 10).first
}

private func loadZafiroLog(client: OpenWrtClient, sessionId: String, configName: String) async -> String {
    for name in Array(Set(["passwall", configName, "passwall2"])) {
        let text = await client.getLuciText(sessionId: sessionId, path: "admin/services/\(name)/get_log", timeoutSeconds: 8)
        if !text.isEmpty, !text.localizedCaseInsensitiveContains("<html") {
            return normalizedLogText(text)
        }
    }
    for path in ["/tmp/log/passwall.log", "/tmp/log/passwall2.log"] {
        let result = await client.callUbus(sessionId, commands: [fileReadCommand(path)], timeoutSeconds: 8).first
        let text = fileReadText(result)
        if !text.isEmpty {
            return normalizedLogText(text)
        }
    }
    return ""
}

private func loadZafiroLuciLog(client: OpenWrtClient, sessionId: String, configName: String, path: String, fallbackFile: String) async -> String {
    for name in uniqueOrdered([configName, "passwall", "passwall2"]) {
        let text = await client.getLuciText(sessionId: sessionId, path: "admin/services/\(name)/\(path)", timeoutSeconds: 8)
        if !text.isEmpty, !text.localizedCaseInsensitiveContains("<html") {
            return normalizedLogText(text)
        }
    }
    let result = await client.callUbus(sessionId, commands: [fileReadCommand(fallbackFile)], timeoutSeconds: 10).first
    return normalizedLogText(fileReadText(result))
}

private func systemLogCommands(lines: Int? = 1000) -> [UbusCommand] {
    var params: [String: JSONValue] = ["oneshot": .bool(true), "stream": .bool(false)]
    if let lines {
        params["lines"] = .number(Double(lines))
    }
    return [
        UbusCommand(objectName: "log", method: "read", params: params),
        fileExecCommand("/usr/libexec/syslog-wrapper"),
        fileExecCommand("/bin/sh", "-c", systemLogFallbackScript(lines: lines))
    ]
}

private func systemLogFallbackScript(lines: Int?) -> String {
    if let lines {
        return "log_file=$(uci -q get system.@system[0].log_file 2>/dev/null); if [ -n \"$log_file\" ] && [ -f \"$log_file\" ]; then /usr/bin/tail -n \(lines) \"$log_file\" 2>/dev/null || /bin/tail -n \(lines) \"$log_file\"; elif [ -x /sbin/logread ]; then /sbin/logread -l \(lines) -e ^; else /usr/sbin/logread -l \(lines) -e ^; fi"
    }
    return "log_file=$(uci -q get system.@system[0].log_file 2>/dev/null); if [ -n \"$log_file\" ] && [ -f \"$log_file\" ]; then /bin/cat \"$log_file\"; elif [ -x /sbin/logread ]; then /sbin/logread -e ^; else /usr/sbin/logread -e ^; fi"
}

private func systemLogText(primary: JSONValue?, fallbacks: [String]) -> String {
    let formatted = formattedSystemLogLines(primary).joined(separator: "\n")
    let primaryText = formatted.ifBlank(primary.map(logPayloadText) ?? "")
    let fallback = fallbacks
        .map(normalizedLogText)
        .first { !$0.isEmpty } ?? ""
    return normalizedLogText(primaryText.ifBlank(fallback)).ifBlank("No log data")
}

private func formattedSystemLogLines(_ payload: JSONValue?) -> [String] {
    let entries = payload?.objectValue?["log"]?.arrayValue
        ?? payload?.objectValue?["result"]?.arrayValue
        ?? payload?.arrayValue
        ?? []

    return entries.compactMap { entry -> String? in
        guard let object = entry.objectValue else { return entry.stringValue }
        let message = jsonText(object["msg"] ?? object["message"]).ifBlank(jsonText(object["text"]))
        guard !message.isEmpty else { return nil }

        let priority = jsonText(object["priority"]).ifBlank(jsonText(object["prio"]))
        let priorityValue = Int(priority)
        let facility = priorityValue.map { syslogFacilityName($0 / 8) } ?? "unknown"
        let severity = priorityValue.map { syslogSeverityName($0 % 8) } ?? "unknown"
        let timestamp = formattedSystemLogTime(object["time"]?.doubleValue)
        return "[\(timestamp)] \(facility).\(severity): \(message)"
    }
}

private func logPayloadText(_ payload: JSONValue) -> String {
    if let object = payload.objectValue {
        return object["stdout"]?.stringValue
            ?? object["data"]?.stringValue
            ?? object["log"]?.stringValue
            ?? payload.stringValue
            ?? payload.prettyPrinted
    }
    return payload.stringValue ?? payload.prettyPrinted
}

private func formattedSystemLogTime(_ value: Double?) -> String {
    guard let value, value > 0 else { return "-" }
    let seconds = value > 10_000_000_000 ? value / 1000 : value
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    formatter.timeStyle = .medium
    return formatter.string(from: Date(timeIntervalSince1970: seconds))
}

private func syslogFacilityName(_ value: Int) -> String {
    switch value {
    case 0: "kern"
    case 1: "user"
    case 2: "mail"
    case 3: "daemon"
    case 4: "auth"
    case 5: "syslog"
    case 6: "lpr"
    case 7: "news"
    case 8: "uucp"
    case 9, 15: "cron"
    case 10: "authpriv"
    case 11: "ftp"
    case 12: "ntp"
    case 13: "security"
    case 14: "console"
    case 16...23: "local\(value - 16)"
    default: "unknown"
    }
}

private func syslogSeverityName(_ value: Int) -> String {
    switch value {
    case 0: "emerg"
    case 1: "alert"
    case 2: "crit"
    case 3: "err"
    case 4: "warn"
    case 5: "notice"
    case 6: "info"
    case 7: "debug"
    default: "unknown"
    }
}

private func kernelLogText(_ text: String) -> String {
    normalizedLogText(text).ifBlank("No log data")
}

private func normalizedLogText(_ text: String) -> String {
    htmlDecoded(text)
        .replacingOccurrences(of: "\r\n", with: "\n")
        .replacingOccurrences(of: "\r", with: "\n")
        .replacingOccurrences(of: "<br />", with: "\n")
        .replacingOccurrences(of: "<br/>", with: "\n")
        .replacingOccurrences(of: "<br>", with: "\n")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func boundedLogText(_ text: String, maxLines: Int = 300, maxCharacters: Int = 80_000) -> String {
    let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !normalized.isEmpty else { return "No log data" }

    let lines = normalized.components(separatedBy: .newlines)
    var bounded = lines.suffix(maxLines).joined(separator: "\n")
    if bounded.count > maxCharacters {
        bounded = String(bounded.suffix(maxCharacters))
        if let newline = bounded.firstIndex(of: "\n") {
            bounded = String(bounded[bounded.index(after: newline)...])
        }
    }
    return bounded
}

private func fileExecCommand(_ command: String, _ params: String...) -> UbusCommand {
    fileExecCommand(command, params: params)
}

private func fileExecCommand(_ command: String, params: [String]) -> UbusCommand {
    UbusCommand(objectName: "file", method: "exec", params: [
        "command": .string(command),
        "params": .array(params.map { .string($0) }),
        "env": .null
    ])
}

private func fileReadCommand(_ path: String) -> UbusCommand {
    UbusCommand(objectName: "file", method: "read", params: ["path": .string(path)])
}

private func readRemoteTextFile(client: OpenWrtClient, sessionId: String, path: String) async -> String {
    let result = await client.callUbus(sessionId, commands: [fileReadCommand(path)], timeoutSeconds: 10).first
    let text = fileReadText(result)
    if !text.isEmpty {
        return text
    }
    let fallback = await client.callUbus(sessionId, commands: [fileExecCommand("/bin/cat", path)], timeoutSeconds: 10).first
    return execText(fallback)
}

private func readSysupgradeBackupList(client: OpenWrtClient, sessionId: String) async -> String {
    let result = await client.callUbus(
        sessionId,
        commands: [fileExecCommand("/sbin/sysupgrade", "--list-backup")],
        timeoutSeconds: 30
    ).first
    let text = execText(result).trimmingCharacters(in: .whitespacesAndNewlines)
    if !text.isEmpty {
        return text
    }
    if let result, result.status != .ok {
        return result.detail.ifBlank(result.status.message)
    }
    return "No data"
}

private func writeRemoteTextFile(client: OpenWrtClient, sessionId: String, path: String, text: String, mode: String? = nil) async -> String {
    var commands = [
        UbusCommand(objectName: "file", method: "write", params: [
            "path": .string(path),
            "data": .string(text)
        ])
    ]
    if let mode, !mode.isEmpty {
        commands.append(fileExecCommand("/bin/chmod", mode, path))
    }
    let results = await client.callUbus(sessionId, commands: commands, timeoutSeconds: 15)
    if results.allSatisfy({ $0.resultCode == 0 }) {
        return ""
    }
    let encoded = Data(text.utf8).base64EncodedString()
    return await client.executeCgiExec(
        sessionId: sessionId,
        command: "printf %s \(shellQuote(encoded)) | /usr/bin/base64 -d > \(shellQuote(path)); \(mode.map { "/bin/chmod \($0) \(shellQuote(path)); " } ?? "")true",
        includeStderr: true,
        timeoutSeconds: 20
    )
}

private func normalizedScriptText(_ text: String) -> String {
    text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\r\n", with: "\n") + "\n"
}

private func parseLedConfigurationState(results: [UbusResult]) -> LedConfigurationState {
    let ledPayload = results[safe: 0]?.payload?.objectValue ?? [:]
    let leds = ledPayload.keys.sorted()
    let triggers = Array(Set(ledPayload.values.flatMap { value -> [String] in
        value.objectValue?["triggers"]?.arrayValue?.compactMap { $0.stringValue } ?? []
    })).sorted()
    let sections = uciSections(results[safe: 1]?.payload)
    let entries = sections.sorted { $0.key < $1.key }.compactMap { name, section -> LedConfigEntry? in
        guard jsonText(section[".type"] ?? section["type"]) == "led" else { return nil }
        let rows = [
            InfoRow(label: "Name", value: jsonText(section["name"])),
            InfoRow(label: "LED Name", value: jsonText(section["sysfs"])),
            InfoRow(label: "Trigger", value: jsonText(section["trigger"])),
            InfoRow(label: "Interval", value: jsonText(section["interval"]))
        ].filter { !$0.value.isEmpty }
        return LedConfigEntry(
            sectionName: name,
            name: jsonText(section["name"]),
            sysfs: jsonText(section["sysfs"]),
            trigger: jsonText(section["trigger"]),
            interval: jsonText(section["interval"]).ifBlank("50"),
            rows: rows
        )
    }
    return LedConfigurationState(
        leds: leds,
        triggers: triggers.ifEmpty(["none", "default-on", "timer", "heartbeat", "netdev"]),
        entries: entries,
        rawText: [
            "[leds]",
            results[safe: 0]?.payload?.prettyPrinted ?? "",
            "[system uci]",
            results[safe: 1]?.payload?.prettyPrinted ?? ""
        ].joined(separator: "\n")
    )
}

private func parseMountState(results: [UbusResult], filesystems: String) -> MountState {
    let devicesText = summarizeArray(results[safe: 0]?.payload, limit: 80)
    let mounts = results[safe: 1]?.payload?.arrayValue ?? results[safe: 1]?.payload?.objectValue?["result"]?.arrayValue ?? []
    let fstab = uciSections(results[safe: 2]?.payload)
    let global = firstUciSection(fstab, type: "global") ?? fstab["@global[0]"] ?? [:]
    let globalValues: [String: String] = [
        "anon_swap": boolOption(global["anon_swap"]) ? "1" : "0",
        "anon_mount": boolOption(global["anon_mount"]) ? "1" : "0",
        "auto_swap": boolOption(global["auto_swap"], defaultValue: true) ? "1" : "0",
        "auto_mount": boolOption(global["auto_mount"], defaultValue: true) ? "1" : "0",
        "check_fs": boolOption(global["check_fs"]) ? "1" : "0"
    ]
    let mountedRows = mounts.compactMap { value -> InfoRow? in
        guard let object = value.objectValue else { return nil }
        let device = jsonText(object["device"]).ifBlank(jsonText(object["filesystem"]))
        let mount = jsonText(object["mount"]).ifBlank(jsonText(object["target"]))
        let size = object["size"]?.intValue ?? 0
        let free = object["free"]?.intValue ?? object["avail"]?.intValue ?? 0
        let used = max(size - free, 0)
        let usage = size > 0 ? usageText(used: used, total: size) : jsonText(object["used"])
        return InfoRow(label: mount.ifBlank(device.ifBlank("Mounted filesystem")), value: [device, usage].filter { !$0.isEmpty }.joined(separator: " / "))
    }
    let mountedFilesystems = mounts.compactMap { value -> MountedFilesystemItem? in
        guard let object = value.objectValue else { return nil }
        let device = jsonText(object["device"]).ifBlank(jsonText(object["filesystem"]))
        let mount = jsonText(object["mount"]).ifBlank(jsonText(object["target"]))
        let size = object["size"]?.intValue ?? 0
        let free = object["free"]?.intValue ?? object["avail"]?.intValue ?? 0
        let avail = object["avail"]?.intValue ?? free
        let used = max(size - free, 0)
        let availableText = size > 0 ? "\(formatBytes(avail)) / \(formatBytes(size))" : jsonText(object["available"])
        let usedText = size > 0 ? "\(String(format: "%.1f", Double(used) / Double(size) * 100))% (\(formatBytes(used)))" : jsonText(object["used"])
        return MountedFilesystemItem(
            device: device.ifBlank("-"),
            mountPoint: mount.ifBlank("-"),
            available: availableText.ifBlank("-"),
            used: usedText.ifBlank("-"),
            canUnmount: mountCanUnmount(mount)
        )
    }
    let mountEntries = fstab.sorted { $0.key < $1.key }.compactMap { name, section -> InfoRow? in
        guard jsonText(section[".type"] ?? section["type"]) == "mount" else { return nil }
        let target = jsonText(section["target"])
        let source = jsonText(section["uuid"]).ifBlank(jsonText(section["label"]).ifBlank(jsonText(section["device"])))
        let enabled = boolOption(section["enabled"]) ? "enabled" : "disabled"
        return InfoRow(label: target.ifBlank(name), value: [source, jsonText(section["fstype"]).ifBlank("auto"), enabled].filter { !$0.isEmpty }.joined(separator: " / "))
    }
    let swapEntries = fstab.sorted { $0.key < $1.key }.compactMap { name, section -> InfoRow? in
        guard jsonText(section[".type"] ?? section["type"]) == "swap" else { return nil }
        let source = jsonText(section["uuid"]).ifBlank(jsonText(section["label"]).ifBlank(jsonText(section["device"])))
        let enabled = boolOption(section["enabled"]) ? "enabled" : "disabled"
        return InfoRow(label: name, value: [source, enabled].filter { !$0.isEmpty }.joined(separator: " / "))
    }
    let mountConfigs = fstab.sorted { $0.key < $1.key }.compactMap { name, section -> MountConfigEntry? in
        guard jsonText(section[".type"] ?? section["type"]) == "mount" else { return nil }
        return mountConfigEntry(name: name, type: "mount", section: section)
    }
    let swapConfigs = fstab.sorted { $0.key < $1.key }.compactMap { name, section -> MountConfigEntry? in
        guard jsonText(section[".type"] ?? section["type"]) == "swap" else { return nil }
        return mountConfigEntry(name: name, type: "swap", section: section)
    }
    return MountState(
        globalRows: [
            InfoRow(label: "Anonymous Swap", value: enabledText(global["anon_swap"]).ifBlank("Disabled")),
            InfoRow(label: "Anonymous Mount", value: enabledText(global["anon_mount"]).ifBlank("Disabled")),
            InfoRow(label: "Automount Swap", value: enabledText(global["auto_swap"]).ifBlank("Enabled")),
            InfoRow(label: "Automount Filesystem", value: enabledText(global["auto_mount"]).ifBlank("Enabled")),
            InfoRow(label: "Check filesystems before mount", value: enabledText(global["check_fs"]).ifBlank("Disabled"))
        ],
        mountedRows: mountedRows,
        mountedFilesystems: mountedFilesystems,
        mountEntries: mountEntries,
        swapEntries: swapEntries,
        globalValues: globalValues,
        mountConfigs: mountConfigs,
        swapConfigs: swapConfigs,
        devicesText: devicesText,
        filesystems: filesystems
    )
}

private func mountConfigEntry(name: String, type: String, section: [String: JSONValue]) -> MountConfigEntry {
    let preferred: [(String, String)] = [
        ("enabled", "Enabled"),
        ("uuid", "UUID"),
        ("label", "Label"),
        ("device", "Device"),
        ("target", "Mount point"),
        ("fstype", "Filesystem"),
        ("options", "Mount options"),
        ("freq", "Dump"),
        ("passno", "Pass")
    ]
    let rows = preferred.compactMap { key, label -> InfoRow? in
        let text = key == "enabled" ? (boolOption(section[key], defaultValue: true) ? "enabled" : "disabled") : jsonText(section[key])
        return text.isEmpty ? nil : InfoRow(label: label, value: text)
    }
    return MountConfigEntry(
        sectionName: name,
        type: type,
        enabled: boolOption(section["enabled"], defaultValue: true),
        uuid: jsonText(section["uuid"]),
        label: jsonText(section["label"]),
        device: jsonText(section["device"]),
        target: jsonText(section["target"]),
        fstype: jsonText(section["fstype"]),
        options: jsonText(section["options"]).ifBlank("defaults"),
        freq: jsonText(section["freq"]),
        passno: jsonText(section["passno"]),
        rows: rows
    )
}

private func mountCanUnmount(_ mountPoint: String) -> Bool {
    guard !mountPoint.isEmpty else { return false }
    if mountPoint == "/" || mountPoint == "/overlay" || mountPoint == "/rom" {
        return false
    }
    if mountPoint == "/tmp" || mountPoint.hasPrefix("/tmp/") {
        return false
    }
    if mountPoint == "/dev" || mountPoint.hasPrefix("/dev/") {
        return false
    }
    return true
}

private func firmwareRows(boardPayload: JSONValue?) -> [InfoRow] {
    let board = boardPayload?.objectValue ?? [:]
    let release = board["release"]?.objectValue ?? [:]
    return [
        InfoRow(label: "Hostname", value: jsonText(board["hostname"])),
        InfoRow(label: "Model", value: jsonText(board["model"])),
        InfoRow(label: "Target", value: jsonText(release["target"])),
        InfoRow(label: "OpenWrt", value: jsonText(release["description"])),
        InfoRow(label: "Kernel", value: jsonText(board["kernel"]))
    ].filter { !$0.value.isEmpty }
}

private func parseMtdBlocks(_ text: String) -> [MtdBlockItem] {
    let pattern = #"^mtd(\d+):\s+[0-9a-fA-F]+\s+[0-9a-fA-F]+\s+"([^"]+)""#
    let regex = try? NSRegularExpression(pattern: pattern)
    return text.components(separatedBy: .newlines).compactMap { line -> MtdBlockItem? in
        guard let match = regex?.firstMatch(in: line, range: NSRange(line.startIndex..<line.endIndex, in: line)),
              let numberRange = Range(match.range(at: 1), in: line),
              let nameRange = Range(match.range(at: 2), in: line) else {
            return nil
        }
        return MtdBlockItem(number: String(line[numberRange]), name: String(line[nameRange]))
    }
}

private func mtdRows(_ text: String) -> [InfoRow] {
    parseMtdBlocks(text).map { InfoRow(label: "mtd\($0.number)", value: $0.name) }
}

private func attendedRows(_ results: [UbusResult]) -> [InfoRow] {
    let board = results[safe: 0]?.payload?.objectValue ?? [:]
    let release = board["release"]?.objectValue ?? [:]
    let version = results[safe: 1]?.payload?.objectValue ?? [:]
    return [
        InfoRow(label: "Distribution", value: jsonText(release["distribution"])),
        InfoRow(label: "Version", value: jsonText(release["version"])),
        InfoRow(label: "Revision", value: jsonText(release["revision"])),
        InfoRow(label: "Target", value: jsonText(release["target"])),
        InfoRow(label: "LuCI", value: [jsonText(version["branch"]), jsonText(version["revision"])].filter { !$0.isEmpty }.joined(separator: " "))
    ].filter { !$0.value.isEmpty }
}

private func attendedSysupgradeConfig(_ payload: JSONValue?) -> (server: [String: String], client: [String: String]) {
    let sections = uciSections(payload)
    let server = firstUciSection(sections, type: "server") ?? sections["@server[0]"] ?? sections["server"] ?? [:]
    let client = firstUciSection(sections, type: "client") ?? sections["@client[0]"] ?? sections["client"] ?? [:]
    return (
        server: [
            "url": jsonText(server["url"]),
            "rebuilder": jsonText(server["rebuilder"]).replacingOccurrences(of: ", ", with: "\n")
        ],
        client: [
            "login_check_for_upgrades": boolOption(client["login_check_for_upgrades"]) ? "1" : "0",
            "auto_search": boolOption(client["auto_search"], defaultValue: true) ? "1" : "0",
            "advanced_mode": boolOption(client["advanced_mode"]) ? "1" : "0"
        ]
    )
}

private func attendedCurrentRunningText(_ boardPayload: JSONValue?) -> String {
    let release = boardPayload?.objectValue?["release"]?.objectValue ?? [:]
    let version = jsonText(release["version"])
    let revision = jsonText(release["revision"])
    guard !version.isEmpty || !revision.isEmpty else { return "" }
    return "Currently running: \(version) - \(revision)"
}

private func attendedSysupgradeCheckResult(
    packagePayload: JSONValue?,
    boardPayload: JSONValue?,
    luciPayload: JSONValue?,
    config: (server: [String: String], client: [String: String])
) async -> String {
    let board = boardPayload?.objectValue ?? [:]
    let release = board["release"]?.objectValue ?? [:]
    let packageInfo = packagePayload?.objectValue ?? [:]
    let packages = packageInfo["packages"]?.objectValue ?? [:]
    let version = jsonText(release["version"])
    let revision = jsonText(release["revision"])
    let target = jsonText(release["target"])
    let profile = jsonText(board["board_name"])
    let branch = attendedSysupgradeBranch(version)
    let advancedMode = (config.client["advanced_mode"] ?? "0").uciBool
    let serverURL = attendedSysupgradeServerURL(config.server["url"])

    guard !version.isEmpty, !revision.isEmpty, !target.isEmpty else {
        return "Unable to determine firmware version, revision, or target from system board data."
    }
    guard let url = attendedSysupgradeCheckURL(serverURL: serverURL, version: version, target: target) else {
        return "Invalid sysupgrade server URL: \(serverURL)"
    }

    let response = await fetchAttendedSysupgradeJSON(url)
    guard response.ok else {
        return [
            "Error connecting to upgrade server",
            "Could not reach API at \"\(url.absoluteString)\". Please try again later.",
            response.text
        ].filter { !$0.isEmpty }.joined(separator: "\n")
    }

    var candidates: [(version: String, revision: String?)] = []
    if version.hasSuffix("SNAPSHOT") {
        let remoteRevision = jsonText(response.json?.objectValue?["revision"])
        if attendedSysupgradeRevisionCount(revision) < attendedSysupgradeRevisionCount(remoteRevision) {
            candidates.append((version, remoteRevision))
        }
    } else {
        let latest = (response.json?.objectValue?["latest"]?.arrayValue ?? [])
            .compactMap { $0.stringValue }
            .sorted()
            .reversed()
        for remoteVersion in latest {
            let remoteBranch = attendedSysupgradeBranch(remoteVersion)
            if version == remoteVersion {
                break
            }
            candidates.insert((remoteVersion, nil), at: 0)
            if branch == remoteBranch {
                break
            }
        }
    }

    if advancedMode {
        candidates.insert((version, revision), at: 0)
    }

    if candidates.isEmpty {
        return "No upgrade available\nThe device runs the latest firmware version \(version) - \(revision)"
    }

    var lines = [
        "New firmware upgrade available",
        "Currently running: \(version) - \(revision)",
        "Select firmware version:"
    ]
    lines.append(contentsOf: candidates.map { candidate in
        let label = [candidate.version, candidate.revision].compactMap { $0 }.joined(separator: " - ")
        if candidate.version == version && candidate.revision == revision {
            return "[installed] \(label)"
        }
        return label
    })
    if advancedMode {
        lines.append("Board Name / Profile: \(profile)")
        lines.append("Packages: \(packages.keys.sorted().joined(separator: ", "))")
    }
    let luciVersion = jsonText(packages["luci-app-attendedsysupgrade"]).ifBlank(jsonText(luciPayload?.objectValue?["revision"]))
    if !luciVersion.isEmpty {
        lines.append("Client: luci/\(luciVersion)")
    }
    return lines.joined(separator: "\n")
}

private func attendedSysupgradeBranch(_ version: String) -> String {
    version.replacingOccurrences(of: "-SNAPSHOT", with: "")
        .split(separator: ".")
        .prefix(2)
        .joined(separator: ".")
}

private func attendedSysupgradeRevisionCount(_ revision: String) -> Int {
    let trimmed = revision.trimmingCharacters(in: .whitespacesAndNewlines)
    let withoutPrefix = trimmed.hasPrefix("r") ? String(trimmed.dropFirst()) : trimmed
    return Int(withoutPrefix.split(separator: "-").first ?? "") ?? 0
}

private func attendedSysupgradeServerURL(_ value: String?) -> String {
    let trimmed = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.ifBlank(defaultAttendedSysupgradeServerURL).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
}

private func attendedSysupgradeCheckURL(serverURL: String, version: String, target: String) -> URL? {
    if version.hasSuffix("SNAPSHOT") {
        return URL(string: "\(serverURL)/api/v1/revision/\(version)/\(target)")
    }
    return URL(string: "\(serverURL)/api/v1/overview")
}

private func fetchAttendedSysupgradeJSON(_ url: URL) async -> (ok: Bool, json: JSONValue?, text: String) {
    do {
        var request = URLRequest(url: url, timeoutInterval: 30)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        let (data, response) = try await URLSession.shared.data(for: request)
        let text = String(data: data, encoding: .utf8) ?? ""
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(statusCode),
              let object = try? JSONSerialization.jsonObject(with: data) else {
            return (false, nil, text)
        }
        return (true, JSONValue(any: object), text)
    } catch {
        return (false, nil, error.localizedDescription)
    }
}

private func loadZafiroRuleListText(client: OpenWrtClient, sessionId: String, configName: String, key: String) async -> String {
    if let text = await loadZafiroRuleListTextFromPage(client: client, sessionId: sessionId, configName: configName, key: key), !text.isEmpty {
        return text
    }

    if let readType = zafiroReadonlyRuleType(key) {
        for name in uniqueOrdered([configName, "passwall", "passwall2"]) {
            let text = await client.getLuciText(sessionId: sessionId, path: "admin/services/\(name)/read_rulelist", params: ["type": readType], timeoutSeconds: 12)
            if !text.isEmpty, !text.localizedCaseInsensitiveContains("<html") {
                return text
            }
        }
    }

    if let path = zafiroRuleListPath(key) {
        return await loadZafiroRuleFileText(client: client, sessionId: sessionId, path: path)
    }

    return ""
}

private func loadZafiroRuleListTextFromPage(client: OpenWrtClient, sessionId: String, configName: String, key: String) async -> String? {
    let textareaIds = zafiroRuleListTextareaIds(key)
    guard !textareaIds.isEmpty else { return nil }

    for name in uniqueOrdered([configName, "passwall", "passwall2"]) {
        let html = await client.getLuciText(sessionId: sessionId, path: "admin/services/\(name)/rule_list", timeoutSeconds: 15)
        guard !html.isEmpty, html.localizedCaseInsensitiveContains("<textarea") else { continue }
        for id in textareaIds {
            if let text = zafiroTextareaValue(from: html, id: id) {
                return text
            }
        }
    }

    return nil
}

private func loadZafiroRuleFileText(client: OpenWrtClient, sessionId: String, path: String) async -> String {
    let result = await client.callUbus(sessionId, commands: [fileReadCommand(path)], timeoutSeconds: 8).first
    let text = fileReadText(result)
    if result?.resultCode == 0, !text.isEmpty {
        return text
    }
    let fallback = await client.callUbus(sessionId, commands: [fileExecCommand("/bin/cat", path)], timeoutSeconds: 8).first
    return execText(fallback)
}

private func zafiroRuleListTextareaIds(_ key: String) -> [String] {
    switch key {
    case "route_hosts":
        return ["hosts", "cbid.passwall.@global_rules[0].hosts"]
    case "gfwlist":
        return ["gfw_textarea"]
    case "chnlist":
        return ["chn_textarea"]
    case "chnroute":
        return ["chnroute_textarea"]
    default:
        return [key, "cbid.passwall.@global_rules[0].\(key)"]
    }
}

private func zafiroTextareaValue(from html: String, id: String) -> String? {
    let escaped = NSRegularExpression.escapedPattern(for: id)
    let patterns = [
        #"<textarea\b[^>]*\bid\s*=\s*['"]"# + escaped + #"['"][^>]*>([\s\S]*?)</textarea>"#,
        #"<textarea\b[^>]*\bname\s*=\s*['"]"# + escaped + #"['"][^>]*>([\s\S]*?)</textarea>"#,
        #"<textarea\b(?=[^>]*\bid\s*=\s*['"][^'"]*"# + escaped + #"[^'"]*['"])[^>]*>([\s\S]*?)</textarea>"#,
        #"<textarea\b(?=[^>]*\bname\s*=\s*['"][^'"]*"# + escaped + #"[^'"]*['"])[^>]*>([\s\S]*?)</textarea>"#
    ]
    for pattern in patterns {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              let range = Range(match.range(at: 1), in: html) else {
            continue
        }
        return htmlDecoded(String(html[range]))
    }
    return nil
}

private func htmlDecoded(_ value: String) -> String {
    let namedDecoded = value
        .replacingOccurrences(of: "\r\n", with: "\n")
        .replacingOccurrences(of: "&quot;", with: "\"")
        .replacingOccurrences(of: "&#34;", with: "\"")
        .replacingOccurrences(of: "&apos;", with: "'")
        .replacingOccurrences(of: "&#39;", with: "'")
        .replacingOccurrences(of: "&lt;", with: "<")
        .replacingOccurrences(of: "&gt;", with: ">")
        .replacingOccurrences(of: "&amp;", with: "&")
    return decodeEscapedUTF8Bytes(decodeUnicodeEscapes(decodeHTMLNumericEntities(namedDecoded)))
}

private func decodeHTMLNumericEntities(_ value: String) -> String {
    guard let regex = try? NSRegularExpression(pattern: #"&#(x[0-9A-Fa-f]+|\d+);"#) else {
        return value
    }

    var decoded = ""
    var cursor = value.startIndex
    let matches = regex.matches(in: value, range: NSRange(value.startIndex..., in: value))

    for match in matches {
        guard let entityRange = Range(match.range(at: 0), in: value),
              let numberRange = Range(match.range(at: 1), in: value) else {
            continue
        }
        decoded += value[cursor..<entityRange.lowerBound]

        let number = String(value[numberRange])
        let radix = number.lowercased().hasPrefix("x") ? 16 : 10
        let scalarText = radix == 16 ? String(number.dropFirst()) : number
        if let scalarValue = UInt32(scalarText, radix: radix),
           let scalar = UnicodeScalar(scalarValue) {
            decoded.append(Character(scalar))
        } else {
            decoded += value[entityRange]
        }

        cursor = entityRange.upperBound
    }

    decoded += value[cursor...]
    return decoded
}

private func decodeUnicodeEscapes(_ value: String) -> String {
    guard value.contains(#"\u"#),
          let regex = try? NSRegularExpression(pattern: #"\\u([0-9A-Fa-f]{4})"#) else {
        return value
    }

    let matches = regex.matches(in: value, range: NSRange(value.startIndex..., in: value))
    guard !matches.isEmpty else { return value }

    var decoded = ""
    var cursor = value.startIndex
    var pendingHighSurrogate: UInt32?

    func appendPendingSurrogateFallback() {
        if let pendingHighSurrogate {
            decoded += String(format: "\\u%04X", pendingHighSurrogate)
        }
        pendingHighSurrogate = nil
    }

    for match in matches {
        guard let escapeRange = Range(match.range(at: 0), in: value),
              let scalarRange = Range(match.range(at: 1), in: value),
              let scalarValue = UInt32(String(value[scalarRange]), radix: 16) else {
            continue
        }

        let literalText = value[cursor..<escapeRange.lowerBound]
        if !literalText.isEmpty {
            appendPendingSurrogateFallback()
            decoded += literalText
        }

        if (0xD800...0xDBFF).contains(scalarValue) {
            appendPendingSurrogateFallback()
            pendingHighSurrogate = scalarValue
        } else if (0xDC00...0xDFFF).contains(scalarValue), let high = pendingHighSurrogate {
            let codepoint = 0x10000 + ((high - 0xD800) << 10) + (scalarValue - 0xDC00)
            if let scalar = UnicodeScalar(codepoint) {
                decoded.append(Character(scalar))
            } else {
                decoded += String(format: "\\u%04X\\u%04X", high, scalarValue)
            }
            pendingHighSurrogate = nil
        } else {
            appendPendingSurrogateFallback()
            if let scalar = UnicodeScalar(scalarValue) {
                decoded.append(Character(scalar))
            } else {
                decoded += value[escapeRange]
            }
        }

        cursor = escapeRange.upperBound
    }

    appendPendingSurrogateFallback()
    decoded += value[cursor...]
    return decoded
}

private func decodeEscapedUTF8Bytes(_ value: String) -> String {
    guard value.contains(#"\x"#),
          let regex = try? NSRegularExpression(pattern: #"(?:\\x[0-9A-Fa-f]{2})+"#) else {
        return value
    }

    var decoded = ""
    var cursor = value.startIndex
    let matches = regex.matches(in: value, range: NSRange(value.startIndex..., in: value))

    for match in matches {
        guard let escapeRange = Range(match.range, in: value) else { continue }
        decoded += value[cursor..<escapeRange.lowerBound]

        let escapedBytes = String(value[escapeRange])
        let hexParts = escapedBytes.components(separatedBy: #"\x"#).filter { !$0.isEmpty }
        let bytes = hexParts.compactMap { UInt8($0, radix: 16) }
        if bytes.count == hexParts.count,
           let text = String(data: Data(bytes), encoding: .utf8) {
            decoded += text
        } else {
            decoded += escapedBytes
        }

        cursor = escapeRange.upperBound
    }

    decoded += value[cursor...]
    return decoded
}

private func execText(_ result: UbusResult?) -> String {
    guard let payload = result?.payload else { return "" }
    if let object = payload.objectValue {
        return object["stdout"]?.stringValue ?? object["data"]?.stringValue ?? payload.prettyPrinted
    }
    return payload.stringValue ?? payload.prettyPrinted
}

private func networkDiagnosticExecText(_ result: UbusResult?) -> String {
    guard let result else { return "No command response" }
    let output = packageManagerExecText(result, includeStderr: true)
    if !output.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return output
    }
    let fallback = [result.status.message, result.detail].filter { !$0.isEmpty }.joined(separator: "\n")
    return fallback.ifBlank("No command output")
}

private func fileReadText(_ result: UbusResult?) -> String {
    guard let payload = result?.payload else { return "" }
    if let object = payload.objectValue {
        return object["data"]?.stringValue ?? object["content"]?.stringValue ?? payload.prettyPrinted
    }
    return payload.stringValue ?? payload.prettyPrinted
}

private func fallbackText(_ result: UbusResult?) -> String {
    let text = execText(result)
    return text.isEmpty ? "" : "\n\(text)"
}

private func sectioned(_ title: String, _ text: String) -> (text: String, sections: [OverviewSection]) {
    let section = OverviewSection(title: title, text: text.isEmpty ? "No data" : text)
    return (section.text, [section])
}

private func normalizedOverviewRefreshSeconds(_ seconds: Int) -> Int {
    overviewRefreshSecondOptions.min {
        abs($0 - seconds) < abs($1 - seconds)
    } ?? 5
}

private func sectionText(_ section: OverviewSection) -> String {
    if !section.text.isEmpty { return section.text }
    return section.rows.map { "\($0.label): \($0.value)" }.joined(separator: "\n")
}

private func summarizeArray(_ value: JSONValue?, limit: Int) -> String {
    if let array = value?.arrayValue {
        return array.prefix(limit).map { $0.prettyPrinted }.joined(separator: "\n")
    }
    if let object = value?.objectValue {
        return object.prefix(limit).map { "\($0.key): \($0.value.stringValue ?? $0.value.prettyPrinted)" }.joined(separator: "\n")
    }
    return value?.stringValue ?? value?.prettyPrinted ?? "No data"
}

private func usageText(used: Int, total: Int) -> String {
    guard total > 0 else { return "-" }
    let percent = Double(used) / Double(total) * 100
    return "\(formatBytes(used)) / \(formatBytes(total)) (\(String(format: "%.1f", percent))%)"
}

private func formatBytes(_ value: Int) -> String {
    let units = ["B", "KB", "MB", "GB", "TB"]
    var amount = Double(value)
    var index = 0
    while amount >= 1024, index < units.count - 1 {
        amount /= 1024
        index += 1
    }
    return index == 0 ? "\(Int(amount)) \(units[index])" : "\(String(format: "%.1f", amount)) \(units[index])"
}

private func formatDuration(_ seconds: Int) -> String {
    let days = seconds / 86400
    let hours = (seconds % 86400) / 3600
    let minutes = (seconds % 3600) / 60
    if days > 0 { return "\(days)d \(hours)h \(minutes)m" }
    if hours > 0 { return "\(hours)h \(minutes)m" }
    return "\(minutes)m"
}

private func formatUnixTime(_ value: Int?) -> String {
    guard let value else { return "-" }
    return Date(timeIntervalSince1970: TimeInterval(value)).formatted(date: .abbreviated, time: .standard)
}

private func unixTimeValue(_ value: JSONValue?) -> Int? {
    guard let value else { return nil }
    if let intValue = value.intValue {
        return intValue
    }
    if let object = value.objectValue {
        for key in ["unixtime", "localtime", "time", "timestamp"] {
            if let intValue = object[key]?.intValue {
                return intValue
            }
        }
    }
    if let array = value.arrayValue {
        for item in array {
            if let intValue = unixTimeValue(item) {
                return intValue
            }
        }
    }
    return nil
}

private func shellQuote(_ value: String) -> String {
    "'\(value.replacingOccurrences(of: "'", with: "'\\''"))'"
}

private extension String {
    var zafiroDiagnosticSnippet: String {
        let cleaned = replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleaned.count > 240 else { return cleaned }
        return String(cleaned.prefix(240)) + "..."
    }
}

private extension Array {
    func ifEmpty(_ fallback: [Element]) -> [Element] {
        isEmpty ? fallback : self
    }

    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }

    mutating func upsert(_ item: Element, same: (Element, Element) -> Bool) {
        if let index = firstIndex(where: { same($0, item) }) {
            self[index] = item
        } else {
            append(item)
        }
    }
}
