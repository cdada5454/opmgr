import Foundation
import SwiftUI
import UIKit

enum StatusRoutingFamily: String, CaseIterable, Identifiable {
    case ipv4 = "IPv4 Routing"
    case ipv6 = "IPv6 Routing"

    var id: String { rawValue }

    var prefix: String {
        switch self {
        case .ipv4: "IPv4"
        case .ipv6: "IPv6"
        }
    }
}

struct RoutingDetailItem: Identifiable {
    var id = UUID().uuidString
    var title: String
    var rows: [InfoRow]
}

struct OverviewScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    @State private var selectedPageID = "Overview"
    @State private var showingStatusMenu = true
    @State private var settingsSearchText = ""
    @State private var isSettingsSearchVisible = false
    @State private var selectedRoutingFamily: StatusRoutingFamily = .ipv4
    @State private var expandedFirewallChainIDs: Set<String> = []
    @FocusState private var settingsSearchFocused: Bool

    var body: some View {
        NavigationStack {
            content
            .navigationTitle((showingStatusMenu ? "Status" : selectedPageID).appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if showingStatusMenu {
                        Button {
                            refreshTopMenu()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundStyle(viewModel.autoRefresh ? Color.primary : Color.secondary)
                        }
                    } else {
                        Button {
                            showingStatusMenu = true
                            hideSettingsSearch()
                        } label: {
                            Label("返回", systemImage: "chevron.left")
                        }
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    if showingStatusMenu {
                        Button {
                            showSettingsSearch()
                        } label: {
                            Image(systemName: "magnifyingglass")
                        }
                    } else {
                        Button {
                            viewModel.refreshOverview()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 0.45)
                                .onEnded { _ in showSettingsSearch() }
                        )
                        .disabled(viewModel.loading || viewModel.devices.isEmpty)
                    }
                }
            }
            .task {
                refreshSelectedStatusPageIfNeeded()
            }
            .onChange(of: viewModel.appSearchTarget) {
                guard case .status(let pageID) = viewModel.appSearchTarget else { return }
                selectedPageID = pageID
                showingStatusMenu = false
                hideSettingsSearch()
                refreshSelectedStatusPage()
                viewModel.appSearchTarget = nil
            }
            .onAppear {
                guard case .status(let pageID) = viewModel.appSearchTarget else { return }
                selectedPageID = pageID
                showingStatusMenu = false
                hideSettingsSearch()
                refreshSelectedStatusPage()
                viewModel.appSearchTarget = nil
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        let pages = availablePages
        if showsDetailScroll(for: pages) {
            statusDetailScroll(pages: pages)
        } else {
            List {
                if isSettingsSearchVisible {
                    Section {
                        AppSettingsSearchControl(text: $settingsSearchText, focused: $settingsSearchFocused) {
                            hideSettingsSearch()
                        }
                    }
                }
                if viewModel.devices.isEmpty {
                    ContentUnavailableView {
                        Label("No Devices".appLocalized(language), systemImage: "router")
                    } description: {
                        Text(verbatim: "Add a router in System Administration.".appLocalized(language))
                    }
                } else {
                    if !viewModel.tags.isEmpty {
                        Section {
                            if !viewModel.tags.isEmpty {
                                Picker("Tag".appLocalized(language), selection: Binding(get: { viewModel.selectedTag ?? "" }, set: { viewModel.selectTag($0.isEmpty ? nil : $0) })) {
                                    Text(verbatim: "All".appLocalized(language)).tag("")
                                    ForEach(viewModel.tags, id: \.self) { tag in
                                        Text(tag).tag(tag)
                                    }
                                }
                            }
                        }
                    }

                    if pages.isEmpty {
                        ContentUnavailableView {
                            Label("LuCI Status Not Installed".appLocalized(language), systemImage: "rectangle.slash")
                        } description: {
                            Text(verbatim: "This router does not expose LuCI status menu entries.".appLocalized(language))
                        }
                    } else if isSettingsSearchVisible, !settingsSearchQuery.isEmpty {
                        AppSettingsSearchResultsSection(results: appSettingsSearchResults(viewModel: viewModel, query: settingsSearchQuery)) { result in
                            openAppSearchResult(result, viewModel: viewModel)
                            hideSettingsSearch()
                        }
                    } else if showingStatusMenu {
                        Section {
                            StatusPageMenu(pages: pages) { page in
                                selectedPageID = page.id
                                showingStatusMenu = false
                                refreshSelectedStatusPage()
                            }
                        }
                    } else if pages.contains(where: { $0.id == selectedPageID }) {
                        ForEach(devicesForStatusPage) { device in
                            Section {
                                LuCIOverviewDeviceView(device: device, selectedPageID: selectedPageID, showsCardTitle: false)
                            }
                        }
                    } else {
                        ContentUnavailableView {
                            Label("Not Installed".appLocalized(language), systemImage: "rectangle.slash")
                        } description: {
                            Text(verbatim: "This LuCI status page is not installed on this router.".appLocalized(language))
                        }
                    }
                }
            }
        }
    }

    private func showsDetailScroll(for pages: [StatusPageGroup]) -> Bool {
        !viewModel.devices.isEmpty
            && !showingStatusMenu
            && pages.contains(where: { $0.id == selectedPageID })
            && !(isSettingsSearchVisible && !settingsSearchQuery.isEmpty)
    }

    private func statusDetailScroll(pages: [StatusPageGroup]) -> some View {
        List {
            if isSettingsSearchVisible {
                Section {
                    AppSettingsSearchControl(text: $settingsSearchText, focused: $settingsSearchFocused) {
                        hideSettingsSearch()
                    }
                }
            }

            if !viewModel.tags.isEmpty {
                Section {
                    Picker("Tag".appLocalized(language), selection: Binding(get: { viewModel.selectedTag ?? "" }, set: { viewModel.selectTag($0.isEmpty ? nil : $0) })) {
                        Text(verbatim: "All".appLocalized(language)).tag("")
                        ForEach(viewModel.tags, id: \.self) { tag in
                            Text(tag).tag(tag)
                        }
                    }
                }
            }

            ForEach(devicesForStatusPage) { device in
                if let page = pages.first(where: { $0.id == selectedPageID }) {
                    let types = page.types.filter { viewModel.isOverviewTypeAvailable($0, for: device) }
                    ForEach(types, id: \.self) { type in
                        let showsPageDescription = type == types.first
                        if type == .firewall, let display = display(for: type, device: device), !display.sections.isEmpty {
                            ForEach(Array(display.sections.enumerated()), id: \.element.title) { sectionIndex, section in
                                Section {
                                    OverviewCardView(
                                        display: display.withSections([section]),
                                        type: type,
                                        device: device,
                                        showsTitle: false,
                                        showsSystemTitle: false,
                                        routingFamily: $selectedRoutingFamily,
                                        expandedFirewallChainIDs: $expandedFirewallChainIDs
                                    )
                            } header: {
                                if showsPageDescription && sectionIndex == 0, let description = statusPageDescription(page) {
                                    Text(verbatim: description.appLocalized(language))
                                }
                            }
                                .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                            }
                        } else if type == .realtimeLoad {
                            Section {
                                OverviewCardView(
                                    display: display(for: type, device: device),
                                    type: type,
                                    device: device,
                                    showsTitle: true,
                                    showsSystemTitle: false,
                                    routingFamily: $selectedRoutingFamily,
                                    expandedFirewallChainIDs: $expandedFirewallChainIDs
                                )
                            } header: {
                                if let description = statusPageDescription(page) {
                                    Text(verbatim: description.appLocalized(language))
                                }
                            }
                            .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                        } else {
                            Section {
                                OverviewCardView(
                                    display: display(for: type, device: device),
                                    type: type,
                                    device: device,
                                    showsTitle: type != .firewall,
                                    showsSystemTitle: false,
                                    routingFamily: $selectedRoutingFamily,
                                    expandedFirewallChainIDs: $expandedFirewallChainIDs
                                )
                            } header: {
                                if showsPageDescription, let description = statusPageDescription(page) {
                                    Text(verbatim: description.appLocalized(language))
                                }
                            }
                            .listRowInsets(EdgeInsets(top: type == .systemInfo ? 14 : 10, leading: type == .systemInfo ? 22 : 16, bottom: 10, trailing: 16))
                        }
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

    private var devicesForStatusPage: [Device] {
        viewModel.primaryVisibleDevice.map { [$0] } ?? []
    }

    private func refreshSelectedStatusPageIfNeeded() {
        guard !viewModel.devices.isEmpty else { return }
        if showingStatusMenu {
            if viewModel.overviews.isEmpty {
                viewModel.refreshOverview()
            }
        } else {
            refreshSelectedStatusPage()
        }
    }

    private func refreshSelectedStatusPage() {
        guard let device = viewModel.primaryVisibleDevice else { return }
        viewModel.refreshOverview(for: device)
    }

    private func display(for type: OverviewType, device: Device) -> OverviewDisplay? {
        viewModel.overviews["\(device.guid):\(type.rawValue)"]
    }

    private func statusPageDescription(_ page: StatusPageGroup) -> String? {
        let description = page.description.trimmingCharacters(in: .whitespacesAndNewlines)
        return description.isEmpty ? nil : description
    }

    private var availablePages: [StatusPageGroup] {
        let pageIDs = Set(viewModel.visibleDevices.flatMap { device in
            statusPageGroups().compactMap { page -> String? in
                let types = page.types.filter { viewModel.isOverviewTypeAvailable($0, for: device) }
                return types.isEmpty ? nil : page.id
            }
        })
        let ordered = statusPageGroups().filter { pageIDs.contains($0.id) }
        if !ordered.contains(where: { $0.id == selectedPageID }), let first = ordered.first {
            Task { @MainActor in selectedPageID = first.id }
        }
        return ordered
    }
}

struct StatusPageMenu: View {
    @Environment(\.appLanguageID) private var language
    var pages: [StatusPageGroup]
    var onSelect: (StatusPageGroup) -> Void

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

struct LuCIOverviewDeviceView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var selectedPageID: String
    var showsCardTitle: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            let pages = availablePages
            if pages.isEmpty {
                ContentUnavailableView(
                    "LuCI Status Not Installed".appLocalized(language),
                    systemImage: "rectangle.slash",
                    description: Text(verbatim: "This router does not expose LuCI status menu entries.".appLocalized(language))
                )
            } else if let page = pages.first(where: { $0.id == selectedPageID }) {
                ForEach(Array(page.types.enumerated()), id: \.element) { index, type in
                    OverviewCardView(display: display(for: type), type: type, device: device, showsTitle: showsCardTitle)
                    if index < page.types.count - 1 {
                        Divider()
                    }
                }
            } else {
                ContentUnavailableView(
                    "Not Installed".appLocalized(language),
                    systemImage: "rectangle.slash",
                    description: Text(verbatim: "This LuCI status page is not installed on this router.".appLocalized(language))
                )
            }
        }
        .padding(.top, selectedPageID == "Overview" ? 0 : 4)
        .padding(.bottom, 4)
        .task {
            viewModel.ensureDeviceCapabilities(device)
        }
    }

    private var availablePages: [StatusPageGroup] {
        statusPageGroups().compactMap { page in
            let types = page.types.filter { viewModel.isOverviewTypeAvailable($0, for: device) }
            guard !types.isEmpty else { return nil }
            return StatusPageGroup(title: page.title, symbol: page.symbol, types: types)
        }
    }

    private func display(for type: OverviewType) -> OverviewDisplay? {
        viewModel.overviews["\(device.guid):\(type.rawValue)"]
    }
}

func statusPageGroups() -> [StatusPageGroup] {
    [
        StatusPageGroup(title: "Overview", symbol: "rectangle.grid.2x2", types: [.systemInfo, .networkStatus, .dhcpLeases, .wifiStatus]),
        StatusPageGroup(title: "Routing", symbol: "point.topleft.down.curvedto.point.bottomright.up", types: [.routes]),
        StatusPageGroup(title: "Firewall", symbol: "flame", types: [.firewall]),
        StatusPageGroup(title: "System Log", symbol: "doc.text", types: [.systemLog, .kernelLog]),
        StatusPageGroup(title: "Processes", symbol: "cpu", types: [.processes]),
        StatusPageGroup(title: "Realtime Graphs", symbol: "gauge.with.dots.needle.67percent", types: [.realtimeLoad, .networkTraffic, .wifiStatus, .activeConnections, .channelAnalysis])
    ]
}

struct StatusPageGroup: Identifiable {
    var id: String { title }
    var title: String
    var symbol: String
    var types: [OverviewType]

    var description: String {
        switch title {
        case "Overview": "System, network, DHCP leases and wireless status at a glance."
        case "Routing": "IPv4 and IPv6 routes, rules and neighbor entries."
        case "Firewall": "Active firewall rules and packet filtering status."
        case "System Log": "System and kernel logs with filtering and paging."
        case "Processes": "Running processes with signal controls."
        case "Realtime Graphs": "Live load, traffic, wireless and connection views."
        default: title
        }
    }

    var iconColor: Color {
        switch title {
        case "Overview": .blue
        case "Routing": .green
        case "Firewall": .red
        case "System Log": .brown
        case "Processes": .purple
        case "Realtime Graphs": .cyan
        default: .accentColor
        }
    }
}

struct OverviewSummaryBlock: View {
    @Environment(\.appLanguageID) private var language
    var display: OverviewDisplay?
    var fallbackDeviceName: String
    var type: OverviewType

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                OverviewTypeTitle(type: type, font: .subheadline.weight(.semibold))
                Spacer()
                Text(verbatim: (display?.status.message ?? "Not loaded").appLocalized(language))
                    .font(.caption)
                    .foregroundStyle(display?.status == .ok ? Color.secondary : Color.red)
            }

            if let display, !display.sections.isEmpty {
                ForEach(display.sections.prefix(type == .systemInfo ? 3 : 1)) { section in
                    OverviewSectionRowsView(section: section)
                }
            } else {
                Text(verbatim: (display?.text ?? "Tap refresh to load this overview.").appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
        }
    }
}

private extension OverviewDisplay {
    func withSections(_ sections: [OverviewSection]) -> OverviewDisplay {
        var copy = self
        copy.sections = sections
        return copy
    }
}

private extension View {
    @ViewBuilder
    func overviewInfoLongPress(enabled: Bool, perform action: @escaping () -> Void) -> some View {
        if enabled {
            self.simultaneousGesture(
                LongPressGesture(minimumDuration: 0.55)
                    .onEnded { _ in action() }
            )
        } else {
            self
        }
    }
}

struct OverviewCardView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var display: OverviewDisplay?
    var type: OverviewType
    var device: Device?
    var showsTitle: Bool = true
    var showsSystemTitle: Bool = false
    @Binding var routingFamily: StatusRoutingFamily
    @Binding var expandedFirewallChainIDs: Set<String>
    @State private var cardInfo: CardInfo?
    @State private var routingDetail: RoutingDetailItem?

    init(
        display: OverviewDisplay?,
        type: OverviewType,
        device: Device?,
        showsTitle: Bool = true,
        showsSystemTitle: Bool = false,
        routingFamily: Binding<StatusRoutingFamily> = .constant(.ipv4),
        expandedFirewallChainIDs: Binding<Set<String>> = .constant([])
    ) {
        self.display = display
        self.type = type
        self.device = device
        self.showsTitle = showsTitle
        self.showsSystemTitle = showsSystemTitle
        self._routingFamily = routingFamily
        self._expandedFirewallChainIDs = expandedFirewallChainIDs
    }

    var body: some View {
        VStack(alignment: .leading, spacing: type == .systemInfo ? 8 : 8) {
            if showsTitle && (type != .systemInfo || showsSystemTitle) {
                HStack {
                    OverviewTypeTitle(type: type, font: .headline)
                    Spacer()
                    if type == .routes {
                        Picker("Routing section".appLocalized(language), selection: $routingFamily) {
                            ForEach(StatusRoutingFamily.allCases) { family in
                                Text(family.rawValue).tag(family)
                            }
                        }
                        .pickerStyle(.menu)
                        .font(.caption)
                    } else {
                        Text(verbatim: (display?.status.message ?? "Not loaded").appLocalized(language))
                            .font(.caption)
                            .foregroundStyle(display?.status == .ok ? Color.secondary : Color.red)
                    }
                }
                Divider()
            }

            if type == .realtimeLoad, let device {
                RealtimeGraphsPanel(device: device)
            } else if let display, !display.sections.isEmpty {
                let sections = displaySections(display.sections)
                ForEach(Array(sections.enumerated()), id: \.offset) { index, section in
                    if (type == .systemLog || type == .kernelLog), !section.text.isEmpty {
                        LogDisclosureSection(section: section, kind: type == .kernelLog ? .kernel : .system)
                    } else {
                        overviewSectionBody(section)
                    }
                    if type != .firewall && index < sections.count - 1 {
                        Divider()
                    }
                }
            } else {
                Text(verbatim: (display?.text ?? "Tap refresh to load this overview.").appLocalized(language))
                    .font(.system(.footnote, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
        }
        .padding(.top, type == .systemInfo || type == .realtimeLoad ? 0 : 4)
        .padding(.bottom, 4)
        .contentShape(Rectangle())
        .overviewInfoLongPress(enabled: type != .firewall) {
            InfoCardTapSuppression.mark()
            cardInfo = CardInfo(title: type.title, message: overviewTypeDescription(type))
        }
        .alert(item: $cardInfo) { info in
            Alert(
                title: Text(verbatim: info.title.appLocalized(language)),
                message: Text(verbatim: info.message.appLocalized(language)),
                dismissButton: .default(Text(verbatim: "OK".appLocalized(language)))
            )
        }
        .sheet(item: $routingDetail) { detail in
            RoutingDetailSheet(item: detail)
                .presentationDetents([.medium, .large])
        }
    }

    @ViewBuilder
    private func overviewSectionBody(_ section: OverviewSection) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsSectionTitle(section) {
                OverviewSectionTitle(section: section, fallbackType: sectionTitleFallbackType(for: section))
                if hasSectionContent(section) {
                    Divider()
                }
            }
            if type == .processes, let device {
                ProcessStatusTable(device: device, rows: section.rows)
            } else if !displayRows(for: section).isEmpty {
                let rows = displayRows(for: section)
                if type == .firewall {
                    FirewallStatusRows(rows: rows, chainNamespace: section.title, expandedChainIDs: $expandedFirewallChainIDs) { row in
                        routingDetail = firewallRuleDetailItem(for: row)
                    } onChainLongPress: { chain in
                        cardInfo = CardInfo(title: "Firewall Chain", message: chain.value)
                    }
                    .padding(.top, showsSectionTitle(section) ? 8 : 0)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(rows.enumerated()), id: \.element.id) { rowIndex, row in
                            if isRoutingDrilldownSection(section) {
                                RoutingDrilldownRow(row: row, section: section) {
                                    routingDetail = routingDetailItem(for: row, section: section)
                                }
                                .padding(.vertical, rows.count > 1 ? 3 : 0)
                            } else {
                                AppLabeledContent(row.label, value: row.value)
                                    .padding(.vertical, rows.count > 1 ? 3 : 0)
                            }
                            if rowIndex < rows.count - 1 {
                                Divider()
                            }
                        }
                    }
                    .padding(.leading, nestedRowsLeadingPadding(for: section))
                    .overlay(alignment: .leading) {
                        if showsNestedRowsGuide(for: section) {
                            Rectangle()
                                .fill(Color.secondary.opacity(0.18))
                                .frame(width: 2)
                        }
                    }
                }
            }
            if !section.text.isEmpty {
                Text(section.text)
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
    }

    private func sectionTitleFallbackType(for section: OverviewSection) -> OverviewType? {
        if type == .networkStatus || type == .dhcpLeases || type == .routes || type == .firewall {
            return nil
        }
        return type
    }

    private func showsSectionTitle(_ section: OverviewSection) -> Bool {
        !(type == .networkStatus && section.title == "Network")
            && !(type == .processes && section.title == "Processes")
    }

    private func hasSectionContent(_ section: OverviewSection) -> Bool {
        !displayRows(for: section).isEmpty || !section.text.isEmpty
    }

    private func nestedRowsLeadingPadding(for section: OverviewSection) -> CGFloat {
        showsNestedRowsGuide(for: section) ? 12 : 0
    }

    private func showsNestedRowsGuide(for section: OverviewSection) -> Bool {
        (type == .networkStatus && section.title != "Network") || type == .dhcpLeases || type == .routes
    }

    private func isRoutingDrilldownSection(_ section: OverviewSection) -> Bool {
        type == .routes && (section.title.contains("Routes") || section.title.contains("Rules"))
    }

    private func displaySections(_ sections: [OverviewSection]) -> [OverviewSection] {
        guard type == .routes else {
            return sections
        }
        return sections.filter { $0.title.contains(routingFamily.prefix) }
    }

    private func displayRows(for section: OverviewSection) -> [InfoRow] {
        guard type == .systemInfo, section.title == "Port status" else {
            return section.rows
        }
        return section.rows.map { row in
            let parts = row.value.components(separatedBy: " / ")
                .filter { $0.hasPrefix("RX ") || $0.hasPrefix("TX ") }
            return InfoRow(label: row.label, value: parts.joined(separator: "\n").ifBlank("-"))
        }
    }

    private func routingDetailItem(for row: InfoRow, section: OverviewSection) -> RoutingDetailItem {
        if section.title.contains("Routes") {
            return RoutingDetailItem(
                title: row.label,
                rows: [
                    InfoRow(label: "Device", value: routingField("Device", in: row.value)),
                    InfoRow(label: "Target", value: row.label),
                    InfoRow(label: "Gateway", value: routingField("Gateway", in: row.value)),
                    InfoRow(label: "Source", value: routingField("Source", in: row.value)),
                    InfoRow(label: "Metric", value: routingField("Metric", in: row.value)),
                    InfoRow(label: "Table", value: routingField("Table", in: row.value)),
                    InfoRow(label: "Protocol", value: routingField("Protocol", in: row.value))
                ]
            )
        }

        return RoutingDetailItem(
            title: row.label,
            rows: routingRuleRows(priority: row.label, rule: row.value)
        )
    }

    private func routingField(_ field: String, in value: String) -> String {
        let prefix = "\(field) "
        return value
            .components(separatedBy: " / ")
            .first { $0.hasPrefix(prefix) }
            .map { String($0.dropFirst(prefix.count)).ifBlank("-") } ?? "-"
    }

    private func routingRuleRows(priority: String, rule: String) -> [InfoRow] {
        let tokens = rule.split { $0 == " " || $0 == "\t" }.map(String.init)
        return [
            InfoRow(label: "Rule", value: rule),
            InfoRow(label: "Priority", value: priority),
            InfoRow(label: "Ingress", value: routingRuleTokenValue("iif", tokens: tokens)),
            InfoRow(label: "Source", value: routingRuleAddressValue("from", tokens: tokens)),
            InfoRow(label: "Src Port", value: routingRuleTokenValue("sport", tokens: tokens)),
            InfoRow(label: "Action", value: routingRuleAction(tokens: tokens)),
            InfoRow(label: "IP Protocol", value: routingRuleTokenValue("ipproto", tokens: tokens)),
            InfoRow(label: "Egress", value: routingRuleTokenValue("oif", tokens: tokens)),
            InfoRow(label: "Destination", value: routingRuleAddressValue("to", tokens: tokens)),
            InfoRow(label: "Dest Port", value: routingRuleTokenValue("dport", tokens: tokens)),
            InfoRow(label: "Table", value: routingRuleTokenValue("lookup", tokens: tokens).ifBlank(routingRuleTokenValue("table", tokens: tokens)))
        ].map { row in
            InfoRow(label: row.label, value: row.value.ifBlank("-"))
        }
    }

    private func routingRuleAddressValue(_ key: String, tokens: [String]) -> String {
        let value = routingRuleTokenValue(key, tokens: tokens)
        return value == "all" ? "any" : value
    }

    private func routingRuleAction(tokens: [String]) -> String {
        for action in ["lookup", "table", "goto", "nat", "blackhole", "prohibit", "unreachable", "throw"] {
            if tokens.contains(action) {
                return action == "table" ? "lookup" : action
            }
        }
        return ""
    }

    private func routingRuleTokenValue(_ key: String, tokens: [String]) -> String {
        guard let index = tokens.firstIndex(of: key), tokens.indices.contains(index + 1) else { return "" }
        return tokens[index + 1]
    }

    private func firewallRuleDetailItem(for row: InfoRow) -> RoutingDetailItem {
        RoutingDetailItem(
            title: "Rule",
            rows: [
                InfoRow(label: "Rule matches", value: firewallRuleField("Rule matches", in: row.value)),
                InfoRow(label: "Rule actions", value: firewallRuleField("Rule actions", in: row.value))
            ]
        )
    }

    private func firewallRuleField(_ field: String, in value: String) -> String {
        let prefix = "\(field): "
        return value
            .components(separatedBy: .newlines)
            .first { $0.hasPrefix(prefix) }
            .map { String($0.dropFirst(prefix.count)).ifBlank("-") } ?? "-"
    }
}

struct RoutingDrilldownRow: View {
    var row: InfoRow
    var section: OverviewSection
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Text(row.label)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.up.forward")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct FirewallStatusRows: View {
    var rows: [InfoRow]
    var chainNamespace: String
    @Binding var expandedChainIDs: Set<String>
    var onRuleTap: (InfoRow) -> Void
    var onChainLongPress: (InfoRow) -> Void
    @State private var expandedContentHeights: [String: CGFloat] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(firewallGroups) { group in
                if let chain = group.chain {
                    firewallChainGroup(chain: chain, rows: group.rows)
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(group.rows) { row in
                            firewallStandaloneRow(row)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func firewallChainGroup(chain: InfoRow, rows: [InfoRow]) -> some View {
        let chainID = firewallChainID(chain)
        let isExpanded = expandedChainIDs.contains(chainID)

        VStack(alignment: .leading, spacing: 0) {
            Button {
                guard !InfoCardTapSuppression.shouldSuppressTap() else { return }
                if !rows.isEmpty {
                    toggleChain(chainID)
                }
            } label: {
                HStack(spacing: 8) {
                    Label {
                        Text(chain.value)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    } icon: {
                        Image(systemName: "flame")
                            .foregroundStyle(Color.red)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if !rows.isEmpty {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                            .fixedSize()
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .highPriorityGesture(
                LongPressGesture(minimumDuration: 0.55)
                    .onEnded { _ in
                        InfoCardTapSuppression.mark()
                        onChainLongPress(chain)
                    }
            )

            if !rows.isEmpty {
                firewallExpandedRows(rows)
                    .padding(.top, 8)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(
                        GeometryReader { proxy in
                            Color.clear
                                .preference(key: FirewallExpandedContentHeightKey.self, value: [chainID: proxy.size.height])
                        }
                    )
                    .frame(height: isExpanded ? expandedContentHeights[chainID] : 0, alignment: .top)
                    .clipped()
                    .animation(isExpanded ? .easeOut(duration: 0.2) : nil, value: isExpanded)
            }
        }
        .padding(.vertical, 4)
        .onPreferenceChange(FirewallExpandedContentHeightKey.self) { heights in
            expandedContentHeights.merge(heights) { _, new in new }
        }
    }

    private func firewallExpandedRows(_ rows: [InfoRow]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                firewallNestedRow {
                    firewallRow(row)
                }
                if index < rows.count - 1 {
                    Divider()
                        .padding(.leading, 12)
                }
            }
        }
    }

    @ViewBuilder
    private func firewallStandaloneRow(_ row: InfoRow) -> some View {
        if row.label == "__firewall_chain__" {
            firewallChainGroup(chain: row, rows: [])
        } else {
            firewallRow(row)
                .padding(.vertical, 7)
                .padding(.horizontal, 10)
                .background(Color.secondary.opacity(0.035), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    @ViewBuilder
    private func firewallRow(_ row: InfoRow) -> some View {
        switch row.label {
        case "__firewall_chain__":
            Text(row.value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        case "__firewall_meta__":
            Text(row.value)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        case "__firewall_rule__":
            Button {
                onRuleTap(row)
            } label: {
                HStack(spacing: 8) {
                    Text(firewallRuleMatches(row.value))
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.up.forward")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        case "__firewall_empty__":
            Text(row.value)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        default:
            AppLabeledContent(row.label, value: row.value)
                .font(.footnote)
        }
    }

    private func firewallNestedRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(.vertical, 6)
            .padding(.leading, 12)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(Color.secondary.opacity(0.18))
                    .frame(width: 2)
            }
    }

    private var firewallGroups: [FirewallRowGroup] {
        var groups: [FirewallRowGroup] = []
        var currentChain: InfoRow?
        var currentRows: [InfoRow] = []

        func flush() {
            guard currentChain != nil || !currentRows.isEmpty else { return }
            groups.append(FirewallRowGroup(chain: currentChain, rows: currentRows))
            currentChain = nil
            currentRows = []
        }

        for row in rows {
            if row.label == "__firewall_chain__" {
                flush()
                currentChain = row
            } else {
                currentRows.append(row)
            }
        }
        flush()

        return groups
    }

    private func firewallChainID(_ chain: InfoRow) -> String {
        "\(chainNamespace)|\(chain.value)"
    }

    private func toggleChain(_ id: String) {
        if expandedChainIDs.contains(id) {
            expandedChainIDs.remove(id)
        } else {
            expandedChainIDs.insert(id)
        }
    }

    private func firewallRuleMatches(_ value: String) -> String {
        let prefix = "Rule matches: "
        return value
            .components(separatedBy: .newlines)
            .first { $0.hasPrefix(prefix) }
            .map { String($0.dropFirst(prefix.count)).ifBlank("-") } ?? "-"
    }
}

struct FirewallRowGroup: Identifiable {
    var id: String { chain?.id ?? rows.first?.id ?? UUID().uuidString }
    var chain: InfoRow?
    var rows: [InfoRow]
}

private struct FirewallExpandedContentHeightKey: PreferenceKey {
    static var defaultValue: [String: CGFloat] = [:]

    static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
        value.merge(nextValue()) { _, new in new }
    }
}

struct RoutingDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    var item: RoutingDetailItem

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(item.rows) { row in
                        AppLabeledContent(row.label, value: row.value)
                    }
                }
            }
            .navigationTitle(item.title.appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done".appLocalized(language)) {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct RealtimeGraphsPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device

    private var state: RealtimeGraphState {
        viewModel.realtimeGraphStates[device.guid] ?? RealtimeGraphState(message: "Loading realtime graph data...")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if state.graphs.isEmpty {
                Text(verbatim: state.message.ifBlank("No realtime graph data available.").appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(state.graphs.enumerated()), id: \.element.id) { index, graph in
                    RealtimeGraphCard(graph: graph)
                    if index < state.graphs.count - 1 {
                        Divider()
                    }
                }
            }

            if let updatedAt = state.updatedAt {
                Text(verbatim: String(format: "Updated %@".appLocalized(language), updatedAt.formatted(date: .omitted, time: .standard)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .task(id: device.guid) {
            while !Task.isCancelled {
                viewModel.refreshRealtimeGraphs(device)
                try? await Task.sleep(for: .seconds(3))
            }
        }
    }
}

struct RealtimeGraphCard: View {
    @Environment(\.appLanguageID) private var language
    var graph: RealtimeGraph

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: localizedRealtimeGraphTitle(graph.title, language: language))
                .font(.subheadline.weight(.semibold))
            Text(verbatim: localizedRealtimeGraphDescription(graph.description, language: language))
                .font(.caption)
                .foregroundStyle(.secondary)
            RealtimeLineChart(series: graph.series)
                .frame(height: 170)
            if graph.usesStackedRealtimeLegend {
                RealtimeStackedLegend(graph: graph)
            } else {
                RealtimeLegend(series: graph.series)
            }
        }
        .padding(.vertical, 4)
    }
}

func localizedRealtimeGraphTitle(_ title: String, language: String) -> String {
    if title.hasPrefix("Bandwidth ") {
        return String(format: "Bandwidth %@".appLocalized(language), String(title.dropFirst("Bandwidth ".count)))
    }
    if title.hasPrefix("Wireless Signal ") {
        return String(format: "Wireless Signal %@".appLocalized(language), String(title.dropFirst("Wireless Signal ".count)))
    }
    if title.hasPrefix("Wireless Rate ") {
        return String(format: "Wireless Rate %@".appLocalized(language), String(title.dropFirst("Wireless Rate ".count)))
    }
    return title.appLocalized(language)
}

func localizedRealtimeGraphDescription(_ description: String, language: String) -> String {
    if description.hasPrefix("Realtime RX/TX throughput for "),
       description.hasSuffix(", matching LuCI's interface graph counters.") {
        let start = description.index(description.startIndex, offsetBy: "Realtime RX/TX throughput for ".count)
        let end = description.index(description.endIndex, offsetBy: -", matching LuCI's interface graph counters.".count)
        return String(
            format: "Realtime RX/TX throughput for %@, matching LuCI's interface graph counters.".appLocalized(language),
            String(description[start..<end])
        )
    }
    if description.hasPrefix("Realtime signal and noise levels for "),
       description.hasSuffix(".") {
        let start = description.index(description.startIndex, offsetBy: "Realtime signal and noise levels for ".count)
        let end = description.index(before: description.endIndex)
        return String(format: "Realtime signal and noise levels for %@.".appLocalized(language), String(description[start..<end]))
    }
    if description.hasPrefix("Realtime wireless bitrate for "),
       description.hasSuffix(".") {
        let start = description.index(description.startIndex, offsetBy: "Realtime wireless bitrate for ".count)
        let end = description.index(before: description.endIndex)
        return String(format: "Realtime wireless bitrate for %@.".appLocalized(language), String(description[start..<end]))
    }
    return description.appLocalized(language)
}

extension RealtimeGraph {
    var usesStackedRealtimeLegend: Bool {
        id == "load" || id.hasPrefix("bandwidth:") || id == "connections"
    }
}

struct RealtimeLineChart: View {
    var series: [RealtimeSeries]

    var body: some View {
        Canvas { context, size in
            guard size.width > 0, size.height > 0 else { return }
            let insets = EdgeInsets(top: 12, leading: 8, bottom: 18, trailing: 8)
            let rect = CGRect(
                x: insets.leading,
                y: insets.top,
                width: max(size.width - insets.leading - insets.trailing, 1),
                height: max(size.height - insets.top - insets.bottom, 1)
            )
            let allValues = series.flatMap(\.values)
            let maxValue = max(allValues.max() ?? 1, 1)
            let minValue = min(allValues.min() ?? 0, 0)
            let span = max(maxValue - minValue, 1)

            var grid = Path()
            for i in 0...4 {
                let y = rect.minY + rect.height * CGFloat(i) / 4
                grid.move(to: CGPoint(x: rect.minX, y: y))
                grid.addLine(to: CGPoint(x: rect.maxX, y: y))
            }
            context.stroke(grid, with: .color(.secondary.opacity(0.22)), lineWidth: 0.5)

            for item in series {
                guard item.values.count > 1 else { continue }
                var path = Path()
                let denominator = CGFloat(max(item.values.count - 1, 1))
                for (index, value) in item.values.enumerated() {
                    let x = rect.minX + rect.width * CGFloat(index) / denominator
                    let normalized = (value - minValue) / span
                    let y = rect.maxY - rect.height * CGFloat(normalized)
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                context.stroke(path, with: .color(realtimeColor(item.colorName)), lineWidth: 2)
            }

            let maxText = Text(formatRealtimeValue(maxValue, unit: series.first?.unit ?? ""))
                .font(.caption2)
                .foregroundStyle(.secondary)
            context.draw(maxText, at: CGPoint(x: rect.minX, y: rect.minY), anchor: .topLeading)
        }
        .background(.secondary.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

struct RealtimeLegend: View {
    var series: [RealtimeSeries]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RealtimeLegendHeader(labelWidth: 88)
            ForEach(series) { item in
                RealtimeLegendRow(item: item, label: item.label, labelWidth: 88)
            }
        }
    }
}

struct RealtimeStackedLegend: View {
    var graph: RealtimeGraph

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RealtimeLegendHeader(labelWidth: 54)
            ForEach(graph.series) { item in
                RealtimeLegendRow(item: item, label: shortLabel(for: item.label), labelWidth: 54)
            }
        }
    }

    private func shortLabel(for label: String) -> String {
        switch graph.id {
        case "load":
            if label.hasPrefix("1 ") { return "1min" }
            if label.hasPrefix("5 ") { return "5min" }
            if label.hasPrefix("15 ") { return "15min" }
            return label
        case "connections":
            return label
        default:
            if graph.id.hasPrefix("bandwidth:") {
                if label == "Inbound" { return "In" }
                if label == "Outbound" { return "Out" }
            }
            return label
        }
    }
}

struct RealtimeLegendHeader: View {
    var labelWidth: CGFloat

    var body: some View {
        HStack(spacing: 8) {
            Text("")
                .frame(width: labelWidth, alignment: .leading)
            RealtimeLegendMetricLabel("Current")
            RealtimeLegendMetricLabel("Average")
            RealtimeLegendMetricLabel("Peak")
        }
    }
}

struct RealtimeLegendRow: View {
    @Environment(\.appLanguageID) private var language
    var item: RealtimeSeries
    var label: String
    var labelWidth: CGFloat

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Circle()
                    .fill(realtimeColor(item.colorName))
                    .frame(width: 8, height: 8)
                Text(verbatim: label.appLocalized(language))
                    .font(.caption)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(width: labelWidth, alignment: .leading)

            RealtimeLegendMetricValue(formatRealtimeValue(item.currentValue, unit: item.unit))
            RealtimeLegendMetricValue(formatRealtimeValue(item.averageValue, unit: item.unit))
            RealtimeLegendMetricValue(formatRealtimeValue(item.peakValue, unit: item.unit))
        }
    }
}

struct RealtimeLegendMetricLabel: View {
    @Environment(\.appLanguageID) private var language
    var text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(verbatim: text.appLocalized(language))
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(minWidth: 58, maxWidth: .infinity, alignment: .trailing)
    }
}

struct RealtimeLegendMetricValue: View {
    var text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .frame(minWidth: 58, maxWidth: .infinity, alignment: .trailing)
    }
}

extension RealtimeSeries {
    var currentValue: Double {
        values.last ?? 0
    }

    var averageValue: Double {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Double(values.count)
    }

    var peakValue: Double {
        if unit == "dBm" {
            return values.max() ?? 0
        }
        return values.map { abs($0) }.max() ?? 0
    }
}

func overviewTypeDescription(_ type: OverviewType) -> String {
    switch type {
    case .systemInfo:
        "System information, firmware version, uptime, memory, storage and port status."
    case .networkStatus:
        "Network interfaces, connected devices, addressing, routing status and conntrack usage."
    case .networkTraffic:
        "Realtime RX/TX traffic counters and throughput for available network interfaces."
    case .wifiStatus:
        "Wireless radios, SSIDs, clients, signal information and wireless runtime status."
    case .dhcpLeases:
        "Current DHCP and DHCPv6 leases reported by LuCI."
    case .activeConnections:
        "Active conntrack entries and realtime connection counts."
    case .firewall:
        "Firewall configuration and live packet filtering rules."
    case .routes:
        "IPv4 and IPv6 routes, routing rules and neighbor tables."
    case .systemLog:
        "System log entries with filtering and paging."
    case .kernelLog:
        "Kernel log entries with severity parsing and filtering."
    case .processes:
        "Running processes with PID, owner, CPU/memory details and signal controls."
    case .channelAnalysis:
        "Wireless channel scan data used to inspect nearby networks and channel overlap."
    case .realtimeLoad:
        "Realtime LuCI graphs for system load, bandwidth, wireless signal/rate and connections."
    }
}

func realtimeColor(_ name: String) -> Color {
    switch name {
    case "red": .red
    case "orange": .orange
    case "yellow": .yellow
    case "green": .green
    case "blue": .blue
    case "purple": .purple
    case "pink": .pink
    case "cyan": .cyan
    case "teal": .teal
    case "brown": .brown
    default: .accentColor
    }
}

func formatRealtimeValue(_ value: Double, unit: String) -> String {
    if unit == "B/s" {
        let units = ["B/s", "KB/s", "MB/s", "GB/s"]
        var amount = max(value, 0)
        var index = 0
        while amount >= 1024, index < units.count - 1 {
            amount /= 1024
            index += 1
        }
        return index == 0 ? "\(Int(amount)) \(units[index])" : "\(String(format: "%.1f", amount)) \(units[index])"
    }
    if unit == "Mbit/s" {
        return "\(String(format: "%.1f", value)) \(unit)"
    }
    if unit == "dBm" {
        return "\(Int(value.rounded())) \(unit)"
    }
    if unit.isEmpty {
        return value >= 10 ? String(format: "%.0f", value) : String(format: "%.2f", value)
    }
    return "\(String(format: "%.2f", value)) \(unit)"
}

struct LogDisclosureSection: View {
    var section: OverviewSection
    var kind: LuCILogKind

    var body: some View {
        NavigationLink {
            LuCILogDetailPage(section: section, kind: kind)
        } label: {
            HStack(spacing: 10) {
                OverviewSectionTitle(section: section)
                Spacer()
                Text("\(LuCILogEntry.entries(from: section.text, kind: kind).count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
    }
}

struct LuCILogDetailPage: View {
    @Environment(\.appLanguageID) private var language
    var section: OverviewSection
    var kind: LuCILogKind
    private let pageSize = 150
    @State private var filters = LuCILogFilterState()
    @State private var draftFilters = LuCILogFilterState()
    @State private var showingFilters = false
    @State private var page = 0

    private var allEntries: [LuCILogEntry] {
        LuCILogEntry.entries(from: section.text, kind: kind)
    }

    private var sourceEntries: [LuCILogEntry] {
        let limit = Int(filters.maxRows.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 1000
        guard kind == .system, limit > 0 else { return allEntries }
        return Array(allEntries.suffix(limit))
    }

    private var filteredEntries: [LuCILogEntry] {
        filteredLogEntries(sourceEntries, kind: kind, filters: filters)
    }

    private var pageCount: Int {
        max(Int(ceil(Double(filteredEntries.count) / Double(pageSize))), 1)
    }

    private var pageEntries: [LuCILogEntry] {
        let clampedPage = min(max(page, 0), pageCount - 1)
        let start = clampedPage * pageSize
        return Array(filteredEntries.dropFirst(start).prefix(pageSize))
    }

    var body: some View {
        LuCILogTextView(entries: pageEntries)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(.container, edges: [.top, .bottom])
            .navigationTitle(section.title.appLocalized(language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    logSettingsMenu
                }
            }
            .sheet(isPresented: $showingFilters) {
                NavigationStack {
                    LuCILogFilterEditor(kind: kind, filters: $draftFilters)
                        .navigationTitle("Filter".appLocalized(language))
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel".appLocalized(language)) {
                                    showingFilters = false
                                }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save".appLocalized(language)) {
                                    filters = draftFilters
                                    showingFilters = false
                                }
                            }
                        }
                }
            }
            .onChange(of: section.text) {
                page = max(pageCount - 1, 0)
            }
            .onChange(of: filteredEntries.count) {
                page = min(page, max(pageCount - 1, 0))
            }
            .onChange(of: filters) {
                page = min(page, max(pageCount - 1, 0))
            }
            .onAppear {
                page = max(pageCount - 1, 0)
            }
    }

    private var logSettingsMenu: some View {
        Menu {
            Text("\("Rows".appLocalized(language)): \(filteredEntries.count)/\(sourceEntries.count)")
            Text("\("Page".appLocalized(language)): \(min(page + 1, pageCount))/\(pageCount)")
            Divider()
            Button {
                page = 0
            } label: {
                Label {
                    Text(verbatim: "Scroll to head".appLocalized(language))
                } icon: {
                    Image(systemName: "arrow.up.to.line")
                }
            }
            .disabled(page <= 0)
            Button {
                page = max(page - 1, 0)
            } label: {
                Label {
                    Text(verbatim: "Previous".appLocalized(language))
                } icon: {
                    Image(systemName: "chevron.left")
                }
            }
            .disabled(page <= 0)
            Button {
                page = min(page + 1, pageCount - 1)
            } label: {
                Label {
                    Text(verbatim: "Next".appLocalized(language))
                } icon: {
                    Image(systemName: "chevron.right")
                }
            }
            .disabled(page >= pageCount - 1)
            Button {
                page = pageCount - 1
            } label: {
                Label {
                    Text(verbatim: "Scroll to tail".appLocalized(language))
                } icon: {
                    Image(systemName: "arrow.down.to.line")
                }
            }
            .disabled(page >= pageCount - 1)
            Divider()
            Button {
                draftFilters = filters
                showingFilters = true
            } label: {
                Label {
                    Text(verbatim: "Filter".appLocalized(language))
                } icon: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
            }
        } label: {
            Label {
                Text(verbatim: "Settings".appLocalized(language))
            } icon: {
                Image(systemName: "slider.horizontal.3")
            }
        }
    }
}

struct LogPagerButton: View {
    var symbol: String
    var disabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(width: 30, height: 30)
        }
        .disabled(disabled)
    }
}

enum ProcessStatusColumn {
    static let pid: CGFloat = 54
    static let owner: CGFloat = 86
    static let command: CGFloat = 340
    static let spacing: CGFloat = 10
    static let tableWidth: CGFloat = pid + owner + command + spacing * 2
}

struct ProcessStatusTable: View {
    @Environment(\.appLanguageID) private var language
    var device: Device
    var rows: [InfoRow]
    @State private var page = 0
    private let pageSize = 50

    private var pageCount: Int {
        max(Int(ceil(Double(rows.count) / Double(pageSize))), 1)
    }

    private var pageRows: [InfoRow] {
        let clampedPage = min(max(page, 0), pageCount - 1)
        let start = clampedPage * pageSize
        return Array(rows.dropFirst(start).prefix(pageSize))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(verbatim: String(format: "%lld processes".appLocalized(language), Int64(rows.count)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    page = max(page - 1, 0)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(page <= 0)
                Button {
                    page = min(page + 1, pageCount - 1)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(page >= pageCount - 1)
                Text("\(min(page + 1, pageCount))/\(pageCount)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.borderless)

            ScrollView(.horizontal, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: ProcessStatusColumn.spacing) {
                        Text(verbatim: "PID".appLocalized(language)).frame(width: ProcessStatusColumn.pid, alignment: .leading)
                        Text(verbatim: "Owner".appLocalized(language)).frame(width: ProcessStatusColumn.owner, alignment: .leading)
                        Text(verbatim: "Command".appLocalized(language)).frame(width: ProcessStatusColumn.command, alignment: .leading)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: ProcessStatusColumn.tableWidth, alignment: .leading)

                    ForEach(Array(pageRows.enumerated()), id: \.element.id) { index, row in
                        ProcessStatusRow(device: device, row: row)
                        if index < pageRows.count - 1 {
                            Divider()
                                .frame(width: ProcessStatusColumn.tableWidth)
                        }
                    }
                }
            }
        }
        .onChange(of: rows.count) {
            page = min(page, pageCount - 1)
        }
    }
}

struct ProcessStatusRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var row: InfoRow
    @State private var showingDetails = false
    @State private var confirmingSignal: Int?

    private var owner: String { processField("Owner") }
    private var command: String { processField("Command") }
    private var cpu: String { processField("CPU usage (%)") }
    private var memory: String { processField("Memory usage (%)") }
    private let rowHeight: CGFloat = 50

    var body: some View {
        HStack(alignment: .center, spacing: ProcessStatusColumn.spacing) {
            Text(row.label)
                .font(.subheadline.monospacedDigit())
                .frame(width: ProcessStatusColumn.pid, height: rowHeight, alignment: .leading)
            Text(owner)
                .font(.subheadline)
                .lineLimit(2)
                .frame(width: ProcessStatusColumn.owner, height: rowHeight, alignment: .leading)
            Text(command)
                .font(.subheadline)
                .lineLimit(2)
                .frame(width: ProcessStatusColumn.command, height: rowHeight, alignment: .leading)
        }
        .frame(width: ProcessStatusColumn.tableWidth, height: rowHeight, alignment: .leading)
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .highPriorityGesture(
            LongPressGesture(minimumDuration: 0.45)
                .onEnded { _ in showingDetails = true }
        )
        .sheet(isPresented: $showingDetails) {
            ProcessStatusDetailSheet(
                pid: row.label,
                owner: owner,
                command: command,
                cpu: cpu,
                memory: memory,
                onSignal: { signal in
                    confirmingSignal = signal
                    showingDetails = false
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .confirmationDialog(String(format: "Signal process %@?".appLocalized(language), row.label), isPresented: Binding(get: { confirmingSignal != nil }, set: { if !$0 { confirmingSignal = nil } }), titleVisibility: .visible) {
            if let signal = confirmingSignal {
                Button((signal == 1 ? "Hang Up" : signal == 15 ? "Terminate" : "Kill").appLocalized(language), role: signal == 1 ? nil : .destructive) {
                    viewModel.signalProcess(device: device, pid: row.label, signal: signal)
                    confirmingSignal = nil
                }
            }
            Button("Cancel".appLocalized(language), role: .cancel) { confirmingSignal = nil }
        }
    }

    private func processField(_ label: String) -> String {
        for line in row.value.components(separatedBy: .newlines) {
            let prefix = "\(label): "
            if line.hasPrefix(prefix) {
                return String(line.dropFirst(prefix.count)).ifBlank("-")
            }
        }
        return "-"
    }
}

struct ProcessStatusDetailSheet: View {
    @Environment(\.appLanguageID) private var language
    var pid: String
    var owner: String
    var command: String
    var cpu: String
    var memory: String
    var onSignal: (Int) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    AppLabeledContent("CPU usage (%)", value: cpu)
                    AppLabeledContent("Memory usage (%)", value: memory)
                }

                Section {
                    Button("Hang Up".appLocalized(language)) { onSignal(1) }
                    Button("Terminate".appLocalized(language), role: .destructive) { onSignal(15) }
                    Button("Kill".appLocalized(language), role: .destructive) { onSignal(9) }
                }
            }
            .navigationTitle(String(format: "Process %@".appLocalized(language), pid))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct PaginatedLogTextView: View {
    @Environment(\.appLanguageID) private var language
    var text: String
    var pageSize: Int = 300
    @State private var page = 0

    private var lines: [String] {
        text.components(separatedBy: .newlines)
    }

    private var pageCount: Int {
        max(Int(ceil(Double(lines.count) / Double(pageSize))), 1)
    }

    private var pageText: String {
        let clampedPage = min(max(page, 0), pageCount - 1)
        let start = clampedPage * pageSize
        return lines.dropFirst(start).prefix(pageSize).joined(separator: "\n")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: String(format: "%lld lines".appLocalized(language), Int64(lines.count)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    page = max(page - 1, 0)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(page <= 0)
                Button {
                    page = min(page + 1, pageCount - 1)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(page >= pageCount - 1)
                Button {
                    page = pageCount - 1
                } label: {
                    Image(systemName: "text.line.last.and.arrowtriangle.forward")
                }
                .disabled(page >= pageCount - 1)
                Text("\(min(page + 1, pageCount))/\(pageCount)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.borderless)

            ScrollView([.horizontal, .vertical]) {
                Text(pageText)
                    .font(.system(.footnote, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(.vertical, 4)
            }
        }
        .padding()
        .onChange(of: text) {
            page = max(pageCount - 1, 0)
        }
        .onAppear {
            page = max(pageCount - 1, 0)
        }
    }
}

struct LegacyProcessStatusRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var row: InfoRow
    @State private var confirmingSignal: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AppLabeledContent(row.label, value: row.value)
            HStack {
                Button("Hang Up".appLocalized(language)) { confirmingSignal = 1 }
                Button("Terminate".appLocalized(language), role: .destructive) { confirmingSignal = 15 }
                Button("Kill".appLocalized(language), role: .destructive) { confirmingSignal = 9 }
            }
            .font(.caption)
            .buttonStyle(.borderless)
        }
        .confirmationDialog(String(format: "Signal process %@?".appLocalized(language), row.label), isPresented: Binding(get: { confirmingSignal != nil }, set: { if !$0 { confirmingSignal = nil } }), titleVisibility: .visible) {
            if let signal = confirmingSignal {
                Button((signal == 1 ? "Hang Up" : signal == 15 ? "Terminate" : "Kill").appLocalized(language), role: signal == 1 ? nil : .destructive) {
                    viewModel.signalProcess(device: device, pid: row.label, signal: signal)
                    confirmingSignal = nil
                }
            }
            Button("Cancel".appLocalized(language), role: .cancel) { confirmingSignal = nil }
        }
    }
}

enum LuCILogKind {
    case system
    case kernel
}

private struct LogExpandedContentHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct LuCILogFilterState: Equatable {
    var textFilter = ""
    var invertTextFilter = false
    var facilityFilter = "any"
    var invertFacilityFilter = false
    var severityFilter = "any"
    var invertSeverityFilter = false
    var maxRows = "1000"
    var fromTime = "0"
    var toTime = ""
    var invertTimeRange = false
    var minKernelSeverity = ""
    var invertKernelSeverity = false
    var reverseKernelSort = false
}

struct LuCILogTextView: View {
    @Environment(\.appLanguageID) private var language
    var entries: [LuCILogEntry]

    var body: some View {
        logLines
            .padding(.horizontal, 6)
            .padding(.vertical, 6)
    }

    private var logLines: some View {
        ScrollView(.vertical) {
            if entries.isEmpty {
                Text(verbatim: "No matching log data".appLocalized(language))
                    .font(.system(.footnote, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
            } else {
                LazyVStack(alignment: .leading, spacing: 2) {
                    ForEach(entries) { entry in
                        Text(entry.displayLine)
                            .font(.system(.footnote, design: .monospaced))
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }
        }
    }
}

private func filteredLogEntries(_ sourceEntries: [LuCILogEntry], kind: LuCILogKind, filters: LuCILogFilterState) -> [LuCILogEntry] {
    var entries = sourceEntries

    switch kind {
    case .system:
        entries = entries.filter { entry in
            logFilterMatch(value: entry.facility, filter: filters.facilityFilter, anyValue: "any", inverted: filters.invertFacilityFilter)
                && logFilterMatch(value: entry.severityName, filter: filters.severityFilter, anyValue: "any", inverted: filters.invertSeverityFilter)
        }
    case .kernel:
        entries = filteredKernelLogEntries(entries, filters: filters)
        if filters.reverseKernelSort {
            entries.reverse()
        }
    }

    let query = filters.textFilter.trimmingCharacters(in: .whitespacesAndNewlines)
    if !query.isEmpty {
        entries = entries.filter { entry in
            let match = entry.displayLine.localizedCaseInsensitiveContains(query)
            return filters.invertTextFilter ? !match : match
        }
    }

    return entries
}

private func filteredKernelLogEntries(_ entries: [LuCILogEntry], filters: LuCILogFilterState) -> [LuCILogEntry] {
    let start = Double(filters.fromTime.trimmingCharacters(in: .whitespacesAndNewlines))
    let end = Double(filters.toTime.trimmingCharacters(in: .whitespacesAndNewlines))
    var result = entries

    if start != nil || end != nil {
        result = result.filter { entry in
            guard let time = entry.time else { return false }
            var inRange = true
            if let start, let end {
                inRange = time >= start && time <= end
            } else if let start {
                inRange = time >= start
            } else if let end {
                inRange = time <= end
            }
            return filters.invertTimeRange ? !inRange : inRange
        }
    }

    let minSeverity = Int(filters.minKernelSeverity.trimmingCharacters(in: .whitespacesAndNewlines))
    if let minSeverity {
        result = result.filter { entry in
            guard let severity = entry.severityValue else { return false }
            let match = severity >= minSeverity
            return filters.invertKernelSeverity ? !match : match
        }
    }

    return result
}

private func logFilterMatch(value: String?, filter: String, anyValue: String, inverted: Bool) -> Bool {
    let match = filter == anyValue || value == filter
    return inverted ? !match : match
}

struct LuCILogFilterEditor: View {
    @Environment(\.appLanguageID) private var language
    var kind: LuCILogKind
    @Binding var filters: LuCILogFilterState

    var body: some View {
        Form {
            if kind == .system {
                Section("System Log".appLocalized(language)) {
                    LogFilterRow(title: "Facility", inverted: $filters.invertFacilityFilter) {
                        Picker("Facility".appLocalized(language), selection: $filters.facilityFilter) {
                            ForEach(LuCILogEntry.facilityOptions) { option in
                                Text(verbatim: option.label.appLocalized(language)).tag(option.value)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .font(.subheadline)
                    }

                    LogFilterRow(title: "Severity", inverted: $filters.invertSeverityFilter) {
                        Picker("Severity".appLocalized(language), selection: $filters.severityFilter) {
                            ForEach(LuCILogEntry.syslogSeverityOptions) { option in
                                Text(verbatim: option.label.appLocalized(language)).tag(option.value)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .font(.subheadline)
                    }

                    LogFilterRow(title: "Rows", inverted: .constant(false)) {
                        LogFilterField("1000", text: $filters.maxRows, width: 96, numeric: true)
                    }
                }
            } else {
                Section("Kernel Log".appLocalized(language)) {
                    LogFilterRow(title: "Between", inverted: $filters.invertTimeRange) {
                        VStack(alignment: .leading, spacing: 8) {
                            LogFilterField("0.000000", text: $filters.fromTime, numeric: true)
                            LogFilterField("0.000000", text: $filters.toTime, numeric: true)
                        }
                    }

                    LogFilterRow(title: "Severity", inverted: $filters.invertKernelSeverity) {
                        Picker("Severity".appLocalized(language), selection: $filters.minKernelSeverity) {
                            ForEach(LuCILogEntry.kernelSeverityOptions) { option in
                                Text(verbatim: option.label.appLocalized(language)).tag(option.value)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .font(.subheadline)
                    }

                    Toggle("Reverse sort".appLocalized(language), isOn: $filters.reverseKernelSort)
                }
            }

            Section("Text".appLocalized(language)) {
                LogFilterRow(title: "Including", inverted: $filters.invertTextFilter) {
                    LogFilterField("Filter text", text: $filters.textFilter)
                }
            }
        }
    }
}

struct LogFilterRow<Content: View>: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    @Binding var inverted: Bool
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: 8) {
            Button {
                inverted.toggle()
            } label: {
                Image(systemName: inverted ? "minus.circle.fill" : "circle")
                    .imageScale(.medium)
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.borderless)
            .foregroundStyle(inverted ? Color.accentColor : Color.secondary)

            Text(verbatim: title.appLocalized(language))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 72, alignment: .leading)

            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct LogFilterField: View {
    @Environment(\.appLanguageID) private var language
    var placeholder: String
    @Binding var text: String
    var width: CGFloat?
    var numeric: Bool

    init(_ placeholder: String, text: Binding<String>, width: CGFloat? = nil, numeric: Bool = false) {
        self.placeholder = placeholder
        self._text = text
        self.width = width
        self.numeric = numeric
    }

    var body: some View {
        Group {
            if numeric {
                TextField(placeholder.appLocalized(language), text: $text)
                    .textFieldStyle(.plain)
                    .numericInput()
            } else {
                TextField(placeholder.appLocalized(language), text: $text)
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()
            }
        }
        .font(.subheadline)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(width: width)
        .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
        .opmgrSurface(cornerRadius: 8)
    }
}

struct LuCILogEntry: Identifiable {
    var id: Int
    var displayLine: String
    var facility: String?
    var severityName: String?
    var severityValue: Int?
    var time: Double?

    static let facilityOptions: [LuCILogOption] = [
        .init(value: "any", label: "Any"), .init(value: "kern", label: "Kernel"), .init(value: "user", label: "User"), .init(value: "mail", label: "Mail"),
        .init(value: "daemon", label: "Daemon"), .init(value: "auth", label: "Auth"), .init(value: "syslog", label: "Syslog"), .init(value: "lpr", label: "LPR"),
        .init(value: "news", label: "News"), .init(value: "uucp", label: "UUCP"), .init(value: "cron", label: "Cron"), .init(value: "authpriv", label: "Auth Priv"),
        .init(value: "ftp", label: "FTP"), .init(value: "ntp", label: "NTP"), .init(value: "security", label: "Log audit"), .init(value: "console", label: "Log alert"),
        .init(value: "local0", label: "Local 0"), .init(value: "local1", label: "Local 1"), .init(value: "local2", label: "Local 2"), .init(value: "local3", label: "Local 3"),
        .init(value: "local4", label: "Local 4"), .init(value: "local5", label: "Local 5"), .init(value: "local6", label: "Local 6"), .init(value: "local7", label: "Local 7")
    ]

    static let syslogSeverityOptions: [LuCILogOption] = [
        .init(value: "any", label: "Any"), .init(value: "emerg", label: "Emergency"), .init(value: "alert", label: "Alert"), .init(value: "crit", label: "Critical"),
        .init(value: "err", label: "Error"), .init(value: "warn", label: "Warning"), .init(value: "notice", label: "Notice"), .init(value: "info", label: "Info"), .init(value: "debug", label: "Debug")
    ]

    static let kernelSeverityOptions: [LuCILogOption] = [
        .init(value: "", label: "Default"), .init(value: "1", label: "Alert"), .init(value: "2", label: "Critical"), .init(value: "3", label: "Error"),
        .init(value: "4", label: "Warning"), .init(value: "5", label: "Notice"), .init(value: "6", label: "Info"), .init(value: "7", label: "Debug")
    ]

    static func entries(from text: String, kind: LuCILogKind) -> [LuCILogEntry] {
        let rawLines = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        switch kind {
        case .system:
            return rawLines.enumerated().map { index, line in
                let parsed = parseSystemLine(line)
                return LuCILogEntry(id: index, displayLine: line, facility: parsed.facility, severityName: parsed.severity, severityValue: nil, time: nil)
            }
        case .kernel:
            var lastSeverity: Int?
            var lastTime: Double?
            return rawLines.enumerated().map { index, line in
                let parsed = parseKernelLine(line, lastSeverity: lastSeverity, lastTime: lastTime)
                if parsed.severity != nil {
                    lastSeverity = parsed.severity
                }
                if parsed.time != nil {
                    lastTime = parsed.time
                }
                return LuCILogEntry(
                    id: index,
                    displayLine: parsed.display,
                    facility: "kern",
                    severityName: parsed.severity.map(kernelSeverityName),
                    severityValue: parsed.severity,
                    time: parsed.time
                )
            }
        }
    }

    private static func parseSystemLine(_ line: String) -> (facility: String?, severity: String?) {
        for token in line.split(whereSeparator: { $0.isWhitespace }) {
            let cleaned = token.trimmingCharacters(in: CharacterSet(charactersIn: "[]:"))
            let parts = cleaned.split(separator: ".", maxSplits: 1).map(String.init)
            guard parts.count == 2 else { continue }
            if facilityOptions.contains(where: { $0.value == parts[0] }),
               syslogSeverityOptions.contains(where: { $0.value == parts[1] }) {
                return (parts[0], parts[1])
            }
        }
        return (nil, nil)
    }

    private static func parseKernelLine(_ line: String, lastSeverity: Int?, lastTime: Double?) -> (display: String, severity: Int?, time: Double?) {
        var display = line
        var severity = lastSeverity

        if line.hasPrefix("<"), let end = line.firstIndex(of: ">") {
            let tag = String(line[line.index(after: line.startIndex)..<end])
            display = String(line[line.index(after: end)...])
            if tag != "c" {
                severity = Int(tag)
            }
        }

        let time = kernelTime(from: display) ?? lastTime
        return (display, severity, time)
    }

    private static func kernelTime(from line: String) -> Double? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasPrefix("["), let end = trimmed.firstIndex(of: "]") else { return nil }
        let raw = trimmed[trimmed.index(after: trimmed.startIndex)..<end]
        return Double(raw.trimmingCharacters(in: .whitespaces))
    }

    private static func kernelSeverityName(_ value: Int) -> String {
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
}

struct LuCILogOption: Identifiable {
    var value: String
    var label: String
    var id: String { value }
}
