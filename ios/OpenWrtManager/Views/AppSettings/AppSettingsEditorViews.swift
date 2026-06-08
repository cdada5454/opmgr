import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SettingsContent: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var embedded: Bool
    @State private var editingDevice: Device?
    @State private var editingIdentity: Identity?
    @State private var deviceEditorReturnAnchor: String?
    @State private var pendingScrollAnchor: String?
    @State private var deletingTarget: AppSettingsDeleteTarget?

    var body: some View {
        Group {
            if embedded {
                embeddedSettings
            } else {
                standaloneSettings
            }
        }
        .sheet(item: $editingDevice) { device in
            DeviceEditorView(device: device, identities: viewModel.identities) { saved in
                let returnAnchor = deviceEditorReturnAnchor ?? appSettingsAddDeviceAnchor
                viewModel.saveDevice(saved)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    pendingScrollAnchor = returnAnchor
                }
            }
        }
        .sheet(item: $editingIdentity) { identity in
            IdentityEditorView(identity: identity) { saved in
                viewModel.saveIdentity(saved)
            }
        }
        .alert(deleteAlertTitle.appLocalized(language), isPresented: deletingTargetPresented) {
            Button("Confirm".appLocalized(language), role: .destructive) {
                switch deletingTarget {
                case .device(let deletingDevice):
                    viewModel.deleteDevice(deletingDevice)
                case .identity(let deletingIdentity):
                    viewModel.deleteIdentity(deletingIdentity)
                case nil:
                    break
                }
                deletingTarget = nil
            }
            Button("Cancel".appLocalized(language), role: .cancel) {
                deletingTarget = nil
            }
        } message: {
            Text(verbatim: deleteAlertMessage)
        }
    }

    private var standaloneSettings: some View {
        ScrollViewReader { proxy in
            List {
                overviewRefreshSettings
                    .id("settings-overview")
                appearanceSettings
                    .id("settings-appearance")
                languageSettings
                    .id("settings-language")
                deviceSettings
                    .id("settings-devices")
                identitySettings
                    .id("settings-identities")
            }
            .navigationTitle("App Settings".appLocalized(language))
            .onChange(of: pendingScrollAnchor) { _, anchor in
                guard let anchor else { return }
                DispatchQueue.main.async {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        proxy.scrollTo(anchor, anchor: .center)
                    }
                    pendingScrollAnchor = nil
                }
            }
        }
    }

    @ViewBuilder
    private var embeddedSettings: some View {
        DisclosureGroup("Overview Refresh".appLocalized(language)) {
            overviewRefreshControls
        }
        DisclosureGroup("Appearance".appLocalized(language)) {
            appearanceControls
        }
        DisclosureGroup("Language".appLocalized(language)) {
            languageControls
        }
        DisclosureGroup("Devices".appLocalized(language)) {
            deviceControls
        }
        DisclosureGroup("Identities".appLocalized(language)) {
            identityControls
        }
    }

    private var overviewRefreshSettings: some View {
        Section {
            overviewRefreshControls
        } header: {
            Text(verbatim: "Configure local app preferences, devices, and identities.".appLocalized(language))
        }
    }

    private var appearanceSettings: some View {
        Section("Appearance".appLocalized(language)) {
            appearanceControls
        }
    }

    private var languageSettings: some View {
        Section("Language".appLocalized(language)) {
            languageControls
        }
    }

    private var deviceSettings: some View {
        Section("Devices".appLocalized(language)) {
            deviceControls
        }
    }

    private var identitySettings: some View {
        Section("Identities".appLocalized(language)) {
            identityControls
        }
    }

    @ViewBuilder
    private var overviewRefreshControls: some View {
        SystemSettingControlRow(title: "Auto refresh", longPressText: viewModel.autoRefresh ? "Enabled" : "Disabled") {
            Toggle("Auto refresh".appLocalized(language), isOn: Binding(
                get: { viewModel.autoRefresh },
                set: { viewModel.setAutoRefresh($0) }
            ))
            .labelsHidden()
        }
        SystemSettingControlRow(title: "Refresh interval", longPressText: refreshIntervalTitle(viewModel.autoRefreshSeconds)) {
            Picker("Refresh interval".appLocalized(language), selection: Binding(
                get: { viewModel.autoRefreshSeconds },
                set: { viewModel.setAutoRefresh(viewModel.autoRefresh, seconds: $0) }
            )) {
                ForEach(overviewRefreshIntervals, id: \.seconds) { interval in
                    Text(verbatim: interval.title.appLocalized(language)).tag(interval.seconds)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .disabled(!viewModel.autoRefresh)
        }
    }

    private var appearanceControls: some View {
        SystemSettingControlRow(title: "Dark theme", longPressText: viewModel.darkTheme ? "Enabled" : "Disabled") {
            Toggle("Dark theme".appLocalized(language), isOn: Binding(get: { viewModel.darkTheme }, set: { viewModel.setDarkTheme($0) }))
                .labelsHidden()
        }
    }

    private var languageControls: some View {
        SystemSettingControlRow(title: "Language", longPressText: appLanguageTitle(viewModel.appLanguage)) {
            Picker("Language".appLocalized(language), selection: Binding(
                get: { viewModel.appLanguage },
                set: { viewModel.setAppLanguage($0) }
            )) {
                Text(verbatim: "English".appLocalized(language)).tag("en")
                Text("中文").tag("zh-Hans")
            }
            .labelsHidden()
            .pickerStyle(.menu)
        }
    }

    @ViewBuilder
    private var deviceControls: some View {
        if viewModel.devices.isEmpty {
            Text(verbatim: "No devices configured".appLocalized(language))
                .foregroundStyle(.secondary)
        }
        ForEach(viewModel.devices) { device in
            VStack(alignment: .leading) {
                Text(device.name)
                Text(device.baseURLString())
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !device.tag.isEmpty {
                    Text(device.tag)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .gesture(
                LongPressGesture(minimumDuration: 0.45)
                    .exclusively(before: TapGesture())
                    .onEnded { result in
                        switch result {
                        case .first:
                            deletingTarget = .device(device)
                        case .second:
                            deviceEditorReturnAnchor = appSettingsDeviceAnchor(device.guid)
                            editingDevice = device
                        }
                    }
            )
            .id(appSettingsDeviceAnchor(device.guid))
        }
        .onDelete { offsets in
            offsets.map { viewModel.devices[$0] }.forEach(viewModel.deleteDevice)
        }
        Button {
            deviceEditorReturnAnchor = appSettingsAddDeviceAnchor
            editingDevice = Device()
        } label: {
            Label("Add Device".appLocalized(language), systemImage: "plus")
        }
        .id(appSettingsAddDeviceAnchor)
    }

    @ViewBuilder
    private var identityControls: some View {
        if viewModel.identities.isEmpty {
            Text(verbatim: "No identities configured".appLocalized(language))
                .foregroundStyle(.secondary)
        }
        ForEach(viewModel.identities) { identity in
            VStack(alignment: .leading) {
                Text(identity.name)
                Text(identity.username)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .gesture(
                LongPressGesture(minimumDuration: 0.45)
                    .exclusively(before: TapGesture())
                    .onEnded { result in
                        switch result {
                        case .first:
                            deletingTarget = .identity(identity)
                        case .second:
                            editingIdentity = identity
                        }
                    }
            )
        }
        .onDelete { offsets in
            offsets.map { viewModel.identities[$0] }.forEach(viewModel.deleteIdentity)
        }
        Button {
            editingIdentity = Identity()
        } label: {
            Label("Add Identity".appLocalized(language), systemImage: "plus")
        }
    }

    private func refreshIntervalTitle(_ seconds: Int) -> String {
        overviewRefreshIntervals.first { $0.seconds == seconds }?.title ?? "\(seconds)s"
    }

    private func appLanguageTitle(_ language: String) -> String {
        switch language {
        case "zh-Hans": "中文"
        default: "English"
        }
    }

    private var deletingTargetPresented: Binding<Bool> {
        Binding(
            get: { deletingTarget != nil },
            set: { isPresented in
                if !isPresented {
                    deletingTarget = nil
                }
            }
        )
    }

    private var deleteAlertTitle: String {
        switch deletingTarget {
        case .device:
            "Delete device?"
        case .identity:
            "Delete identity?"
        case nil:
            "Delete?"
        }
    }

    private var deleteAlertMessage: String {
        switch deletingTarget {
        case .device(let device):
            String(format: "Delete %@?".appLocalized(language), device.name)
        case .identity(let identity):
            String(format: "Delete %@?".appLocalized(language), identity.name)
        case nil:
            ""
        }
    }
}

private enum AppSettingsDeleteTarget {
    case device(Device)
    case identity(Identity)
}

private let appSettingsAddDeviceAnchor = "settings-add-device"

private func appSettingsDeviceAnchor(_ guid: String) -> String {
    "settings-device-\(guid)"
}

struct AppSettingsEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language

    var body: some View {
        NavigationStack {
            SettingsContent(embedded: false)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel".appLocalized(language)) { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done".appLocalized(language)) { dismiss() }
                    }
                }
        }
    }
}

