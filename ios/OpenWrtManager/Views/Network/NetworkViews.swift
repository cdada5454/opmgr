import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum NetworkPage: String, CaseIterable, Identifiable {
    case interfaces = "接口"
    case wireless = "无线"
    case dhcp = "DHCP"
    case dns = "DNS"
    case staticRoutes = "静态路由"
    case firewall = "防火墙"
    case diagnostics = "诊断"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .interfaces: "Interfaces"
        case .wireless: "Wireless"
        case .dhcp: "DHCP"
        case .dns: "DNS"
        case .staticRoutes: "Static Routes"
        case .firewall: "Firewall"
        case .diagnostics: "Diagnostics"
        }
    }

    var symbol: String {
        switch self {
        case .interfaces: "globe"
        case .wireless: "wifi"
        case .dhcp: "server.rack"
        case .dns: "tag"
        case .staticRoutes: "point.topleft.down.curvedto.point.bottomright.up"
        case .firewall: "flame"
        case .diagnostics: "stethoscope"
        }
    }

    var description: String {
        switch self {
        case .interfaces: "Manage network interfaces, devices, and global options. Start, stop, restart, and edit common UCI network settings."
        case .wireless: "Manage radios, SSIDs, clients, and scan results. Enable, reload, create, edit, or remove wireless networks."
        case .dhcp: "Review active leases, DHCP interfaces, and static leases. Edit DHCP pools and fixed address bindings."
        case .dns: "Manage dnsmasq settings, host hints, and DNS records including hostnames, CNAME, MX, SRV, and DNS-RR entries."
        case .staticRoutes: "View and edit static routes and routing rules from the network UCI configuration."
        case .firewall: "View and edit firewall zones, forwarding rules, redirects, traffic rules, NAT rules, and IP sets."
        case .diagnostics: "Run ping, DNS lookup, traceroute, and ARP scan commands to test network reachability."
        }
    }
}

extension NetworkPage {
    var iconColor: Color {
        switch self {
        case .interfaces: .orange
        case .wireless: .pink
        case .dhcp: .cyan
        case .dns: .indigo
        case .staticRoutes: .green
        case .firewall: .red
        case .diagnostics: .blue
        }
    }
}

struct NetworkScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    @State private var selectedPage: NetworkPage = .interfaces
    @State private var showingNetworkMenu = true
    @State private var selectedDnsPage: NetworkDnsPage?
    @State private var selectedDnsRecordKind: DnsRecordKind?
    @State private var selectedFirewallPage: FirewallPage?
    @State private var diagnosticHost = "openwrt.org"
    @State private var settingsSearchText = ""
    @State private var isSettingsSearchVisible = false
    @FocusState private var settingsSearchFocused: Bool

    var body: some View {
        NavigationStack {
                List {
                    if isSettingsSearchVisible {
                        Section {
                            AppSettingsSearchControl(text: $settingsSearchText, focused: $settingsSearchFocused) {
                                hideSettingsSearch()
                            }
                        }
                    }
                    if viewModel.visibleDevices.isEmpty {
                        ContentUnavailableView {
                            Label("No Devices".appLocalized(language), systemImage: "router")
                        } description: {
                            Text(verbatim: "Add a router in System Administration.".appLocalized(language))
                        }
                    } else {
                        let pages = availablePages
                        if pages.isEmpty {
                            ContentUnavailableView {
                                Label("LuCI Network Not Installed".appLocalized(language), systemImage: "rectangle.slash")
                            } description: {
                                Text(verbatim: "This router does not expose LuCI network menu entries.".appLocalized(language))
                            }
                        } else if isSettingsSearchVisible, !settingsSearchQuery.isEmpty {
                            AppSettingsSearchResultsSection(results: appSettingsSearchResults(viewModel: viewModel, query: settingsSearchQuery)) { result in
                                openAppSearchResult(result, viewModel: viewModel)
                                hideSettingsSearch()
                            }
                        } else if showingNetworkMenu {
                            Section {
                                NetworkPageMenu(pages: pages) { page in
                                    selectedPage = page
                                    showingNetworkMenu = false
                                }
                            }
                        } else if pages.contains(selectedPage) {
                            networkPageContent(selectedPage)
                        } else {
                            ContentUnavailableView {
                                Label("Not Installed".appLocalized(language), systemImage: "rectangle.slash")
                            } description: {
                                Text(verbatim: "This LuCI network page is not installed on this router.".appLocalized(language))
                            }
                        }
                    }
                }
                .task {
                    for device in viewModel.visibleDevices {
                        viewModel.ensureDeviceCapabilities(device)
                    }
                }
                .navigationTitle(navigationTitle.appLocalized(language))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        if showingNetworkMenu {
                            Button {
                                refreshTopMenu()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                                .foregroundStyle(viewModel.autoRefresh ? Color.primary : Color.secondary)
                            }
                        } else {
                            Button {
                                if selectedPage == .dns, selectedDnsPage == .records, selectedDnsRecordKind != nil {
                                    selectedDnsRecordKind = nil
                                } else if selectedPage == .dns, selectedDnsPage != nil {
                                    selectedDnsPage = nil
                                    selectedDnsRecordKind = nil
                                } else if selectedPage == .firewall, selectedFirewallPage != nil {
                                    selectedFirewallPage = nil
                                } else {
                                    showingNetworkMenu = true
                                    hideSettingsSearch()
                                }
                            } label: {
                                Label("Back".appLocalized(language), systemImage: "chevron.left")
                            }
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        if showingNetworkMenu {
                            Button {
                                showSettingsSearch()
                            } label: {
                                Image(systemName: "magnifyingglass")
                            }
                        } else if !viewModel.visibleDevices.isEmpty {
                            Button {
                                refreshVisibleNetworkPage()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                            }
                            .simultaneousGesture(
                                LongPressGesture(minimumDuration: 0.45)
                                    .onEnded { _ in showSettingsSearch() }
                            )
                        }
                    }
                }
                .onChange(of: selectedPage) {
                    selectedDnsPage = nil
                    selectedDnsRecordKind = nil
                    selectedFirewallPage = nil
                }
                .onChange(of: viewModel.appSearchTarget) {
                    handleAppSearchTarget()
                }
                .onAppear {
                    handleAppSearchTarget()
                }
                .task(id: networkAutoRefreshTaskID) {
                    guard viewModel.selectedSection == .network, viewModel.autoRefresh else { return }
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(viewModel.normalizedAutoRefreshIntervalSeconds))
                        guard !Task.isCancelled else { break }
                        if showingNetworkMenu {
                            refreshNetworkMenu(showLoading: false)
                        } else {
                            refreshVisibleNetworkPage(showLoading: false)
                        }
                    }
                }
        }
    }

    private var settingsSearchQuery: String {
        settingsSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func showSettingsSearch() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isSettingsSearchVisible = true
        }
        DispatchQueue.main.async {
            settingsSearchFocused = true
        }
    }

    private func hideSettingsSearch() {
        settingsSearchText = ""
        settingsSearchFocused = false
        withAnimation(.easeInOut(duration: 0.2)) {
            isSettingsSearchVisible = false
        }
    }

    private func refreshTopMenu() {
        viewModel.setAutoRefresh(!viewModel.autoRefresh)
    }

    private var networkAutoRefreshTaskID: String {
        [
            "\(viewModel.autoRefresh)",
            "\(viewModel.normalizedAutoRefreshIntervalSeconds)",
            viewModel.selectedSection.rawValue,
            showingNetworkMenu ? "menu" : "page",
            selectedPage.rawValue,
            selectedDnsPage?.rawValue ?? "",
            selectedDnsRecordKind?.rawValue ?? "",
            selectedFirewallPage?.rawValue ?? "",
            viewModel.visibleDevices.map(\.guid).joined(separator: ",")
        ].joined(separator: "|")
    }

    private func refreshNetworkMenu(showLoading: Bool = true) {
        for device in viewModel.visibleDevices {
            viewModel.refreshDeviceCapabilities(device, showDetail: false, showLoading: showLoading)
        }
    }

    private func refreshVisibleNetworkPage(showLoading: Bool = true) {
        for device in viewModel.visibleDevices {
            refresh(selectedPage, device: device, showLoading: showLoading)
        }
    }

    private func handleAppSearchTarget() {
        switch viewModel.appSearchTarget {
        case .networkPage(let rawValue):
            guard let page = NetworkPage.allCases.first(where: { $0.rawValue == rawValue }) else { return }
            selectedPage = page
            showingNetworkMenu = false
            selectedDnsPage = nil
            selectedDnsRecordKind = nil
            selectedFirewallPage = nil
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
        case .networkDnsPage(let rawValue):
            guard let page = NetworkDnsPage.allCases.first(where: { $0.rawValue == rawValue }) else { return }
            selectedPage = .dns
            showingNetworkMenu = false
            selectedDnsPage = page
            selectedDnsRecordKind = nil
            selectedFirewallPage = nil
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
        case .networkFirewallPage(let rawValue):
            guard let page = FirewallPage.allCases.first(where: { $0.rawValue == rawValue }) else { return }
            selectedPage = .firewall
            showingNetworkMenu = false
            selectedDnsPage = nil
            selectedDnsRecordKind = nil
            selectedFirewallPage = page
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
        default:
            break
        }
    }

    private var availablePages: [NetworkPage] {
        let pages = Set(viewModel.visibleDevices.flatMap { device in
            NetworkPage.allCases.filter { page in
                viewModel.isNetworkPageAvailable(page.rawValue, for: device)
            }
        })
        let ordered = NetworkPage.allCases.filter { pages.contains($0) }
        if !ordered.contains(selectedPage), let first = ordered.first {
            Task { @MainActor in selectedPage = first }
        }
        return ordered
    }

    private var fallbackPage: NetworkPage {
        availablePages.first ?? .interfaces
    }

    private var navigationTitle: String {
        if showingNetworkMenu {
            return "Network"
        }
        if selectedPage == .dns, selectedDnsPage == .records, let selectedDnsRecordKind {
            return selectedDnsRecordKind.title
        }
        if selectedPage == .dns, let selectedDnsPage {
            return selectedDnsPage.title
        }
        if selectedPage == .firewall, let selectedFirewallPage {
            return selectedFirewallPage.title
        }
        return selectedPage.title
    }

    @ViewBuilder
    private func networkPageContent(_ page: NetworkPage) -> some View {
        if page == .interfaces {
            ForEach(viewModel.visibleDevices) { device in
                NetworkInterfacesView(device: device)
            }
        } else {
            ForEach(viewModel.visibleDevices) { device in
                Section {
                    switch page {
                    case .interfaces:
                        EmptyView()

                    case .wireless:
                        WirelessView(device: device)

                    case .dhcp:
                        NetworkDhcpView(device: device)

                    case .dns:
                        NetworkDnsView(device: device, selectedPage: $selectedDnsPage, selectedRecordKind: $selectedDnsRecordKind)

                    case .staticRoutes:
                        NetworkStaticRoutesView(device: device)

                    case .firewall:
                        NetworkFirewallView(device: device, selectedPage: $selectedFirewallPage)

                    case .diagnostics:
                        NetworkDiagnosticsView(device: device)
                    }
                } header: {
                    if page == .dns, let selectedDnsPage, selectedDnsRecordKind == nil {
                        DnsPageDescriptionHeader(page: selectedDnsPage)
                    } else if page == .diagnostics {
                        NetworkPageDescriptionHeader(page: page)
                    }
                }
            }
        }
    }

    private func refresh(_ page: NetworkPage, device: Device, showLoading: Bool = true) {
        switch page {
        case .interfaces:
            viewModel.refreshInterfaces(device, showLoading: showLoading)
        case .wireless:
            viewModel.updateWifiDevices(device, showLoading: showLoading)
            viewModel.openWifiClients(device, showLoading: showLoading)
        case .dhcp:
            viewModel.refreshDhcp(device, showLoading: showLoading)
        case .dns:
            viewModel.refreshDns(device, showLoading: showLoading)
        case .staticRoutes:
            viewModel.loadStaticRoutesConfig(device, showLoading: showLoading)
        case .firewall:
            viewModel.loadFirewallConfig(device, showLoading: showLoading)
        case .diagnostics:
            viewModel.loadNetworkDiagnostics(device, showLoading: showLoading)
        }
    }
}

struct NetworkPageMenu: View {
    @Environment(\.appLanguageID) private var language
    var pages: [NetworkPage]
    var onSelect: (NetworkPage) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                InfoCardButton(title: page.title, message: page.description) {
                    onSelect(page)
                } label: {
                    HStack(alignment: .center, spacing: 14) {
                        Image(systemName: page.symbol)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(page.iconColor)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: page.title.appLocalized(language))
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(verbatim: page.description.appLocalized(language))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Image(systemName: "chevron.right")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 13)
                    .contentShape(Rectangle())
                }

                if index < pages.count - 1 {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
    }
}

struct NetworkPageDescriptionHeader: View {
    @Environment(\.appLanguageID) private var language
    var page: NetworkPage

