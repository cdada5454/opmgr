import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum AppSettingsSearchAction {
    case openStatus(pageID: String)
    case openSystemPage(SystemPage)
    case openSystemEditor(String)
    case openServicesPage(ServicesPage)
    case openZafiroPage(ZafiroPage)
    case openNetworkPage(NetworkPage)
    case openNetworkDnsPage(NetworkDnsPage)
    case openNetworkFirewallPage(FirewallPage)
    case openVPNApp(path: String)
}

struct AppSettingsSearchResult: Identifiable {
    var id: String
    var title: String
    var description: String
    var systemImage: String
    var iconColor: Color
    var action: AppSettingsSearchAction
}

func localizedAppSearchText(_ text: String, language: String) -> String {
    let direct = text.appLocalized(language)
    if direct != text {
        return direct
    }

    if let dynamic = localizedAppSearchDynamicText(text, language: language) {
        return dynamic
    }

    if let colonRange = text.range(of: ": ") {
        let prefix = String(text[..<colonRange.lowerBound])
        let suffix = String(text[colonRange.upperBound...])
        let separator = language == AppLanguage.chinese.rawValue ? "：" : ": "
        return "\(localizedAppSearchBreadcrumb(prefix, language: language))\(separator)\(localizedAppSearchText(suffix, language: language))"
    }

    if text.hasPrefix("Open the "), text.hasSuffix(" section.") {
        let start = text.index(text.startIndex, offsetBy: "Open the ".count)
        let end = text.index(text.endIndex, offsetBy: -" section.".count)
        let section = String(text[start..<end])
        return String(
            format: "Open the %@ section.".appLocalized(language),
            localizedAppSearchText(section, language: language)
        )
    }

    if text.hasPrefix("Open "), text.hasSuffix(".") {
        let start = text.index(text.startIndex, offsetBy: "Open ".count)
        let end = text.index(before: text.endIndex)
        let target = String(text[start..<end])
        return String(format: "Open %@.".appLocalized(language), localizedAppSearchText(target, language: language))
    }

    return text
}

private func localizedAppSearchDynamicText(_ text: String, language: String) -> String? {
    guard language == AppLanguage.chinese.rawValue else { return nil }

    let exact: [String: String] = [
        "interfaces": "接口",
        "devices": "设备",
        "global": "全局",
        "overview": "概览",
        "clients": "客户端",
        "scan": "扫描",
        "leases": "租约",
        "static leases": "静态租约",
        "records": "记录",
        "routes": "路由",
        "rules": "规则",
        "PassWall": "PassWall",
        "LuCI Services": "LuCI 服务",
        "Static IPv4 Routes": "静态 IPv4 路由",
        "Static IPv6 Routes": "静态 IPv6 路由",
        "IPv4 Rules": "IPv4 规则",
        "IPv6 Rules": "IPv6 规则",
        "Zones": "区域",
        "Port Forwards": "端口转发",
        "Traffic Rules": "流量规则",
        "NAT Rules": "NAT 规则",
        "IP Sets": "IP 集",
        "Custom Rules": "自定义规则"
    ]
    if let localized = exact[text] {
        return localized
    }

    let prefixes = [
        ("Interfaces ", "接口 "),
        ("Wireless ", "无线 "),
        ("DHCP ", "DHCP "),
        ("DNS ", "DNS "),
        ("DNS Record ", "DNS 记录 "),
        ("Firewall ", "防火墙 "),
        ("PassWall ", "PassWall ")
    ]
    for (prefix, localizedPrefix) in prefixes where text.hasPrefix(prefix) {
        let suffix = String(text.dropFirst(prefix.count))
        return localizedPrefix + localizedAppSearchText(suffix, language: language)
    }

    return nil
}

private func localizedAppSearchBreadcrumb(_ text: String, language: String) -> String {
    text
        .components(separatedBy: " > ")
        .map { localizedAppSearchText($0, language: language) }
        .joined(separator: " > ")
}