struct OverviewRefreshInterval {
    var seconds: Int
    var title: String
}

let overviewRefreshIntervals: [OverviewRefreshInterval] = overviewRefreshSecondOptions.map { seconds in
    OverviewRefreshInterval(seconds: seconds, title: seconds == 5 ? "\(seconds)s (LuCI default)" : "\(seconds)s")
}

struct DeviceEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @State private var device: Device
    @State private var isCheckingConnectivity = false
    @State private var connectivityResult: DeviceConnectivityResult?
    @State private var showingConnectivityResult = false
    @State private var connectivityTask: Task<Void, Never>?
    @State private var isCheckingAuthentication = false
    @State private var authenticationResult: AuthResult?
    @State private var authenticationMessage = ""
    @State private var showingAuthenticationResult = false
    @State private var authenticationTask: Task<Void, Never>?
    var identities: [Identity]
    var onSave: (Device) -> Void

    init(device: Device, identities: [Identity], onSave: @escaping (Device) -> Void) {
        self._device = State(initialValue: device)
        self.identities = identities
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingControlRow(title: "Display name", longPressText: device.displayName) {
                        TextField("Display name".appLocalized(language), text: $device.displayName)
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Address", longPressText: device.address) {
                        TextField("Address".appLocalized(language), text: $device.address)
                            .routerTextInput()
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Port", longPressText: device.port) {
                        TextField("Port".appLocalized(language), text: $device.port)
                            .numericInput()
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Tag", longPressText: device.tag) {
                        TextField("Tag".appLocalized(language), text: $device.tag)
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Use HTTPS", longPressText: device.useSecureConnection ? "Enabled" : "Disabled") {
                        Toggle("Use HTTPS".appLocalized(language), isOn: $device.useSecureConnection)
                            .labelsHidden()
                    }
                    SystemSettingControlRow(title: "Trust self-signed certificate", longPressText: device.ignoreBadCertificate ? "Enabled" : "Disabled") {
                        Toggle("Trust self-signed certificate".appLocalized(language), isOn: $device.ignoreBadCertificate)
                            .labelsHidden()
                    }
                    if let hash = device.pinnedCertificateHash, !hash.isEmpty {
                        AdministrationReadOnlyRow(title: "Pinned SHA-1", value: hash)
                    }
                    Button {
                        checkConnectivity()
                    } label: {
                        HStack(alignment: .center, spacing: 12) {
                            Text(verbatim: "Connectivity".appLocalized(language))
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                                .frame(width: 178, alignment: .leading)
                                .layoutPriority(2)

                            Spacer(minLength: 8)

                            if isCheckingConnectivity {
                                ProgressView()
                            } else {
                                Text(verbatim: "Check".appLocalized(language))
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } header: {
                    Text(verbatim: "Router".appLocalized(language))
                }

                Section {
                    DeviceIdentityMenuRow(
                        selectedIdentityName: selectedIdentityName,
                        identities: identities,
                        selection: $device.identityGuid
                    )
                    Button {
                        checkAuthentication()
                    } label: {
                        HStack(alignment: .center, spacing: 12) {
                            Text(verbatim: "Authentication".appLocalized(language))
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                                .frame(width: 178, alignment: .leading)
                                .layoutPriority(2)

                            Spacer(minLength: 8)

                            if isCheckingAuthentication {
                                ProgressView()
                            } else {
                                Text(verbatim: "Test".appLocalized(language))
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } header: {
                    Text(verbatim: "Identity".appLocalized(language))
                }

                Section {
                    SystemSettingControlRow(title: "WIFI Interfaces", longPressText: device.wifiDevices.joined(separator: ", ")) {
                        TextField("Comma-separated names".appLocalized(language), text: Binding(
                            get: { device.wifiDevices.joined(separator: ", ") },
                            set: { device.wifiDevices = $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty } }
                        ))
                        .routerTextInput()
                        .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text(verbatim: "WIFI Interfaces".appLocalized(language))
                }
            }
            .navigationTitle((device.guid.isEmpty ? "Add Device" : "Device").appLocalized(language))
            .sheet(isPresented: $showingConnectivityResult, onDismiss: cancelConnectivityCheck) {
                DeviceConnectivityCheckSheet(
                    target: device.baseURLString(),
                    isChecking: isCheckingConnectivity,
                    result: connectivityResult,
                    onClose: {
                        cancelConnectivityCheck()
                        showingConnectivityResult = false
                    }
                )
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $showingAuthenticationResult, onDismiss: cancelAuthenticationCheck) {
                DeviceAuthenticationCheckSheet(
                    target: device.baseURLString(),
                    identityName: selectedIdentityName,
                    isChecking: isCheckingAuthentication,
                    result: authenticationResult,
                    message: authenticationMessage,
                    onClose: {
                        cancelAuthenticationCheck()
                        showingAuthenticationResult = false
                    }
                )
                .presentationDetents([.medium])
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        onSave(device)
                        dismiss()
                    }
                    .disabled(device.address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private var selectedIdentityName: String {
        identities.first { $0.guid == device.identityGuid }?.name ?? "None".appLocalized(language)
    }

    private func checkConnectivity() {
        connectivityTask?.cancel()
        let trimmedAddress = device.address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAddress.isEmpty else {
            isCheckingConnectivity = false
            connectivityResult = DeviceConnectivityResult(
                baseURL: "",
                baseStatusCode: nil,
                baseError: "Address is required before checking connectivity.",
                luciURL: nil,
                luciStatusCode: nil,
                luciError: nil,
                status: .error,
                luciDetected: false,
                message: "Address is required before checking connectivity."
            )
            showingConnectivityResult = true
            return
        }

        isCheckingConnectivity = true
        connectivityResult = nil
        showingConnectivityResult = true
        let client = OpenWrtClient(device: device, identity: nil) { hash in
            Task { @MainActor in
                if device.pinnedCertificateHash?.isEmpty != false {
                    device.pinnedCertificateHash = hash
                }
            }
        }
        connectivityTask = Task {
            let result = await client.checkConnectivity()
            guard !Task.isCancelled else { return }
            await MainActor.run {
                connectivityResult = result
                isCheckingConnectivity = false
                connectivityTask = nil
            }
        }
    }

    private func cancelConnectivityCheck() {
        connectivityTask?.cancel()
        connectivityTask = nil
        isCheckingConnectivity = false
    }

    private func checkAuthentication() {
        authenticationTask?.cancel()
        let trimmedAddress = device.address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAddress.isEmpty else {
            isCheckingAuthentication = false
            authenticationResult = AuthResult(status: .error, session: nil)
            authenticationMessage = "Address is required before testing authentication."
            showingAuthenticationResult = true
            return
        }
        guard let identity = identities.first(where: { $0.guid == device.identityGuid }) else {
            isCheckingAuthentication = false
            authenticationResult = AuthResult(status: .forbidden, session: nil)
            authenticationMessage = "Select an identity before testing authentication."
            showingAuthenticationResult = true
            return
        }

        isCheckingAuthentication = true
        authenticationResult = nil
        authenticationMessage = ""
        showingAuthenticationResult = true
        let client = OpenWrtClient(device: device, identity: identity) { hash in
            Task { @MainActor in
                if device.pinnedCertificateHash?.isEmpty != false {
                    device.pinnedCertificateHash = hash
                }
            }
        }
        authenticationTask = Task {
            let result = await client.authenticate()
            guard !Task.isCancelled else { return }
            await MainActor.run {
                authenticationResult = result
                authenticationMessage = result.status == .ok ? "Authentication succeeded." : result.status.message
                isCheckingAuthentication = false
                authenticationTask = nil
            }
        }
    }

    private func cancelAuthenticationCheck() {
        authenticationTask?.cancel()
        authenticationTask = nil
        isCheckingAuthentication = false
    }
}

private struct DeviceConnectivityCheckSheet: View {
    @Environment(\.appLanguageID) private var language
    var target: String
    var isChecking: Bool
    var result: DeviceConnectivityResult?
    var onClose: () -> Void
    @State private var copiedResult = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if isChecking {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text(verbatim: String(format: "Checking %@...".appLocalized(language), target))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                    } else if let result {
                        ConnectivityStatusRow(
                            title: "Target Web",
                            status: result.baseError == nil ? "Reachable" : "Not reachable",
                            detail: result.baseStatusCode.map { "HTTP \($0)" } ?? result.baseError ?? result.baseURL,
                            isReachable: result.baseError == nil
                        )
                        ConnectivityStatusRow(
                            title: "LuCI Page",
                            status: result.luciDetected ? "Reachable" : "Not reachable",
                            detail: result.luciStatusCode.map { "HTTP \($0)" } ?? result.luciError ?? "/cgi-bin/luci/",
                            isReachable: result.luciDetected
                        )
                    } else {
                        Text(verbatim: String(format: "Ready to check %@.".appLocalized(language), target))
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text(verbatim: "Result".appLocalized(language))
                }

                if let result {
                    Section("Detail".appLocalized(language)) {
                        Text(verbatim: result.message.appLocalized(language))
                        if !result.baseURL.isEmpty {
                            DetailLine(title: "Target URL", value: result.baseURL)
                        }
                        if let baseError = result.baseError {
                            DetailLine(title: "Target Error", value: baseError)
                        }
                        if let luciURL = result.luciURL {
                            DetailLine(title: "LuCI URL", value: luciURL)
                        }
                        if let luciError = result.luciError {
                            DetailLine(title: "LuCI Error", value: luciError)
                        }
                    }
                }
            }
            .navigationTitle("Connectivity Check".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .bottomBar) {
                    Button((copiedResult ? "Copied" : "Copy Result").appLocalized(language)) {
                        copyResult()
                    }
                    .disabled(result == nil)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close".appLocalized(language)) {
                        onClose()
                    }
                }
            }
        }
    }

    private func copyResult() {
        guard let result else { return }
        UIPasteboard.general.string = result.copyText(target: target, language: language)
        copiedResult = true
    }
}