    var body: some View {
        Text(verbatim: page.description.appLocalized(language))
            .textCase(nil)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct NetworkPagePicker: View {
    @Environment(\.appLanguageID) private var language
    @Binding var selectedPage: NetworkPage
    var pages: [NetworkPage]

    var body: some View {
        Picker("Network Page".appLocalized(language), selection: $selectedPage) {
            ForEach(pages) { page in
                Label(page.title.appLocalized(language), systemImage: page.symbol)
                    .tag(page)
            }
        }
        .pickerStyle(.menu)
    }
}

enum NetworkInterfacesTab: String, CaseIterable, Identifiable {
    case interfaces = "Interfaces"
    case devices = "Devices"
    case global = "Global"

    var id: String { rawValue }
}

struct NetworkInterfacesView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var selectedTab: NetworkInterfacesTab = .interfaces
    @State private var addingInterface = false
    @State private var addingDeviceConfig = false
    @State private var editingInterface: InterfaceItem?
    @State private var editingDevice: NetworkDeviceItem?
    @State private var editingGlobal = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Network section".appLocalized(language), selection: $selectedTab) {
                ForEach(NetworkInterfacesTab.allCases) { tab in
                    Text(verbatim: tab.rawValue.appLocalized(language)).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            HStack(spacing: 8) {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.refreshInterfaces(device) }
                switch selectedTab {
                case .interfaces:
                    ActionButton("Add Interface", "plus.circle") { addingInterface = true }
                case .devices:
                    ActionButton("Add Config", "plus.circle") { addingDeviceConfig = true }
                case .global:
                    ActionButton("Edit Global", "slider.horizontal.3") { editingGlobal = true }
                    if canAddATMBridge {
                        ActionButton("Add ATM", "plus.circle") { viewModel.addATMBridge(device: device) }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)

            switch selectedTab {
            case .interfaces:
                let interfaces = viewModel.interfaces[device.guid] ?? []
                if interfaces.isEmpty {
                    Text(verbatim: "Refresh to load interface data.".appLocalized(language))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(interfaces) { item in
                        InterfaceRow(device: device, item: item) {
                            editingInterface = item
                        }
                    }
                }

            case .devices:
                let devices = viewModel.networkDevices[device.guid] ?? []
                if devices.isEmpty {
                    Text(verbatim: "Refresh to load network device data.".appLocalized(language))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(devices) { item in
                        NetworkDeviceRow(device: device, item: item) {
                            editingDevice = item
                        }
                    }
                }

            case .global:
                let sections = viewModel.networkGlobalSections[device.guid] ?? []
                if sections.isEmpty {
                    Text(verbatim: "Refresh to load global network options.".appLocalized(language))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(sections) { section in
                        OverviewSectionRowsView(section: section)
                    }
                }
            }
        }
        .task(id: device.guid) {
            if viewModel.interfaces[device.guid]?.isEmpty != false {
                viewModel.refreshInterfaces(device)
            }
        }
        .sheet(isPresented: $addingInterface) {
            NetworkInterfaceEditorView(device: device, item: nil)
        }
        .sheet(isPresented: $addingDeviceConfig) {
            NetworkDeviceEditorView(
                device: device,
                item: NetworkDeviceItem(sectionName: "", name: "", type: "ethernet", configured: false, rows: [])
            )
        }
        .sheet(item: $editingInterface) { item in
            NetworkInterfaceEditorView(device: device, item: item)
        }
        .sheet(item: $editingDevice) { item in
            NetworkDeviceEditorView(device: device, item: item)
        }
        .sheet(isPresented: $editingGlobal) {
            NetworkGlobalEditorView(device: device, sections: viewModel.networkGlobalSections[device.guid] ?? [])
        }
    }

    private var canAddATMBridge: Bool {
        viewModel.networkSupportsATMBridge[device.guid] == true
            || (viewModel.networkGlobalSections[device.guid] ?? []).contains { $0.title.hasPrefix("ATM Bridge") }
    }
}

struct NetworkDiagnosticsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var pingHost = "openwrt.org"
    @State private var routeHost = "openwrt.org"
    @State private var dnsHost = "openwrt.org"
    @State private var arpDevice = ""
    @State private var defaultsApplied = false

    private var state: NetworkDiagnosticsState {
        viewModel.networkDiagnostics[device.guid] ?? NetworkDiagnosticsState()
    }

    private var output: String {
        viewModel.networkDiagnosticOutputs[device.guid] ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 10)], spacing: 10) {
                DiagnosticCommandCell(title: "Ping", text: $pingHost) {
                    if state.hasPing6 {
                        Menu {
                            Button("IPv4 Ping".appLocalized(language)) {
                                viewModel.runNetworkDiagnostic(device: device, command: .ping4, target: pingHost)
                            }
                            Button("IPv6 Ping".appLocalized(language)) {
                                viewModel.runNetworkDiagnostic(device: device, command: .ping6, target: pingHost)
                            }
                        } label: {
                            Label("Ping".appLocalized(language), systemImage: "dot.radiowaves.left.and.right")
                                .frame(maxWidth: .infinity, minHeight: 34)
                        }
                        .opmgrSecondaryButtonStyle()
                    } else {
                        ActionButton("Ping", "dot.radiowaves.left.and.right") {
                            viewModel.runNetworkDiagnostic(device: device, command: .ping4, target: pingHost)
                        }
                    }
                }

                DiagnosticCommandCell(title: "Traceroute", text: $routeHost) {
                    if state.hasTraceroute6 {
                        Menu {
                            Button("IPv4 Traceroute".appLocalized(language)) {
                                viewModel.runNetworkDiagnostic(device: device, command: .traceroute4, target: routeHost)
                            }
                            Button("IPv6 Traceroute".appLocalized(language)) {
                                viewModel.runNetworkDiagnostic(device: device, command: .traceroute6, target: routeHost)
                            }
                        } label: {
                            Label("Traceroute".appLocalized(language), systemImage: "point.topleft.down.curvedto.point.bottomright.up")
                                .frame(maxWidth: .infinity, minHeight: 34)
                        }
                        .opmgrSecondaryButtonStyle()
                    } else {
                        ActionButton("Traceroute", "point.topleft.down.curvedto.point.bottomright.up") {
                            viewModel.runNetworkDiagnostic(device: device, command: .traceroute4, target: routeHost)
                        }
                    }
                }

                DiagnosticCommandCell(title: "Nslookup", text: $dnsHost) {
                    ActionButton("Nslookup", "magnifyingglass") {
                        viewModel.runNetworkDiagnostic(device: device, command: .nslookup, target: dnsHost)
                    }
                }

                if state.hasArpScan {
                    DiagnosticCommandCell(title: "Arp-scan") {
                        Picker("Interface".appLocalized(language), selection: $arpDevice) {
                            ForEach(state.devices) { item in
                                Text(item.name).tag(item.name)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .opmgrSurface()
                    } command: {
                        ActionButton("Arp-scan", "network") {
                            viewModel.runNetworkDiagnostic(device: device, command: .arpScan, target: arpDevice)
                        }
                        .disabled(arpDevice.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(verbatim: "Command output".appLocalized(language))
                    .font(.subheadline.weight(.semibold))
                ScrollView([.horizontal, .vertical]) {
                    Text(output)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, minHeight: 260, alignment: .topLeading)
                        .padding(10)
                }
                .opmgrSurface()
            }
        }
        .task(id: device.guid) {
            if viewModel.networkDiagnostics[device.guid] == nil {
                viewModel.loadNetworkDiagnostics(device)
            } else {
                applyDefaults(state)
            }
        }
        .onChange(of: viewModel.networkDiagnostics[device.guid]) { _, newValue in
            if let newValue {
                applyDefaults(newValue)
            }
        }
    }

    private func applyDefaults(_ state: NetworkDiagnosticsState) {
        guard !defaultsApplied else { return }
        pingHost = state.pingHost
        routeHost = state.routeHost
        dnsHost = state.dnsHost
        arpDevice = state.devices.first?.name ?? ""
        defaultsApplied = true
    }
}

struct DiagnosticCommandCell<Input: View, Command: View>: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    @ViewBuilder var input: Input
    @ViewBuilder var command: Command

    init(title: String, @ViewBuilder input: () -> Input, @ViewBuilder command: () -> Command) {
        self.title = title
        self.input = input()
        self.command = command()
    }

    init(title: String, text: Binding<String>, @ViewBuilder command: () -> Command) where Input == TextField<Text> {
        self.title = title
        self.input = TextField(title, text: text)
        self.command = command()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: title.appLocalized(language))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            input
                .routerTextInput()
                .textFieldStyle(.plain)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .opmgrSurface()
            command
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

enum NetworkRoutePage: String, CaseIterable, Identifiable {
    case routes4 = "Static IPv4 Routes"
    case routes6 = "Static IPv6 Routes"
    case rules4 = "IPv4 Rules"
    case rules6 = "IPv6 Rules"

    var id: String { rawValue }

    var sectionType: String {
        switch self {
        case .routes4: "route"
        case .routes6: "route6"
        case .rules4: "rule"
        case .rules6: "rule6"
        }
    }

    var symbol: String {
        switch self {
        case .routes4: "point.topleft.down.curvedto.point.bottomright.up"
        case .routes6: "point.topleft.down.curvedto.point.bottomright.up.fill"
        case .rules4: "list.bullet.rectangle"
        case .rules6: "list.bullet.rectangle.fill"
        }
    }

    func items(from state: NetworkRoutingState) -> [NetworkRouteItem] {
        switch self {
        case .routes4: state.routes4
        case .routes6: state.routes6
        case .rules4: state.rules4
        case .rules6: state.rules6
        }
    }
}

struct NetworkStaticRoutesView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var selectedPage: NetworkRoutePage = .routes4
    @State private var addingRoute = false
    @State private var editingRoute: NetworkRouteItem?

    private var state: NetworkRoutingState {
        viewModel.networkRouting[device.guid] ?? NetworkRoutingState()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Routing section".appLocalized(language), selection: $selectedPage) {
                ForEach(NetworkRoutePage.allCases) { page in
                    Text(verbatim: page.rawValue.appLocalized(language)).tag(page)
                }
            }
            .pickerStyle(.menu)

            HStack(spacing: 8) {
                ActionButton("Refresh", "arrow.clockwise") {
                    viewModel.loadStaticRoutesConfig(device)
                }
                ActionButton("Add", "plus.circle") {
                    addingRoute = true
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)

            let items = selectedPage.items(from: state)
            if items.isEmpty {
                Text(verbatim: String(format: "Add a new %@ entry.".appLocalized(language), selectedPage.rawValue.appLocalized(language)))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    NetworkRouteRow(device: device, item: item) {
                        editingRoute = item
                    }
                    if index < items.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .task(id: device.guid) {
            if viewModel.networkRouting[device.guid] == nil {
                viewModel.loadStaticRoutesConfig(device)
            }
        }
        .sheet(isPresented: $addingRoute) {
            NetworkRouteEditorView(device: device, page: selectedPage, item: nil, state: state)
        }
        .sheet(item: $editingRoute) { item in
            NetworkRouteEditorView(device: device, page: NetworkRoutePage.allCases.first { $0.sectionType == item.type } ?? selectedPage, item: item, state: state)
        }
    }
}

struct NetworkRouteRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var item: NetworkRouteItem
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                    Text(item.type)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Edit".appLocalized(language)) { onEdit() }
                    Button("Delete".appLocalized(language), role: .destructive) {
                        viewModel.deleteNetworkRoute(device: device, item: item)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
            ForEach(Array(item.rows.enumerated()), id: \.element.id) { index, row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
                if index < item.rows.count - 1 {
                    Divider()
                }
            }
        }
        .padding(.vertical, 6)
    }
}

struct NetworkRouteEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var page: NetworkRoutePage
    var existingItem: NetworkRouteItem?
    var state: NetworkRoutingState
    @State private var values: [String: String]

    init(device: Device, page: NetworkRoutePage, item: NetworkRouteItem?, state: NetworkRoutingState) {
        self.device = device
        self.page = page
        self.existingItem = item
        self.state = state
        self._values = State(initialValue: item?.values ?? [:])
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("General Settings".appLocalized(language)) {
                    ForEach(generalOptions) { option in
                        DnsOptionRow(option: option, value: binding(for: option.key))
                    }
                }
                Section("Advanced Settings".appLocalized(language)) {
                    ForEach(advancedOptions) { option in
                        DnsOptionRow(option: option, value: binding(for: option.key))
                    }
                }
            }
            .navigationTitle(String(format: (existingItem == nil ? "Add %@" : "Edit %@").appLocalized(language), page.rawValue.appLocalized(language)))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.saveNetworkRoute(device: device, item: routeItem)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private var generalOptions: [DnsOption] {
        page.sectionType.hasPrefix("route")
            ? networkRouteOptions(page: page, state: state, advanced: false)
            : networkRuleOptions(page: page, state: state, advanced: false)
    }

    private var advancedOptions: [DnsOption] {
        page.sectionType.hasPrefix("route")
            ? networkRouteOptions(page: page, state: state, advanced: true)
            : networkRuleOptions(page: page, state: state, advanced: true)
    }

    private var routeItem: NetworkRouteItem {
        NetworkRouteItem(
            sectionName: existingItem?.sectionName ?? "",
            type: page.sectionType,
            title: "",
            values: values,
            rows: existingItem?.rows ?? []
        )
    }

    private var canSave: Bool {
        if page.sectionType.hasPrefix("route") {
            return !(values["target"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return true
    }

    private func binding(for key: String) -> Binding<String> {
        Binding(
            get: { values[key] ?? "" },
            set: { values[key] = $0 }
        )
    }
}

enum FirewallPage: String, CaseIterable, Identifiable {
    case zones = "Zones"
    case forwards = "Port Forwards"
    case rules = "Traffic Rules"
    case nats = "NAT Rules"
    case ipsets = "IP Sets"
    case custom = "Custom Rules"

    var id: String { rawValue }
    var title: String { rawValue }

    var symbol: String {
        switch self {
        case .zones: "square.3.layers.3d"
        case .forwards: "arrowshape.turn.up.right"
        case .rules: "list.bullet.rectangle"
        case .nats: "arrow.triangle.2.circlepath"
        case .ipsets: "number.square"
        case .custom: "doc.plaintext"
        }
    }

    var iconColor: Color {
        switch self {
        case .zones: .teal
        case .forwards: .blue
        case .rules: .orange
        case .nats: .purple
        case .ipsets: .green
        case .custom: .red
        }
    }

    var description: String {
        switch self {
        case .zones: "General firewall defaults, zones, covered networks, forwarding, masquerading and conntrack options."
        case .forwards: "DNAT port forwards from an external zone to internal hosts and services."
        case .rules: "Packet filtering rules, helper, mark, DSCP, logging, limits and time restrictions."
        case .nats: "Fine-grained source NAT, masquerade and source rewrite rules."
        case .ipsets: "firewall4/firewall3 IP set definitions for large address, network, MAC and port matches."
        case .custom: "Raw custom firewall script loaded from /etc/firewall.user."
        }
    }
}

struct NetworkFirewallView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @Binding var selectedPage: FirewallPage?

    private var state: FirewallState {
        viewModel.firewallStates[device.guid] ?? FirewallState()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let selectedPage {
                switch selectedPage {
                case .zones:
                    FirewallZonesView(device: device, state: state)
                case .forwards:
                    FirewallItemsView(device: device, page: .forwards, items: state.portForwards, state: state)
                case .rules:
                    FirewallItemsView(device: device, page: .rules, items: state.trafficRules, state: state)
                case .nats:
                    FirewallItemsView(device: device, page: .nats, items: state.natRules, state: state)
                case .ipsets:
                    FirewallItemsView(device: device, page: .ipsets, items: state.ipSets, state: state)
                case .custom:
                    FirewallCustomRulesView(device: device, text: state.customRules)
                }
            } else {
                FirewallPageListView(selectedPage: $selectedPage)
            }
        }
        .task(id: device.guid) {
            if viewModel.firewallStates[device.guid] == nil {
                viewModel.loadFirewallConfig(device)
            }
        }
    }
}

struct FirewallPageListView: View {
    @Environment(\.appLanguageID) private var language
    @Binding var selectedPage: FirewallPage?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(FirewallPage.allCases.enumerated()), id: \.element.id) { index, page in
                InfoCardButton(title: page.title, message: page.description) {
                    selectedPage = page
                } label: {
                    HStack(alignment: .center, spacing: 14) {
                        Image(systemName: page.symbol)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(page.iconColor)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: page.title.appLocalized(language))
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(verbatim: page.description.appLocalized(language))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 13)
                    .contentShape(Rectangle())
                }

                if index < FirewallPage.allCases.count - 1 {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
    }
}