struct AppSettingsSearchControl: View {
    @Environment(\.appLanguageID) private var language
    @Binding var text: String
    @FocusState.Binding var focused: Bool
    var onClose: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search settings".appLocalized(language), text: $text)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .focused($focused)
            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

struct AppSettingsSearchResultsSection: View {
    @Environment(\.appLanguageID) private var language
    var results: [AppSettingsSearchResult]
    var onSelect: (AppSettingsSearchResult) -> Void

    var body: some View {
        Section("Search Results".appLocalized(language)) {
            if results.isEmpty {
                ContentUnavailableView {
                    Label("No Matching Settings".appLocalized(language), systemImage: "magnifyingglass")
                } description: {
                    Text(verbatim: "Try a different search term.".appLocalized(language))
                }
            } else {
                ForEach(results) { result in
                    SettingsEntryButton(
                        title: localizedAppSearchText(result.title, language: language),
                        systemImage: result.systemImage,
                        iconColor: result.iconColor,
                        description: localizedAppSearchText(result.description, language: language)
                    ) {
                        onSelect(result)
                    }
                }
            }
        }
    }
}

@MainActor
func appSettingsSearchResults(viewModel: AppViewModel, query: String) -> [AppSettingsSearchResult] {
    let searchText = query.trimmingCharacters(in: .whitespacesAndNewlines)
    let devices = viewModel.visibleDevices
    var results: [AppSettingsSearchResult] = []

    let statusPages = Set(devices.flatMap { device in
        statusPageGroups().compactMap { page -> String? in
            let types = page.types.filter { viewModel.isOverviewTypeAvailable($0, for: device) }
            return types.isEmpty ? nil : page.id
        }
    })
    results.append(contentsOf: statusPageGroups().filter { statusPages.contains($0.id) }.map { page in
        AppSettingsSearchResult(
            id: "status:\(page.id)",
            title: page.title,
            description: "Status: \(page.description)",
            systemImage: page.symbol,
            iconColor: page.iconColor,
            action: .openStatus(pageID: page.id)
        )
    })

    let systemPages = Set(devices.flatMap { viewModel.systemPages(for: $0) })
    results.append(contentsOf: SystemPage.allCases.filter { systemPages.contains($0) }.map { page in
        AppSettingsSearchResult(
            id: "system:\(page.rawValue)",
            title: page.rawValue,
            description: "System: \(page.description)",
            systemImage: page.symbol,
            iconColor: page.iconColor,
            action: .openSystemPage(page)
        )
    })

    if systemPages.contains(.system) {
        results.append(contentsOf: [
            AppSettingsSearchResult(
                id: "system-editor:general",
                title: "General Settings",
                description: "System > System: Here you can configure the basic aspects of your device like its hostname or the timezone.",
                systemImage: "gearshape",
                iconColor: .blue,
                action: .openSystemEditor("general")
            ),
            AppSettingsSearchResult(
                id: "system-editor:logging",
                title: "Logging",
                description: "System > System: Configure system log storage, remote log forwarding, and log output levels.",
                systemImage: "doc.text",
                iconColor: .orange,
                action: .openSystemEditor("logging")
            ),
            AppSettingsSearchResult(
                id: "system-editor:time",
                title: "Time Synchronization",
                description: "System > System: Configure local time, NTP client behavior, and upstream NTP server candidates.",
                systemImage: "clock",
                iconColor: .purple,
                action: .openSystemEditor("time")
            ),
            AppSettingsSearchResult(
                id: "system-editor:language",
                title: "Language and Style",
                description: "System > System: Configure LuCI language, theme design, and table filter behavior.",
                systemImage: "paintbrush",
                iconColor: .teal,
                action: .openSystemEditor("language")
            )
        ])
    }

    if systemPages.contains(.administration) {
        results.append(AppSettingsSearchResult(
            id: "system-editor:app-settings",
            title: "App Settings",
            description: "System > Administration: Configure local app preferences, devices, and identities.",
            systemImage: "gearshape",
            iconColor: .cyan,
            action: .openSystemEditor("app-settings")
        ))
        results.append(AppSettingsSearchResult(
            id: "system-editor:router-password",
            title: "Router Password",
            description: "System > Administration: Changes the password for accessing the device as (rpcd) user.",
            systemImage: "key.fill",
            iconColor: .indigo,
            action: .openSystemEditor("router-password")
        ))
        if devices.contains(where: { appHasPasswordPolicy($0, viewModel: viewModel) }) {
            results.append(AppSettingsSearchResult(
                id: "system-editor:password-policy",
                title: "Password Policy",
                description: "System > Administration: Configure password complexity requirements for router password changes.",
                systemImage: "checkmark.shield",
                iconColor: .green,
                action: .openSystemEditor("password-policy")
            ))
        }
        if devices.contains(where: { appHasDropbear($0, viewModel: viewModel) }) {
            results.append(AppSettingsSearchResult(
                id: "system-editor:ssh-access",
                title: "SSH Access",
                description: "System > Administration: Dropbear offers SSH network shell access and an integrated SCP server.",
                systemImage: "terminal",
                iconColor: .blue,
                action: .openSystemEditor("ssh-access")
            ))
            if devices.contains(where: { appHasSshKeys($0, viewModel: viewModel) }) {
                results.append(AppSettingsSearchResult(
                    id: "system-editor:ssh-keys",
                    title: "SSH Keys",
                    description: "System > Administration: Public keys allow for passwordless SSH logins with higher security than plain passwords.",
                    systemImage: "key.horizontal",
                    iconColor: .purple,
                    action: .openSystemEditor("ssh-keys")
                ))
            }
        }
        if devices.contains(where: { appHasHttpAccess($0, viewModel: viewModel) }) {
            results.append(AppSettingsSearchResult(
                id: "system-editor:http-access",
                title: "HTTP(S) Access",
                description: "System > Administration: uHTTPd offers HTTP or HTTPS network access.",
                systemImage: "network",
                iconColor: .teal,
                action: .openSystemEditor("http-access")
            ))
        }
        if devices.contains(where: { appHasRepoKeys($0, viewModel: viewModel) }) {
            results.append(AppSettingsSearchResult(
                id: "system-editor:repo-keys",
                title: "Repo Public Keys",
                description: "System > Administration: Repository public keys allow signed package lists to be trusted by the package manager.",
                systemImage: "shippingbox.and.arrow.backward",
                iconColor: .orange,
                action: .openSystemEditor("repo-keys")
            ))
        }
        if devices.contains(where: { appHasPlugins($0, viewModel: viewModel) }) {
            results.append(AppSettingsSearchResult(
                id: "system-editor:plugins",
                title: "Plugins",
                description: "System > Administration: Configure LuCI plugins, global plugin enablement, and individual plugin settings.",
                systemImage: "puzzlepiece.extension",
                iconColor: .pink,
                action: .openSystemEditor("plugins")
            ))
        }
    }

    let servicesPages = Set(devices.flatMap { device in
        ServicesPage.allCases.filter { page in
            switch page {
            case .zafiro:
                viewModel.isNetworkPageAvailable("PassWall", for: device)
            case .luciApps:
                viewModel.hasLuciCategory("services", for: device)
            }
        }
    })
    results.append(contentsOf: ServicesPage.allCases.filter { servicesPages.contains($0) }.map { page in
        AppSettingsSearchResult(
            id: "services:\(page.rawValue)",
            title: page.rawValue,
            description: "Services: \(page.description)",
            systemImage: page.symbol,
            iconColor: page.iconColor,
            action: .openServicesPage(page)
        )
    })
    if servicesPages.contains(.zafiro) {
        results.append(contentsOf: ZafiroPage.allCases.map { page in
            AppSettingsSearchResult(
                id: "passwall:\(page.rawValue)",
                title: "PassWall \(page.rawValue)",
                description: "Services > PassWall: \(page.description)",
                systemImage: page.symbol,
                iconColor: page.iconColor,
                action: .openZafiroPage(page)
            )
        })
    }
    let serviceApps = uniqueLuciApps(devices: devices, category: "services", viewModel: viewModel)
    results.append(contentsOf: serviceApps.map { app in
        AppSettingsSearchResult(
            id: "services-app:\(app.path)",
            title: app.title,
            description: "Services > LuCI Services: \(app.path)",
            systemImage: "puzzlepiece.extension",
            iconColor: .orange,
            action: .openServicesPage(.luciApps)
        )
    })

    let networkPages = Set(devices.flatMap { device in
        NetworkPage.allCases.filter { viewModel.isNetworkPageAvailable($0.rawValue, for: device) }
    })
    results.append(contentsOf: NetworkPage.allCases.filter { networkPages.contains($0) }.map { page in
        AppSettingsSearchResult(
            id: "network:\(page.rawValue)",
            title: page.title,
            description: "Network: \(page.description)",
            systemImage: page.symbol,
            iconColor: page.iconColor,
            action: .openNetworkPage(page)
        )
    })
    if networkPages.contains(.interfaces) {
        results.append(contentsOf: NetworkInterfacesTab.allCases.map { tab in
            AppSettingsSearchResult(
                id: "network:interfaces:\(tab.rawValue)",
                title: "Interfaces \(tab.rawValue)",
                description: "Network > Interfaces: Open the \(tab.rawValue.lowercased()) section.",
                systemImage: "globe",
                iconColor: .orange,
                action: .openNetworkPage(.interfaces)
            )
        })
    }
    if networkPages.contains(.wireless) {
        results.append(contentsOf: WirelessTab.allCases.map { tab in
            AppSettingsSearchResult(
                id: "network:wireless:\(tab.rawValue)",
                title: "Wireless \(tab.rawValue)",
                description: "Network > Wireless: Open the \(tab.rawValue.lowercased()) section.",
                systemImage: "wifi",
                iconColor: .pink,
                action: .openNetworkPage(.wireless)
            )
        })
    }
    if networkPages.contains(.dhcp) {
        results.append(contentsOf: DhcpTab.allCases.map { tab in
            AppSettingsSearchResult(
                id: "network:dhcp:\(tab.rawValue)",
                title: "DHCP \(tab.rawValue)",
                description: "Network > DHCP: Open the \(tab.rawValue.lowercased()) section.",
                systemImage: "server.rack",
                iconColor: .cyan,
                action: .openNetworkPage(.dhcp)
            )
        })
    }
    if networkPages.contains(.dns) {
        results.append(contentsOf: NetworkDnsPage.allCases.map { page in
            AppSettingsSearchResult(
                id: "network:dns:\(page.rawValue)",
                title: "DNS \(page.title)",
                description: "Network > DNS: \(page.description)",
                systemImage: page.symbol,
                iconColor: page.iconColor,
                action: .openNetworkDnsPage(page)
            )
        })
        results.append(contentsOf: DnsRecordKind.allCases.map { kind in
            AppSettingsSearchResult(
                id: "network:dns-record:\(kind.rawValue)",
                title: "DNS Record \(kind.title)",
                description: "Network > DNS > DNS Records: \(kind.description)",
                systemImage: kind.symbol,
                iconColor: kind.iconColor,
                action: .openNetworkDnsPage(.records)
            )
        })
    }
    if networkPages.contains(.staticRoutes) {
        results.append(contentsOf: NetworkRoutePage.allCases.map { page in
            AppSettingsSearchResult(
                id: "network:routes:\(page.rawValue)",
                title: page.rawValue,
                description: "Network > Static Routes: Open \(page.rawValue.lowercased()).",
                systemImage: page.symbol,
                iconColor: .green,
                action: .openNetworkPage(.staticRoutes)
            )
        })
    }
    if networkPages.contains(.firewall) {
        results.append(contentsOf: FirewallPage.allCases.map { page in
            AppSettingsSearchResult(
                id: "network:firewall:\(page.rawValue)",
                title: "Firewall \(page.title)",
                description: "Network > Firewall: \(page.description)",
                systemImage: page.symbol,
                iconColor: page.iconColor,
                action: .openNetworkFirewallPage(page)
            )
        })
    }

    let vpnApps = uniqueLuciApps(devices: devices, category: "vpn", viewModel: viewModel)
    results.append(contentsOf: vpnApps.map { app in
        AppSettingsSearchResult(
            id: "vpn:\(app.path)",
            title: app.title,
            description: "VPN: \(app.path)",
            systemImage: "lock.shield",
            iconColor: .indigo,
            action: .openVPNApp(path: app.path)
        )
    })

    return results.filter {
        settingsEntryMatches(searchText, title: $0.title, description: $0.description)
    }
}

@MainActor
func openAppSearchResult(_ result: AppSettingsSearchResult, viewModel: AppViewModel) {
    switch result.action {
    case .openStatus(let pageID):
        viewModel.selectedSection = .overview
        viewModel.appSearchTarget = .status(pageID: pageID)
    case .openSystemPage(let page):
        viewModel.selectedSection = .system
        viewModel.appSearchTarget = .systemPage(rawValue: page.rawValue)
    case .openSystemEditor(let id):
        viewModel.selectedSection = .system
        viewModel.appSearchTarget = .systemEditor(id: id)
    case .openServicesPage(let page):
        viewModel.selectedSection = .services
        viewModel.appSearchTarget = .servicesPage(rawValue: page.rawValue)
    case .openZafiroPage(let page):
        viewModel.selectedSection = .services
        viewModel.appSearchTarget = .zafiroPage(rawValue: page.rawValue)
    case .openNetworkPage(let page):
        viewModel.selectedSection = .network
        viewModel.appSearchTarget = .networkPage(rawValue: page.rawValue)
    case .openNetworkDnsPage(let page):
        viewModel.selectedSection = .network
        viewModel.appSearchTarget = .networkDnsPage(rawValue: page.rawValue)
    case .openNetworkFirewallPage(let page):
        viewModel.selectedSection = .network
        viewModel.appSearchTarget = .networkFirewallPage(rawValue: page.rawValue)
    case .openVPNApp(let path):
        viewModel.selectedSection = .vpn
        viewModel.appSearchTarget = .vpnApp(path: path)
    }
}

@MainActor
func uniqueLuciApps(devices: [Device], category: String, viewModel: AppViewModel) -> [LuciAppEntry] {
    var seen: Set<String> = []
    var apps: [LuciAppEntry] = []
    for app in devices.flatMap({ viewModel.luciApps(for: $0, category: category) }) {
        guard !seen.contains(app.path) else { continue }
        seen.insert(app.path)
        apps.append(app)
    }
    return apps.sorted {
        if $0.order == $1.order { return $0.title < $1.title }
        return $0.order < $1.order
    }
}

@MainActor
func appHasPasswordPolicy(_ device: Device, viewModel: AppViewModel) -> Bool {
    viewModel.hasLuciMenu("admin/system/admin/pwpolicy", for: device) || viewModel.hasConfig("rpcd", for: device)
}

@MainActor
func appHasDropbear(_ device: Device, viewModel: AppViewModel) -> Bool {
    viewModel.hasLuciMenu("admin/system/admin/dropbear", for: device)
        || viewModel.hasConfig("dropbear", for: device)
        || viewModel.hasExecutable("/usr/sbin/dropbear", for: device)
}

@MainActor
func appHasHttpAccess(_ device: Device, viewModel: AppViewModel) -> Bool {
    viewModel.hasLuciMenu("admin/system/admin/uhttpd", for: device)
        || viewModel.hasConfig("uhttpd", for: device)
        || viewModel.hasExecutable("/usr/sbin/uhttpd", for: device)
}

@MainActor
func appHasRepoKeys(_ device: Device, viewModel: AppViewModel) -> Bool {
    viewModel.hasLuciMenu("admin/system/admin/repokeys", for: device)
        || viewModel.hasDirectory("/etc/opkg/keys", for: device)
        || viewModel.hasDirectory("/etc/apk/keys", for: device)
}

@MainActor
func appHasPlugins(_ device: Device, viewModel: AppViewModel) -> Bool {
    viewModel.hasLuciMenu("admin/system/plugins", for: device) || viewModel.hasConfig("luci_plugins", for: device)
}

@MainActor
func appHasSshKeys(_ device: Device, viewModel: AppViewModel) -> Bool {
    appHasDropbear(device, viewModel: viewModel) && viewModel.hasLuciMenu("admin/system/admin/sshkeys", for: device)
}