private struct DeviceAuthenticationCheckSheet: View {
    @Environment(\.appLanguageID) private var language
    var target: String
    var identityName: String
    var isChecking: Bool
    var result: AuthResult?
    var message: String
    var onClose: () -> Void
    @State private var copiedResult = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if isChecking {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text(verbatim: String(format: "Testing %@ on %@...".appLocalized(language), identityName, target))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                    } else if let result {
                        ConnectivityStatusRow(
                            title: "Authentication",
                            status: result.status == .ok ? "Succeeded" : "Failed",
                            detail: message.ifBlank(result.status.message),
                            isReachable: result.status == .ok
                        )
                    } else {
                        Text(verbatim: String(format: "Ready to test %@ on %@.".appLocalized(language), identityName, target))
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text(verbatim: "Result".appLocalized(language))
                }

                Section("Detail".appLocalized(language)) {
                    DetailLine(title: "Target URL", value: target)
                    DetailLine(title: "Identity", value: identityName)
                    if let result {
                        DetailLine(title: "Status", value: result.status.message, localizesValue: true)
                        if result.session?.isEmpty == false {
                            DetailLine(title: "Session", value: "Received", localizesValue: true)
                        }
                    }
                    if !message.isEmpty {
                        DetailLine(title: "Message", value: message, localizesValue: true)
                    }
                }
            }
            .navigationTitle("Authentication Test".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .bottomBar) {
                    Button((copiedResult ? "Copied" : "Copy Result").appLocalized(language)) {
                        copyResult()
                    }
                    .disabled(result == nil && message.isEmpty)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close".appLocalized(language)) {
                        onClose()
                    }
                }
            }
        }
    }

    private func copyResult() {
        var lines = [
            "Authentication Test".appLocalized(language),
            "\("Target".appLocalized(language)): \(target)",
            "\("Identity".appLocalized(language)): \(identityName)"
        ]
        if let result {
            lines.append("\("Status".appLocalized(language)): \(result.status.message.appLocalized(language))")
            lines.append("\("Session".appLocalized(language)): \((result.session?.isEmpty == false ? "Received" : "None").appLocalized(language))")
        }
        if !message.isEmpty {
            lines.append("\("Message".appLocalized(language)): \(message.appLocalized(language))")
        }
        UIPasteboard.general.string = lines.joined(separator: "\n")
        copiedResult = true
    }
}