struct FirewallZonesView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var state: FirewallState
    @State private var editingDefaults: FirewallItem?
    @State private var editingZone: FirewallItem?
    @State private var addingZone = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.loadFirewallConfig(device) }
                ActionButton("Add Zone", "plus.circle") { addingZone = true }
            }
            if let defaults = state.defaults {
                FirewallItemRow(device: device, item: defaults, canDelete: false) {
                    editingDefaults = defaults
                }
                if !state.zones.isEmpty {
                    Divider()
                }
            }
            if state.zones.isEmpty {
                Text(verbatim: "Add a firewall zone to create zone-based traffic policies.".appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(state.zones.enumerated()), id: \.element.id) { index, item in
                    FirewallItemRow(device: device, item: item) {
                        editingZone = item
                    }
                    if index < state.zones.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .sheet(item: $editingDefaults) { item in
            FirewallEditorView(device: device, page: .zones, item: item, state: state, defaultsMode: true)
        }
        .sheet(item: $editingZone) { item in
            FirewallEditorView(device: device, page: .zones, item: item, state: state)
        }
        .sheet(isPresented: $addingZone) {
            FirewallEditorView(
                device: device,
                page: .zones,
                item: FirewallItem(sectionName: "", type: "zone", title: "New zone", values: ["input": "REJECT", "output": "ACCEPT", "forward": "REJECT"], rows: []),
                state: state
            )
        }
    }
}

struct FirewallItemsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var page: FirewallPage
    var items: [FirewallItem]
    var state: FirewallState
    @State private var adding = false
    @State private var editingItem: FirewallItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.loadFirewallConfig(device) }
                ActionButton("Add", "plus.circle") { adding = true }
            }
            if items.isEmpty {
                Text(verbatim: String(format: "Add a new %@ entry.".appLocalized(language), page.title.appLocalized(language)))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    FirewallItemRow(device: device, item: item) {
                        editingItem = item
                    }
                    if index < items.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .sheet(isPresented: $adding) {
            FirewallEditorView(device: device, page: page, item: newItem, state: state)
        }
        .sheet(item: $editingItem) { item in
            FirewallEditorView(device: device, page: page, item: item, state: state)
        }
    }

    private var newItem: FirewallItem {
        switch page {
        case .forwards:
            FirewallItem(sectionName: "", type: "redirect", title: "New forward", values: ["enabled": "1", "target": "DNAT", "src": "wan", "dest": "lan", "proto": "tcp udp"], rows: [])
        case .rules:
            FirewallItem(sectionName: "", type: "rule", title: "New rule", values: ["enabled": "1", "target": "ACCEPT", "src": "wan", "dest": "lan", "proto": "tcp udp"], rows: [])
        case .nats:
            FirewallItem(sectionName: "", type: "nat", title: "New NAT", values: ["enabled": "1", "target": "SNAT", "src": "lan", "proto": "all"], rows: [])
        case .ipsets:
            FirewallItem(sectionName: "", type: "ipset", title: "New IP set", values: ["enabled": "1", "family": "ipv4", "match": "ip"], rows: [])
        default:
            FirewallItem(sectionName: "", type: "zone", title: "New zone", values: [:], rows: [])
        }
    }
}

struct FirewallItemRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var item: FirewallItem
    var canDelete: Bool = true
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                    Text(item.type)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Edit".appLocalized(language)) { onEdit() }
                    if canDelete {
                        Button("Delete".appLocalized(language), role: .destructive) {
                            viewModel.deleteFirewallItem(device: device, item: item)
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
            let rows = Array(item.rows.prefix(10))
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
                if index < rows.count - 1 {
                    Divider()
                }
            }
        }
        .padding(.vertical, 6)
    }
}

struct FirewallEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var page: FirewallPage
    var item: FirewallItem
    var state: FirewallState
    var defaultsMode: Bool = false
    @State private var values: [String: String]

    init(device: Device, page: FirewallPage, item: FirewallItem, state: FirewallState, defaultsMode: Bool = false) {
        self.device = device
        self.page = page
        self.item = item
        self.state = state
        self.defaultsMode = defaultsMode
        self._values = State(initialValue: item.values)
    }

    var body: some View {
        NavigationStack {
            Form {
                ForEach(optionSections.indices, id: \.self) { index in
                    let group = optionSections[index]
                    Section(group.title.appLocalized(language)) {
                        ForEach(group.options) { option in
                            DnsOptionRow(option: option, value: Binding(
                                get: { values[option.key] ?? "" },
                                set: { values[option.key] = $0 }
                            ))
                        }
                    }
                }
            }
            .navigationTitle(editorTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        let edited = FirewallItem(sectionName: item.sectionName, type: item.type, title: item.title, values: values, rows: item.rows)
                        if defaultsMode {
                            viewModel.saveFirewallDefaults(device: device, item: edited)
                        } else {
                            viewModel.saveFirewallItem(device: device, item: edited)
                        }
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private var canSave: Bool {
        switch item.type {
        case "zone", "ipset":
            return !(values["name"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        default:
            return true
        }
    }

    private var optionSections: [(title: String, options: [DnsOption])] {
        firewallOptionSections(page: page, item: item, state: state, defaultsMode: defaultsMode)
    }

    private var editorTitle: String {
        if item.sectionName.isEmpty {
            return String(format: "Add %@".appLocalized(language), page.title.appLocalized(language))
        }
        return String(format: "Edit %@".appLocalized(language), item.title.appLocalized(language))
    }
}

struct FirewallCustomRulesView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var text: String

    init(device: Device, text: String) {
        self.device = device
        self._text = State(initialValue: text)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.loadFirewallConfig(device) }
                ActionButton("Save", "checkmark.circle") {
                    viewModel.saveFirewallCustomRules(device: device, text: text)
                }
            }
            ZStack(alignment: .topLeading) {
                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(verbatim: "# Put custom firewall rules here".appLocalized(language))
                        .font(.footnote)
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)
                }
                TextEditor(text: $text)
                    .font(.system(.footnote, design: .monospaced))
                    .frame(minHeight: 360)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
            }
            .opmgrSurface()
        }
        .onChange(of: viewModel.firewallStates[device.guid]?.customRules ?? "") { _, newValue in
            text = newValue
        }
    }
}

