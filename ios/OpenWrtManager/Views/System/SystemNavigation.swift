import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SystemScreen: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var selectedPageID = SystemPage.system.rawValue
    @State private var showingSystemMenu = true
    @State private var systemGeneralDevice: Device?
    @State private var systemLoggingDevice: Device?
    @State private var systemTimeDevice: Device?
    @State private var systemLanguageDevice: Device?
    @State private var routerPasswordDevice: Device?
    @State private var passwordPolicyDevice: Device?
    @State private var sshAccessDevice: Device?
    @State private var httpAccessDevice: Device?
    @State private var sshKeysDevice: Device?
    @State private var repoKeysDevice: Device?
    @State private var pluginsDevice: Device?
    @State private var showingAppSettings = false
    @State private var showingInitialAppSettings = false
    @State private var pendingRebootDevice: Device?
    @State private var settingsSearchText = ""
    @State private var isSettingsSearchVisible = false
    @FocusState private var settingsSearchFocused: Bool

    var body: some View {
        Group {
            if viewModel.visibleDevices.isEmpty || showingInitialAppSettings {
                NavigationStack {
                    SettingsContent(embedded: false)
                        .toolbar {
                            if !viewModel.visibleDevices.isEmpty {
                                ToolbarItem(placement: .confirmationAction) {
                                    Button("Done".appLocalized(language)) {
                                        showingInitialAppSettings = false
                                        refreshSystemMenu(showLoading: false)
                                    }
                                }
                            }
                        }
                        .onAppear {
                            showingInitialAppSettings = true
                        }
                }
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
                        let pages = availablePages
                        if pages.isEmpty {
                            ContentUnavailableView(
                                "LuCI System Not Installed".appLocalized(language),
                                systemImage: "rectangle.slash",
                                description: Text(verbatim: "This router does not expose LuCI system menu entries.".appLocalized(language))
                            )
                        } else if isSettingsSearchVisible, !settingsSearchQuery.isEmpty {
                            AppSettingsSearchResultsSection(results: appSettingsSearchResults(viewModel: viewModel, query: settingsSearchQuery)) { result in
                                openAppSearchResult(result, viewModel: viewModel)
                                hideSettingsSearch()
                            }
                        } else if showingSystemMenu {
                            Section {
                                SystemPageMenu(pages: pages) { page in
                                    openSystemPage(page)
                                }
                            }
                        } else if let selectedPage {
                            ForEach(devicesForSystemPage(selectedPage)) { device in
                                if selectedPage.usesStandaloneDetailRows {
                                    systemPageContent(selectedPage, device: device)
                                        .task {
                                            viewModel.ensureDeviceCapabilities(device)
                                        }
                                } else if let description = systemPageDetailDescription(selectedPage) {
                                    Section {
                                        systemPageContent(selectedPage, device: device)
                                    } header: {
                                        Text(verbatim: description.appLocalized(language))
                                    }
                                    .task {
                                        viewModel.ensureDeviceCapabilities(device)
                                    }
                                } else {
                                    Section {
                                        systemPageContent(selectedPage, device: device)
                                    }
                                    .task {
                                        viewModel.ensureDeviceCapabilities(device)
                                    }
                                }
                            }
                        } else {
                            ContentUnavailableView(
                                "Not Installed".appLocalized(language),
                                systemImage: "rectangle.slash",
                                description: Text(verbatim: "This LuCI page is not installed on this router.".appLocalized(language))
                            )
                        }
                    }
                    .navigationTitle((showingSystemMenu ? "System" : selectedPage?.rawValue ?? "System").appLocalized(language))
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            if showingSystemMenu {
                                Button {
                                    refreshTopMenu()
                                } label: {
                                    Image(systemName: "arrow.clockwise")
                                .foregroundStyle(viewModel.autoRefresh ? Color.primary : Color.secondary)
                                }
                            } else {
                                Button {
                                    showingSystemMenu = true
                                    hideSettingsSearch()
                                } label: {
                                    Label("返回", systemImage: "chevron.left")
                                }
                            }
                        }
                        ToolbarItem(placement: .primaryAction) {
                            if showingSystemMenu {
                                Button {
                                    showSettingsSearch()
                                } label: {
                                    Image(systemName: "magnifyingglass")
                                }
                            } else if !viewModel.visibleDevices.isEmpty {
                                Button {
                                    refreshVisibleSystemPage()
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
                    .onChange(of: viewModel.appSearchTarget) {
                        handleAppSearchTarget()
                    }
                    .onAppear {
                        handleAppSearchTarget()
                    }
                    .alert("Restart router?".appLocalized(language), isPresented: pendingRebootPresented) {
                        Button("Confirm".appLocalized(language), role: .destructive) {
                            confirmPendingReboot()
                        }
                        Button("Cancel".appLocalized(language), role: .cancel) {
                            pendingRebootDevice = nil
                        }
                    } message: {
                        Text(verbatim: String(format: "This will restart %@.".appLocalized(language), pendingRebootDevice?.name ?? "the router".appLocalized(language)))
                    }
                    .task(id: systemAutoRefreshTaskID) {
                        guard viewModel.selectedSection == .system, viewModel.autoRefresh, !isSystemEditorPresented else { return }
                        while !Task.isCancelled {
                            try? await Task.sleep(for: .seconds(viewModel.normalizedAutoRefreshIntervalSeconds))
                            guard !Task.isCancelled else { break }
                            if showingSystemMenu {
                                refreshSystemMenu(showLoading: false)
                            } else {
                                refreshVisibleSystemPage(showLoading: false)
                            }
                        }
                    }
                }
            }
        }
        .fullScreenCover(item: $routerPasswordDevice) { device in
            RouterPasswordEditorView(device: device)
        }
        .fullScreenCover(item: $passwordPolicyDevice) { device in
            PasswordPolicyEditorView(device: device)
        }
        .fullScreenCover(item: $sshAccessDevice) { device in
            SshAccessEditorView(device: device)
        }
        .fullScreenCover(item: $httpAccessDevice) { device in
            HttpAccessEditorView(device: device)
        }
        .fullScreenCover(item: $sshKeysDevice) { device in
            SshKeysEditorView(device: device)
        }
        .fullScreenCover(item: $repoKeysDevice) { device in
            RepoKeysEditorView(device: device)
        }
        .fullScreenCover(item: $pluginsDevice) { device in
            PluginsEditorView(device: device)
        }
        .fullScreenCover(item: $systemGeneralDevice) { device in
            SystemGeneralEditorView(device: device)
        }
        .fullScreenCover(item: $systemLoggingDevice) { device in
            SystemLoggingEditorView(device: device)
        }
        .fullScreenCover(item: $systemTimeDevice) { device in
            SystemTimeSynchronizationEditorView(device: device)
        }
        .fullScreenCover(item: $systemLanguageDevice) { device in
            SystemLanguageStyleEditorView(device: device)
        }
        .fullScreenCover(isPresented: $showingAppSettings) {
            AppSettingsEditorView()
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

    private var pendingRebootPresented: Binding<Bool> {
        Binding(
            get: { pendingRebootDevice != nil },
            set: { isPresented in
                if !isPresented {
                    pendingRebootDevice = nil
                }
            }
        )
    }

    private func openSystemPage(_ page: SystemPage) {
        if page == .reboot {
            pendingRebootDevice = viewModel.visibleDevices.first
            hideSettingsSearch()
            return
        }
        selectedPageID = page.rawValue
        showingSystemMenu = false
    }

    private func confirmPendingReboot() {
        guard let device = pendingRebootDevice else { return }
        pendingRebootDevice = nil
        viewModel.reboot(device)
    }

    private func refreshTopMenu() {
        viewModel.setAutoRefresh(!viewModel.autoRefresh)
    }

    private var systemAutoRefreshTaskID: String {
        [
            "\(viewModel.autoRefresh)",
            "\(viewModel.normalizedAutoRefreshIntervalSeconds)",
            viewModel.selectedSection.rawValue,
            showingSystemMenu ? "menu" : "page",
            selectedPageID,
            isSystemEditorPresented ? "editing" : "idle",
            viewModel.visibleDevices.map(\.guid).joined(separator: ",")
        ].joined(separator: "|")
    }

    private var isSystemEditorPresented: Bool {
        systemGeneralDevice != nil
            || systemLoggingDevice != nil
            || systemTimeDevice != nil
            || systemLanguageDevice != nil
            || routerPasswordDevice != nil
            || passwordPolicyDevice != nil
            || sshAccessDevice != nil
            || httpAccessDevice != nil
            || sshKeysDevice != nil
            || repoKeysDevice != nil
            || pluginsDevice != nil
            || showingAppSettings
    }

    private var selectedPage: SystemPage? {
        SystemPage.allCases.first { $0.rawValue == selectedPageID }
    }

    private func systemPageDetailDescription(_ page: SystemPage) -> String? {
        switch page {
        case .scheduledTasks:
            "This is the system crontab in which scheduled tasks can be defined."
        case .ledConfiguration:
            "Load LED configuration to view available LEDs, triggers and configured LED actions."
        case .backupFlash:
            page.description
        default:
            nil
        }
    }

    private func devicesForSystemPage(_ page: SystemPage) -> [Device] {
        Array(viewModel.visibleDevices.prefix(1))
    }

    private func refreshVisibleSystemPage(showLoading: Bool = true) {
        guard let selectedPage else { return }
        for device in devicesForSystemPage(selectedPage) {
            refreshSystemPage(selectedPage, device: device, showLoading: showLoading)
        }
    }

    private func refreshSystemMenu(showLoading: Bool = true) {
        for device in viewModel.visibleDevices {
            viewModel.refreshDeviceCapabilities(device, showDetail: false, showLoading: showLoading)
        }
    }

    private func refreshSystemPage(_ page: SystemPage, device: Device, showLoading: Bool) {
        switch page {
        case .system:
            viewModel.loadSystemTabState(device, showLoading: showLoading)
        case .administration:
            viewModel.loadAdministrationState(device, showLoading: showLoading)
        case .software:
            break
        case .startup:
            viewModel.loadStartupState(device, showLoading: showLoading)
        case .scheduledTasks:
            viewModel.loadScheduledTasksState(device, showLoading: showLoading)
        case .mountPoints:
            viewModel.loadMountPointsState(device, showLoading: showLoading)
        case .ledConfiguration:
            viewModel.loadLedConfigurationState(device, showLoading: showLoading)
        case .attendedSysupgrade:
            viewModel.loadAttendedSysupgradeState(device, showLoading: showLoading)
        case .backupFlash:
            viewModel.loadFirmwareState(device, showLoading: showLoading)
        case .reboot:
            break
        }
    }

    private func handleAppSearchTarget() {
        guard let device = viewModel.visibleDevices.first else { return }
        switch viewModel.appSearchTarget {
        case .systemPage(let rawValue):
            if let page = SystemPage.allCases.first(where: { $0.rawValue == rawValue }) {
                openSystemPage(page)
            } else {
                selectedPageID = rawValue
                showingSystemMenu = false
            }
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
        case .systemEditor(let id):
            openSystemEditor(id, device: device)
            hideSettingsSearch()
            viewModel.appSearchTarget = nil
        default:
            break
        }
    }

    private func openSystemEditor(_ id: String, device: Device) {
        switch id {
        case "general":
            selectedPageID = SystemPage.system.rawValue
            showingSystemMenu = false
            systemGeneralDevice = device
        case "logging":
            selectedPageID = SystemPage.system.rawValue
            showingSystemMenu = false
            systemLoggingDevice = device
        case "time":
            selectedPageID = SystemPage.system.rawValue
            showingSystemMenu = false
            systemTimeDevice = device
        case "language":
            selectedPageID = SystemPage.system.rawValue
            showingSystemMenu = false
            systemLanguageDevice = device
        case "router-password":
            selectedPageID = SystemPage.administration.rawValue
            showingSystemMenu = false
            routerPasswordDevice = device
        case "password-policy":
            selectedPageID = SystemPage.administration.rawValue
            showingSystemMenu = false
            passwordPolicyDevice = device
        case "ssh-access":
            selectedPageID = SystemPage.administration.rawValue
            showingSystemMenu = false
            sshAccessDevice = device
        case "http-access":
            selectedPageID = SystemPage.administration.rawValue
            showingSystemMenu = false
            httpAccessDevice = device
        case "ssh-keys":
            selectedPageID = SystemPage.administration.rawValue
            showingSystemMenu = false
            sshKeysDevice = device
        case "repo-keys":
            selectedPageID = SystemPage.administration.rawValue
            showingSystemMenu = false
            repoKeysDevice = device
        case "plugins":
            selectedPageID = SystemPage.administration.rawValue
            showingSystemMenu = false
            pluginsDevice = device
        case "app-settings":
            showingAppSettings = true
        default:
            break
        }
    }

    private func hasPasswordPolicy(_ device: Device) -> Bool {
        viewModel.hasLuciMenu("admin/system/admin/pwpolicy", for: device) || viewModel.hasConfig("rpcd", for: device)
    }

    private func hasDropbear(_ device: Device) -> Bool {
        viewModel.hasLuciMenu("admin/system/admin/dropbear", for: device)
            || viewModel.hasConfig("dropbear", for: device)
            || viewModel.hasExecutable("/usr/sbin/dropbear", for: device)
    }

    private func hasHttpAccess(_ device: Device) -> Bool {
        viewModel.hasLuciMenu("admin/system/admin/uhttpd", for: device)
            || viewModel.hasConfig("uhttpd", for: device)
            || viewModel.hasExecutable("/usr/sbin/uhttpd", for: device)
    }

    private func hasRepoKeys(_ device: Device) -> Bool {
        viewModel.hasLuciMenu("admin/system/admin/repokeys", for: device)
            || viewModel.hasDirectory("/etc/opkg/keys", for: device)
            || viewModel.hasDirectory("/etc/apk/keys", for: device)
    }

    private func hasPlugins(_ device: Device) -> Bool {
        viewModel.hasLuciMenu("admin/system/plugins", for: device) || viewModel.hasConfig("luci_plugins", for: device)
    }

    @ViewBuilder
    private func systemPageContent(_ page: SystemPage, device: Device) -> some View {
        switch page {
        case .system:
            SystemSettingsPanel(
                device: device,
                searchText: "",
                onEditGeneral: { systemGeneralDevice = device },
                onEditLogging: { systemLoggingDevice = device },
                onEditTime: { systemTimeDevice = device },
                onEditLanguage: { systemLanguageDevice = device }
            )
        case .administration:
            AdministrationPanel(
                device: device,
                searchText: "",
                onEditRouterPassword: { routerPasswordDevice = device },
                onEditPasswordPolicy: { passwordPolicyDevice = device },
                onEditSshAccess: { sshAccessDevice = device },
                onEditHttpAccess: { httpAccessDevice = device },
                onEditSshKeys: { sshKeysDevice = device },
                onEditRepoKeys: { repoKeysDevice = device },
                onEditPlugins: { pluginsDevice = device },
                onEditAppSettings: { showingAppSettings = true }
            )
        case .software:
            SoftwarePanel(device: device)
        case .startup:
            StartupPanel(device: device)
        case .scheduledTasks:
            ScheduledTasksPanel(device: device)
        case .mountPoints:
            MountPointsPanel(device: device)
        case .ledConfiguration:
            LedConfigurationPanel(device: device)
        case .attendedSysupgrade:
            AttendedSysupgradePanel(device: device)
        case .backupFlash:
            BackupFlashPanel(device: device)
        case .reboot:
            RebootPanel(device: device)
        }
    }

    private var availablePages: [SystemPage] {
        let pages = Set(viewModel.visibleDevices.flatMap { viewModel.systemPages(for: $0) })
        let ordered = SystemPage.allCases.filter { pages.contains($0) }
        if !ordered.contains(where: { $0.rawValue == selectedPageID }), let first = ordered.first {
            Task { @MainActor in selectedPageID = first.rawValue }
        }
        return ordered
    }
}

extension SystemPage {
    var usesStandaloneDetailRows: Bool {
        switch self {
        case .software, .startup, .mountPoints, .attendedSysupgrade:
            true
        default:
            false
        }
    }

    var description: String {
        switch self {
        case .system: "Configure hostname, time, language, logging, and core system properties."
        case .administration: "Manage router access, SSH settings, and administrator credentials."
        case .software: "Review installed packages, search available packages, and check updates."
        case .startup: "Control init scripts and inspect services started during boot."
        case .scheduledTasks: "View and edit cron jobs used for recurring router tasks."
        case .mountPoints: "Inspect mounted filesystems and storage-related configuration."
        case .ledConfiguration: "Configure router LEDs and their trigger behavior."
        case .attendedSysupgrade: "Check attended upgrade status and firmware upgrade helpers."
        case .backupFlash: "Create backups, restore archives, or prepare firmware flashing."
        case .reboot: "Restart the router from the system control page."
        }
    }

    var iconColor: Color {
        switch self {
        case .system: .blue
        case .administration: .indigo
        case .software: .orange
        case .startup: .green
        case .scheduledTasks: .purple
        case .mountPoints: .teal
        case .ledConfiguration: .yellow
        case .attendedSysupgrade: .cyan
        case .backupFlash: .brown
        case .reboot: .red
        }
    }
}

struct SystemPageMenu: View {
    @Environment(\.appLanguageID) private var language
    var pages: [SystemPage]
    var onSelect: (SystemPage) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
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

                if index < pages.count - 1 {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
    }
}

struct SystemPagePicker: View {
    @Environment(\.appLanguageID) private var language
    @Binding var selectedPageID: String
    var pages: [SystemPage]

    var body: some View {
        Picker("System Page".appLocalized(language), selection: $selectedPageID) {
            ForEach(pages) { page in
                Label(page.rawValue.appLocalized(language), systemImage: page.symbol)
                    .tag(page.rawValue)
            }
        }
        .pickerStyle(.menu)
    }
}