private extension DeviceConnectivityResult {
    func copyText(target: String, language: String) -> String {
        var lines = [
            "Connectivity Check".appLocalized(language),
            "\("Target".appLocalized(language)): \(target)",
            "\("Status".appLocalized(language)): \(status.message.appLocalized(language))",
            "\("LuCI Detected".appLocalized(language)): \((luciDetected ? "Yes" : "No").appLocalized(language))",
            "\("Message".appLocalized(language)): \(message.appLocalized(language))"
        ]
        if !baseURL.isEmpty {
            lines.append("\("Target URL".appLocalized(language)): \(baseURL)")
        }
        if let baseStatusCode {
            lines.append("\("Target HTTP".appLocalized(language)): \(baseStatusCode)")
        }
        if let baseError {
            lines.append("\("Target Error".appLocalized(language)): \(baseError.appLocalized(language))")
        }
        if let luciURL {
            lines.append("\("LuCI URL".appLocalized(language)): \(luciURL)")
        }
        if let luciStatusCode {
            lines.append("\("LuCI HTTP".appLocalized(language)): \(luciStatusCode)")
        }
        if let luciError {
            lines.append("\("LuCI Error".appLocalized(language)): \(luciError.appLocalized(language))")
        }
        return lines.joined(separator: "\n")
    }
}

