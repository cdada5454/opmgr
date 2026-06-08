import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum ZafiroPage: String, CaseIterable, Identifiable {
    case basic = "基本设置"
    case advanced = "高级设置"
    case subscribe = "节点订阅"
    case nodes = "节点列表"
    case components = "组件更新"
    case rules = "规则管理"
    case access = "访问控制"
    case server = "服务器端"
    case logs = "运行日志"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .basic: "switch.2"
        case .advanced: "slider.horizontal.3"
        case .subscribe: "link.badge.plus"
        case .nodes: "point.3.connected.trianglepath.dotted"
        case .components: "shippingbox"
        case .rules: "list.bullet.clipboard"
        case .access: "person.badge.key"
        case .server: "server.rack"
        case .logs: "doc.text.magnifyingglass"
        }
    }

    var description: String {
        switch self {
        case .basic: "运行状态、主开关、DNS、代理模式和维护设置。"
        case .advanced: "透明代理、规则、访问和高级运行参数。"
        case .subscribe: "管理订阅链接、过滤规则并更新订阅节点。"
        case .nodes: "查看、添加、复制、测试和删除代理节点。"
        case .components: "检查并更新 Xray、Sing-box 等组件。"
        case .rules: "更新规则源、列表文件和计划任务。"
        case .access: "按来源设备或地址配置访问控制。"
        case .server: "管理 PassWall 服务器端用户和日志。"
        case .logs: "查看和清空 PassWall 运行日志。"
        }
    }

    var iconColor: Color {
        switch self {
        case .basic: .teal
        case .advanced: .indigo
        case .subscribe: .blue
        case .nodes: .orange
        case .components: .purple
        case .rules: .green
        case .access: .pink
        case .server: .cyan
        case .logs: .red
        }
    }
}

enum ZafiroBasicPage: String, CaseIterable, Identifiable {
    case status = "运行状态"
    case main = "主要"
    case dns = "DNS"
    case proxy = "模式"
    case log = "日志"
    case faq = "FAQ"
    case maintain = "维护"

    var id: String { rawValue }
}

