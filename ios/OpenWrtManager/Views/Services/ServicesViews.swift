import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum ServicesPage: String, CaseIterable, Identifiable {
    case zafiro = "PassWall"
    case luciApps = "LuCI Services"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .zafiro: "shield.lefthalf.filled"
        case .luciApps: "wrench.and.screwdriver"
        }
    }

    var description: String {
        switch self {
        case .zafiro: "Open PassWall configuration, runtime status, rules, nodes, and logs."
        case .luciApps: "Open additional LuCI service apps detected on this router."
        }
    }

    var iconColor: Color {
        switch self {
        case .zafiro: .red
        case .luciApps: .orange
        }
    }
}

struct ServicesScreen: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedPage: ServicesPage = .zafiro
    @State private var showingServicesMenu = true
    @State private var settingsSearchText = ""
    @State private var isSettingsSearchVisible = false
    @FocusState private var settingsSearchFocused: Bool

    var body: some View {
        if selectedPage == .zafiro, !showingServicesMenu {
            ZafiroScreen(
                onBack: { showingServicesMenu = true },
                onOpenServicesPage: { page in
                    selectedPage = page
                    showingServicesMenu = false
                }
            )
        } else {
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
                                Label("No Services".appLocalized(language), systemImage: "wrench.and.screwdriver")
                            } description: {
                                Text(verbatim: "This router does not expose LuCI service menu entries.".appLocalized(language))
                            }
                        } else if isSettingsSearchVisible, !settingsSearchQuery.isEmpty {
                            AppSettingsSearchResultsSection(results: appSettingsSearchResults(viewModel: viewModel, query: settingsSearchQuery)) { result in
                                openAppSearchResult(result, viewModel: viewModel)
                                hideSettingsSearch()
                            }
                        } else if showingServicesMenu {
                            Section {
                                ServicesPageMenu(
                                    pages: pages,
                                    titleForPage: { serviceMenuTitle(for: $0) }
                                ) { page in
                                    selectedPage = page
                                    showingServicesMenu = false
                                }
                            }
                        } else if selectedPage == .luciApps {
                            ForEach(viewModel.visibleDevices) { device in
                                Section(device.name) {
                                    DynamicLuciAppsSection(device: device, category: "services", emptyTitle: "No Services")
                                }
                                .task {
                                    viewModel.ensureDeviceCapabilities(device)
                                }
                            }
                        }
                    }
                }
                .navigationTitle((showingServicesMenu ? "Services" : selectedPage.rawValue).appLocalized(language))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        if showingServicesMenu {
                            Button {
                                refreshTopMenu()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                                .foregroundStyle(viewModel.autoRefresh ? Color.primary : Color.secondary)
                            }
                        } else {
                            Button {
                                showingServicesMenu = true
                                hideSettingsSearch()
                            } label: {
                                Label("返回", systemImage: "chevron.left")
                            }
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        if showingServicesMenu {
                            Button {
                                showSettingsSearch()
                            } label: {
                                Image(systemName: "magnifyingglass")
                            }
                        } else if !viewModel.visibleDevices.isEmpty {
                            Button {
                                refreshVisibleServicesContent()
                            } label: {
                                Image(systemName: "arrow.triangle.2.circlepath")
                            }
                            .simultaneousGesture(
                                LongPressGesture(minimumDuration: 0.45)
                                    .onEnded { _ in showSettingsSearch() }
                            )
                        }
                    }
                }
                .task {
                    for device in viewModel.visibleDevices {
                        viewModel.ensureDeviceCapabilities(device)
                    }
                }
                .onChange(of: viewModel.appSearchTarget) {
                    handleAppSearchTarget()
                }
                .onAppear {
                    handleAppSearchTarget()
                }
                .task(id: servicesAutoRefreshTaskID) {
                    guard viewModel.selectedSection == .services, viewModel.autoRefresh else { return }
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(viewModel.normalizedAutoRefreshIntervalSeconds))
                        guard !Task.isCancelled else { break }
                        refreshVisibleServicesContent(showLoading: false)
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

    private var servicesAutoRefreshTaskID: String {
        [
            "\(viewModel.autoRefresh)",
            "\(viewModel.normalizedAutoRefreshIntervalSeconds)",
            viewModel.selectedSection.rawValue,
            showingServicesMenu ? "menu" : "page",
            selectedPage.rawValue,
            viewModel.visibleDevices.map(\.guid).joined(separator: ",")
        ].joined(separator: "|")
    }

    private func refreshVisibleServicesContent(showLoading: Bool = true) {
        for device in viewModel.visibleDevices {
            viewModel.refreshDeviceCapabilities(device, showDetail: false, showLoading: showLoading)
        }
    }

    private func handleAppSearchTarget() {
        switch viewModel.appSearchTarget {
        case .servicesPage(let rawValue):
            if let page = ServicesPage.allCases.first(where: { $0.rawValue == rawValue }) {
                selectedPage = page
                showingServicesMenu = false
            }
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
        case .zafiroPage:
            selectedPage = .zafiro
            showingServicesMenu = false
            hideSettingsSearch()
        default:
            break
        }
    }

    private var availablePages: [ServicesPage] {
        let pages = Set(viewModel.visibleDevices.flatMap { device in
            ServicesPage.allCases.filter { page in
                switch page {
                case .zafiro:
                    viewModel.isNetworkPageAvailable("PassWall", for: device)
                case .luciApps:
                    viewModel.hasLuciCategory("services", for: device)
                }
            }
        })
        let ordered = ServicesPage.allCases.filter { pages.contains($0) }
        if !ordered.contains(selectedPage), let first = ordered.first {
            Task { @MainActor in selectedPage = first }
        }
        return ordered
    }

    private func serviceMenuTitle(for page: ServicesPage) -> String {
        switch page {
        case .zafiro:
            guard let device = viewModel.visibleDevices.first else { return page.rawValue }
            return viewModel.serviceDisplayName(device: device, serviceName: zafiroServiceName(device), fallbackName: page.rawValue)
        case .luciApps:
            return page.rawValue
        }
    }

    private func zafiroServiceName(_ device: Device) -> String {
        let services = viewModel.services[device.guid] ?? []
        if services.contains(where: { $0.name.localizedCaseInsensitiveContains("passwall2") }) {
            return "passwall2"
        }
        return services.first { $0.name.localizedCaseInsensitiveContains("passwall") }?.name ?? "passwall"
    }
}