private struct DetailLine: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    var localizesValue = false

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(verbatim: title.appLocalized(language))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(verbatim: localizesValue ? value.appLocalized(language) : value)
                .font(.caption)
                .foregroundStyle(.primary)
                .textSelection(.enabled)
        }
        .padding(.vertical, 2)
    }
}

private struct ConnectivityStatusRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var status: String
    var detail: String
    var isReachable: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: isReachable ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(isReachable ? .green : .red)
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: title.appLocalized(language))
                    .font(.body.weight(.semibold))
                Text(verbatim: detail.appLocalized(language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(verbatim: status.appLocalized(language))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isReachable ? .green : .red)
        }
        .padding(.vertical, 4)
    }
}

private struct DeviceIdentityMenuRow: View {
    @Environment(\.appLanguageID) private var language
    var selectedIdentityName: String
    var identities: [Identity]
    @Binding var selection: String
    @State private var showingFullText = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(verbatim: "Identity".appLocalized(language))
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(width: 178, alignment: .leading)
                .layoutPriority(2)

            Menu {
                Button("None".appLocalized(language)) {
                    selection = ""
                }

                ForEach(identities) { identity in
                    Button(identity.name) {
                        selection = identity.guid
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(verbatim: selectedIdentityName.appLocalized(language))
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .font(.body)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .contentShape(Rectangle())
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.45) {
            showingFullText = true
        }
        .alert("Identity".appLocalized(language), isPresented: $showingFullText) {
            Button("OK".appLocalized(language), role: .cancel) { }
        } message: {
            Text(selectedIdentityName)
        }
    }
}

struct IdentityEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @State private var identity: Identity
    var onSave: (Identity) -> Void

    init(identity: Identity, onSave: @escaping (Identity) -> Void) {
        self._identity = State(initialValue: identity)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingControlRow(title: "Display name", longPressText: identity.displayName) {
                        TextField("Display name".appLocalized(language), text: $identity.displayName)
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Username", longPressText: identity.username) {
                        TextField("Username".appLocalized(language), text: $identity.username)
                            .routerTextInput()
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Password") {
                        SecureField("Password".appLocalized(language), text: $identity.password)
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text(verbatim: "Identity".appLocalized(language))
                }
            }
            .navigationTitle((identity.guid.isEmpty ? "Add Identity" : "Identity").appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        onSave(identity)
                        dismiss()
                    }
                    .disabled(identity.username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