func firewallOptionSections(page: FirewallPage, item: FirewallItem, state: FirewallState, defaultsMode: Bool) -> [(title: String, options: [DnsOption])] {
    if defaultsMode || item.type == "defaults" {
        return [
            ("General Settings", [
                DnsOption(key: "synflood_protect", title: "Enable SYN-flood protection", kind: .toggle, description: "Protect against SYN-flood attacks."),
                DnsOption(key: "drop_invalid", title: "Drop invalid packets", kind: .toggle, description: "Drop packets with invalid connection tracking state."),
                DnsOption(key: "input", title: "Input", kind: .picker(firewallPolicyOptions()), description: "Default policy for incoming traffic to the device."),
                DnsOption(key: "output", title: "Output", kind: .picker(firewallPolicyOptions()), description: "Default policy for outgoing traffic from the device."),
                DnsOption(key: "forward", title: "Forward", kind: .picker(firewallPolicyOptions()), description: "Default policy for routed traffic between zones.")
            ]),
            ("Routing/NAT Offloading", [
                DnsOption(key: "flow_offloading", title: "Software flow offloading", kind: .toggle, description: "Enable software flow offloading for routing/NAT. Not fully compatible with QoS/SQM."),
                DnsOption(key: "flow_offloading_hw", title: "Hardware flow offloading", kind: .toggle, description: "Enable hardware flow offloading when supported by the device.")
            ])
        ]
    }

    switch item.type {
    case "zone":
        return [
            ("General Settings", [
                DnsOption(key: "name", title: "Name", kind: .text, placeholder: "lan", description: "Zone name. LuCI uses this name in forwarding, rule and NAT references."),
                DnsOption(key: "input", title: "Input", kind: .picker(firewallPolicyOptions()), description: "Default policy for traffic entering this zone and targeting the device."),
                DnsOption(key: "output", title: "Output", kind: .picker(firewallPolicyOptions()), description: "Default policy for traffic leaving the device through this zone."),
                DnsOption(key: "forward", title: "Intra zone forward", kind: .picker(firewallPolicyOptions()), description: "Default policy for forwarded traffic between networks within this zone."),
                DnsOption(key: "masq", title: "IPv4 Masquerading", kind: .toggle, description: "Enable IPv4 network address and port translation for outbound traffic on this zone."),
                DnsOption(key: "mtu_fix", title: "MSS clamping", kind: .toggle, description: "Clamp TCP MSS to avoid MTU problems on forwarded connections."),
                DnsOption(key: "network", title: "Covered networks", kind: .multiSelect(choiceOptions(state.networks, includeEmpty: false), allowsCustom: true), placeholder: "custom network", description: "Networks that are members of this zone."),
                DnsOption(key: "out", title: "Allow forward to destination zones", kind: .multiSelect(choiceOptions(state.zoneNames.filter { $0 != item.values["name"] }, includeEmpty: false), allowsCustom: false), description: "Create forwarding rules from this zone to selected destination zones."),
                DnsOption(key: "in", title: "Allow forward from source zones", kind: .multiSelect(choiceOptions(state.zoneNames.filter { $0 != item.values["name"] }, includeEmpty: false), allowsCustom: false), description: "Create forwarding rules from selected source zones to this zone.")
            ]),
            ("Advanced Settings", [
                DnsOption(key: "device", title: "Covered devices", kind: .multiSelect(choiceOptions(state.devices, includeEmpty: false), allowsCustom: true), placeholder: "eth0", description: "Classify traffic by raw network device names not managed as UCI networks."),
                DnsOption(key: "subnet", title: "Covered subnets", kind: .multiline, placeholder: "192.168.1.0/24", description: "Classify traffic by source or destination subnet instead of networks or devices."),
                DnsOption(key: "masq6", title: "IPv6 Masquerading", kind: .toggle, description: "Enable IPv6 network address and port translation for outbound traffic on this zone."),
                DnsOption(key: "family", title: "Restrict to address family", kind: .picker(firewallFamilyOptions(anyTitle: "IPv4 and IPv6", includeAutomatic: false)), description: "Restrict rules generated for this zone to IPv4 or IPv6."),
                DnsOption(key: "masq_src", title: "Masquerade source subnets", kind: .multiline, placeholder: "0.0.0.0/0", description: "Restrict masquerading to traffic from these source subnets."),
                DnsOption(key: "masq_dest", title: "Masquerade destination subnets", kind: .multiline, placeholder: "0.0.0.0/0", description: "Restrict masquerading to traffic toward these destination subnets."),
                DnsOption(key: "log", title: "Enable logging", kind: .multiSelect([SettingOption(value: "filter", title: "filter"), SettingOption(value: "mangle", title: "mangle")], allowsCustom: false), description: "Log matched packets on selected tables to syslog."),
                DnsOption(key: "log_limit", title: "Limit log messages", kind: .text, placeholder: "10/minute", description: "Rate limit for firewall log messages.")
            ]),
            ("Conntrack Settings", [
                DnsOption(key: "masq_allow_invalid", title: "Allow invalid traffic", kind: .toggle, description: "Do not install extra rules to reject forwarded traffic with invalid conntrack state."),
                DnsOption(key: "auto_helper", title: "Automatic helper assignment", kind: .toggle, description: "Automatically assign conntrack helpers based on traffic protocol and port."),
                DnsOption(key: "helper", title: "Conntrack helpers", kind: .multiline, placeholder: "ftp", description: "Explicitly choose allowed connection tracking helpers for zone traffic.")
            ]),
            ("Extra iptables arguments", [
                DnsOption(key: "extra_src", title: "Extra source arguments", kind: .text, placeholder: "-p tcp --sport 443", description: "Additional raw iptables arguments for source traffic classification. Use with care."),
                DnsOption(key: "extra_dest", title: "Extra destination arguments", kind: .text, placeholder: "-p tcp --dport 443", description: "Additional raw iptables arguments for destination traffic classification. Use with care.")
            ])
        ]
    case "redirect":
        return [
            ("General Settings", [
                DnsOption(key: "name", title: "Name", kind: .text, placeholder: "Unnamed forward", description: "Optional label for this port forward."),
                DnsOption(key: "enabled", title: "Enable", kind: .toggle, description: "Enable this port forward."),
                DnsOption(key: "family", title: "Restrict to address family", kind: .picker(firewallFamilyOptions(anyTitle: "IPv4 and IPv6", includeAutomatic: true)), description: "Restrict this redirect to IPv4, IPv6, both, or infer automatically."),
                DnsOption(key: "proto", title: "Protocol", kind: .multiSelect(firewallProtocolOptions(), allowsCustom: true), placeholder: "custom protocol", description: "Match incoming traffic protocol."),
                DnsOption(key: "src", title: "Source zone", kind: .picker(zoneOptions(state.zoneNames, includeAny: false, includeLocal: false, defaultTitle: "unspecified")), description: "Zone from which incoming traffic originates."),
                DnsOption(key: "src_dport", title: "External port", kind: .text, placeholder: "80", description: "Match incoming traffic directed at this port or port range on the router."),
                DnsOption(key: "dest", title: "Internal zone", kind: .picker(zoneOptions(state.zoneNames, includeAny: false, includeLocal: true, defaultTitle: "this device")), description: "Destination zone receiving redirected traffic."),
                DnsOption(key: "dest_ip", title: "Internal IP address", kind: .text, placeholder: "192.168.1.100", description: "Redirect matched traffic to this internal host."),
                DnsOption(key: "dest_port", title: "Internal port", kind: .text, placeholder: "80", description: "Redirect matched traffic to this destination port."),
                DnsOption(key: "target", title: "Action", kind: .picker([SettingOption(value: "DNAT", title: "DNAT")]), description: "Port forwards use DNAT.")
            ]),
            ("Advanced Settings", firewallSharedMatchOptions(state: state, includeDeviceDirection: false) + [
                DnsOption(key: "src_dip", title: "External IP address", kind: .text, placeholder: "203.0.113.2", description: "Only match incoming traffic directed at this external IP address."),
                DnsOption(key: "reflection", title: "Enable NAT Loopback", kind: .toggle, description: "Enable access to the external address from inside the internal network."),
                DnsOption(key: "reflection_src", title: "Loopback source IP", kind: .picker([SettingOption(value: "", title: "Use internal IP address"), SettingOption(value: "external", title: "Use external IP address")]), description: "Source IP address mode for reflected traffic."),
                DnsOption(key: "reflection_zone", title: "Reflection zones", kind: .multiSelect(choiceOptions(state.zoneNames, includeEmpty: false), allowsCustom: false), description: "Zones from which reflection rules are created."),
                DnsOption(key: "helper", title: "Match helper", kind: .text, placeholder: "any", description: "Match traffic using the specified connection tracking helper."),
                DnsOption(key: "mark", title: "Match mark", kind: .text, placeholder: "0x1/0xf", description: "Match firewall mark, optionally with mask."),
                DnsOption(key: "limit", title: "Limit matching", kind: .text, placeholder: "25/minute", description: "Rate limit matching packets."),
                DnsOption(key: "limit_burst", title: "Limit burst", kind: .text, placeholder: "5", description: "Initial burst for the packet rate limit."),
                DnsOption(key: "log", title: "Enable logging", kind: .toggle, description: "Log matched packets to syslog."),
                DnsOption(key: "log_limit", title: "Limit log messages", kind: .text, placeholder: "10/minute", description: "Rate limit for log messages."),
                DnsOption(key: "extra", title: "Extra arguments", kind: .text, description: "Pass additional raw iptables arguments. Use with care.")
            ])
        ]
    case "rule":
        return [
            ("General Settings", [
                DnsOption(key: "name", title: "Name", kind: .text, placeholder: "Unnamed rule", description: "Optional label for this traffic rule."),
                DnsOption(key: "enabled", title: "Enable", kind: .toggle, description: "Enable this traffic rule."),
                DnsOption(key: "proto", title: "Protocol", kind: .multiSelect(firewallProtocolOptions(), allowsCustom: true), placeholder: "custom protocol", description: "Match traffic protocol."),
                DnsOption(key: "src", title: "Source zone", kind: .picker(zoneOptions(state.zoneNames, includeAny: true, includeLocal: true, defaultTitle: "unspecified")), description: "Zone or local device from which traffic originates."),
                DnsOption(key: "src_ip", title: "Source address", kind: .multiline, placeholder: "192.168.1.10", description: "Match packets from these source addresses or ranges."),
                DnsOption(key: "src_port", title: "Source port", kind: .multiline, placeholder: "1024-65535", description: "Match packets from these source ports or ranges."),
                DnsOption(key: "dest", title: "Destination zone", kind: .picker(zoneOptions(state.zoneNames, includeAny: true, includeLocal: true, defaultTitle: "unspecified")), description: "Destination zone or local device."),
                DnsOption(key: "dest_ip", title: "Destination address", kind: .multiline, placeholder: "192.168.1.1", description: "Match packets to these destination addresses or ranges."),
                DnsOption(key: "dest_port", title: "Destination port", kind: .multiline, placeholder: "22", description: "Match packets to these destination ports or ranges."),
                DnsOption(key: "target", title: "Action", kind: .picker(firewallRuleTargetOptions()), description: "Firewall action for matched packets."),
                DnsOption(key: "set_helper", title: "Tracking helper", kind: .text, placeholder: "ftp", description: "Assign the specified connection tracking helper to matched traffic."),
                DnsOption(key: "set_mark", title: "Set firewall mark", kind: .text, placeholder: "0x1", description: "Assign a firewall mark to matched packets."),
                DnsOption(key: "set_xmark", title: "XOR firewall mark", kind: .text, placeholder: "0x1/0xf", description: "XOR a firewall mark on matched packets."),
                DnsOption(key: "set_dscp", title: "Set DSCP", kind: .text, placeholder: "CS0", description: "Assign a DSCP classification to matched packets.")
            ]),
            ("Advanced Settings", [
                DnsOption(key: "direction", title: "Match device", kind: .picker([SettingOption(value: "", title: "unspecified"), SettingOption(value: "in", title: "Inbound device"), SettingOption(value: "out", title: "Outbound device")]), description: "Tie this rule to a specific inbound or outbound network device."),
                DnsOption(key: "device", title: "Device name", kind: .picker(choiceOptions(state.devices, includeEmpty: true)), description: "Network device name for inbound or outbound matching."),
                DnsOption(key: "family", title: "Restrict to address family", kind: .picker(firewallFamilyOptions(anyTitle: "IPv4 and IPv6", includeAutomatic: false)), description: "Restrict this rule to IPv4 or IPv6."),
                DnsOption(key: "icmp_type", title: "Match ICMP type", kind: .multiSelect(icmpTypeOptions(), allowsCustom: true), placeholder: "custom ICMP type", description: "Match selected ICMP or ICMPv6 message types."),
                DnsOption(key: "ipset", title: "Use ipset", kind: .picker(choiceOptions(state.ipSetNames, includeEmpty: true)), description: "Match traffic using a firewall IP set."),
                DnsOption(key: "src_mac", title: "Source MAC address", kind: .multiline, placeholder: "00:11:22:33:44:55", description: "Match traffic from these source MAC addresses."),
                DnsOption(key: "helper", title: "Match helper", kind: .text, placeholder: "any", description: "Match traffic using the specified connection tracking helper."),
                DnsOption(key: "mark", title: "Match mark", kind: .text, placeholder: "0x1/0xf", description: "Match firewall mark, optionally with mask."),
                DnsOption(key: "dscp", title: "Match DSCP", kind: .text, placeholder: "CS0", description: "Match DSCP classification."),
                DnsOption(key: "limit", title: "Limit matching", kind: .text, placeholder: "25/minute", description: "Rate limit matching packets."),
                DnsOption(key: "limit_burst", title: "Limit burst", kind: .text, placeholder: "5", description: "Initial burst for the packet rate limit."),
                DnsOption(key: "log", title: "Enable logging", kind: .toggle, description: "Log matched packets to syslog."),
                DnsOption(key: "log_limit", title: "Limit log messages", kind: .text, placeholder: "10/minute", description: "Rate limit for log messages."),
                DnsOption(key: "extra", title: "Extra arguments", kind: .text, description: "Pass additional raw iptables arguments. Use with care.")
            ]),
            ("Time Restrictions", firewallTimeOptions())
        ]
    case "nat":
        return [
            ("General Settings", [
                DnsOption(key: "name", title: "Name", kind: .text, placeholder: "Unnamed NAT", description: "Optional label for this NAT rule."),
                DnsOption(key: "enabled", title: "Enable", kind: .toggle, description: "Enable this NAT rule."),
                DnsOption(key: "family", title: "Restrict to address family", kind: .picker(firewallFamilyOptions(anyTitle: "IPv4 and IPv6", includeAutomatic: true)), description: "Restrict this NAT rule to IPv4, IPv6, both, or infer automatically."),
                DnsOption(key: "proto", title: "Protocol", kind: .multiSelect(firewallProtocolOptions(), allowsCustom: true), placeholder: "custom protocol", description: "Match forwarded traffic protocol."),
                DnsOption(key: "src", title: "Outbound zone", kind: .picker(zoneOptions(state.zoneNames, includeAny: true, includeLocal: false, defaultTitle: "unspecified")), description: "Outbound zone for forwarded traffic."),
                DnsOption(key: "src_ip", title: "Source address", kind: .multiline, placeholder: "192.168.1.0/24", description: "Match forwarded traffic from these source addresses or ranges."),
                DnsOption(key: "src_port", title: "Source port", kind: .text, placeholder: "1024-65535", description: "Match forwarded traffic from this source port or range."),
                DnsOption(key: "dest_ip", title: "Destination address", kind: .multiline, placeholder: "198.51.100.10", description: "Match forwarded traffic to these destination addresses or ranges."),
                DnsOption(key: "dest_port", title: "Destination port", kind: .text, placeholder: "443", description: "Match forwarded traffic to this destination port or range."),
                DnsOption(key: "target", title: "Action", kind: .picker(firewallNatTargetOptions()), description: "Source NAT action for matched traffic."),
                DnsOption(key: "snat_ip", title: "Rewrite IP address", kind: .text, placeholder: "203.0.113.5", description: "Rewrite matched traffic to this source IP address."),
                DnsOption(key: "snat_port", title: "Rewrite port", kind: .text, placeholder: "do not rewrite", description: "Rewrite matched traffic to this source port or range.")
            ]),
            ("Advanced Settings", [
                DnsOption(key: "ipset", title: "Use ipset", kind: .picker(choiceOptions(state.ipSetNames, includeEmpty: true)), description: "Match traffic using a firewall IP set."),
                DnsOption(key: "device", title: "Outbound device", kind: .picker(choiceOptions(state.devices, includeEmpty: true)), description: "Match forwarded traffic using this outbound network device."),
                DnsOption(key: "mark", title: "Match mark", kind: .text, placeholder: "0x1/0xf", description: "Match firewall mark, optionally with mask."),
                DnsOption(key: "limit", title: "Limit matching", kind: .text, placeholder: "25/minute", description: "Rate limit matching packets."),
                DnsOption(key: "limit_burst", title: "Limit burst", kind: .text, placeholder: "5", description: "Initial burst for the packet rate limit."),
                DnsOption(key: "log", title: "Enable logging", kind: .toggle, description: "Log matched packets to syslog."),
                DnsOption(key: "extra", title: "Extra arguments", kind: .text, description: "Pass additional raw iptables arguments. Use with care.")
            ]),
            ("Time Restrictions", firewallTimeOptions())
        ]
    case "ipset":
        return [
            ("General Settings", [
                DnsOption(key: "name", title: "Name", kind: .text, placeholder: "myset", description: "Name of this firewall IP set."),
                DnsOption(key: "comment", title: "Comment", kind: .text, placeholder: "Comment", description: "Optional comment stored with this IP set."),
                DnsOption(key: "family", title: "Family", kind: .picker([SettingOption(value: "any", title: "IPv4 and IPv6"), SettingOption(value: "ipv4", title: "IPv4"), SettingOption(value: "ipv6", title: "IPv6")]), description: "Address family for this IP set."),
                DnsOption(key: "match", title: "Packet Field Match", kind: .multiSelect(ipSetMatchOptions(), allowsCustom: true), placeholder: "direction_datatype", description: "Packet fields to match. Syntax: direction_datatype, e.g. src_port or dest_net."),
                DnsOption(key: "entry", title: "IPs/Networks/MACs", kind: .multiline, placeholder: "192.168.1.10\n2001:db8::1\n00:11:22:33:44:55", description: "Static entries in this set."),
                DnsOption(key: "loadfile", title: "Include File", kind: .text, placeholder: "/etc/luci-uploads/set.txt", description: "Path to a file containing CIDRs, subnets, host IPs or similar entries."),
                DnsOption(key: "enabled", title: "Enabled", kind: .toggle, description: "Enable this IP set.")
            ]),
            ("Advanced Settings", [
                DnsOption(key: "maxelem", title: "Max Entries", kind: .text, placeholder: "65536", description: "Maximum number of entries."),
                DnsOption(key: "external", title: "Refer To External Set", kind: .text, description: "Use an existing external ipset instead of creating a new one."),
                DnsOption(key: "storage", title: "Storage Method", kind: .picker([SettingOption(value: "", title: "auto"), SettingOption(value: "bitmap", title: "bitmap"), SettingOption(value: "hash", title: "hash"), SettingOption(value: "list", title: "list")]), description: "firewall3 storage method."),
                DnsOption(key: "iprange", title: "IP range", kind: .text, placeholder: "192.168.1.0/24", description: "IP range for bitmap/hash IP matches."),
                DnsOption(key: "portrange", title: "Port range", kind: .text, placeholder: "1000-2000", description: "Port range for port matches."),
                DnsOption(key: "netmask", title: "Netmask", kind: .text, placeholder: "24", description: "Netmask for ipset entries."),
                DnsOption(key: "hashsize", title: "Initial Hash Size", kind: .text, placeholder: "1024", description: "Initial hash size for hash storage."),
                DnsOption(key: "timeout", title: "Timeout", kind: .text, placeholder: "0", description: "Entry timeout in seconds. 0 means permanent."),
                DnsOption(key: "counters", title: "Counters", kind: .toggle, description: "Enable packet and byte counters for this set.")
            ])
        ]
    default:
        return []
    }
}

func firewallSharedMatchOptions(state: FirewallState, includeDeviceDirection: Bool) -> [DnsOption] {
    [
        DnsOption(key: "ipset", title: "Use ipset", kind: .picker(choiceOptions(state.ipSetNames, includeEmpty: true)), description: "Match traffic using a firewall IP set."),
        DnsOption(key: "src_mac", title: "Source MAC address", kind: .multiline, placeholder: "00:11:22:33:44:55", description: "Only match incoming traffic from these MAC addresses."),
        DnsOption(key: "src_ip", title: "Source IP address", kind: .multiline, placeholder: "203.0.113.0/24", description: "Only match incoming traffic from these source addresses or ranges."),
        DnsOption(key: "src_port", title: "Source port", kind: .text, placeholder: "1024-65535", description: "Only match incoming traffic from this source port or range.")
    ]
}

func firewallTimeOptions() -> [DnsOption] {
    [
        DnsOption(key: "weekdays", title: "Week Days", kind: .multiSelect([("Sun", "Sunday"), ("Mon", "Monday"), ("Tue", "Tuesday"), ("Wed", "Wednesday"), ("Thu", "Thursday"), ("Fri", "Friday"), ("Sat", "Saturday")].map { SettingOption(value: $0.0, title: $0.1) }, allowsCustom: false), description: "Restrict this rule to selected weekdays."),
        DnsOption(key: "monthdays", title: "Month Days", kind: .multiSelect((1...31).map { SettingOption(value: String($0), title: String($0)) }, allowsCustom: false), description: "Restrict this rule to selected days of the month."),
        DnsOption(key: "start_time", title: "Start Time", kind: .text, placeholder: "hh:mm:ss", description: "Start time for this rule."),
        DnsOption(key: "stop_time", title: "Stop Time", kind: .text, placeholder: "hh:mm:ss", description: "Stop time for this rule."),
        DnsOption(key: "start_date", title: "Start Date", kind: .text, placeholder: "yyyy-mm-dd", description: "Start date for this rule."),
        DnsOption(key: "stop_date", title: "Stop Date", kind: .text, placeholder: "yyyy-mm-dd", description: "Stop date for this rule."),
        DnsOption(key: "utc_time", title: "Time in UTC", kind: .toggle, description: "Interpret configured time restrictions as UTC.")
    ]
}

func choiceOptions(_ values: [String], includeEmpty: Bool, emptyTitle: String = "unspecified") -> [SettingOption] {
    (includeEmpty ? [SettingOption(value: "", title: emptyTitle)] : []) +
    Array(Set(values)).sorted().map { SettingOption(value: $0, title: $0) }
}

func zoneOptions(_ zones: [String], includeAny: Bool, includeLocal: Bool, defaultTitle: String) -> [SettingOption] {
    var options = [SettingOption(value: "", title: defaultTitle)]
    if includeAny {
        options.append(SettingOption(value: "*", title: "any zone"))
    }
    if includeLocal {
        options.append(SettingOption(value: "", title: "this device"))
    }
    options.append(contentsOf: zones.map { SettingOption(value: $0, title: $0) })
    return options
}