struct ServicesPageMenu: View {
    @Environment(\.appLanguageID) private var language
    var pages: [ServicesPage]
    var titleForPage: (ServicesPage) -> String
    var onSelect: (ServicesPage) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                let title = titleForPage(page)
                InfoCardButton(title: title, message: page.description) {
                    onSelect(page)
                } label: {
                    HStack(alignment: .center, spacing: 14) {
                        Image(systemName: page.symbol)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(page.iconColor)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: title.appLocalized(language))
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

struct DynamicLuciAppsScreen: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var category: String
    var title: String
    var symbol: String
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
                } else {
                    ForEach(viewModel.visibleDevices) { device in
                        let apps = viewModel.luciApps(for: device, category: category)
                        Section(device.name) {
                            if apps.isEmpty {
                                ContentUnavailableView {
                                    Label(String(format: "No %@".appLocalized(language), title.appLocalized(language)), systemImage: "rectangle.slash")
                                } description: {
                                    Text(verbatim: String(format: "This router does not expose LuCI %@ menu entries.".appLocalized(language), title.appLocalized(language)))
                                }
                            } else {
                                ForEach(apps) { app in
                                    DynamicLuciAppRow(device: device, app: app)
                                }
                            }
                        }
                        .task {
                            viewModel.ensureDeviceCapabilities(device)
                        }
                    }
                }
            }
            .navigationTitle(title.appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        refreshTopMenu()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                                .foregroundStyle(viewModel.autoRefresh ? Color.primary : Color.secondary)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showSettingsSearch()
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                }
            }
            .onChange(of: viewModel.appSearchTarget) {
                handleAppSearchTarget()
            }
            .onAppear {
                handleAppSearchTarget()
            }
            .task(id: dynamicLuciAppsAutoRefreshTaskID) {
                guard viewModel.autoRefresh else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(viewModel.normalizedAutoRefreshIntervalSeconds))
                    guard !Task.isCancelled else { break }
                    refreshDynamicLuciApps(showLoading: false)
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

    private var dynamicLuciAppsAutoRefreshTaskID: String {
        [
            "\(viewModel.autoRefresh)",
            "\(viewModel.normalizedAutoRefreshIntervalSeconds)",
            category,
            viewModel.selectedSection.rawValue,
            viewModel.visibleDevices.map(\.guid).joined(separator: ",")
        ].joined(separator: "|")
    }

    private func refreshDynamicLuciApps(showLoading: Bool = true) {
        for device in viewModel.visibleDevices {
            viewModel.refreshDeviceCapabilities(device, showDetail: false, showLoading: showLoading)
        }
    }

    private func handleAppSearchTarget() {
        guard case .vpnApp = viewModel.appSearchTarget else { return }
        hideSettingsSearch()
        viewModel.appSearchTarget = nil
    }
}