struct ZafiroScreen: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var onBack: (() -> Void)?
    var onOpenServicesPage: ((ServicesPage) -> Void)?
    @State private var selectedPage: ZafiroPage = .basic
    @State private var selectedBasicPage: ZafiroBasicPage?
    @State private var selectedRulesPage: ZafiroRulesPage = .manage
    @State private var componentKey = "xray"
    @State private var connectKey = "google"
    @State private var showingZafiroMenu = true
    @State private var settingsSearchText = ""
    @State private var isSettingsSearchVisible = false
    @State private var draftServiceName = ""
    @State private var showingRename = false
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
                if isSettingsSearchVisible, !settingsSearchQuery.isEmpty {
                    AppSettingsSearchResultsSection(results: appSettingsSearchResults(viewModel: viewModel, query: settingsSearchQuery)) { result in
                        openAppSearchResult(result, viewModel: viewModel)
                        hideSettingsSearch()
                    }
                } else if viewModel.visibleDevices.isEmpty {
                    ContentUnavailableView {
                        Label("No Devices".appLocalized(language), systemImage: "router")
                    } description: {
                        Text(verbatim: "Add a router in System Administration.".appLocalized(language))
                    }
                } else if selectedPage == .basic, selectedBasicPage != nil, let device = selectedDevice {
                    zafiroPageContent(device)
                } else if showingZafiroMenu {
                    Section {
                        ZafiroPageMenu { page in
                            selectedPage = page
                            selectedBasicPage = nil
                            showingZafiroMenu = false
                        }
                    }
                } else {
                    if selectedPage == .rules {
                            Section("Page".appLocalized(language)) {
                            Picker("", selection: $selectedRulesPage) {
                                ForEach(ZafiroRulesPage.allCases) { page in
                                    Text(verbatim: page.rawValue.appLocalized(language)).tag(page)
                                }
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .controlSize(.large)
                            .frame(height: 52)
                            .frame(maxWidth: .infinity)
                            .listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 2, trailing: 16))
                        }
                    }

                    if let device = selectedDevice {
                        if selectedPage == .rules {
                            Section(selectedRulesPage.rawValue.appLocalized(language)) {
                                zafiroPageContent(device)
                            }
                        } else if selectedPage == .nodes {
                            Section {
                                ZafiroNodeListSettingsView(device: device, sections: viewModel.zafiroSections[device.guid] ?? [])
                            }
                            ZafiroNodeList(device: device, sections: viewModel.zafiroSections[device.guid] ?? [], nodes: viewModel.zafiroNodes[device.guid] ?? [])
                        } else if selectedPage == .logs {
                            Section {
                                zafiroPageContent(device)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
                            } header: {
                                HStack {
                                    Text(verbatim: selectedPage.rawValue.appLocalized(language))
                                    Spacer()
                                    Button {
                                        viewModel.clearZafiroLog(device)
                                    } label: {
                                        Label("清空", systemImage: "trash")
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                        } else {
                            Section(selectedPage.rawValue.appLocalized(language)) {
                                zafiroPageContent(device)
                            }
                        }
                    }
                }
            }
            .navigationTitle(navigationTitle.appLocalized(language))
            .task(id: selectedDevice?.guid) {
                if let device = selectedDevice,
                   viewModel.zafiroSections[device.guid]?.isEmpty != false,
                   viewModel.services[device.guid]?.contains(where: { $0.name.localizedCaseInsensitiveContains("passwall") }) != true {
                    viewModel.refreshZafiro(device, showDetail: false)
                }
            }
            .task(id: zafiroAutoRefreshTaskID) {
                guard viewModel.selectedSection == .services, viewModel.autoRefresh, let device = selectedDevice else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(viewModel.normalizedAutoRefreshIntervalSeconds))
                    guard !Task.isCancelled else { break }
                    viewModel.refreshZafiro(device, showDetail: false, showLoading: false)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if showingZafiroMenu, onBack == nil {
                        Button {
                            refreshTopMenu()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundStyle(viewModel.autoRefresh ? Color.primary : Color.secondary)
                        }
                    } else if selectedPage == .basic, selectedBasicPage != nil {
                        Button {
                            selectedBasicPage = nil
                        } label: {
                            Label("返回", systemImage: "chevron.left")
                        }
                    } else if !showingZafiroMenu {
                        Button {
                            showingZafiroMenu = true
                            hideSettingsSearch()
                        } label: {
                            Label("返回", systemImage: "chevron.left")
                        }
                    } else if let onBack {
                        Button {
                            onBack()
                        } label: {
                            Label("返回", systemImage: "chevron.left")
                        }
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    if showingZafiroMenu {
                        Button {
                            if let device = selectedDevice {
                                let serviceName = zafiroServiceName(device)
                                draftServiceName = viewModel.serviceDisplayName(device: device, serviceName: serviceName, fallbackName: "PassWall")
                                showingRename = true
                            }
                        } label: {
                            Image(systemName: "square.and.pencil")
                        }
                        .disabled(selectedDevice == nil)
                    } else {
                        Button {
                            if let device = selectedDevice {
                                viewModel.refreshZafiro(device)
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 0.45)
                                .onEnded { _ in showSettingsSearch() }
                        )
                        .disabled(selectedDevice == nil)
                    }
                }
            }
            .alert("Rename Service".appLocalized(language), isPresented: $showingRename) {
                TextField("Display name".appLocalized(language), text: $draftServiceName)
                Button("Clear".appLocalized(language)) {
                    if let device = selectedDevice {
                        viewModel.setServiceAlias(device: device, serviceName: zafiroServiceName(device), alias: "")
                    }
                }
                Button("Cancel".appLocalized(language), role: .cancel) { }
                Button("Save".appLocalized(language)) {
                    if let device = selectedDevice {
                        viewModel.setServiceAlias(device: device, serviceName: zafiroServiceName(device), alias: draftServiceName)
                    }
                }
            } message: {
                if let device = selectedDevice {
                    Text(zafiroServiceName(device))
                }
            }
            .onChange(of: viewModel.appSearchTarget) {
                handleAppSearchTarget()
            }
        }
    }

    private var selectedDevice: Device? {
        return viewModel.visibleDevices.first
    }

    private var navigationTitle: String {
        if showingZafiroMenu, let device = selectedDevice {
            return viewModel.serviceDisplayName(device: device, serviceName: zafiroServiceName(device), fallbackName: "PassWall")
        }
        return showingZafiroMenu ? "PassWall" : (selectedBasicPage?.rawValue ?? selectedPage.rawValue)
    }

    private func zafiroServiceName(_ device: Device) -> String {
        let services = viewModel.services[device.guid] ?? []
        if services.contains(where: { $0.name.localizedCaseInsensitiveContains("passwall2") }) {
            return "passwall2"
        }
        return services.first { $0.name.localizedCaseInsensitiveContains("passwall") }?.name ?? "passwall"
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

    private var zafiroAutoRefreshTaskID: String {
        [
            "\(viewModel.autoRefresh)",
            "\(viewModel.normalizedAutoRefreshIntervalSeconds)",
            viewModel.selectedSection.rawValue,
            selectedDevice?.guid ?? "",
            showingZafiroMenu ? "menu" : "page",
            selectedPage.rawValue,
            selectedBasicPage?.rawValue ?? "",
            selectedRulesPage.rawValue
        ].joined(separator: "|")
    }

    private func handleAppSearchTarget() {
        switch viewModel.appSearchTarget {
        case .zafiroPage(let rawValue):
            guard let page = ZafiroPage.allCases.first(where: { $0.rawValue == rawValue }) else { return }
            selectedPage = page
            selectedBasicPage = nil
            showingZafiroMenu = false
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
        case .servicesPage(let rawValue):
            guard let page = ServicesPage.allCases.first(where: { $0.rawValue == rawValue }) else { return }
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
            onOpenServicesPage?(page)
        default:
            break
        }
    }

    @ViewBuilder
    private func zafiroPageContent(_ device: Device) -> some View {
        let sections = viewModel.zafiroSections[device.guid] ?? []
        let serverSections = viewModel.zafiroServerSections[device.guid] ?? []
        switch selectedPage {
        case .basic:
            ZafiroBasicContent(
                device: device,
                sections: sections,
                selectedPage: $selectedBasicPage,
                summaryRows: viewModel.zafiroSummaryRows[device.guid] ?? [],
                statusRows: viewModel.zafiroStatusRows[device.guid] ?? [],
                statusChecks: viewModel.zafiroStatusChecks[device.guid] ?? [],
                currentNodeRows: viewModel.zafiroCurrentNodeRows[device.guid] ?? [],
                services: viewModel.services[device.guid] ?? [],
                nodes: viewModel.zafiroNodes[device.guid] ?? []
            )

        case .advanced:
            ZafiroAdvancedView(device: device, sections: sections)

        case .subscribe:
            ZafiroSubscribeView(device: device, sections: sections, nodes: viewModel.zafiroNodes[device.guid] ?? [])

        case .nodes:
            EmptyView()

        case .components:
            TextField("Component key".appLocalized(language), text: $componentKey)
                .routerTextInput()
            Button("Check Component".appLocalized(language)) { viewModel.refreshZafiroComponentCheck(device: device, key: componentKey) }
                .disabled(componentKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button("Update Component".appLocalized(language)) { viewModel.updateZafiroComponent(device: device, key: componentKey) }
                .disabled(componentKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            ZafiroComponentList(
                device: device,
                sections: sections,
                versions: viewModel.zafiroComponentVersions[device.guid] ?? [:],
                updateStatus: viewModel.zafiroComponentUpdateStatus[device.guid] ?? [:]
            )

        case .rules:
            ZafiroRulesView(
                device: device,
                sections: sections,
                listTexts: viewModel.zafiroRuleListTexts[device.guid] ?? [:],
                selectedPage: selectedRulesPage
            )

        case .access:
            ZafiroAccessControlView(
                device: device,
                sections: sections,
                nodes: viewModel.zafiroNodes[device.guid] ?? []
            )

        case .server:
            ZafiroServerSideView(device: device, sections: serverSections)

        case .logs:
            ZafiroRuntimeLogsView(device: device)
        }
    }

    private func zafiroSections(_ sections: [ZafiroConfigSection], types: Set<String>) -> [ZafiroConfigSection] {
        sections.filter { types.contains($0.type.lowercased()) }
    }
}

struct ZafiroPageMenu: View {
    @Environment(\.appLanguageID) private var language
    var onSelect: (ZafiroPage) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(ZafiroPage.allCases.enumerated()), id: \.element.id) { index, page in
                InfoCardButton(title: page.rawValue, message: page.description) {
                    onSelect(page)
                } label: {
                    HStack(alignment: .center, spacing: 14) {
                        Image(systemName: page.symbol)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(page.iconColor)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: page.rawValue.appLocalized(language))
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

                if index < ZafiroPage.allCases.count - 1 {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
    }
}

struct ZafiroServicesView: View {
    @Environment(\.appLanguageID) private var language
    var device: Device
    var services: [ServiceItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: "Services".appLocalized(language))
                .font(.subheadline.weight(.semibold))
            if services.isEmpty {
                Text(verbatim: "No PassWall services loaded".appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(services) { service in
                    ServiceRow(device: device, service: service)
                }
            }
        }
    }
}

struct ZafiroBasicContent: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var sections: [ZafiroConfigSection]
    @Binding var selectedPage: ZafiroBasicPage?
    var summaryRows: [InfoRow]
    var statusRows: [InfoRow]
    var statusChecks: [ZafiroStatusCheck]
    var currentNodeRows: [InfoRow]
    var services: [ServiceItem]
    var nodes: [ZafiroNode]

    private var globalRows: [InfoRow] {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global") == .orderedSame }?.rows ?? []
    }

    private var socksSections: [ZafiroConfigSection] {
        sections.filter { $0.type.localizedCaseInsensitiveCompare("socks") == .orderedSame }
    }

    var body: some View {
        if let selectedPage {
            switch selectedPage {
            case .status:
                ZafiroInfoRowsView(title: "Summary", rows: summaryRows)
                ZafiroStatusCheckGrid(
                    title: "Running Status",
                    checks: statusChecks.filter { ["tcp", "udp", "dns", "haproxy"].contains($0.key) },
                    onCheck: nil
                )
                ZafiroStatusCheckGrid(
                    title: "Ping Checks",
                    checks: statusChecks.filter { ["aliyun", "google", "github", "youtube"].contains($0.key) },
                    onCheck: { key in viewModel.refreshZafiroConnectCheck(device: device, key: key) }
                )
                ZafiroInfoRowsView(title: "Status Detail", rows: statusRows)
                ZafiroServicesView(device: device, services: services)

            case .main:
                ZafiroMainSettingsView(device: device, rows: zafiroBasicRows(globalRows, for: .main), nodes: nodes)
                ZafiroConfigSectionList(sections: socksSections)

            case .dns:
                ZafiroDNSSettingsView(device: device, rows: zafiroBasicRows(globalRows, for: .dns))

            case .proxy:
                ZafiroProxyModeSettingsView(device: device, rows: zafiroBasicRows(globalRows, for: .proxy))

            case .log:
                ZafiroLogSettingsView(device: device, rows: zafiroBasicRows(globalRows, for: .log))
                ActionGrid {
                    ActionButton("Log", "doc.text") { viewModel.refreshZafiroLog(device) }
                    ActionButton("Clear Log", "trash") { viewModel.clearZafiroLog(device) }
                }

            case .faq:
                ZafiroFAQView(device: device)

            case .maintain:
                ZafiroMaintainView(device: device)
            }
        } else {
            ForEach(ZafiroBasicPage.allCases) { page in
                Button {
                    selectedPage = page
                } label: {
                    HStack {
                        Text(verbatim: page.rawValue.appLocalized(language))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                }
            }
        }
    }
}

struct ZafiroInfoRowsView: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var rows: [InfoRow]

    var body: some View {
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: title.appLocalized(language))
                    .font(.subheadline.weight(.semibold))
                ForEach(rows) { row in
                    AppLabeledContent(row.label, value: row.value)
                        .font(.footnote)
                }
            }
        }
    }
}