func firewallPolicyOptions() -> [SettingOption] {
    [
        SettingOption(value: "REJECT", title: "reject"),
        SettingOption(value: "DROP", title: "drop"),
        SettingOption(value: "ACCEPT", title: "accept")
    ]
}

func firewallFamilyOptions(anyTitle: String, includeAutomatic: Bool) -> [SettingOption] {
    (includeAutomatic ? [SettingOption(value: "", title: "automatic")] : [SettingOption(value: "", title: anyTitle)]) + [
        SettingOption(value: "any", title: anyTitle),
        SettingOption(value: "ipv4", title: "IPv4 only"),
        SettingOption(value: "ipv6", title: "IPv6 only")
    ]
}

func firewallProtocolOptions() -> [SettingOption] {
    [
        SettingOption(value: "tcp udp", title: "TCP+UDP"),
        SettingOption(value: "tcp", title: "TCP"),
        SettingOption(value: "udp", title: "UDP"),
        SettingOption(value: "icmp", title: "ICMP"),
        SettingOption(value: "icmpv6", title: "ICMPv6"),
        SettingOption(value: "esp", title: "ESP"),
        SettingOption(value: "gre", title: "GRE"),
        SettingOption(value: "all", title: "any/all")
    ]
}

func firewallRuleTargetOptions() -> [SettingOption] {
    [
        SettingOption(value: "DROP", title: "drop"),
        SettingOption(value: "ACCEPT", title: "accept"),
        SettingOption(value: "REJECT", title: "reject"),
        SettingOption(value: "NOTRACK", title: "don't track"),
        SettingOption(value: "HELPER", title: "assign conntrack helper"),
        SettingOption(value: "MARK", title: "apply firewall mark"),
        SettingOption(value: "DSCP", title: "DSCP classification")
    ]
}

func firewallNatTargetOptions() -> [SettingOption] {
    [
        SettingOption(value: "SNAT", title: "SNAT - Rewrite to specific source IP or port"),
        SettingOption(value: "MASQUERADE", title: "MASQUERADE - Automatically rewrite source IP"),
        SettingOption(value: "ACCEPT", title: "ACCEPT - Disable address rewriting")
    ]
}

func icmpTypeOptions() -> [SettingOption] {
    ["echo-request", "echo-reply", "destination-unreachable", "port-unreachable", "time-exceeded", "packet-too-big", "router-solicitation", "router-advertisement", "neighbour-solicitation", "neighbour-advertisement", "redirect"].map {
        SettingOption(value: $0, title: $0)
    }
}

func ipSetMatchOptions() -> [SettingOption] {
    ["ip", "port", "mac", "net", "set", "src_ip", "src_port", "src_mac", "src_net", "src_set", "dest_ip", "dest_port", "dest_mac", "dest_net", "dest_set"].map {
        SettingOption(value: $0, title: $0)
    }
}

func networkRouteOptions(page: NetworkRoutePage, state: NetworkRoutingState, advanced: Bool) -> [DnsOption] {
    let family6 = page == .routes6
    if !advanced {
        return [
            DnsOption(key: "interface", title: "Interface", kind: .picker(interfaceOptions(state.interfaces)), description: "Specifies the logical interface name of the parent (or master) interface this route belongs to."),
            DnsOption(key: "type", title: "Route type", kind: .picker(routeTypeOptions()), description: "Specifies the route type to be created."),
            DnsOption(key: "target", title: "Target", kind: .text, placeholder: family6 ? "::/0" : "0.0.0.0/0", description: "Network address."),
            DnsOption(key: "gateway", title: "Gateway", kind: .text, placeholder: family6 ? "fe80::1" : "192.168.0.1", description: "Specifies the network gateway. If omitted, the gateway from the parent interface is taken if any, otherwise creates a link scope route. If set to 0.0.0.0 no gateway will be specified for the route.")
        ]
    }
    return [
        DnsOption(key: "metric", title: "Metric", kind: .text, placeholder: "0", description: "Ordinal: routes with the lowest metric match first."),
        DnsOption(key: "mtu", title: "MTU", kind: .text, placeholder: "1500", description: "Packets exceeding this value may be fragmented."),
        DnsOption(key: "table", title: "Table", kind: .picker(routeTableOptions(state.routeTables)), description: "Routing table into which to insert this rule. A numeric table index, or symbol alias declared in /etc/iproute2/rt_tables. Special aliases local (255), main (254) and default (253) are also valid. Only interfaces using this table (via override) will use this route."),
        DnsOption(key: "source", title: "Source", kind: .text, description: "Specifies the preferred source address when sending to destinations covered by the target. This is only used if no default route matches the destination gateway."),
        DnsOption(key: "onlink", title: "On-link", kind: .toggle, description: "When enabled, gateway is on-link even if the gateway does not match any interface prefix."),
        DnsOption(key: "disabled", title: "Disable", kind: .toggle)
    ]
}

func networkRuleOptions(page: NetworkRoutePage, state: NetworkRoutingState, advanced: Bool) -> [DnsOption] {
    let family6 = page == .rules6
    if !advanced {
        return [
            DnsOption(key: "priority", title: "Priority", kind: .text, placeholder: "30000", description: "Execution order of this IP rule: lower numbers go first."),
            DnsOption(key: "action", title: "Rule type", kind: .picker(ruleActionOptions()), description: "Specifies the rule target routing action."),
            DnsOption(key: "in", title: "Incoming interface", kind: .picker(interfaceOptions(state.interfaces)), description: "Match traffic from this interface."),
            DnsOption(key: "src", title: "Source", kind: .text, placeholder: family6 ? "::/0" : "0.0.0.0/0", description: "Match traffic from this source subnet (CIDR notation)."),
            DnsOption(key: "ipproto", title: "IP Protocol", kind: .picker(ipProtocolOptions()), description: "Match traffic IP protocol type."),
            DnsOption(key: "out", title: "Outgoing interface", kind: .picker(interfaceOptions(state.interfaces)), description: "Match traffic destined to this interface."),
            DnsOption(key: "dest", title: "Destination", kind: .text, placeholder: family6 ? "::/0" : "0.0.0.0/0", description: "Match traffic destined to this subnet (CIDR notation).")
        ]
    }
    return [
        DnsOption(key: "lookup", title: "Table", kind: .picker(routeTableOptions(state.routeTables)), description: "Routing table to use for traffic matching this rule. A numeric table index, or symbol alias declared in /etc/iproute2/rt_tables. Special aliases local (255), main (254) and default (253) are also valid. Matched traffic re-targets to an interface using this table."),
        DnsOption(key: "goto", title: "Jump to rule", kind: .text, placeholder: "80000", description: "Jumps to another rule specified by its priority value."),
        DnsOption(key: "mark", title: "Firewall mark", kind: .text, placeholder: "0x1/0xf", description: "Specifies the fwmark and optionally its mask to match, e.g. 0xFF to match mark 255 or 0x0/0x1 to match any even mark value."),
        DnsOption(key: "sport", title: "Source port", kind: .text, placeholder: "0-65535", description: "Match traffic from this source port (range)."),
        DnsOption(key: "dport", title: "Destination port", kind: .text, placeholder: "0-65535", description: "Match traffic from this destination port (range)."),
        DnsOption(key: "tos", title: "Type of service", kind: .text, placeholder: "10", description: "Specifies the TOS value to match in IP headers."),
        DnsOption(key: "uidrange", title: "User identifier", kind: .text, placeholder: "1000-1005", description: "Specifies an individual UID or range of UIDs to match."),
        DnsOption(key: "suppress_prefixlength", title: "Prefix suppressor", kind: .text, placeholder: family6 ? "64" : "24", description: "Reject routing decisions that have a prefix length less than or equal to the specified value. Prevents overly broad routes being considered."),
        DnsOption(key: "invert", title: "Invert match", kind: .toggle, description: "If set, the meaning of the match options is inverted."),
        DnsOption(key: "disabled", title: "Disable", kind: .toggle)
    ]
}

func interfaceOptions(_ interfaces: [String]) -> [SettingOption] {
    [SettingOption(value: "", title: "unspecified")] +
    interfaces.map { SettingOption(value: $0, title: $0) }
}

func routeTypeOptions() -> [SettingOption] {
    [
        SettingOption(value: "", title: "unicast"),
        SettingOption(value: "local", title: "local"),
        SettingOption(value: "broadcast", title: "broadcast"),
        SettingOption(value: "multicast", title: "multicast"),
        SettingOption(value: "unreachable", title: "unreachable"),
        SettingOption(value: "prohibit", title: "prohibit"),
        SettingOption(value: "blackhole", title: "blackhole"),
        SettingOption(value: "anycast", title: "anycast"),
        SettingOption(value: "throw", title: "throw")
    ]
}

func ruleActionOptions() -> [SettingOption] {
    [
        SettingOption(value: "", title: "unicast"),
        SettingOption(value: "unreachable", title: "unreachable"),
        SettingOption(value: "prohibit", title: "prohibit"),
        SettingOption(value: "blackhole", title: "blackhole"),
        SettingOption(value: "throw", title: "throw")
    ]
}

func routeTableOptions(_ tables: [InfoRow]) -> [SettingOption] {
    let builtin = [
        SettingOption(value: "", title: "auto"),
        SettingOption(value: "local", title: "local (255)"),
        SettingOption(value: "main", title: "main (254)"),
        SettingOption(value: "default", title: "default (253)")
    ]
    let parsed = tables.map { row in
        SettingOption(value: row.label, title: "\(row.label) (\(row.value))")
    }
    return builtin + parsed.filter { option in !builtin.contains(where: { $0.value == option.value }) }
}

func ipProtocolOptions() -> [SettingOption] {
    [
        SettingOption(value: "", title: "any"),
        SettingOption(value: "0", title: "HOPOPT"),
        SettingOption(value: "1", title: "ICMP"),
        SettingOption(value: "2", title: "IGMP"),
        SettingOption(value: "3", title: "GGP"),
        SettingOption(value: "4", title: "IP-ENCAP"),
        SettingOption(value: "5", title: "ST"),
        SettingOption(value: "6", title: "TCP"),
        SettingOption(value: "8", title: "EGP"),
        SettingOption(value: "9", title: "IGP"),
        SettingOption(value: "12", title: "PUP"),
        SettingOption(value: "17", title: "UDP"),
        SettingOption(value: "20", title: "HMP"),
        SettingOption(value: "22", title: "XNS-IDP"),
        SettingOption(value: "27", title: "RDP"),
        SettingOption(value: "29", title: "ISO-TP4"),
        SettingOption(value: "33", title: "DCCP"),
        SettingOption(value: "36", title: "XTP"),
        SettingOption(value: "37", title: "DDP"),
        SettingOption(value: "38", title: "IDPR-CMTP"),
        SettingOption(value: "41", title: "IPv6"),
        SettingOption(value: "43", title: "IPv6-Route"),
        SettingOption(value: "44", title: "IPv6-Frag"),
        SettingOption(value: "45", title: "IDRP"),
        SettingOption(value: "46", title: "RSVP"),
        SettingOption(value: "47", title: "GRE"),
        SettingOption(value: "50", title: "IPSEC-ESP"),
        SettingOption(value: "51", title: "IPSEC-AH"),
        SettingOption(value: "57", title: "SKIP"),
        SettingOption(value: "58", title: "IPv6-ICMP"),
        SettingOption(value: "89", title: "OSPF"),
        SettingOption(value: "132", title: "SCTP")
    ]
}

enum DhcpTab: String, CaseIterable, Identifiable {
    case summary = "Overview"
    case interfaces = "Interfaces"
    case leases = "Static Leases"

    var id: String { rawValue }
}

struct NetworkDhcpView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var selectedTab: DhcpTab = .summary
    @State private var addingLease = false
    @State private var editingInterface: DhcpInterfaceItem?
    @State private var editingLease: DhcpStaticLeaseItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("DHCP section".appLocalized(language), selection: $selectedTab) {
                ForEach(DhcpTab.allCases) { tab in
                    Text(verbatim: tab.rawValue.appLocalized(language)).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            HStack(spacing: 8) {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.refreshDhcp(device) }
                ActionButton("Add Static Lease", "plus.circle") { addingLease = true }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)

            Group {
                switch selectedTab {
                case .summary:
                    let sections = viewModel.dhcpDnsSections[device.guid] ?? []
                    if sections.isEmpty {
                        Text(verbatim: "Refresh to load DHCP leases and configuration.".appLocalized(language))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(sections) { section in
                            OverviewSectionRowsView(section: section)
                        }
                    }

                case .interfaces:
                    let interfaces = viewModel.dhcpInterfaces[device.guid] ?? []
                    if interfaces.isEmpty {
                        Text(verbatim: "Refresh to load DHCP interfaces.".appLocalized(language))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(interfaces) { item in
                            DhcpInterfaceRow(item: item) {
                                editingInterface = item
                            }
                        }
                    }

                case .leases:
                    let leases = viewModel.dhcpStaticLeases[device.guid] ?? []
                    if leases.isEmpty {
                        Text(verbatim: "Add a static lease to create a fixed address binding.".appLocalized(language))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(leases) { item in
                            DhcpStaticLeaseRow(device: device, item: item) {
                                editingLease = item
                            }
                        }
                    }
                }
            }
            .transaction { transaction in
                transaction.animation = nil
            }
        }
        .task(id: device.guid) {
            if viewModel.dhcpDnsSections[device.guid]?.isEmpty != false {
                viewModel.refreshDhcp(device)
            }
        }
        .sheet(isPresented: $addingLease) {
            DhcpStaticLeaseEditorView(device: device, item: nil)
        }
        .sheet(item: $editingInterface) { item in
            DhcpInterfaceEditorView(device: device, item: item)
        }
        .sheet(item: $editingLease) { item in
            DhcpStaticLeaseEditorView(device: device, item: item)
        }
    }
}

struct DhcpInterfaceRow: View {
    @Environment(\.appLanguageID) private var language
    var item: DhcpInterfaceItem
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.interfaceName)
                        .font(.subheadline.weight(.semibold))
                    Text(verbatim: (item.ignored ? "Disabled" : "Enabled").appLocalized(language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: onEdit) {
                    Image(systemName: "slider.horizontal.3")
                }
            }
            ForEach(item.rows) { row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
            }
        }
        .padding(.vertical, 6)
    }
}

struct DhcpStaticLeaseRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var item: DhcpStaticLeaseItem
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: item.hostname.ifBlank(item.ipv4.ifBlank(item.mac.ifBlank("Static lease".appLocalized(language)))))
                        .font(.subheadline.weight(.semibold))
                    Text([item.ipv4, item.mac].filter { !$0.isEmpty }.joined(separator: "  "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Edit".appLocalized(language)) { onEdit() }
                    Button("Delete".appLocalized(language), role: .destructive) {
                        viewModel.deleteDhcpStaticLease(device: device, sectionName: item.sectionName)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
            ForEach(item.rows) { row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
            }
        }
        .padding(.vertical, 6)
    }
}