struct DynamicLuciAppsSection: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var category: String
    var emptyTitle: String

    var body: some View {
        let apps = viewModel.luciApps(for: device, category: category)
        if apps.isEmpty {
            ContentUnavailableView {
                Label(emptyTitle.appLocalized(language), systemImage: "rectangle.slash")
            } description: {
                Text(verbatim: String(format: "This router does not expose extra LuCI %@ menu entries.".appLocalized(language), category.appLocalized(language)))
            }
        } else {
            ForEach(apps) { app in
                DynamicLuciAppRow(device: device, app: app)
            }
        }
    }
}

struct DynamicLuciAppRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var app: LuciAppEntry
    @State private var isExpanded = false
    @State private var draftServiceName = ""
    @State private var initializedServiceName = false

    private var infoMessage: String {
        "\("LuCI path".appLocalized(language)): \(app.path)\n\("UCI config".appLocalized(language)): \(app.hasConfig ? app.configName : "Not installed".appLocalized(language))\n\("Init script".appLocalized(language)): \(app.hasInitScript ? app.serviceName : "Not installed".appLocalized(language))"
    }

    private var displayTitle: String {
        app.hasInitScript ? viewModel.serviceDisplayName(device: device, serviceName: app.serviceName, fallbackName: app.title) : app.title
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            InfoCardButton(title: displayTitle, message: infoMessage) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: app.category == "vpn" ? "lock.shield" : "puzzlepiece.extension")
                        .frame(width: 24)
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(verbatim: displayTitle.appLocalized(language))
                            .font(.subheadline.weight(.semibold))
                        Text(verbatim: app.hasInitScript && displayTitle != app.title ? "\(app.title.appLocalized(language)) - \(app.path)" : app.path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
            }

            if isExpanded {
                VStack(alignment: .leading, spacing: 10) {
                    OverviewRows(rows: [
                        InfoRow(label: "LuCI path", value: app.path),
                        InfoRow(label: "Action path", value: app.actionPath.ifBlank(app.path)),
                        InfoRow(label: "UCI config", value: app.hasConfig ? app.configName : "Not installed"),
                        InfoRow(label: "Init script", value: app.hasInitScript ? app.serviceName : "Not installed")
                    ])

                    HStack(spacing: 8) {
                        ActionButton("Open LuCI", "safari") { viewModel.openLuciAppPath(device: device, app: app) }
                        if app.hasConfig {
                            ActionButton("Show UCI", "doc.text") { viewModel.loadLuciAppConfig(device: device, app: app) }
                        }
                    }

                    if app.hasInitScript {
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Display name".appLocalized(language), text: $draftServiceName)
                            HStack(spacing: 8) {
                                ActionButton("Save", "checkmark.circle") {
                                    viewModel.setServiceAlias(device: device, serviceName: app.serviceName, alias: draftServiceName)
                                }
                                ActionButton("Clear", "xmark.circle") {
                                    draftServiceName = app.title
                                    viewModel.setServiceAlias(device: device, serviceName: app.serviceName, alias: "")
                                }
                            }
                        }
                        HStack(spacing: 8) {
                            ActionButton("Start", "play.fill") { viewModel.setServiceAction(device: device, serviceName: app.serviceName, action: "start") }
                            ActionButton("Stop", "stop.fill") { viewModel.setServiceAction(device: device, serviceName: app.serviceName, action: "stop") }
                            ActionButton("Restart", "arrow.clockwise") { viewModel.setServiceAction(device: device, serviceName: app.serviceName, action: "restart") }
                        }
                        HStack(spacing: 8) {
                            ActionButton("Enable", "checkmark.circle") { viewModel.setServiceAction(device: device, serviceName: app.serviceName, action: "enable") }
                            ActionButton("Disable", "xmark.circle") { viewModel.setServiceAction(device: device, serviceName: app.serviceName, action: "disable") }
                        }
                    }
                }
                .padding(.vertical, 6)
            }
        }
        .onAppear {
            guard app.hasInitScript, !initializedServiceName else { return }
            draftServiceName = viewModel.serviceDisplayName(device: device, serviceName: app.serviceName, fallbackName: app.title)
            initializedServiceName = true
        }
    }
}
struct ServiceRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var service: ServiceItem

    var body: some View {
        HStack {
            NavigationLink {
                ServiceDetailView(device: device, service: service)
            } label: {
                VStack(alignment: .leading) {
                    Text(verbatim: viewModel.serviceDisplayName(device: device, serviceName: service.name).appLocalized(language))
                    Text(verbatim: serviceSummary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            Spacer()
            Menu {
                Button("Start".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "start") }
                Button("Stop".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "stop") }
                Button("Restart".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "restart") }
                Button("Enable".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "enable") }
                Button("Disable".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "disable") }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
    }

    private var serviceSummary: String {
        let status = "\((service.running ? "running" : "stopped").appLocalized(language)) / \((service.enabled ? "enabled" : "disabled").appLocalized(language))"
        let alias = viewModel.serviceAlias(device: device, serviceName: service.name)
        return alias.isEmpty ? status : "\(service.name) - \(status)"
    }
}