struct DhcpInterfaceEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var item: DhcpInterfaceItem

    init(device: Device, item: DhcpInterfaceItem) {
        self.device = device
        self._item = State(initialValue: item)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("DHCP".appLocalized(language)) {
                    TextField("Interface".appLocalized(language), text: $item.interfaceName)
                        .routerTextInput()
                    Toggle("Ignore interface".appLocalized(language), isOn: $item.ignored)
                    TextField("Start".appLocalized(language), text: $item.start)
                        .numericInput()
                    TextField("Limit".appLocalized(language), text: $item.limit)
                        .numericInput()
                    TextField("Lease time".appLocalized(language), text: $item.leaseTime)
                        .routerTextInput()
                }
                Section("IPv6".appLocalized(language)) {
                    Picker("DHCPv4".appLocalized(language), selection: $item.dhcpv4) {
                        Text(verbatim: "server".appLocalized(language)).tag("server")
                        Text(verbatim: "relay".appLocalized(language)).tag("relay")
                        Text(verbatim: "disabled".appLocalized(language)).tag("disabled")
                    }
                    Picker("DHCPv6".appLocalized(language), selection: $item.dhcpv6) {
                        Text(verbatim: "server".appLocalized(language)).tag("server")
                        Text(verbatim: "relay".appLocalized(language)).tag("relay")
                        Text(verbatim: "hybrid".appLocalized(language)).tag("hybrid")
                        Text(verbatim: "disabled".appLocalized(language)).tag("disabled")
                    }
                    Picker("RA".appLocalized(language), selection: $item.ra) {
                        Text(verbatim: "server".appLocalized(language)).tag("server")
                        Text(verbatim: "relay".appLocalized(language)).tag("relay")
                        Text(verbatim: "hybrid".appLocalized(language)).tag("hybrid")
                        Text(verbatim: "disabled".appLocalized(language)).tag("disabled")
                    }
                    Picker("NDP".appLocalized(language), selection: $item.ndp) {
                        Text(verbatim: "disabled".appLocalized(language)).tag("disabled")
                        Text(verbatim: "relay".appLocalized(language)).tag("relay")
                        Text(verbatim: "hybrid".appLocalized(language)).tag("hybrid")
                    }
                }
            }
            .navigationTitle("DHCP \(item.interfaceName)")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.saveDhcpInterface(device: device, item: item)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct DhcpStaticLeaseEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var item: DhcpStaticLeaseItem

    init(device: Device, item: DhcpStaticLeaseItem?) {
        self.device = device
        self._item = State(initialValue: item ?? DhcpStaticLeaseItem(sectionName: "", hostname: "", mac: "", ipv4: "", ipv6: "", duid: "", hostId: "", leaseTime: "", tag: "", dns: true, rows: []))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Static lease".appLocalized(language)) {
                    TextField("Hostname".appLocalized(language), text: $item.hostname)
                        .routerTextInput()
                    TextField("MAC addresses".appLocalized(language), text: $item.mac)
                        .routerTextInput()
                    TextField("IPv4 address".appLocalized(language), text: $item.ipv4)
                        .routerTextInput()
                    TextField("IPv6 suffix".appLocalized(language), text: $item.ipv6)
                        .routerTextInput()
                    TextField("DUID", text: $item.duid)
                        .routerTextInput()
                    TextField("Host ID".appLocalized(language), text: $item.hostId)
                        .routerTextInput()
                    TextField("Lease time".appLocalized(language), text: $item.leaseTime)
                        .routerTextInput()
                    TextField("Tags".appLocalized(language), text: $item.tag)
                        .routerTextInput()
                    Toggle("Create DNS records".appLocalized(language), isOn: $item.dns)
                }
            }
            .navigationTitle((item.sectionName.isEmpty ? "Add static lease" : "Edit static lease").appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.saveDhcpStaticLease(device: device, item: item)
                        dismiss()
                    }
                    .disabled(item.hostname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && item.mac.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

enum DnsRecordKind: String, CaseIterable, Identifiable {
    case domain = "domain"
    case srvhost = "srvhost"
    case mxhost = "mxhost"
    case cname = "cname"
    case dnsrr = "dnsrr"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .domain: "Hostname"
        case .srvhost: "SRV"
        case .mxhost: "MX"
        case .cname: "CNAME"
        case .dnsrr: "DNS-RR"
        }
    }

    var symbol: String {
        switch self {
        case .domain: "tag"
        case .srvhost: "server.rack"
        case .mxhost: "envelope"
        case .cname: "link"
        case .dnsrr: "number"
        }
    }

    var iconColor: Color {
        switch self {
        case .domain: .blue
        case .srvhost: .teal
        case .mxhost: .orange
        case .cname: .purple
        case .dnsrr: .green
        }
    }

    var description: String {
        switch self {
        case .domain: "Bind a hostname or FQDN to an IP address."
        case .srvhost: "Bind service records to a domain and specify service locations."
        case .mxhost: "Configure mail exchange records for a domain."
        case .cname: "Set an alias for a hostname."
        case .dnsrr: "Set arbitrary DNS resource record data."
        }
    }
}

enum NetworkDnsPage: String, CaseIterable, Identifiable {
    case general
    case cache
    case devices
    case records
    case dnssec
    case filter
    case forwards
    case limits
    case logging
    case files
    case ipsets

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: "General"
        case .cache: "Cache"
        case .devices: "Devices & Ports"
        case .records: "DNS Records"
        case .dnssec: "DNSSEC"
        case .filter: "Filter"
        case .forwards: "Forwards"
        case .limits: "Limits"
        case .logging: "Logging"
        case .files: "Resolv & Hosts Files"
        case .ipsets: "IPsets"
        }
    }

    var symbol: String {
        switch self {
        case .general: "gearshape"
        case .cache: "internaldrive"
        case .devices: "network"
        case .records: "list.bullet.rectangle"
        case .dnssec: "checkmark.shield"
        case .filter: "line.3.horizontal.decrease.circle"
        case .forwards: "arrowshape.turn.up.right"
        case .limits: "speedometer"
        case .logging: "doc.text"
        case .files: "folder"
        case .ipsets: "number.square"
        }
    }

    var iconColor: Color {
        switch self {
        case .general: .teal
        case .cache: .orange
        case .devices: .blue
        case .records: .purple
        case .dnssec: .green
        case .filter: .pink
        case .forwards: .cyan
        case .limits: .red
        case .logging: .indigo
        case .files: .brown
        case .ipsets: .mint
        }
    }

    var description: String {
        switch self {
        case .general: "Configure dnsmasq enable state, authoritative answers, local domain, bogus private reverse lookups and domain handling."
        case .cache: "Adjust DNS cache size, TTL behavior, negative caching and stale cache serving policy."
        case .devices: "Bind dnsmasq to interfaces, ports and listen addresses for LAN, WAN or custom DNS services."
        case .records: "Manage hostname, SRV, MX, CNAME and custom DNS resource records."
        case .dnssec: "Validate DNS replies with DNSSEC and control unsigned domain verification."
        case .filter: "Filter private reverse lookups, proxied domain IPv6 and upstream resolver behavior."
        case .forwards: "Configure upstream DNS servers, domain-specific forwards and rebind protection behavior."
        case .limits: "Tune concurrent queries, packet size, EDNS limits and resource usage."
        case .logging: "Configure DNS query logging, log facility and extra diagnostic output."
        case .files: "Control resolv.conf, hosts files, DHCP host files and generated host records."
        case .ipsets: "Populate nftables or ipset sets from DNS answers for firewall and policy routing matches."
        }
    }
}

enum DnsOptionKind {
    case text
    case toggle
    case multiline
    case picker([SettingOption])
    case multiSelect([SettingOption], allowsCustom: Bool)
}

struct DnsOption: Identifiable {
    var key: String
    var title: String
    var kind: DnsOptionKind
    var placeholder: String = ""
    var description: String = ""
    var id: String { key }
}

struct NetworkDnsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @Binding var selectedPage: NetworkDnsPage?
    @Binding var selectedRecordKind: DnsRecordKind?
    @State private var selectedSectionName = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let selectedPage {
                switch selectedPage {
                case .records:
                    DnsRecordsSettingsView(device: device, selectedKind: $selectedRecordKind)
                case .ipsets:
                    DnsIpSetsSettingsView(device: device)
                default:
                    if let section = selectedConfigSection {
                        DnsConfigPageView(device: device, page: selectedPage, section: section)
                    } else {
                        Text(verbatim: "Refresh to load dnsmasq configuration.".appLocalized(language))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                DnsPageListView(selectedPage: $selectedPage)

                let configs = viewModel.dnsConfigSections[device.guid] ?? []
                if configs.count > 1 {
                    Picker("dnsmasq instance".appLocalized(language), selection: $selectedSectionName) {
                        ForEach(configs) { config in
                            Text(verbatim: config.title.appLocalized(language)).tag(config.sectionName)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
        }
        .task(id: device.guid) {
            if viewModel.dnsSections[device.guid]?.isEmpty != false {
                viewModel.refreshDns(device)
            }
            if viewModel.interfaces[device.guid]?.isEmpty != false {
                viewModel.refreshInterfaces(device)
            }
        }
        .onChange(of: viewModel.dnsConfigSections[device.guid] ?? []) { _, configs in
            if selectedSectionName.isEmpty || !configs.contains(where: { $0.sectionName == selectedSectionName }) {
                selectedSectionName = configs.first?.sectionName ?? ""
            }
        }
    }

    private var selectedConfigSection: DnsConfigSection? {
        let configs = viewModel.dnsConfigSections[device.guid] ?? []
        if let match = configs.first(where: { $0.sectionName == selectedSectionName }) {
            return match
        }
        return configs.first
    }
}

struct DnsPageListView: View {
    @Environment(\.appLanguageID) private var language
    @Binding var selectedPage: NetworkDnsPage?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(NetworkDnsPage.allCases.enumerated()), id: \.element.id) { index, page in
                Button {
                    selectedPage = page
                } label: {
                    HStack(alignment: .center, spacing: 14) {
                        Image(systemName: page.symbol)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(page.iconColor)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: page.title.appLocalized(language))
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(verbatim: page.description.appLocalized(language))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 13)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if index < NetworkDnsPage.allCases.count - 1 {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
    }
}

struct DnsPageDescriptionHeader: View {
    @Environment(\.appLanguageID) private var language
    var page: NetworkDnsPage

    var body: some View {
        Text(verbatim: page.description.appLocalized(language))
            .textCase(nil)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct DnsConfigPageView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var page: NetworkDnsPage
    var section: DnsConfigSection
    @State private var values: [String: String]

    init(device: Device, page: NetworkDnsPage, section: DnsConfigSection) {
        self.device = device
        self.page = page
        self.section = section
        self._values = State(initialValue: section.values)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: section.title.appLocalized(language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if page != .general {
                    Button {
                        saveConfig()
                    } label: {
                        Label("Save", systemImage: "checkmark.circle")
                    }
                    .opmgrSecondaryButtonStyle()
                }
            }

            ForEach(options) { option in
                DnsOptionRow(option: option, value: Binding(
                    get: { values[option.key] ?? "" },
                    set: { values[option.key] = $0 }
                ))
            }

            if page == .general {
                ActionGrid {
                    ActionButton("Reset", "arrow.counterclockwise") {
                        values = section.values
                    }
                    ActionButton("Save", "checkmark.circle") {
                        saveConfig()
                    }
                }
            }
        }
        .onChange(of: section) { _, newValue in
            values = newValue.values
        }
    }

    private func saveConfig() {
        viewModel.saveDnsConfigSection(
            device: device,
            sectionName: section.sectionName,
            values: saveValues,
            listOptions: listOptionKeys
        )
    }

    private var options: [DnsOption] {
        dnsOptions(
            for: page,
            interfaceChoices: dnsInterfaceOptions(viewModel.interfaces[device.guid] ?? []),
            addressChoices: dnsAddressOptions(viewModel.interfaces[device.guid] ?? [])
        )
    }

    private var listOptionKeys: Set<String> {
        Set(options.compactMap { option in
            if case .multiline = option.kind {
                return option.key
            }
            if case .multiSelect = option.kind {
                return option.key
            }
            return nil
        })
    }

    private var saveValues: [String: String] {
        options.reduce(into: [String: String]()) { result, option in
            result[option.key] = values[option.key] ?? ""
        }
    }
}

struct DnsOptionRow: View {
    @Environment(\.appLanguageID) private var language
    var option: DnsOption
    @Binding var value: String
    @State private var showingDescription = false
    @State private var showingInlineEditor = false
    @State private var showingSheetEditor = false
    @State private var draftValue = ""
    @State private var customEnabled = false

    var body: some View {
        optionContent
            .alert(localizedTitle, isPresented: $showingDescription) {
                Button("OK".appLocalized(language), role: .cancel) {}
            } message: {
                Text(verbatim: localizedDescription.ifBlank("No description.".appLocalized(language)))
            }
            .alert(String(format: "Edit %@".appLocalized(language), localizedTitle), isPresented: $showingInlineEditor) {
                TextField(localizedPlaceholder.ifBlank(localizedTitle), text: $draftValue)
                    .routerTextInput()
                    .font(dnsOptionFont)
                Button("Cancel".appLocalized(language), role: .cancel) {}
                Button("OK".appLocalized(language)) {
                    value = draftValue
                }
            } message: {
                Text(verbatim: localizedDescription.ifBlank("Edit this value.".appLocalized(language)))
            }
            .sheet(isPresented: $showingSheetEditor) {
                NavigationStack {
                    DnsMultilineOptionEditor(option: option, text: $draftValue) {
                        value = draftValue
                        showingSheetEditor = false
                    }
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel".appLocalized(language)) {
                                showingSheetEditor = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
    }

    @ViewBuilder
    private var optionContent: some View {
        switch option.kind {
        case .toggle:
            HStack(spacing: 8) {
                Toggle(localizedTitle, isOn: Binding(
                    get: { value.uciBool },
                    set: { value = $0 ? "1" : "0" }
                ))
                .font(dnsOptionFont)
                infoButton
            }
        case .picker(let choices):
            HStack(spacing: 8) {
                Picker(localizedTitle, selection: Binding(
                    get: { value },
                    set: { value = $0 }
                )) {
                    ForEach(choices) { choice in
                        Text(verbatim: choice.title.appLocalized(language)).tag(choice.value)
                    }
                }
                .pickerStyle(.menu)
                .font(dnsOptionFont)
                infoButton
            }
        case .text:
            if option.key == "local" || option.key == "domain" {
                DnsInlineSummaryRow(option: option, value: value.ifBlank(option.placeholder), editTrigger: .tap) {
                    draftValue = value
                    showingInlineEditor = true
                } onInfo: {
                    showingDescription = true
                }
            } else {
                HStack(spacing: 8) {
                    Text(verbatim: localizedTitle)
                        .font(dnsOptionFont)
                        .frame(minWidth: 150, alignment: .leading)
                    TextField(localizedPlaceholder.ifBlank(localizedTitle), text: $value)
                        .routerTextInput()
                        .font(dnsOptionFont)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(dnsInputBackground)
                    infoButton
                }
            }
        case .multiline:
            if option.key == "address" {
                DnsInlineSummaryRow(option: option, value: dnsSummaryText(value, placeholder: option.placeholder), editTrigger: .tap) {
                    draftValue = value.listEditorText
                    showingSheetEditor = true
                } onInfo: {
                    showingDescription = true
                }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(verbatim: localizedTitle)
                            .font(dnsOptionFont)
                        Spacer()
                        infoButton
                    }
                    ZStack(alignment: .topLeading) {
                        if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text(verbatim: localizedPlaceholder)
                                .font(dnsOptionFont)
                                .foregroundStyle(.tertiary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 13)
                        }
                        TextEditor(text: Binding(
                            get: { value.listEditorText },
                            set: { value = $0 }
                        ))
                        .font(dnsOptionFont)
                        .frame(minHeight: 86)
                        .scrollContentBackground(.hidden)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                    }
                    .background(dnsInputBackground)
                }
            }
        case .multiSelect(let choices, let allowsCustom):
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(verbatim: localizedTitle)
                        .font(dnsOptionFont)
                    Spacer()
                    Menu {
                        ForEach(choices) { choice in
                            Button {
                                toggleChoice(choice.value)
                            } label: {
                                Label(choice.title.appLocalized(language), systemImage: selectedValues.contains(choice.value) ? "checkmark" : "")
                            }
                        }
                        if allowsCustom {
                            Divider()
                            Button {
                                customEnabled.toggle()
                            } label: {
                                Label("Custom".appLocalized(language), systemImage: showsCustomInput ? "checkmark" : "")
                            }
                        }
                    } label: {
                        Label("Select".appLocalized(language), systemImage: "checklist")
                    }
                    .opmgrSecondaryButtonStyle()
                    infoButton
                }

                if !selectedPresetTitles(choices).isEmpty {
                    Text(verbatim: selectedPresetTitles(choices))
                        .font(dnsOptionFont)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if showsCustomInput {
                    ZStack(alignment: .topLeading) {
                        if customValuesText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text(verbatim: localizedPlaceholder.ifBlank("Custom values".appLocalized(language)))
                                .font(dnsOptionFont)
                                .foregroundStyle(.tertiary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 13)
                        }
                        TextEditor(text: Binding(
                            get: { customValuesText },
                            set: { setCustomValues($0, choices: choices) }
                        ))
                        .font(dnsOptionFont)
                        .frame(minHeight: 76)
                        .scrollContentBackground(.hidden)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                    }
                    .background(dnsInputBackground)
                }
            }
        }
    }

    private var selectedValues: Set<String> {
        Set(dnsListValues(value))
    }

    private var showsCustomInput: Bool {
        customEnabled || hasCustomValues(choices: currentMultiSelectChoices)
    }

    private var currentMultiSelectChoices: [SettingOption] {
        if case .multiSelect(let choices, _) = option.kind {
            return choices
        }
        return []
    }

    private func toggleChoice(_ choice: String) {
        var items = dnsListValues(value)
        if items.contains(choice) {
            items.removeAll { $0 == choice }
        } else {
            items.append(choice)
        }
        value = items.joined(separator: "\n")
    }

    private func selectedPresetTitles(_ choices: [SettingOption]) -> String {
        let selected = selectedValues
        return choices
            .filter { selected.contains($0.value) }
            .map { $0.title.appLocalized(language) }
            .joined(separator: ", ")
    }

    private var localizedTitle: String {
        option.title.appLocalized(language)
    }

    private var localizedPlaceholder: String {
        option.placeholder.appLocalized(language)
    }

    private var localizedDescription: String {
        option.description.appLocalized(language)
    }

    private var customValuesText: String {
        customValues(choices: currentMultiSelectChoices).joined(separator: "\n")
    }

    private func setCustomValues(_ text: String, choices: [SettingOption]) {
        let presetValues = Set(choices.map(\.value))
        let selectedPresets = dnsListValues(value).filter { presetValues.contains($0) }
        let custom = dnsListValues(text).filter { !presetValues.contains($0) }
        value = (selectedPresets + custom).joined(separator: "\n")
    }

    private func customValues(choices: [SettingOption]) -> [String] {
        let presetValues = Set(choices.map(\.value))
        return dnsListValues(value).filter { !presetValues.contains($0) }
    }

    private func hasCustomValues(choices: [SettingOption]) -> Bool {
        !customValues(choices: choices).isEmpty
    }

    private var dnsInputBackground: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(Color.secondary.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.secondary.opacity(0.22), lineWidth: 1)
            )
    }

    private var infoButton: some View {
        Button {
            showingDescription = true
        } label: {
            Image(systemName: "info.circle")
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel("\(localizedTitle) \("description".appLocalized(language))")
    }
}

enum DnsInlineSummaryEditTrigger {
    case tap
    case longPress
}

struct DnsInlineSummaryRow: View {
    @Environment(\.appLanguageID) private var language
    var option: DnsOption
    var value: String
    var editTrigger: DnsInlineSummaryEditTrigger
    var onEdit: () -> Void
    var onInfo: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            rowContent
                .contentShape(Rectangle())
                .onTapGesture {
                    if editTrigger == .tap {
                        onEdit()
                    }
                }
                .onLongPressGesture(minimumDuration: 0.45) {
                    if editTrigger == .longPress {
                        onEdit()
                    }
                }

            Button {
                onInfo()
            } label: {
                Image(systemName: "info.circle")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("\(option.title.appLocalized(language)) \("description".appLocalized(language))")
        }
    }

    private var rowContent: some View {
        HStack(spacing: 10) {
            Text(verbatim: option.title.appLocalized(language))
                .font(dnsOptionFont)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .frame(width: 170, alignment: .leading)

            Text(verbatim: value.ifBlank(option.placeholder.appLocalized(language)))
                .font(dnsOptionFont)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)

            if editTrigger == .tap {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

private let dnsOptionFont: Font = .callout

struct DnsMultilineOptionEditor: View {
    @Environment(\.appLanguageID) private var language
    var option: DnsOption
    @Binding var text: String
    var onSave: () -> Void

    var body: some View {
        Form {
            Section {
                TextEditor(text: $text)
                    .routerTextInput()
                    .font(dnsOptionFont)
                    .frame(minHeight: 180)
            } header: {
                Text(verbatim: option.title.appLocalized(language))
            } footer: {
                Text(verbatim: option.description.appLocalized(language).ifBlank(option.placeholder.appLocalized(language)))
            }
        }
        .navigationTitle(option.title.appLocalized(language))
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save".appLocalized(language)) {
                    onSave()
                }
            }
        }
    }
}

private func dnsSummaryText(_ value: String, placeholder: String) -> String {
    let items = dnsListValues(value)
    if items.isEmpty {
        return placeholder
    }
    if items.count == 1 {
        return items[0]
    }
    return "\(items[0]) + \(items.count - 1)"
}

struct DnsRecordsSettingsView: View {
    @Environment(\.appLanguageID) private var language
    var device: Device
    @Binding var selectedKind: DnsRecordKind?

    var body: some View {
        if let selectedKind {
            DnsRecordKindSettingsView(device: device, kind: selectedKind)
        } else {
            VStack(spacing: 6) {
                ForEach(DnsRecordKind.allCases) { kind in
                    Button {
                        selectedKind = kind
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: kind.symbol)
                                .font(.body)
                                .foregroundStyle(kind.iconColor)
                                .frame(width: 22)
                                .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(verbatim: kind.title.appLocalized(language))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                Text(verbatim: kind.description.appLocalized(language))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                                .padding(.top, 4)
                        }
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct DnsRecordKindSettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var kind: DnsRecordKind
    @State private var addingRecord = false
    @State private var editingRecord: DnsRecordItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ActionGrid {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.refreshDns(device) }
                ActionButton("Add", "plus.circle") { addingRecord = true }
            }

            let records = (viewModel.dnsRecords[device.guid] ?? []).filter { $0.type == kind.rawValue }
            if records.isEmpty {
                Text(verbatim: String(format: "Add a new %@ record.".appLocalized(language), kind.title.appLocalized(language)))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(records) { record in
                    DnsRecordRow(device: device, item: record) {
                        editingRecord = record
                    }
                }
            }
        }
        .sheet(isPresented: $addingRecord) {
            DnsRecordEditorView(device: device, kind: kind, item: nil)
        }
        .sheet(item: $editingRecord) { item in
            DnsRecordEditorView(device: device, kind: kind, item: item)
        }
    }
}

struct DnsIpSetsSettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var addingIpSet = false
    @State private var editingIpSet: DnsIpSetItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ActionGrid {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.refreshDns(device) }
                ActionButton("Add IPset", "plus.circle") { addingIpSet = true }
            }

            let ipsets = viewModel.dnsIpSets[device.guid] ?? []
            if ipsets.isEmpty {
                Text(verbatim: "Add an IPset to place matching FQDN query results into a netfilter set.".appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(ipsets) { item in
                    DnsIpSetRow(device: device, item: item) {
                        editingIpSet = item
                    }
                }
            }
        }
        .sheet(isPresented: $addingIpSet) {
            DnsIpSetEditorView(device: device, item: nil)
        }
        .sheet(item: $editingIpSet) { item in
            DnsIpSetEditorView(device: device, item: item)
        }
    }
}

struct DnsIpSetRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var item: DnsIpSetItem
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: item.names.ifBlank("IP Set".appLocalized(language)))
                        .font(.subheadline.weight(.semibold))
                    Text(item.domains)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Edit".appLocalized(language)) { onEdit() }
                    Button("Delete".appLocalized(language), role: .destructive) {
                        viewModel.deleteDnsIpSet(device: device, sectionName: item.sectionName)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
            ForEach(item.rows) { row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
            }
        }
        .padding(.vertical, 6)
    }
}