struct ServiceDetailView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var service: ServiceItem
    @State private var draftName = ""
    @State private var showingRename = false
    @State private var initialized = false

    var body: some View {
        Form {
            Section("Name".appLocalized(language)) {
                AppLabeledContent("Original service", value: service.name)
            }
            Section("Status".appLocalized(language)) {
                AppLabeledContent("Runtime", value: service.running ? "running" : "stopped")
                AppLabeledContent("Startup", value: service.enabled ? "enabled" : "disabled")
            }
            Section("Actions".appLocalized(language)) {
                Button("Start".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "start") }
                Button("Stop".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "stop") }
                Button("Restart".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "restart") }
                Button("Enable".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "enable") }
                Button("Disable".appLocalized(language)) { viewModel.setServiceAction(device: device, serviceName: service.name, action: "disable") }
            }
        }
        .navigationTitle(viewModel.serviceDisplayName(device: device, serviceName: service.name).appLocalized(language))
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    draftName = viewModel.serviceDisplayName(device: device, serviceName: service.name)
                    showingRename = true
                } label: {
                    Image(systemName: "square.and.pencil")
                }
            }
        }
        .alert("Rename Service".appLocalized(language), isPresented: $showingRename) {
            TextField("Display name".appLocalized(language), text: $draftName)
            Button("Clear".appLocalized(language)) {
                draftName = service.name
                viewModel.setServiceAlias(device: device, serviceName: service.name, alias: "")
            }
            Button("Cancel".appLocalized(language), role: .cancel) { }
            Button("Save".appLocalized(language)) {
                viewModel.setServiceAlias(device: device, serviceName: service.name, alias: draftName)
            }
        } message: {
            Text(verbatim: service.name)
        }
        .onAppear {
            guard !initialized else { return }
            draftName = viewModel.serviceDisplayName(device: device, serviceName: service.name)
            initialized = true
        }
    }
}