struct DnsIpSetEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var item: DnsIpSetItem

    init(device: Device, item: DnsIpSetItem?) {
        self.device = device
        self._item = State(initialValue: item ?? DnsIpSetItem(sectionName: "", names: "", domains: "", table: "", tableFamily: "inet", rows: []))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("IP Set".appLocalized(language)) {
                    DnsOptionRow(option: DnsOption(key: "name", title: "Name of the set", kind: .multiline), value: $item.names)
                    DnsOptionRow(option: DnsOption(key: "domain", title: "FQDN", kind: .multiline), value: $item.domains)
                    TextField("Netfilter table name".appLocalized(language), text: $item.table)
                        .routerTextInput()
                        .font(dnsOptionFont)
                    Picker("Table IP family".appLocalized(language), selection: $item.tableFamily) {
                        Text("IPv4+6").tag("inet")
                        Text("IPv4").tag("ip")
                        Text("IPv6").tag("ip6")
                    }
                    .font(dnsOptionFont)
                }
            }
            .navigationTitle((item.sectionName.isEmpty ? "Add IP Set" : "Edit IP Set").appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.saveDnsIpSet(device: device, item: item)
                        dismiss()
                    }
                    .disabled(item.names.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || item.domains.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct DnsRecordRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var item: DnsRecordItem
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                    Text([item.type.uppercased(), item.name, item.value, item.extra].filter { !$0.isEmpty }.joined(separator: "  "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Edit".appLocalized(language)) { onEdit() }
                    Button("Delete".appLocalized(language), role: .destructive) {
                        viewModel.deleteDnsRecord(device: device, sectionName: item.sectionName)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
            ForEach(item.rows) { row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
            }
        }
        .padding(.vertical, 6)
    }
}

struct DnsRecordEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var kind: DnsRecordKind
    private var existingItem: DnsRecordItem?
    @State private var values: [String: String]

    init(device: Device, kind: DnsRecordKind, item: DnsRecordItem?) {
        self.device = device
        self.kind = kind
        self.existingItem = item
        self._values = State(initialValue: DnsRecordEditorView.initialValues(kind: kind, item: item))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(kind.title.appLocalized(language)) {
                    ForEach(visibleOptions) { option in
                        DnsOptionRow(option: option, value: binding(for: option.key))
                    }
                }
            }
            .navigationTitle(String(format: (existingItem == nil ? "Add %@" : "Edit %@").appLocalized(language), kind.title.appLocalized(language)))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.saveDnsRecord(device: device, item: recordItem)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    private var visibleOptions: [DnsOption] {
        if kind == .dnsrr {
            if trimmedValue("rrnumber") == "65" {
                return dnsRecordOptions(for: kind).filter { $0.key != "_hexdata" }
            }
            return dnsRecordOptions(for: kind).filter { !$0.key.hasPrefix("_svc_") }
        }
        return dnsRecordOptions(for: kind)
    }

    private var recordItem: DnsRecordItem {
        let cleaned = saveValues
        return DnsRecordItem(
            sectionName: existingItem?.sectionName ?? "",
            type: kind.rawValue,
            title: recordTitle(cleaned),
            name: primaryName(cleaned),
            value: primaryValue(cleaned),
            extra: primaryExtra(cleaned),
            values: cleaned,
            rows: existingItem?.rows ?? []
        )
    }

    private var saveValues: [String: String] {
        var result = values.reduce(into: [String: String]()) { output, entry in
            let trimmed = entry.value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && !entry.key.hasPrefix("_") {
                output[entry.key] = trimmed
            }
        }

        if kind == .dnsrr {
            if trimmedValue("rrnumber") == "65" {
                let hex = buildSvcbHex(
                    priority: trimmedValue("_svc_priority"),
                    target: trimmedValue("_svc_target").ifBlank("."),
                    params: trimmedValue("_svc_params")
                )
                if !hex.isEmpty {
                    result["hexdata"] = hex
                }
            } else {
                let raw = trimmedValue("_hexdata")
                if !raw.isEmpty {
                    result["hexdata"] = raw.asciiHexEncoded
                } else {
                    result["hexdata"] = trimmedValue("hexdata").removingHexSeparators
                }
            }
        }

        return result.filter { !$0.value.isEmpty }
    }

    private var canSave: Bool {
        switch kind {
        case .domain:
            return !trimmedValue("name").isEmpty && !trimmedValue("ip").isEmpty
        case .srvhost:
            return !trimmedValue("srv").isEmpty && !trimmedValue("target").isEmpty && !trimmedValue("port").isEmpty
        case .mxhost:
            return !trimmedValue("domain").isEmpty && !trimmedValue("relay").isEmpty
        case .cname:
            return !trimmedValue("cname").isEmpty && !trimmedValue("target").isEmpty
        case .dnsrr:
            return !trimmedValue("rrname").isEmpty && !trimmedValue("rrnumber").isEmpty
        }
    }

    private func binding(for key: String) -> Binding<String> {
        Binding(
            get: { values[key] ?? "" },
            set: { values[key] = $0 }
        )
    }

    private func trimmedValue(_ key: String) -> String {
        (values[key] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func primaryName(_ values: [String: String]) -> String {
        switch kind {
        case .domain: values["name"] ?? ""
        case .srvhost: values["srv"] ?? ""
        case .mxhost: values["domain"] ?? ""
        case .cname: values["cname"] ?? ""
        case .dnsrr: values["rrname"] ?? ""
        }
    }

    private func primaryValue(_ values: [String: String]) -> String {
        switch kind {
        case .domain: values["ip"] ?? ""
        case .srvhost: values["target"] ?? ""
        case .mxhost: values["relay"] ?? ""
        case .cname: values["target"] ?? ""
        case .dnsrr: values["rrnumber"] ?? ""
        }
    }

    private func primaryExtra(_ values: [String: String]) -> String {
        switch kind {
        case .srvhost:
            [values["port"], values["class"], values["weight"]].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " / ")
        case .mxhost:
            values["pref"] ?? ""
        case .dnsrr:
            values["hexdata"] ?? ""
        case .domain, .cname:
            ""
        }
    }

    private func recordTitle(_ values: [String: String]) -> String {
        primaryName(values).ifBlank(kind.title)
    }

    private static func initialValues(kind: DnsRecordKind, item: DnsRecordItem?) -> [String: String] {
        var values = item?.values ?? [:]
        if values.isEmpty, let item {
            values = fallbackValues(kind: kind, item: item)
        }
        if kind == .dnsrr {
            let hexdata = values["hexdata"] ?? ""
            if values["rrnumber"] == "65", let parsed = parseSvcbHex(hexdata) {
                values["_svc_priority"] = String(parsed.priority)
                values["_svc_target"] = parsed.target
                values["_svc_params"] = parsed.params.joined(separator: "\n")
            } else {
                values["_hexdata"] = hexdata.asciiHexDecoded
            }
        }
        return values
    }

    private static func fallbackValues(kind: DnsRecordKind, item: DnsRecordItem) -> [String: String] {
        switch kind {
        case .domain:
            return ["name": item.name, "ip": item.value]
        case .srvhost:
            let parts = item.extra.split { $0 == "," || $0 == "/" }.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            return ["srv": item.name, "target": item.value, "port": parts.element(at: 0), "class": parts.element(at: 1), "weight": parts.element(at: 2)]
        case .mxhost:
            return ["domain": item.name, "relay": item.value, "pref": item.extra]
        case .cname:
            return ["cname": item.name, "target": item.value]
        case .dnsrr:
            return ["rrname": item.name, "rrnumber": item.value, "hexdata": item.extra]
        }
    }
}
struct OverviewSectionRowsView: View {
    var section: OverviewSection

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            OverviewSectionTitle(section: section)
            ForEach(Array(section.rows.enumerated()), id: \.element.id) { index, row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
                if index < section.rows.count - 1 {
                    Divider()
                }
            }
            if !section.text.isEmpty {
                if !section.rows.isEmpty {
                    Divider()
                }
                Text(section.text)
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
        .padding(.vertical, 4)
    }
}

struct OverviewSectionTitle: View {
    @Environment(\.appLanguageID) private var language
    var section: OverviewSection
    var fallbackType: OverviewType?
    var tinted: Bool = true

    var body: some View {
        let symbol = section.symbol.isEmpty ? fallbackType?.symbol ?? "" : section.symbol
        let color = tinted
            ? (section.symbol.isEmpty ? fallbackType.map(overviewTypeColor) ?? overviewSectionColor(section.colorName) : overviewSectionColor(section.colorName))
            : Color.secondary

        if symbol.isEmpty {
            Text(verbatim: section.title.appLocalized(language))
                .font(.subheadline.weight(.semibold))
        } else {
            Label {
                Text(verbatim: section.title.appLocalized(language))
                    .font(.subheadline.weight(.semibold))
            } icon: {
                Image(systemName: symbol)
                    .foregroundStyle(color)
            }
        }
    }
}

struct OverviewTypeTitle: View {
    @Environment(\.appLanguageID) private var language
    var type: OverviewType
    var font: Font
    var tinted: Bool = true

    var body: some View {
        Label {
            Text(verbatim: type.title.appLocalized(language))
                .font(font)
        } icon: {
            Image(systemName: type.symbol)
                .foregroundStyle(tinted ? overviewTypeColor(type) : Color.secondary)
        }
    }
}

func overviewTypeColor(_ type: OverviewType) -> Color {
    switch type {
    case .systemInfo: return .blue
    case .networkStatus: return .teal
    case .networkTraffic: return .cyan
    case .wifiStatus: return .indigo
    case .dhcpLeases: return .green
    case .activeConnections: return .mint
    case .firewall: return .red
    case .routes: return .orange
    case .systemLog: return .gray
    case .kernelLog: return .brown
    case .processes: return .purple
    case .channelAnalysis: return .pink
    case .realtimeLoad: return .yellow
    }
}

func overviewSectionColor(_ name: String) -> Color {
    switch name {
    case "blue": return .blue
    case "teal": return .teal
    case "orange": return .orange
    case "red": return .red
    case "purple": return .purple
    case "green": return .green
    case "yellow": return .yellow
    case "pink": return .pink
    case "cyan": return .cyan
    case "brown": return .brown
    default: return .secondary
    }
}

struct DnsSvcbRecord {
    var priority: Int
    var target: String
    var params: [String]
}

func buildSvcbHex(priority: String, target: String, params: String) -> String {
    var bytes: [UInt8] = []
    let priorityValue = UInt16(priority.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 1
    bytes.append(UInt8((priorityValue >> 8) & 0xff))
    bytes.append(UInt8(priorityValue & 0xff))

    let trimmedTarget = target.trimmingCharacters(in: .whitespacesAndNewlines).ifBlank(".")
    bytes.append(contentsOf: dnsNameWireBytes(trimmedTarget))

    if priorityValue == 0 {
        return trimmedTarget == "." ? "" : bytes.hexString
    }

    var paramList: [(key: UInt16, name: String, value: [UInt8])] = []
    var seenKeys = Set<String>()
    var mandatoryKeys = Set<String>()
    var definedAlpn = Set<String>()
    var noDefaultAlpn = false

    for line in params.components(separatedBy: .newlines).map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) }).filter({ !$0.isEmpty }) {
        let parts = line.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
        let keyName = parts.first.map { String($0).trimmingCharacters(in: .whitespacesAndNewlines).trimmingQuotes.lowercased() } ?? ""
        let value = parts.count > 1 ? String(parts[1]).trimmingCharacters(in: .whitespacesAndNewlines).trimmingQuotes : ""
        guard let keyNumber = svcParamKeyNumber(keyName), !seenKeys.contains(keyName) else { return "" }
        guard keyNumber == 2 || !value.isEmpty else { return "" }

        seenKeys.insert(keyName)
        if keyNumber == 0 {
            mandatoryKeys = Set(value.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })
        }
        if keyNumber == 1 {
            definedAlpn = Set(value.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty })
        }
        if keyNumber == 2 {
            noDefaultAlpn = true
        }

        guard let encoded = encodeSvcParamValue(keyName, value: value) else { return "" }
        paramList.append((keyNumber, keyName, encoded))
    }

    guard !noDefaultAlpn || !definedAlpn.isEmpty else { return "" }
    for key in mandatoryKeys where !seenKeys.contains(key) {
        return ""
    }

    for param in paramList.sorted(by: { $0.key < $1.key }) {
        bytes.append(UInt8((param.key >> 8) & 0xff))
        bytes.append(UInt8(param.key & 0xff))
        let length = UInt16(param.value.count)
        bytes.append(UInt8((length >> 8) & 0xff))
        bytes.append(UInt8(length & 0xff))
        bytes.append(contentsOf: param.value)
    }

    return bytes.hexString
}

func parseSvcbHex(_ hex: String) -> DnsSvcbRecord? {
    let bytes = hex.hexBytes
    guard bytes.count >= 3 else { return nil }
    var offset = 0
    let priority = Int(bytes[offset]) << 8 | Int(bytes[offset + 1])
    offset += 2

    var labels: [String] = []
    while offset < bytes.count {
        let length = Int(bytes[offset])
        offset += 1
        if length == 0 { break }
        guard offset + length <= bytes.count else { return nil }
        let labelBytes = Array(bytes[offset..<(offset + length)])
        labels.append(String(bytes: labelBytes, encoding: .utf8) ?? "")
        offset += length
    }
    let target = labels.isEmpty ? "." : labels.joined(separator: ".") + "."

    var params: [String] = []
    while offset + 4 <= bytes.count {
        let key = UInt16(bytes[offset]) << 8 | UInt16(bytes[offset + 1])
        let length = Int(bytes[offset + 2]) << 8 | Int(bytes[offset + 3])
        offset += 4
        guard offset + length <= bytes.count else { break }
        let value = Array(bytes[offset..<(offset + length)])
        offset += length
        let keyName = svcParamKeyName(key)
        if keyName == "no-default-alpn", value.isEmpty {
            params.append(keyName)
        } else {
            params.append("\(keyName)=\(decodeSvcParamValue(keyName, bytes: value))")
        }
    }

    return DnsSvcbRecord(priority: priority, target: target, params: params)
}

func dnsNameWireBytes(_ name: String) -> [UInt8] {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed != "." else { return [0] }
    let withoutDot = trimmed.hasSuffix(".") ? String(trimmed.dropLast()) : trimmed
    var bytes: [UInt8] = []
    for label in withoutDot.split(separator: ".") {
        let labelBytes = Array(label.utf8)
        bytes.append(UInt8(min(labelBytes.count, 255)))
        bytes.append(contentsOf: labelBytes)
    }
    bytes.append(0)
    return bytes
}

func svcParamKeyNumber(_ name: String) -> UInt16? {
    switch name.lowercased() {
    case "mandatory": return 0
    case "alpn": return 1
    case "no-default-alpn": return 2
    case "port": return 3
    case "ipv4hint": return 4
    case "ech": return 5
    case "ipv6hint": return 6
    default:
        guard name.lowercased().hasPrefix("key"),
              let number = UInt16(name.dropFirst(3)) else {
            return nil
        }
        return number
    }
}

func svcParamKeyName(_ number: UInt16) -> String {
    switch number {
    case 0: "mandatory"
    case 1: "alpn"
    case 2: "no-default-alpn"
    case 3: "port"
    case 4: "ipv4hint"
    case 5: "ech"
    case 6: "ipv6hint"
    default: "key\(number)"
    }
}

func encodeSvcParamValue(_ key: String, value: String) -> [UInt8]? {
    switch key {
    case "mandatory":
        var seen = Set<String>()
        let numbers = value.split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .filter { seen.insert($0).inserted }
            .compactMap(svcParamKeyNumber)
            .filter { $0 != 0 }
            .sorted()
        return numbers.flatMap { [UInt8(($0 >> 8) & 0xff), UInt8($0 & 0xff)] }
    case "alpn":
        return value.split(separator: ",").flatMap { item -> [UInt8] in
            let bytes = Array(String(item).utf8)
            return [UInt8(bytes.count)] + bytes
        }
    case "no-default-alpn":
        return []
    case "port":
        guard let port = UInt16(value) else { return nil }
        return [UInt8((port >> 8) & 0xff), UInt8(port & 0xff)]
    case "ipv4hint":
        return value.split(separator: ",").flatMap { ip in
            ip.split(separator: ".").compactMap { UInt8($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
        }
    case "ipv6hint":
        return value.split(separator: ",").flatMap { ipv6AddressBytes(String($0).trimmingCharacters(in: .whitespacesAndNewlines)) ?? [] }
    case "ech":
        return Array(Data(base64Encoded: value) ?? Data())
    default:
        guard key.lowercased().hasPrefix("key") else { return nil }
        return Array(value.utf8)
    }
}

func decodeSvcParamValue(_ key: String, bytes: [UInt8]) -> String {
    switch key {
    case "mandatory":
        return stride(from: 0, to: bytes.count, by: 2).compactMap { index in
            guard index + 1 < bytes.count else { return nil }
            return svcParamKeyName(UInt16(bytes[index]) << 8 | UInt16(bytes[index + 1]))
        }.joined(separator: ",")
    case "alpn":
        var offset = 0
        var values: [String] = []
        while offset < bytes.count {
            let length = Int(bytes[offset])
            offset += 1
            guard offset + length <= bytes.count else { break }
            values.append(String(bytes: bytes[offset..<(offset + length)], encoding: .utf8) ?? "")
            offset += length
        }
        return values.joined(separator: ",")
    case "port":
        guard bytes.count >= 2 else { return "" }
        return String(UInt16(bytes[0]) << 8 | UInt16(bytes[1]))
    case "ipv4hint":
        return stride(from: 0, to: bytes.count, by: 4).compactMap { index in
            guard index + 3 < bytes.count else { return nil }
            return "\(bytes[index]).\(bytes[index + 1]).\(bytes[index + 2]).\(bytes[index + 3])"
        }.joined(separator: ",")
    case "ipv6hint":
        return stride(from: 0, to: bytes.count, by: 16).compactMap { index in
            guard index + 15 < bytes.count else { return nil }
            return stride(from: index, to: index + 16, by: 2)
                .map { String(format: "%x", UInt16(bytes[$0]) << 8 | UInt16(bytes[$0 + 1])) }
                .joined(separator: ":")
        }.joined(separator: ",")
    case "ech":
        return Data(bytes).base64EncodedString()
    default:
        return String(bytes: bytes, encoding: .utf8) ?? bytes.hexString
    }
}

func ipv6AddressBytes(_ address: String) -> [UInt8]? {
    var storage = in6_addr()
    let result = address.withCString { inet_pton(AF_INET6, $0, &storage) }
    guard result == 1 else { return nil }
    return withUnsafeBytes(of: storage) { Array($0) }
}

extension String {
    var trimmingQuotes: String {
        var result = self
        if result.hasPrefix("\""), result.hasSuffix("\""), result.count >= 2 {
            result.removeFirst()
            result.removeLast()
        }
        return result
    }

    var hexBytes: [UInt8] {
        let cleaned = removingHexSeparators
        var result: [UInt8] = []
        var index = cleaned.startIndex
        while cleaned.distance(from: index, to: cleaned.endIndex) >= 2 {
            let next = cleaned.index(index, offsetBy: 2)
            if let byte = UInt8(cleaned[index..<next], radix: 16) {
                result.append(byte)
            }
            index = next
        }
        return result
    }
}

extension Array where Element == UInt8 {
    var hexString: String {
        map { String(format: "%02x", $0) }.joined()
    }
}
