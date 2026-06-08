import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SystemSettingsPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var searchText: String
    var onEditGeneral: () -> Void
    var onEditLogging: () -> Void
    var onEditTime: () -> Void
    var onEditLanguage: () -> Void

    var state: SystemSettingsState { viewModel.systemSettingsStates[device.guid] ?? SystemSettingsState() }
    var visibleEntries: [SettingsEntryItem] {
        [
            SettingsEntryItem(
                id: "general",
                title: "General Settings",
                systemImage: "gearshape",
                iconColor: .blue,
                description: "Here you can configure the basic aspects of your device like its hostname or the timezone.",
                action: onEditGeneral
            ),
            SettingsEntryItem(
                id: "logging",
                title: "Logging",
                systemImage: "doc.text",
                iconColor: .orange,
                description: "Configure system log storage, remote log forwarding, and log output levels.",
                action: onEditLogging
            ),
            SettingsEntryItem(
                id: "time",
                title: "Time Synchronization",
                systemImage: "clock",
                iconColor: .purple,
                description: "Configure local time, NTP client behavior, and upstream NTP server candidates.",
                action: onEditTime
            ),
            SettingsEntryItem(
                id: "language",
                title: "Language and Style",
                systemImage: "paintbrush",
                iconColor: .teal,
                description: "Configure LuCI language, theme design, and table filter behavior.",
                action: onEditLanguage
            )
        ].filter { settingsEntryMatches(searchText, title: $0.title, description: $0.description) }
    }

    var body: some View {
        Group {
            if state.generalRows.isEmpty {
                Text(verbatim: "Load system settings to view LuCI general, logging, time synchronization, language and style fields.".appLocalized(language))
                    .foregroundStyle(.secondary)
            } else if visibleEntries.isEmpty {
                ContentUnavailableView(
                    "No Matching Settings".appLocalized(language),
                    systemImage: "magnifyingglass",
                    description: Text(verbatim: "Try a different search term.".appLocalized(language))
                )
            } else {
                SettingsEntryGroup(entries: visibleEntries)
            }
        }
        .task {
            if state.generalRows.isEmpty {
                viewModel.loadSystemTabState(device)
            }
        }
    }
}

struct SettingsEntryItem: Identifiable {
    var id: String
    var title: String
    var systemImage: String
    var iconColor: Color = .secondary
    var description: String
    var action: () -> Void
}

struct SettingsEntryGroup: View {
    var entries: [SettingsEntryItem]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                SettingsEntryButton(
                    title: entry.title,
                    systemImage: entry.systemImage,
                    iconColor: entry.iconColor,
                    description: entry.description,
                    onTap: entry.action
                )

                if index < entries.count - 1 {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
    }
}

struct AdministrationEntryGroup: View {
    var entries: [SettingsEntryItem]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                SettingsEntryButton(
                    title: entry.title,
                    systemImage: entry.systemImage,
                    iconColor: entry.iconColor,
                    description: entry.description,
                    onTap: entry.action
                )

                if index < entries.count - 1 {
                    Divider()
                        .padding(.leading, 42)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
    }
}

struct SettingsEntryButton: View {
    var title: String
    var systemImage: String
    var iconColor: Color = .secondary
    var description: String
    var onTap: () -> Void

    var body: some View {
        InfoCardButton(title: title, message: description, action: onTap) {
            SettingsEntryLabel(title: title, systemImage: systemImage, iconColor: iconColor, description: description, showsChevron: true)
        }
    }
}

struct SettingsEntryLabel: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var systemImage: String
    var iconColor: Color = .secondary
    var description: String
    var showsChevron = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: systemImage)
                .font(.title3.weight(.semibold))
                .frame(width: 28)
                .foregroundStyle(iconColor)
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: title.appLocalized(language))
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(verbatim: description.appLocalized(language))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 13)
        .frame(minHeight: 72)
        .contentShape(Rectangle())
    }
}

struct SystemGeneralEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var hostname = ""
    @State private var systemDescription = ""
    @State private var notes = ""
    @State private var localTime = Date()
    @State private var timezone = "UTC"
    @State private var clockTimeStyle = false
    @State private var hourCycle = "default"
    @State private var helpInfo: SystemGeneralHelpInfo?
    @State private var editingLocalTime = false
    @State private var initializedFromState = false

    var state: SystemSettingsState { viewModel.systemSettingsStates[device.guid] ?? SystemSettingsState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemGeneralLocalTimeRow(
                        date: localTime,
                        displayText: luciLocalTimeText,
                        onEdit: { editingLocalTime = true },
                        onShowFullTime: {
                            helpInfo = SystemGeneralHelpInfo(title: "Local Time", message: luciLocalTimeText)
                        },
                        onHelp: {
                            showHelp(
                                title: "Local Time",
                                message: "Current local time reported by LuCI. Change this value to set the router clock when saving."
                            )
                        }
                    )

                    SystemGeneralSettingRow(
                        title: "Sync with Browser",
                        help: "Sets the device clock to the current time from this app session.",
                        onHelp: showHelp
                    ) {
                        Button("Sync".appLocalized(language)) {
                            syncWithBrowser()
                        }
                    }

                    SystemGeneralSettingRow(
                        title: "Sync with NTP",
                        help: "Restarts the NTP service so the device can synchronize time using its configured NTP servers.",
                        onHelp: showHelp
                    ) {
                        Button("Sync".appLocalized(language)) {
                            syncWithNtp()
                        }
                    }

                    SystemGeneralSettingRow(
                        title: "Hostname",
                        help: "Hostname of this device. It is used to identify the router on the local network.",
                        onHelp: showHelp
                    ) {
                        TextField("Hostname".appLocalized(language), text: $hostname)
                            .routerTextInput()
                            .multilineTextAlignment(.trailing)
                    }

                    SystemGeneralSettingRow(
                        title: "Description",
                        help: "Optional short description shown by LuCI for this system.",
                        onHelp: showHelp
                    ) {
                        TextField("Description".appLocalized(language), text: $systemDescription)
                            .routerTextInput()
                            .multilineTextAlignment(.trailing)
                    }

                    SystemGeneralSettingRow(
                        title: "Notes",
                        help: "Optional free-form notes stored with the system configuration.",
                        onHelp: showHelp
                    ) {
                        TextField("Notes".appLocalized(language), text: $notes, axis: .vertical)
                            .routerTextInput()
                            .lineLimit(1...3)
                            .multilineTextAlignment(.trailing)
                    }

                    SystemGeneralSettingRow(
                        title: "Timezone",
                        help: "Timezone used to calculate and display local time on the device.",
                        onHelp: showHelp
                    ) {
                        Picker("Timezone".appLocalized(language), selection: $timezone) {
                            ForEach(state.timezoneNames.isEmpty ? ["UTC"] : state.timezoneNames, id: \.self) { zone in
                                Text(zone).tag(zone)
                            }
                        }
                        .labelsHidden()
                    }

                    SystemGeneralSettingRow(
                        title: "Full TimeZone Name",
                        help: "Show the full timezone name instead of a shortened timezone label.",
                        onHelp: showHelp
                    ) {
                        Toggle("Full TimeZone Name".appLocalized(language), isOn: $clockTimeStyle)
                            .labelsHidden()
                    }

                    SystemGeneralSettingRow(
                        title: "Time Format",
                        help: "Controls whether LuCI displays time using the default, 12-hour, or 24-hour clock format.",
                        onHelp: showHelp
                    ) {
                        Picker("Time Format".appLocalized(language), selection: $hourCycle) {
                            Text(verbatim: "Default".appLocalized(language)).tag("default")
                            Text(verbatim: "12-Hour Clock".appLocalized(language)).tag("12")
                            Text(verbatim: "24-Hour Clock".appLocalized(language)).tag("24")
                        }
                        .labelsHidden()
                    }
                } header: {
                    Text(verbatim: "Here you can configure the basic aspects of your device like its hostname or the timezone.".appLocalized(language))
                }
            }
            .navigationTitle("General Settings".appLocalized(language))
            .sheet(isPresented: $editingLocalTime) {
                NavigationStack {
                    Form {
                        DatePicker("Local Time".appLocalized(language), selection: $localTime, displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(.graphical)
                    }
                    .navigationTitle("Local Time".appLocalized(language))
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("OK".appLocalized(language)) { editingLocalTime = false }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
            .alert(item: $helpInfo) { info in
                Alert(
                    title: Text(verbatim: info.title.appLocalized(language)),
                    message: Text(verbatim: info.message.appLocalized(language)),
                    dismissButton: .default(Text(verbatim: "OK".appLocalized(language)))
                )
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.setSystemGeneralOptions(
                            device: device,
                            hostname: hostname,
                            description: systemDescription,
                            notes: notes,
                            timezone: timezone,
                            clockTimeStyle: clockTimeStyle,
                            hourCycle: hourCycle,
                            localTime: localTime
                        )
                        dismiss()
                    }
                }
            }
            .onAppear {
                applyState(state, includeEditableValues: true)
                initializedFromState = true
            }
            .onChange(of: state) { _, newValue in
                if initializedFromState {
                    applyState(newValue, includeEditableValues: false)
                } else {
                    applyState(newValue, includeEditableValues: true)
                    initializedFromState = true
                }
            }
            .task {
                if state.generalRows.isEmpty {
                    viewModel.loadSystemTabState(device)
                }
            }
            .task(id: systemGeneralAutoRefreshTaskID) {
                guard viewModel.autoRefresh else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(viewModel.normalizedAutoRefreshIntervalSeconds))
                    guard !Task.isCancelled, viewModel.autoRefresh, !editingLocalTime else { continue }
                    viewModel.refreshSystemLocalTime(device)
                }
            }
        }
    }

    private var systemGeneralAutoRefreshTaskID: String {
        "\(viewModel.autoRefresh)-\(viewModel.normalizedAutoRefreshIntervalSeconds)"
    }

    private func applyState(_ state: SystemSettingsState, includeEditableValues: Bool) {
        if let value = state.generalValues["localtime"], let timestamp = TimeInterval(value) {
            localTime = Date(timeIntervalSince1970: timestamp)
        }
        guard includeEditableValues else { return }
        hostname = state.generalValues["hostname"] ?? hostname
        systemDescription = state.generalValues["description"] ?? systemDescription
        notes = state.generalValues["notes"] ?? notes
        timezone = state.generalValues["zonename"] ?? timezone
        clockTimeStyle = (state.generalValues["clock_timestyle"] ?? "0").uciBool
        hourCycle = systemHourCyclePickerValue(state.generalValues["clock_hourcycle"] ?? hourCycle)
    }

    private func showHelp(title: String, message: String) {
        helpInfo = SystemGeneralHelpInfo(title: title, message: message)
    }

    private func syncWithBrowser() {
        let date = Date()
        localTime = date
        viewModel.syncSystemLocalTime(device: device, date: date) { result in
            helpInfo = SystemGeneralHelpInfo(title: "Sync with Browser", message: result)
        }
    }

    private func syncWithNtp() {
        viewModel.restartSystemNtp(device: device) { result in
            helpInfo = SystemGeneralHelpInfo(title: "Sync with NTP", message: result)
        }
    }

    private var luciLocalTimeText: String {
        formatLuciLocalTime(
            localTime,
            zonename: timezone,
            fullTimeZoneName: clockTimeStyle,
            hourCycle: hourCycle
        )
    }
}

struct SystemGeneralHelpInfo: Identifiable {
    var id: String { title }
    var title: String
    var message: String
}

func formatLuciLocalTime(_ date: Date, zonename: String, fullTimeZoneName: Bool, hourCycle: String) -> String {
    let timeZone = TimeZone(identifier: zonename.replacingOccurrences(of: " ", with: "_")) ?? TimeZone(identifier: "UTC") ?? .gmt
    let dateFormatter = DateFormatter()
    dateFormatter.locale = Locale(identifier: "zh_Hans_CN")
    dateFormatter.timeZone = timeZone
    dateFormatter.dateFormat = "yyyy年M月d日"

    let timeFormatter = DateFormatter()
    timeFormatter.locale = Locale(identifier: "en_US_POSIX")
    timeFormatter.timeZone = timeZone
    timeFormatter.dateFormat = "HH:mm:ss"

    return "\(dateFormatter.string(from: date)) \(gmtOffsetText(timeZone: timeZone, date: date)) \(timeFormatter.string(from: date))"
}

private func gmtOffsetText(timeZone: TimeZone, date: Date) -> String {
    let seconds = timeZone.secondsFromGMT(for: date)
    let sign = seconds >= 0 ? "+" : "-"
    let absolute = abs(seconds)
    let hours = absolute / 3600
    let minutes = (absolute % 3600) / 60
    return minutes == 0 ? "GMT\(sign)\(hours)" : "GMT\(sign)\(hours):\(String(format: "%02d", minutes))"
}

struct SystemDetailDescriptionSection: View {
    @Environment(\.appLanguageID) private var language
    var text: String

    var body: some View {
        Text(verbatim: text.appLocalized(language))
            .font(.body)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRowInsets(EdgeInsets(top: 2, leading: 0, bottom: 8, trailing: 0))
            .listRowBackground(Color.clear)
    }
}

struct SystemGeneralSettingRow<Control: View>: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var help: String
    var onHelp: (String, String) -> Void
    @ViewBuilder var control: Control

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(verbatim: localizedTitle)
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(width: 178, alignment: .leading)
                .layoutPriority(2)

            control
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Button {
                onHelp(localizedTitle, help.appLocalized(language))
            } label: {
                Image(systemName: "info.circle")
                    .font(.body)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("\(localizedTitle) \("description".appLocalized(language))")
        }
        .padding(.vertical, 6)
    }

    private var localizedTitle: String {
        title.appLocalized(language)
    }
}

struct SystemSettingControlRow<Control: View>: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var longPressText: String? = nil
    @ViewBuilder var control: Control
    @State private var showingFullText = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(verbatim: localizedTitle)
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(width: 178, alignment: .leading)
                .layoutPriority(2)
                .contentShape(Rectangle())
                .onLongPressGesture(minimumDuration: 0.45) {
                    showingFullText = true
                }

            control
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.45) {
            showingFullText = true
        }
        .alert(localizedTitle, isPresented: $showingFullText) {
            Button("OK".appLocalized(language), role: .cancel) { }
        } message: {
            if let text = longPressText, !text.isEmpty {
                Text(verbatim: text.appLocalized(language))
            }
        }
    }

    private var localizedTitle: String {
        title.appLocalized(language)
    }
}

struct SystemSettingEditorRow<Control: View>: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var longPressText: String? = nil
    @ViewBuilder var control: Control
    @State private var showingFullText = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: localizedTitle)
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .contentShape(Rectangle())
                .onLongPressGesture(minimumDuration: 0.45) {
                    showingFullText = true
                }

            control
                .font(.body)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.45) {
            showingFullText = true
        }
        .alert(localizedTitle, isPresented: $showingFullText) {
            Button("OK".appLocalized(language), role: .cancel) { }
        } message: {
            if let text = longPressText, !text.isEmpty {
                Text(verbatim: text.appLocalized(language))
            }
        }
    }

    private var localizedTitle: String {
        title.appLocalized(language)
    }
}

struct AdministrationReadOnlyRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    @State private var showingFullText = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(verbatim: title.appLocalized(language))
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(width: 178, alignment: .leading)
                .layoutPriority(2)

            Text(value.ifBlank("-"))
                .font(.body)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.45) {
            showingFullText = true
        }
        .alert(title.appLocalized(language), isPresented: $showingFullText) {
            Button("OK".appLocalized(language), role: .cancel) { }
        } message: {
            Text(value.ifBlank("-"))
        }
    }
}

struct AdministrationOverviewRows: View {
    @Environment(\.appLanguageID) private var language
    var rows: [InfoRow]

    var body: some View {
        if rows.isEmpty {
            Text(verbatim: "No data".appLocalized(language))
                .font(.body)
                .foregroundStyle(.secondary)
        } else {
            ForEach(rows) { row in
                AdministrationReadOnlyRow(title: row.label, value: row.value)
            }
        }
    }
}

struct SystemGeneralLocalTimeRow: View {
    @Environment(\.appLanguageID) private var language
    var date: Date
    var displayText: String
    var onEdit: () -> Void
    var onShowFullTime: () -> Void
    var onHelp: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(verbatim: "Local Time".appLocalized(language))
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(minWidth: 132, alignment: .leading)
                .layoutPriority(2)

            Text(displayText)
                .font(.callout)
                .foregroundStyle(.tint)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .contentShape(Rectangle())
                .onTapGesture { onEdit() }
                .onLongPressGesture(minimumDuration: 0.45) {
                    onShowFullTime()
                }
            .layoutPriority(1)

            Button {
                onHelp()
            } label: {
                Image(systemName: "info.circle")
                    .font(.body)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("\("Local Time".appLocalized(language)) \("description".appLocalized(language))")
        }
        .padding(.vertical, 6)
    }
}

struct SystemLoggingEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var logSize = ""
    @State private var logServer = ""
    @State private var logPort = ""
    @State private var logProtocol = "udp"
    @State private var logFile = ""
    @State private var consoleLogLevel = "8"
    @State private var cronLogLevel = "7"

    var state: SystemSettingsState { viewModel.systemSettingsStates[device.guid] ?? SystemSettingsState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingControlRow(title: "System log buffer size", longPressText: logSize) {
                        TextField("128", text: $logSize)
                            .numericInput()
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "External system log server", longPressText: logServer) {
                        TextField("0.0.0.0", text: $logServer)
                            .routerTextInput()
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "External system log port", longPressText: logPort) {
                        TextField("514", text: $logPort)
                            .numericInput()
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Protocol", longPressText: logProtocol.uppercased()) {
                        Picker("Protocol".appLocalized(language), selection: $logProtocol) {
                            Text("UDP").tag("udp")
                            Text("TCP").tag("tcp")
                        }
                        .labelsHidden()
                    }
                    SystemSettingControlRow(title: "Write system log to file", longPressText: logFile) {
                        TextField("/tmp/system.log", text: $logFile)
                            .routerTextInput()
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Log output level", longPressText: loggingLevelTitle(consoleLogLevel)) {
                        Picker("Log output level".appLocalized(language), selection: $consoleLogLevel) {
                            Text(verbatim: "Debug".appLocalized(language)).tag("8")
                            Text(verbatim: "Info".appLocalized(language)).tag("7")
                            Text(verbatim: "Notice".appLocalized(language)).tag("6")
                            Text(verbatim: "Warning".appLocalized(language)).tag("5")
                            Text(verbatim: "Error".appLocalized(language)).tag("4")
                            Text(verbatim: "Critical".appLocalized(language)).tag("3")
                            Text(verbatim: "Alert".appLocalized(language)).tag("2")
                            Text(verbatim: "Emergency".appLocalized(language)).tag("1")
                        }
                        .labelsHidden()
                    }
                    SystemSettingControlRow(title: "Cron log level", longPressText: cronLevelTitle(cronLogLevel)) {
                        Picker("Cron log level".appLocalized(language), selection: $cronLogLevel) {
                            Text(verbatim: "Normal".appLocalized(language)).tag("7")
                            Text(verbatim: "Disabled".appLocalized(language)).tag("9")
                            Text(verbatim: "Debug".appLocalized(language)).tag("5")
                        }
                        .labelsHidden()
                    }
                } header: {
                    Text(verbatim: "Configure system log storage, remote log forwarding, and log output levels.".appLocalized(language))
                }
            }
            .navigationTitle("Logging".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.setSystemLoggingOptions(device: device, values: [
                            "log_size": logSize,
                            "log_ip": logServer,
                            "log_port": logPort,
                            "log_proto": logProtocol,
                            "log_file": logFile,
                            "conloglevel": consoleLogLevel,
                            "cronloglevel": cronLogLevel
                        ])
                        dismiss()
                    }
                }
            }
            .onAppear { applyState(state) }
            .onChange(of: state) { _, newValue in applyState(newValue) }
            .task {
                if state.loggingRows.isEmpty {
                    viewModel.loadSystemTabState(device)
                }
            }
        }
    }

    private func applyState(_ state: SystemSettingsState) {
        logSize = state.loggingValues["log_size"] ?? logSize
        logServer = state.loggingValues["log_ip"] ?? logServer
        logPort = state.loggingValues["log_port"] ?? logPort
        logProtocol = state.loggingValues["log_proto"] ?? logProtocol
        logFile = state.loggingValues["log_file"] ?? logFile
        consoleLogLevel = state.loggingValues["conloglevel"] ?? consoleLogLevel
        cronLogLevel = state.loggingValues["cronloglevel"] ?? cronLogLevel
    }

    private func loggingLevelTitle(_ value: String) -> String {
        switch value {
        case "8": "Debug"
        case "7": "Info"
        case "6": "Notice"
        case "5": "Warning"
        case "4": "Error"
        case "3": "Critical"
        case "2": "Alert"
        case "1": "Emergency"
        default: value
        }
    }

    private func cronLevelTitle(_ value: String) -> String {
        switch value {
        case "7": "Normal"
        case "9": "Disabled"
        case "5": "Debug"
        default: value
        }
    }
}

struct SystemTimeSynchronizationEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var ntpEnabled = true
    @State private var provideNtpServer = false
    @State private var useDhcpNtpServers = true
    @State private var ntpServers = ""

    var state: SystemSettingsState { viewModel.systemSettingsStates[device.guid] ?? SystemSettingsState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingControlRow(title: "Enable NTP client", longPressText: ntpEnabled ? "Enabled" : "Disabled") {
                        Toggle("Enable NTP client".appLocalized(language), isOn: $ntpEnabled)
                            .labelsHidden()
                    }
                    SystemSettingControlRow(title: "Provide NTP server", longPressText: provideNtpServer ? "Enabled" : "Disabled") {
                        Toggle("Provide NTP server".appLocalized(language), isOn: $provideNtpServer)
                            .labelsHidden()
                            .disabled(!ntpEnabled)
                    }
                    SystemSettingControlRow(title: "Use DHCP servers", longPressText: useDhcpNtpServers ? "Enabled" : "Disabled") {
                        Toggle("Use DHCP advertised servers".appLocalized(language), isOn: $useDhcpNtpServers)
                            .labelsHidden()
                            .disabled(!ntpEnabled)
                    }
                    SystemSettingEditorRow(title: "NTP server candidates", longPressText: ntpServers) {
                        TextEditor(text: $ntpServers)
                            .font(.body)
                            .frame(minHeight: 120)
                            .disabled(!ntpEnabled)
                    }
                    SystemSettingControlRow(title: "Restart NTP Server") {
                        Button("Restart".appLocalized(language)) { viewModel.restartSystemNtp(device) }
                    }
                } header: {
                    Text(verbatim: "Configure local time, NTP client behavior, and upstream NTP server candidates.".appLocalized(language))
                }
            }
            .navigationTitle("Time Synchronization".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.setSystemNtpOptions(
                            device: device,
                            enabled: ntpEnabled,
                            provideServer: provideNtpServer,
                            useDhcp: useDhcpNtpServers,
                            servers: ntpServers
                        )
                        dismiss()
                    }
                }
            }
            .onAppear { applyState(state) }
            .onChange(of: state) { _, newValue in applyState(newValue) }
            .task {
                if state.timeRows.isEmpty {
                    viewModel.loadSystemTabState(device)
                }
            }
        }
    }

    private func applyState(_ state: SystemSettingsState) {
        ntpEnabled = (state.timeValues["enabled"] ?? "1").uciBool
        provideNtpServer = (state.timeValues["enable_server"] ?? "0").uciBool
        useDhcpNtpServers = (state.timeValues["use_dhcp"] ?? "1").uciBool
        ntpServers = state.timeValues["server"] ?? state.ntpServers
    }
}

struct SystemLanguageStyleEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var appLanguage
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var language = "auto"
    @State private var design = ""
    @State private var tableFilters = false

    var state: SystemSettingsState { viewModel.systemSettingsStates[device.guid] ?? SystemSettingsState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingControlRow(title: "Language", longPressText: languageDisplayName) {
                        Picker("Language".appLocalized(appLanguage), selection: $language) {
                            ForEach(languagePickerOptions, id: \.value) { option in
                                Text(verbatim: option.label.appLocalized(appLanguage)).tag(option.value)
                            }
                        }
                        .labelsHidden()
                    }
                    SystemSettingControlRow(title: "Design", longPressText: themeDisplayName) {
                        Picker("Design".appLocalized(appLanguage), selection: $design) {
                            ForEach(themePickerOptions, id: \.value) { option in
                                Text(verbatim: option.label.appLocalized(appLanguage)).tag(option.value)
                            }
                        }
                        .labelsHidden()
                    }
                    SystemSettingControlRow(title: "Table Filters", longPressText: tableFilters ? "Enabled" : "Disabled") {
                        Toggle("Table Filters".appLocalized(appLanguage), isOn: $tableFilters)
                            .labelsHidden()
                    }
                } header: {
                    Text(verbatim: "Configure LuCI language, theme design, and table filter behavior.".appLocalized(appLanguage))
                }
            }
            .navigationTitle("Language and Style".appLocalized(appLanguage))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.setLuciLanguageStyle(device: device, language: language, design: design, tableFilters: tableFilters)
                        dismiss()
                    }
                }
            }
            .onAppear { applyState(state) }
            .onChange(of: state) { _, newValue in applyState(newValue) }
            .task {
                if state.languageRows.isEmpty {
                    viewModel.loadSystemTabState(device)
                }
            }
        }
    }

    private func applyState(_ state: SystemSettingsState) {
        language = state.languageValues["lang"] ?? language
        design = state.languageValues["mediaurlbase"] ?? design
        tableFilters = (state.languageValues["tablefilters"] ?? "0").uciBool
    }

    private var languagePickerOptions: [(value: String, label: String)] {
        var options = state.languageOptions
        if !language.isEmpty, options[language] == nil {
            options[language] = language
        }
        return options.sorted {
            if $0.key == "auto" { return true }
            if $1.key == "auto" { return false }
            return $0.value.localizedCaseInsensitiveCompare($1.value) == .orderedAscending
        }.map { (value: $0.key, label: $0.value) }
    }

    private var themePickerOptions: [(value: String, label: String)] {
        var options = state.themeOptions
        if options.isEmpty {
            options[design] = design.ifBlank("Default")
        } else if options[design] == nil {
            options[design] = design.ifBlank("Default")
        }
        return options.sorted {
            $0.value.localizedCaseInsensitiveCompare($1.value) == .orderedAscending
        }.map { (value: $0.key, label: $0.value) }
    }

    private var languageDisplayName: String {
        languagePickerOptions.first { $0.value == language }?.label ?? language
    }

    private var themeDisplayName: String {
        themePickerOptions.first { $0.value == design }?.label ?? design
    }
}

struct AdministrationPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var searchText: String
    var onEditRouterPassword: () -> Void
    var onEditPasswordPolicy: () -> Void
    var onEditSshAccess: () -> Void
    var onEditHttpAccess: () -> Void
    var onEditSshKeys: () -> Void
    var onEditRepoKeys: () -> Void
    var onEditPlugins: () -> Void
    var onEditAppSettings: () -> Void

    var state: AdministrationState { viewModel.administrationStates[device.guid] ?? AdministrationState() }
    var hasPasswordPolicy: Bool {
        viewModel.hasLuciMenu("admin/system/admin/pwpolicy", for: device) || viewModel.hasConfig("rpcd", for: device)
    }
    var hasDropbear: Bool {
        viewModel.hasLuciMenu("admin/system/admin/dropbear", for: device)
            || viewModel.hasConfig("dropbear", for: device)
            || viewModel.hasExecutable("/usr/sbin/dropbear", for: device)
    }
    var hasHttpAccess: Bool {
        viewModel.hasLuciMenu("admin/system/admin/uhttpd", for: device)
            || viewModel.hasConfig("uhttpd", for: device)
            || viewModel.hasExecutable("/usr/sbin/uhttpd", for: device)
    }
    var hasRepoKeys: Bool {
        viewModel.hasLuciMenu("admin/system/admin/repokeys", for: device)
            || viewModel.hasDirectory("/etc/opkg/keys", for: device)
            || viewModel.hasDirectory("/etc/apk/keys", for: device)
    }
    var hasPlugins: Bool {
        viewModel.hasLuciMenu("admin/system/plugins", for: device) || viewModel.hasConfig("luci_plugins", for: device)
    }
    var hasSshKeys: Bool {
        hasDropbear && viewModel.hasLuciMenu("admin/system/admin/sshkeys", for: device)
    }
    var visibleEntries: [SettingsEntryItem] {
        var entries = [
            SettingsEntryItem(
                id: "app-settings",
                title: "App Settings",
                systemImage: "gearshape",
                iconColor: .cyan,
                description: "Configure local app preferences, devices, and identities.",
                action: onEditAppSettings
            ),
            SettingsEntryItem(
                id: "router-password",
                title: "Router Password",
                systemImage: "key.fill",
                iconColor: .indigo,
                description: "Changes the password for accessing the device as (rpcd) user",
                action: onEditRouterPassword
            )
        ]
        if hasPasswordPolicy {
            entries.append(SettingsEntryItem(
                id: "password-policy",
                title: "Password Policy",
                systemImage: "checkmark.shield",
                iconColor: .green,
                description: "Configure password complexity requirements for router password changes.",
                action: onEditPasswordPolicy
            ))
        }
        if hasDropbear {
            entries.append(SettingsEntryItem(
                id: "ssh-access",
                title: "SSH Access",
                systemImage: "terminal",
                iconColor: .blue,
                description: "Dropbear offers SSH network shell access and an integrated SCP server.",
                action: onEditSshAccess
            ))
        }
        if hasSshKeys {
            entries.append(SettingsEntryItem(
                id: "ssh-keys",
                title: "SSH Keys",
                systemImage: "key.horizontal",
                iconColor: .purple,
                description: "Public keys allow for passwordless SSH logins with higher security than plain passwords.",
                action: onEditSshKeys
            ))
        }
        if hasHttpAccess {
            entries.append(SettingsEntryItem(
                id: "http-access",
                title: "HTTP(S) Access",
                systemImage: "network",
                iconColor: .teal,
                description: "uHTTPd offers HTTP or HTTPS network access.",
                action: onEditHttpAccess
            ))
        }
        if hasRepoKeys {
            entries.append(SettingsEntryItem(
                id: "repo-keys",
                title: "Repo Public Keys",
                systemImage: "shippingbox.and.arrow.backward",
                iconColor: .orange,
                description: "Each software repository public key allows packages in lists signed by it to be installed by the package manager.",
                action: onEditRepoKeys
            ))
        }
        if hasPlugins {
            entries.append(SettingsEntryItem(
                id: "plugins",
                title: "Plugins",
                systemImage: "puzzlepiece.extension",
                iconColor: .pink,
                description: "Configure LuCI plugins, global plugin enablement, and individual plugin settings.",
                action: onEditPlugins
            ))
        }
        return entries.filter { rowMatches($0.title, $0.description) }
    }

    var body: some View {
        Group {
            if visibleEntries.isEmpty {
                ContentUnavailableView(
                    "No Matching Settings".appLocalized(language),
                    systemImage: "magnifyingglass",
                    description: Text(verbatim: "Try a different search term.".appLocalized(language))
                )
            } else {
                AdministrationEntryGroup(entries: visibleEntries)
            }
        }
        .task {
            viewModel.ensureDeviceCapabilities(device)
            if state.passwordRows.isEmpty {
                viewModel.loadAdministrationState(device)
            }
        }
    }

    private func rowMatches(_ title: String, _ description: String) -> Bool {
        settingsEntryMatches(searchText, title: title, description: description)
    }
}

func settingsEntryMatches(_ searchText: String, title: String, description: String) -> Bool {
    let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !query.isEmpty else { return true }
    let haystack = "\(title) \(description)".localizedLowercase
    return haystack.contains(query.localizedLowercase)
}

struct RouterPasswordEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var password = ""
    @State private var passwordConfirmation = ""

    var canSave: Bool {
        !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && password == passwordConfirmation
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingControlRow(title: "Password") {
                        SecureField("密码", text: $password)
                            .multilineTextAlignment(.trailing)
                    }
                    SystemSettingControlRow(title: "Confirm Password") {
                        SecureField("确认密码", text: $passwordConfirmation)
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text(verbatim: "Changes the password for accessing the device as (rpcd) user".appLocalized(language))
                }
            }
            .navigationTitle("Router Password".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.setRouterPassword(device: device, username: "root", password: password)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}

struct PasswordPolicyEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var enabled = false
    @State private var minimumLength = ""
    @State private var requireDigits = false
    @State private var requireCase = false
    @State private var requireSpecial = false

    var state: AdministrationState {
        viewModel.administrationStates[device.guid] ?? AdministrationState()
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingControlRow(title: "Enable password policy", longPressText: enabled ? "Enabled" : "Disabled") {
                        Toggle("Enable password policy".appLocalized(language), isOn: $enabled)
                            .labelsHidden()
                    }
                    SystemSettingControlRow(title: "Minimum password length", longPressText: minimumLength) {
                        TextField("Require a minimum password length".appLocalized(language), text: $minimumLength)
                            .numericInput()
                            .multilineTextAlignment(.trailing)
                            .disabled(!enabled)
                    }
                    SystemSettingControlRow(title: "Require digits", longPressText: requireDigits ? "Enabled" : "Disabled") {
                        Toggle("Require digits".appLocalized(language), isOn: $requireDigits)
                            .labelsHidden()
                            .disabled(!enabled)
                    }
                    SystemSettingControlRow(title: "Require upper/lower case", longPressText: requireCase ? "Enabled" : "Disabled") {
                        Toggle("Require upper/lower case".appLocalized(language), isOn: $requireCase)
                            .labelsHidden()
                            .disabled(!enabled)
                    }
                    SystemSettingControlRow(title: "Require special characters", longPressText: requireSpecial ? "Enabled" : "Disabled") {
                        Toggle("Require special characters".appLocalized(language), isOn: $requireSpecial)
                            .labelsHidden()
                            .disabled(!enabled)
                    }
                } header: {
                    Text(verbatim: "Configure password complexity requirements for router password changes.".appLocalized(language))
                }
            }
            .navigationTitle("Password Policy".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.setPasswordPolicy(
                            device: device,
                            enabled: enabled,
                            minimumLength: minimumLength,
                            requireDigits: requireDigits,
                            requireCase: requireCase,
                            requireSpecial: requireSpecial
                        )
                        dismiss()
                    }
                }
            }
            .onAppear { applyState(state) }
            .onChange(of: state) { _, newValue in applyState(newValue) }
            .task {
                if state.passwordPolicyValues.isEmpty {
                    viewModel.loadAdministrationState(device)
                }
            }
        }
    }

    private func applyState(_ state: AdministrationState) {
        enabled = (state.passwordPolicyValues["enabled"] ?? "0").uciBool
        minimumLength = state.passwordPolicyValues["pw_length"] ?? minimumLength
        requireDigits = (state.passwordPolicyValues["digits"] ?? "0").uciBool
        requireCase = (state.passwordPolicyValues["uc_lc"] ?? "0").uciBool
        requireSpecial = (state.passwordPolicyValues["special_characters"] ?? "0").uciBool
    }
}

struct SshAccessEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var instances: [SshAccessInstance] = []
    @State private var didApplyState = false

    var state: AdministrationState { viewModel.administrationStates[device.guid] ?? AdministrationState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach($instances) { $instance in
                        SshAccessInstanceRows(
                            instance: $instance,
                            interfaceOptions: state.sshInterfaceOptions
                        )
                    }
                } header: {
                    Text(verbatim: "Dropbear offers SSH network shell access and an integrated SCP server.".appLocalized(language))
                }
                Section {
                    Button {
                        addInstance()
                    } label: {
                        Label("Add instance".appLocalized(language), systemImage: "plus.circle")
                    }
                }
            }
            .navigationTitle("SSH Access".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.saveSshInstances(device: device, instances: instances)
                        dismiss()
                    }
                    .disabled(instances.isEmpty)
                }
            }
            .onAppear { applyStateIfNeeded(state) }
            .onChange(of: state) { _, newValue in applyStateIfNeeded(newValue) }
            .task {
                if state.sshInstances.isEmpty && state.sshValues.isEmpty {
                    viewModel.loadAdministrationState(device)
                }
            }
        }
    }

    private func applyStateIfNeeded(_ state: AdministrationState) {
        guard !didApplyState, !state.sshInstances.isEmpty else { return }
        instances = state.sshInstances
        didApplyState = true
    }

    private func addInstance() {
        instances.append(SshAccessInstance(
            sectionName: "__new_\(UUID().uuidString)",
            title: "Dropbear Instance \(instances.count + 1)",
            enabled: true,
            bindToInterface: false,
            interfaceName: "",
            directInterfaceName: "",
            port: "22",
            passwordAuthentication: true,
            rootPasswordAuthentication: true,
            gatewayPorts: false
        ))
    }
}

struct SshAccessInstanceRows: View {
    @Environment(\.appLanguageID) private var language
    @Binding var instance: SshAccessInstance
    var interfaceOptions: [String]

    private var activeInterface: Binding<String> {
        Binding {
            instance.bindToInterface ? instance.directInterfaceName : instance.interfaceName
        } set: { newValue in
            if instance.bindToInterface {
                instance.directInterfaceName = newValue
            } else {
                instance.interfaceName = newValue
            }
        }
    }

    private var resolvedInterfaceOptions: [String] {
        var values = interfaceOptions
        for value in [instance.interfaceName, instance.directInterfaceName] where !value.isEmpty && !values.contains(value) {
            values.append(value)
        }
        return values.sorted()
    }

    var body: some View {
        Section(instance.title) {
            SystemSettingControlRow(title: "Enable Instance", longPressText: instance.enabled ? "Enabled" : "Disabled") {
                Toggle("Enable Instance".appLocalized(language), isOn: $instance.enabled)
                    .labelsHidden()
            }
            SystemSettingControlRow(title: "Bind to Interface", longPressText: instance.bindToInterface ? "Enabled" : "Disabled") {
                Toggle("Bind to Interface".appLocalized(language), isOn: $instance.bindToInterface)
                    .labelsHidden()
            }
            SystemSettingControlRow(title: "Interface", longPressText: activeInterface.wrappedValue.ifBlank("All")) {
                Picker("Interface".appLocalized(language), selection: activeInterface) {
                    Text(verbatim: "All".appLocalized(language)).tag("")
                    ForEach(resolvedInterfaceOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
                .pickerStyle(.menu)
            }
            SystemSettingControlRow(title: "Port", longPressText: instance.port) {
                TextField("22", text: $instance.port)
                    .numericInput()
                    .multilineTextAlignment(.trailing)
            }
            SystemSettingControlRow(title: "Password authentication", longPressText: instance.passwordAuthentication ? "Enabled" : "Disabled") {
                Toggle("Password authentication".appLocalized(language), isOn: $instance.passwordAuthentication)
                    .labelsHidden()
            }
            SystemSettingControlRow(title: "Allow root logins with password", longPressText: instance.rootPasswordAuthentication ? "Enabled" : "Disabled") {
                Toggle("Allow root logins with password".appLocalized(language), isOn: $instance.rootPasswordAuthentication)
                    .labelsHidden()
            }
            SystemSettingControlRow(title: "Gateway Ports", longPressText: instance.gatewayPorts ? "Enabled" : "Disabled") {
                Toggle("Gateway Ports".appLocalized(language), isOn: $instance.gatewayPorts)
                    .labelsHidden()
            }
        }
    }
}

struct HttpAccessEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var redirectHttps = false
    @State private var didApplyState = false

    var state: AdministrationState { viewModel.administrationStates[device.guid] ?? AdministrationState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    AdministrationOverviewRows(rows: state.httpRows)
                    SystemSettingControlRow(title: "Redirect to HTTPS") {
                        Toggle("Redirect to HTTPS".appLocalized(language), isOn: $redirectHttps)
                            .labelsHidden()
                    }
                } header: {
                    Text(verbatim: "uHTTPd offers HTTP or HTTPS network access.".appLocalized(language))
                }
            }
            .navigationTitle("HTTP(S) Access".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.setHttpRedirectHttps(device: device, enabled: redirectHttps)
                        dismiss()
                    }
                }
            }
            .onAppear { applyStateIfNeeded(state) }
            .onChange(of: state) { _, newValue in applyStateIfNeeded(newValue) }
            .task {
                if state.httpRows.isEmpty && state.httpValues.isEmpty {
                    viewModel.loadAdministrationState(device)
                }
            }
        }
    }

    private func applyStateIfNeeded(_ state: AdministrationState) {
        guard !didApplyState, !state.httpValues.isEmpty || !state.httpRows.isEmpty else { return }
        redirectHttps = (state.httpValues["redirect_https"] ?? "0").uciBool
        didApplyState = true
    }
}

struct SshKeysEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var sshKeys = ""
    @State private var didApplyState = false

    var state: AdministrationState { viewModel.administrationStates[device.guid] ?? AdministrationState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SystemSettingEditorRow(title: "Authorized Keys", longPressText: sshKeys) {
                        TextEditor(text: $sshKeys)
                            .font(.system(.footnote, design: .monospaced))
                            .frame(minHeight: 220)
                    }
                } header: {
                    Text(verbatim: "Public keys allow for passwordless SSH logins with higher security than plain passwords.".appLocalized(language))
                }
            }
            .navigationTitle("SSH Keys".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.saveSshKeys(device: device, text: sshKeys)
                        dismiss()
                    }
                }
            }
            .onAppear { applyStateIfNeeded(state) }
            .onChange(of: state) { _, newValue in applyStateIfNeeded(newValue) }
            .task {
                if state.passwordRows.isEmpty {
                    viewModel.loadAdministrationState(device)
                }
            }
        }
    }

    private func applyStateIfNeeded(_ state: AdministrationState) {
        guard !didApplyState, !state.passwordRows.isEmpty || !state.sshRows.isEmpty || !state.sshKeys.isEmpty else { return }
        sshKeys = state.sshKeys
        didApplyState = true
    }
}

struct RepoKeysEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var repoKeyText = ""
    @State private var deletingKey: RepoKeyItem?

    var state: AdministrationState { viewModel.administrationStates[device.guid] ?? AdministrationState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if state.repoKeys.isEmpty {
                        Text(verbatim: "No public keys present yet.".appLocalized(language))
                            .font(.body)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(state.repoKeys) { key in
                            VStack(alignment: .leading, spacing: 10) {
                                AdministrationReadOnlyRow(title: "Name", value: key.filename)
                                SystemSettingEditorRow(title: "Key", longPressText: key.key) {
                                    TextEditor(text: .constant(key.key))
                                        .font(.system(.footnote, design: .monospaced))
                                        .frame(minHeight: 96)
                                        .scrollContentBackground(.hidden)
                                }
                                HStack {
                                    Spacer()
                                    Button("Delete".appLocalized(language), role: .destructive) {
                                        deletingKey = key
                                    }
                                    .disabled(key.protected)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                } header: {
                    Text(repoKeysDescription)
                }

                Section {
                    SystemSettingEditorRow(title: "Repository Key", longPressText: repoKeyText) {
                        TextEditor(text: $repoKeyText)
                            .font(.system(.footnote, design: .monospaced))
                            .frame(minHeight: 140)
                    }
                    Button("Add key".appLocalized(language)) {
                        viewModel.addRepoKey(device: device, keyText: repoKeyText)
                        repoKeyText = ""
                    }
                    .disabled(repoKeyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } header: {
                    Text(verbatim: "Add new repository public key by pasting its content, a file, or a URL.".appLocalized(language))
                }
            }
            .navigationTitle("Repository Public Keys".appLocalized(language))
            .alert("Delete key".appLocalized(language), isPresented: deletingKeyPresented) {
                Button("Cancel".appLocalized(language), role: .cancel) { deletingKey = nil }
                Button("Delete key".appLocalized(language), role: .destructive) {
                    if let deletingKey {
                        viewModel.deleteRepoKey(device: device, key: deletingKey)
                    }
                    deletingKey = nil
                }
            } message: {
                if let deletingKey {
                    Text(verbatim: String(format: "Really delete the following software repository public key?\n\n%@".appLocalized(language), deletingKey.filename))
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .task {
                if state.passwordRows.isEmpty {
                    viewModel.loadAdministrationState(device)
                }
            }
        }
    }

    private var repoKeysDescription: String {
        let directory = state.repoKeyDirectory.ifBlank("Not detected")
        return "Each software repository public key (from official or third party repositories) allows packages in lists signed by it to be installed by the package manager.\nEach key is stored as a file in \(directory)."
    }

    private var deletingKeyPresented: Binding<Bool> {
        Binding(
            get: { deletingKey != nil },
            set: { if !$0 { deletingKey = nil } }
        )
    }
}

struct PluginsEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device

    var state: AdministrationState { viewModel.administrationStates[device.guid] ?? AdministrationState() }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    AdministrationOverviewRows(rows: state.pluginRows)
                    if state.pluginItems.isEmpty {
                        Text(verbatim: "No configured plugins found.".appLocalized(language))
                            .font(.body)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(state.pluginItems) { plugin in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(plugin.title)
                                            .font(.subheadline.weight(.semibold))
                                        Text("\(plugin.sectionName) / \(plugin.type)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(verbatim: (plugin.enabled ? "Enabled" : "Disabled").appLocalized(language))
                                        .font(.caption)
                                        .foregroundStyle(plugin.enabled ? Color.green : Color.secondary)
                                }
                                Text(plugin.summary)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                HStack {
                                    Button((plugin.enabled ? "Disable" : "Enable").appLocalized(language)) {
                                        viewModel.setLuciPluginEnabled(device: device, plugin: plugin, enabled: !plugin.enabled)
                                    }
                                    Button("Delete Config".appLocalized(language), role: .destructive) {
                                        viewModel.deleteLuciPluginConfig(device: device, plugin: plugin)
                                    }
                                }
                                .buttonStyle(.borderless)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                } header: {
                    Text(verbatim: "Configure LuCI plugins, global plugin enablement, and individual plugin settings.".appLocalized(language))
                }
            }
            .navigationTitle("Plugins".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .task {
                if state.passwordRows.isEmpty {
                    viewModel.loadAdministrationState(device)
                }
            }
        }
    }
}

struct SoftwarePanel: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    @State private var query = ""
    @State private var installTarget = ""
    @State private var mode: SoftwareMode = .available
    @State private var i18nFilter: SoftwareI18nFilter = .filtered
    @State private var showingPackageImporter = false
    @State private var showingManualInstallPrompt = false

    var body: some View {
        Group {
            Section {
                SystemSettingControlRow(title: "Disk space", longPressText: softwareDiskSpaceDetail) {
                    Text(softwareDiskSpaceSummary)
                        .font(.body.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                SoftwareActionTextButton("Update lists") { viewModel.updateSoftwareLists(device) }
                SoftwareActionTextButton("Upload Package") { showingPackageImporter = true }
                SoftwareActionTextButton(configurePackageManagerTitle) { viewModel.loadPackageManagerConfig(device) }
                SoftwareActionTextButton("Download and install package") { showingManualInstallPrompt = true }
                SoftwareFilterControl(mode: $mode, query: $query, i18nFilter: $i18nFilter) {
                    loadSelectedMode()
                }
            } header: {
                Text(softwareDescription)
            }

            let packages = viewModel.softwarePackages[device.guid] ?? []
            let visiblePackages = visibleSoftwarePackages(from: packages)
            if packages.isEmpty {
                Text(verbatim: "Loading package information...".appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                SoftwarePackageTable(
                    device: device,
                    packages: visiblePackages,
                    totalPackages: packages.count,
                    mode: mode,
                    query: query,
                    onResetFilter: { query = "" }
                )
            }
        }
        .task(id: device.guid) {
            if viewModel.softwarePackages[device.guid]?.isEmpty != false {
                loadSelectedMode()
            }
        }
        .task(id: softwareAutoRefreshTaskID) {
            guard viewModel.selectedSection == .system, viewModel.autoRefresh else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(viewModel.normalizedAutoRefreshIntervalSeconds))
                guard !Task.isCancelled else { break }
                loadSelectedMode(showLoading: false)
            }
        }
        .fileImporter(isPresented: $showingPackageImporter, allowedContentTypes: [.data], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    viewModel.installLocalSoftwarePackage(device: device, fileURL: url)
                }
            case .failure(let error):
                viewModel.message = "Package selection failed: \(error.localizedDescription)"
            }
        }
        .alert("Download and install package".appLocalized(language), isPresented: $showingManualInstallPrompt) {
            TextField("Package name or URL...".appLocalized(language), text: $installTarget)
                .routerTextInput()
            Button("OK".appLocalized(language)) {
                installManualPackage()
            }
            .disabled(installTarget.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button("Cancel".appLocalized(language), role: .cancel) { }
        } message: {
            Text(verbatim: "Enter a package name or URL.".appLocalized(language))
        }
    }

    private var softwareAutoRefreshTaskID: String {
        [
            "\(viewModel.autoRefresh)",
            "\(viewModel.normalizedAutoRefreshIntervalSeconds)",
            viewModel.selectedSection.rawValue,
            device.guid,
            mode.rawValue
        ].joined(separator: "|")
    }

    private var softwareDiskSpaceDetail: String {
        viewModel.softwareDiskSpace[device.guid] ?? "unknown"
    }

    private var softwareDiskSpaceSummary: String {
        let detail = softwareDiskSpaceDetail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard detail != "unknown" else { return detail }
        if let range = detail.range(of: #"^\d+(?:\.\d+)?% used"#, options: .regularExpression) {
            return String(detail[range])
        }
        if let range = detail.range(of: #"\((\d+(?:\.\d+)?%)\)"#, options: .regularExpression) {
            let value = detail[range].trimmingCharacters(in: CharacterSet(charactersIn: "()"))
            return "\(value) used"
        }
        return detail
    }

    private func loadSelectedMode(showLoading: Bool = true) {
        switch mode {
        case .available:
            viewModel.loadAvailableSoftware(device, showLoading: showLoading)
        case .installed:
            viewModel.loadInstalledSoftware(device, showLoading: showLoading)
        case .updates:
            viewModel.loadSoftwareUpdates(device, showLoading: showLoading)
        }
    }

    private func visibleSoftwarePackages(from packages: [SoftwarePackage]) -> [SoftwarePackage] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let searched = needle.isEmpty ? packages : packages.filter {
            $0.name.lowercased().contains(needle) || $0.description.lowercased().contains(needle)
        }
        return i18nFilter.apply(to: searched)
    }

    private func installManualPackage() {
        let target = installTarget.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !target.isEmpty else { return }
        viewModel.installSoftwarePackage(device, packageNameOrURL: target)
    }

    private var softwareDescription: String {
        "Install additional software and upgrade existing packages with opkg or apk.\nWarning: Package operations can break your system."
    }

    private var configurePackageManagerTitle: String {
        if viewModel.hasExecutable("/usr/bin/apk", for: device) || viewModel.hasExecutable("/bin/apk", for: device) {
            return "Configure apk"
        }
        return "Configure opkg"
    }
}

struct SoftwareActionTextButton: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(title.appLocalized(language), action: action)
            .buttonStyle(.plain)
            .font(.body)
            .foregroundStyle(.tint)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 6)
    }
}

struct SoftwareFilterControl: View {
    @Environment(\.appLanguageID) private var language
    @Binding var mode: SoftwareMode
    @Binding var query: String
    @Binding var i18nFilter: SoftwareI18nFilter
    var onModeChange: () -> Void
    @State private var showingFilterPrompt = false
    @State private var draftQuery = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: "Filter".appLocalized(language))
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    filterField
                        .frame(minWidth: 180, maxWidth: .infinity)
                    modePicker
                        .frame(minWidth: 220)
                }

                VStack(alignment: .leading, spacing: 8) {
                    filterField
                    modePicker
                }
            }

            Picker("Display LuCI translation packages".appLocalized(language), selection: $i18nFilter) {
                ForEach(SoftwareI18nFilter.allCases) { filter in
                    Text(verbatim: filter.title.appLocalized(language)).tag(filter)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(.vertical, 6)
        .alert("Filter".appLocalized(language), isPresented: $showingFilterPrompt) {
            TextField("Type to filter...".appLocalized(language), text: $draftQuery)
                .routerTextInput()
            Button("OK".appLocalized(language)) {
                query = draftQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            Button("Cancel".appLocalized(language), role: .cancel) { }
        } message: {
            Text(verbatim: "Enter filter text.".appLocalized(language))
        }
    }

    private var modePicker: some View {
        Picker("Display mode".appLocalized(language), selection: $mode) {
            ForEach(SoftwareMode.allCases) { mode in
                Text(verbatim: mode.title.appLocalized(language)).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .frame(height: 34)
        .onChange(of: mode) { onModeChange() }
    }

    private var filterField: some View {
        Button {
            draftQuery = query
            showingFilterPrompt = true
        } label: {
            Text(verbatim: "Type to filter...".appLocalized(language))
                .foregroundStyle(.tint)
                .lineLimit(1)
                .frame(height: 34)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Type to filter".appLocalized(language))
    }
}

enum SoftwareI18nFilter: String, CaseIterable, Identifiable {
    case filtered
    case all
    case none

    var id: String { rawValue }

    var title: String {
        switch self {
        case .filtered: "filtered"
        case .all: "all"
        case .none: "none"
        }
    }

    func apply(to packages: [SoftwarePackage]) -> [SoftwarePackage] {
        switch self {
        case .all:
            return packages
        case .none:
            return packages.filter { !$0.name.hasPrefix("luci-i18n-") }
        case .filtered:
            return packages.filter { package in
                guard package.name.hasPrefix("luci-i18n-") else { return true }
                return package.name.hasPrefix("luci-i18n-base-") || package.name.hasSuffix("-en")
            }
        }
    }
}

enum SoftwareMode: String, CaseIterable, Identifiable {
    case available
    case installed
    case updates

    var id: String { rawValue }

    var title: String {
        switch self {
        case .available: "Available"
        case .installed: "Installed"
        case .updates: "Updates"
        }
    }
}

struct SoftwarePackageTable: View {
    @Environment(\.appLanguageID) private var language
    var device: Device
    var packages: [SoftwarePackage]
    var totalPackages: Int
    var mode: SoftwareMode
    var query: String
    var onResetFilter: () -> Void
    @State private var page = 0
    private let pageSize = 100

    private var pageCount: Int {
        max(Int(ceil(Double(packages.count) / Double(pageSize))), 1)
    }

    private var pagePackages: [SoftwarePackage] {
        let clamped = min(max(page, 0), pageCount - 1)
        return Array(packages.dropFirst(clamped * pageSize).prefix(pageSize))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(totalPackages == packages.count ? "\(packages.count) packages" : "\(packages.count) of \(totalPackages) packages")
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

            if packages.isEmpty {
                HStack(spacing: 4) {
                    Text(verbatim: noPackagesText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Button("Reset".appLocalized(language)) { onResetFilter() }
                            .font(.footnote)
                            .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 8)
            } else {
                HStack(spacing: 10) {
                    Text(verbatim: "Package name".appLocalized(language))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(verbatim: "Version".appLocalized(language))
                        .frame(width: 120, alignment: .leading)
                    Text(verbatim: "Size".appLocalized(language))
                        .frame(width: 76, alignment: .trailing)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

                ForEach(pagePackages) { package in
                    SoftwarePackageRow(device: device, package: package, mode: mode)
                }
            }
        }
        .onChange(of: packages.count) {
            page = min(page, pageCount - 1)
        }
    }

    private var noPackagesText: String {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty
            ? "No packages".appLocalized(language)
            : String(format: "No packages matching \"%@\".".appLocalized(language), trimmed)
    }
}

struct SoftwarePackageRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var package: SoftwarePackage
    var mode: SoftwareMode
    @State private var showingRemoveConfirmation = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(package.name)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            Text(package.version.ifBlank("-"))
                .font(.caption.monospaced())
                .lineLimit(1)
                .frame(width: 120, alignment: .leading)
            Text(package.size > 0 ? packageSizeText(package.size) : "-")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(width: 76, alignment: .trailing)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.45) {
            guard mode == .installed else { return }
            showingRemoveConfirmation = true
        }
        .alert("Remove package".appLocalized(language), isPresented: $showingRemoveConfirmation) {
            Button("Delete".appLocalized(language), role: .destructive) {
                viewModel.removeSoftwarePackage(device: device, packageName: package.name)
            }
            Button("Cancel".appLocalized(language), role: .cancel) { }
        } message: {
            Text(package.name)
        }
    }
}

func packageSizeText(_ bytes: Int) -> String {
    let units = ["B", "KB", "MB", "GB"]
    var amount = Double(bytes)
    var index = 0
    while amount >= 1024, index < units.count - 1 {
        amount /= 1024
        index += 1
    }
    return index == 0 ? "\(Int(amount)) \(units[index])" : "\(String(format: "%.1f", amount)) \(units[index])"
}

struct StartupPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var rcLocal = ""

    var state: StartupState { viewModel.startupStates[device.guid] ?? StartupState() }

    var body: some View {
        Group {
            Section {
                DisclosureGroup("Initscripts".appLocalized(language)) {
                    HStack(spacing: 10) {
                        Text(verbatim: "Start priority".appLocalized(language))
                            .frame(width: 96, alignment: .leading)
                        Text(verbatim: "Initscript".appLocalized(language))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(verbatim: "Actions".appLocalized(language))
                            .frame(width: 58, alignment: .trailing)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                    ForEach(startupServices) { service in
                        StartupServiceRow(device: device, service: service)
                    }
                }
                DisclosureGroup("Local Startup".appLocalized(language)) {
                    TextEditor(text: $rcLocal)
                        .font(.system(.footnote, design: .monospaced))
                        .frame(minHeight: 220)
                        .onAppear { if rcLocal.isEmpty { rcLocal = state.rcLocal } }
                    Button("Save".appLocalized(language)) { viewModel.saveLocalStartup(device: device, text: rcLocal) }
                }
            } header: {
                Text(verbatim: "Control init scripts and inspect services started during boot.".appLocalized(language))
            }
        }
        .task {
            if state.services.isEmpty && state.rcLocal.isEmpty {
                viewModel.loadStartupState(device)
            }
        }
    }

    private var startupServices: [ServiceItem] {
        state.services
            .filter { !$0.name.isEmpty && $0.startPriority < 100 }
            .sorted {
                if $0.startPriority != $1.startPriority {
                    return $0.startPriority < $1.startPriority
                }
                return $0.name < $1.name
            }
    }
}

struct StartupServiceRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var service: ServiceItem

    var body: some View {
        HStack(spacing: 10) {
            Text(String(format: "%02d", service.startPriority))
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 96, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(service.name)
                    .font(.body.weight(.semibold))
                    .lineLimit(1)
                Text(verbatim: (service.enabled ? "Enabled" : "Disabled").appLocalized(language))
                    .font(.caption)
                    .foregroundStyle(service.enabled ? .green : .secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Menu {
                Button((service.enabled ? "Disable" : "Enable").appLocalized(language)) {
                    viewModel.setStartupServiceAction(device: device, serviceName: service.name, action: service.enabled ? "disable" : "enable")
                }
                Button("Start".appLocalized(language)) {
                    viewModel.setStartupServiceAction(device: device, serviceName: service.name, action: "start")
                }
                Button("Restart".appLocalized(language)) {
                    viewModel.setStartupServiceAction(device: device, serviceName: service.name, action: "restart")
                }
                Button("Reload".appLocalized(language)) {
                    viewModel.setStartupServiceAction(device: device, serviceName: service.name, action: "reload")
                }
                Button("Stop".appLocalized(language)) {
                    viewModel.setStartupServiceAction(device: device, serviceName: service.name, action: "stop")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .frame(width: 58, alignment: .trailing)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.45) {
            viewModel.detailTitle = service.name
            viewModel.detailText = [
                "\("Start priority".appLocalized(language)): \(String(format: "%02d", service.startPriority))",
                "\("Initscript".appLocalized(language)): \(service.name)",
                "\("Startup".appLocalized(language)): \((service.enabled ? "Enabled" : "Disabled").appLocalized(language))"
            ].joined(separator: "\n")
        }
    }
}

struct ScheduledTasksPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var crontab = ""

    var state: ScheduledTasksState { viewModel.scheduledTaskStates[device.guid] ?? ScheduledTasksState() }

    var body: some View {
        Group {
            PanelHeader(title: "Scheduled Tasks", actionTitle: "Load") { viewModel.loadScheduledTasksState(device) }
            TextEditor(text: $crontab)
                .font(.system(.footnote, design: .monospaced))
                .frame(minHeight: 260)
                .onAppear { if crontab.isEmpty { crontab = state.crontab } }
            HStack {
                Button("Save".appLocalized(language)) { viewModel.saveScheduledTasks(device: device, text: crontab) }
                Button("Reload Cron".appLocalized(language)) { viewModel.reloadCron(device) }
            }
        }
        .task {
            if state.crontab.isEmpty {
                viewModel.loadScheduledTasksState(device)
            }
        }
    }
}

struct MountPointsPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var anonSwap = false
    @State private var anonMount = false
    @State private var autoSwap = true
    @State private var autoMount = true
    @State private var checkFilesystems = false

    var state: MountState { viewModel.mountStates[device.guid] ?? MountState() }

    var body: some View {
        Group {
            Section {
                DisclosureGroup("Global Settings".appLocalized(language)) {
                Button("Generate Config".appLocalized(language)) { viewModel.detectMountConfiguration(device) }
                    .buttonStyle(.plain)
                    .font(.body)
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 6)
                Button("Mount attached devices".appLocalized(language)) { viewModel.mountConfiguredFilesystems(device) }
                    .buttonStyle(.plain)
                    .font(.body)
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 6)
                SystemSettingControlRow(title: "Anonymous Swap", longPressText: anonSwap ? "Enabled" : "Disabled") {
                    Toggle("Anonymous Swap".appLocalized(language), isOn: $anonSwap)
                        .labelsHidden()
                }
                SystemSettingControlRow(title: "Anonymous Mount", longPressText: anonMount ? "Enabled" : "Disabled") {
                    Toggle("Anonymous Mount".appLocalized(language), isOn: $anonMount)
                        .labelsHidden()
                }
                SystemSettingControlRow(title: "Automount Swap", longPressText: autoSwap ? "Enabled" : "Disabled") {
                    Toggle("Automount Swap".appLocalized(language), isOn: $autoSwap)
                        .labelsHidden()
                }
                SystemSettingControlRow(title: "Automount Filesystem", longPressText: autoMount ? "Enabled" : "Disabled") {
                    Toggle("Automount Filesystem".appLocalized(language), isOn: $autoMount)
                        .labelsHidden()
                }
                SystemSettingControlRow(title: "Check filesystems before mount", longPressText: checkFilesystems ? "Enabled" : "Disabled") {
                    Toggle("Check filesystems before mount".appLocalized(language), isOn: $checkFilesystems)
                        .labelsHidden()
                }
                Button("Save Global Settings".appLocalized(language)) {
                    viewModel.setFstabGlobalOptions(device: device, values: [
                        "anon_swap": anonSwap ? "1" : "0",
                        "anon_mount": anonMount ? "1" : "0",
                        "auto_swap": autoSwap ? "1" : "0",
                        "auto_mount": autoMount ? "1" : "0",
                        "check_fs": checkFilesystems ? "1" : "0"
                    ])
                }
                }
            } header: {
                Text(verbatim: "Inspect mounted filesystems and storage-related configuration.".appLocalized(language))
            }
            DisclosureGroup("Mounted File Systems".appLocalized(language)) {
                if state.mountedFilesystems.isEmpty {
                    Text(verbatim: "Unable to obtain mount information".appLocalized(language))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(state.mountedFilesystems) { item in
                        MountedFilesystemRow(device: device, item: item)
                    }
                }
            }
            DisclosureGroup("Mount Points".appLocalized(language)) {
                MountEntryEditor(device: device, entry: nil, type: "mount")
                ForEach(state.mountConfigs) { entry in
                    MountEntryEditor(device: device, entry: entry, type: "mount")
                }
            }
            DisclosureGroup("SWAP") {
                MountEntryEditor(device: device, entry: nil, type: "swap")
                ForEach(state.swapConfigs) { entry in
                    MountEntryEditor(device: device, entry: entry, type: "swap")
                }
            }
            DisclosureGroup("Block Devices".appLocalized(language)) {
                Button("Raw Details".appLocalized(language)) { viewModel.loadMountPoints(device) }
                Text(verbatim: state.devicesText.ifBlank("No data".appLocalized(language)))
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
        .task {
            if state.globalRows.isEmpty && state.devicesText.isEmpty {
                viewModel.loadMountPointsState(device)
            }
        }
        .onAppear { applyState(state) }
        .onChange(of: state) { _, newValue in applyState(newValue) }
    }

    private func applyState(_ state: MountState) {
        anonSwap = (state.globalValues["anon_swap"] ?? "0").uciBool
        anonMount = (state.globalValues["anon_mount"] ?? "0").uciBool
        autoSwap = (state.globalValues["auto_swap"] ?? "1").uciBool
        autoMount = (state.globalValues["auto_mount"] ?? "1").uciBool
        checkFilesystems = (state.globalValues["check_fs"] ?? "0").uciBool
    }
}

struct MountedFilesystemRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: MountedFilesystemItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SystemSettingControlRow(title: "Filesystem", longPressText: item.device) {
                Text(item.device)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            SystemSettingControlRow(title: "Mount Point", longPressText: item.mountPoint) {
                Text(item.mountPoint)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            SystemSettingControlRow(title: "Available", longPressText: item.available) {
                Text(item.available)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            SystemSettingControlRow(title: "Used", longPressText: item.used) {
                Text(item.used)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            SystemSettingControlRow(title: "Unmount", longPressText: item.canUnmount ? "Available" : "-") {
                if item.canUnmount {
                    Button("Unmount".appLocalized(language), role: .destructive) {
                        viewModel.unmountFilesystem(device: device, mountPoint: item.mountPoint)
                    }
                } else {
                    Text("-")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

struct MountEntryEditor: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var entry: MountConfigEntry?
    var type: String
    @State private var expanded = false
    @State private var enabled = true
    @State private var uuid = ""
    @State private var label = ""
    @State private var devicePath = ""
    @State private var target = ""
    @State private var fstype = ""
    @State private var options = "defaults"
    @State private var freq = ""
    @State private var passno = ""
    @State private var confirmingDelete = false

    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            Toggle("Enabled".appLocalized(language), isOn: $enabled)
            TextField("UUID", text: $uuid)
                .routerTextInput()
            TextField("Label".appLocalized(language), text: $label)
                .routerTextInput()
            TextField("Device".appLocalized(language), text: $devicePath)
                .routerTextInput()
            if type == "mount" {
                TextField("Mount point".appLocalized(language), text: $target)
                    .routerTextInput()
                TextField("Filesystem".appLocalized(language), text: $fstype)
                    .routerTextInput()
                TextField("Mount options".appLocalized(language), text: $options)
                    .routerTextInput()
                TextField("Dump".appLocalized(language), text: $freq)
                    .numericInput()
                TextField("Pass".appLocalized(language), text: $passno)
                    .numericInput()
            }
            HStack {
                Button(entry == nil ? addTitle : saveTitle) {
                    viewModel.saveFstabEntry(device: device, sectionName: entry?.sectionName ?? "", type: type, values: values)
                }
                if entry != nil {
                    Button("Delete".appLocalized(language), role: .destructive) { confirmingDelete = true }
                }
            }
            if !entryRows.isEmpty {
                OverviewRows(rows: entryRows)
            }
        } label: {
            Text(verbatim: entry?.sectionName ?? addTitle)
        }
        .onAppear { applyEntry() }
        .confirmationDialog(String(format: "Delete %@?".appLocalized(language), localizedTitle), isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete".appLocalized(language), role: .destructive) {
                if let entry {
                    viewModel.deleteFstabEntry(device: device, sectionName: entry.sectionName)
                }
            }
            Button("Cancel".appLocalized(language), role: .cancel) {}
        }
    }

    private var title: String { type == "swap" ? "SWAP" : "Mount Point" }
    private var localizedTitle: String { title.appLocalized(language) }
    private var addTitle: String { String(format: "Add %@".appLocalized(language), localizedTitle) }
    private var saveTitle: String { String(format: "Save %@".appLocalized(language), localizedTitle) }

    private var entryRows: [InfoRow] { entry?.rows ?? [] }

    private var values: [String: String] {
        [
            "enabled": enabled ? "1" : "0",
            "uuid": uuid,
            "label": label,
            "device": devicePath,
            "target": target,
            "fstype": fstype,
            "options": options,
            "freq": freq,
            "passno": passno
        ]
    }

    private func applyEntry() {
        guard let entry else {
            target = type == "mount" ? "/mnt/" : ""
            return
        }
        enabled = entry.enabled
        uuid = entry.uuid
        label = entry.label
        devicePath = entry.device
        target = entry.target
        fstype = entry.fstype
        options = entry.options
        freq = entry.freq
        passno = entry.passno
    }
}

struct LedConfigurationPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device

    var state: LedConfigurationState { viewModel.ledConfigurationStates[device.guid] ?? LedConfigurationState() }

    var body: some View {
        Group {
            PanelHeader(title: "LED Configuration", actionTitle: "Load") { viewModel.loadLedConfigurationState(device) }
            if state.leds.isEmpty && state.entries.isEmpty {
                Text(verbatim: "No LED configuration loaded.".appLocalized(language))
                    .foregroundStyle(.secondary)
            } else {
                DisclosureGroup("Available LEDs".appLocalized(language)) {
                    ForEach(state.leds, id: \.self) { led in
                        Text(led).font(.footnote)
                    }
                }
                DisclosureGroup("LED Actions".appLocalized(language)) {
                    LedConfigurationEditor(device: device, entry: nil, leds: state.leds, triggers: state.triggers)
                    ForEach(state.entries) { entry in
                        LedConfigurationEditor(device: device, entry: entry, leds: state.leds, triggers: state.triggers)
                    }
                }
                DisclosureGroup("Raw Details".appLocalized(language)) {
                    Text(verbatim: state.rawText.ifBlank("No data".appLocalized(language)))
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                }
            }
        }
        .task {
            if state.leds.isEmpty && state.entries.isEmpty {
                viewModel.loadLedConfigurationState(device)
            }
        }
    }
}

struct LedConfigurationEditor: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var entry: LedConfigEntry?
    var leds: [String]
    var triggers: [String]
    @State private var expanded = false
    @State private var name = ""
    @State private var sysfs = ""
    @State private var trigger = ""
    @State private var interval = "50"
    @State private var confirmingDelete = false

    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            TextField("Name".appLocalized(language), text: $name)
                .routerTextInput()
            Picker("LED Name".appLocalized(language), selection: $sysfs) {
                Text(verbatim: "Select LED".appLocalized(language)).tag("")
                ForEach(leds, id: \.self) { led in
                    Text(led).tag(led)
                }
            }
            Picker("Trigger".appLocalized(language), selection: $trigger) {
                Text(verbatim: "Select Trigger".appLocalized(language)).tag("")
                ForEach(triggers, id: \.self) { item in
                    Text(item).tag(item)
                }
            }
            TextField("Interval (milliseconds)".appLocalized(language), text: $interval)
                .numericInput()
            HStack {
                Button((entry == nil ? "Add LED Action" : "Save LED Action").appLocalized(language)) {
                    viewModel.saveLedConfiguration(device: device, sectionName: entry?.sectionName ?? "", values: [
                        "name": name,
                        "sysfs": sysfs,
                        "trigger": trigger,
                        "interval": interval
                    ])
                }
                .disabled(sysfs.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || trigger.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if entry != nil {
                    Button("Delete".appLocalized(language), role: .destructive) { confirmingDelete = true }
                }
            }
            if let entry, !entry.rows.isEmpty {
                OverviewRows(rows: entry.rows)
            }
        } label: {
            Text(verbatim: (entry?.name.ifBlank(entry?.sectionName ?? "LED Action") ?? "Add LED Action").appLocalized(language))
        }
        .onAppear { applyEntry() }
        .confirmationDialog("Delete LED action?".appLocalized(language), isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete".appLocalized(language), role: .destructive) {
                if let entry {
                    viewModel.deleteLedConfiguration(device: device, sectionName: entry.sectionName)
                }
            }
            Button("Cancel".appLocalized(language), role: .cancel) {}
        }
    }

    private func applyEntry() {
        guard let entry else {
            sysfs = leds.first ?? ""
            trigger = triggers.first ?? ""
            return
        }
        name = entry.name
        sysfs = entry.sysfs
        trigger = entry.trigger
        interval = entry.interval
    }
}

private enum AttendedSysupgradePage: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case configuration = "Configuration"

    var id: String { rawValue }
}

private let attendedSysupgradeControlHeight: CGFloat = 34

struct AttendedSysupgradePanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var page: AttendedSysupgradePage = .overview
    @State private var serverURL = ""
    @State private var rebuilders = ""
    @State private var loginCheckForUpgrades = false
    @State private var autoSearch = true
    @State private var advancedMode = false
    @State private var showingFirmwareSearch = false
    @State private var firmwareSearchInProgress = false
    @State private var firmwareSearchMessage = ""

    var state: AttendedSysupgradeState { viewModel.attendedSysupgradeStates[device.guid] ?? AttendedSysupgradeState() }

    var body: some View {
        Group {
            Section {
                Picker("Attended Sysupgrade page".appLocalized(language), selection: $page) {
                    ForEach(AttendedSysupgradePage.allCases) { page in
                        Text(verbatim: page.rawValue.appLocalized(language)).tag(page)
                    }
                }
                .pickerStyle(.segmented)
                .frame(height: attendedSysupgradeControlHeight)

                if page == .overview {
                    Button {
                        searchForFirmwareUpgrade()
                    } label: {
                        Text(verbatim: "Search for firmware upgrade".appLocalized(language))
                            .font(.body)
                            .foregroundStyle(.tint)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    .disabled(firmwareSearchInProgress)

                    if state.rows.isEmpty {
                        Text(verbatim: "No data".appLocalized(language))
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(state.rows) { row in
                            AppLabeledContent(row.label, value: row.value)
                                .font(.body)
                        }
                    }
                    Text(verbatim: state.text.ifBlank("Install auc or owut on the router to use attended sysupgrade checks.".appLocalized(language)))
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                }
            } header: {
                Text(verbatim: "The attended sysupgrade service allows to upgrade vanilla and custom firmware images easily.\nThis is done by building a new firmware on demand via an online service.".appLocalized(language))
            }

            if page == .configuration {
                Section("Server".appLocalized(language)) {
                    AttendedSysupgradeEditableTextRow(
                        title: "Address",
                        help: "Address of the sysupgrade server",
                        placeholder: "Address",
                        value: $serverURL
                    )
                    AttendedSysupgradeEditableTextRow(
                        title: "Rebuilders",
                        help: "Other ASU server instances that rebuild a requested image. Allows to compare checksums and verify that the results are the same.",
                        placeholder: "Rebuilders",
                        value: $rebuilders,
                        multiline: true
                    )
                }

                Section("Client".appLocalized(language)) {
                    AttendedSysupgradeInfoControlRow(
                        title: "Check for upgrades",
                        help: "Check for upgrades whenever the Status -> Overview page is loaded."
                    ) {
                        Toggle("Check for upgrades".appLocalized(language), isOn: $loginCheckForUpgrades)
                            .labelsHidden()
                    }
                    AttendedSysupgradeInfoControlRow(
                        title: "Search on opening",
                        help: "Search for upgrades when opening the Attended Sysupgrade tab"
                    ) {
                        Toggle("Search on opening".appLocalized(language), isOn: $autoSearch)
                            .labelsHidden()
                    }
                    AttendedSysupgradeInfoControlRow(
                        title: "Advanced Mode",
                        help: "Show advanced options like package list modification"
                    ) {
                        Toggle("Advanced Mode".appLocalized(language), isOn: $advancedMode)
                            .labelsHidden()
                    }
                }

                Section {
                    HStack(spacing: 12) {
                        Button {
                            viewModel.saveAttendedSysupgradeConfiguration(
                                device: device,
                                serverURL: serverURL,
                                rebuilders: rebuilders,
                                loginCheckForUpgrades: loginCheckForUpgrades,
                                autoSearch: autoSearch,
                                advancedMode: advancedMode
                            )
                        } label: {
                            Text(verbatim: "Save Configuration".appLocalized(language))
                                .frame(maxWidth: .infinity)
                                .frame(height: attendedSysupgradeControlHeight)
                        }
                        .opmgrProminentButtonStyle()

                        Button(role: .destructive) {
                            resetConfigurationDraft()
                        } label: {
                            Text(verbatim: "Reset".appLocalized(language))
                                .frame(maxWidth: .infinity)
                                .frame(height: attendedSysupgradeControlHeight)
                        }
                        .opmgrProminentButtonStyle()
                        .tint(.red)
                    }
                }
            }
        }
        .task {
            if state.rows.isEmpty && state.serverValues.isEmpty && state.clientValues.isEmpty {
                viewModel.loadAttendedSysupgradeState(device)
            }
        }
        .onAppear { applyState(state) }
        .onChange(of: state) { _, newValue in applyState(newValue) }
        .alert("Search for firmware upgrade".appLocalized(language), isPresented: $showingFirmwareSearch) {
            if !firmwareSearchInProgress {
                Button("OK".appLocalized(language), role: .cancel) { }
            }
        } message: {
            Text(verbatim: firmwareSearchMessage.appLocalized(language))
        }
    }

    private func applyState(_ state: AttendedSysupgradeState) {
        serverURL = state.serverValues["url"] ?? serverURL
        rebuilders = state.serverValues["rebuilder"] ?? rebuilders
        loginCheckForUpgrades = (state.clientValues["login_check_for_upgrades"] ?? "0").uciBool
        autoSearch = (state.clientValues["auto_search"] ?? "1").uciBool
        advancedMode = (state.clientValues["advanced_mode"] ?? "0").uciBool
    }

    private func resetConfigurationDraft() {
        applyState(state)
    }

    private func searchForFirmwareUpgrade() {
        firmwareSearchInProgress = true
        firmwareSearchMessage = "Searching for firmware upgrade..."
        showingFirmwareSearch = true
        viewModel.checkAttendedSysupgrade(device) { result in
            firmwareSearchMessage = result.ifBlank("No data".appLocalized(language))
            firmwareSearchInProgress = false
            showingFirmwareSearch = true
        }
    }
}

struct AttendedSysupgradeEditableTextRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var help: String
    var placeholder: String
    @Binding var value: String
    var multiline = false
    @State private var showingEditor = false
    @State private var draftValue = ""

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(verbatim: localizedTitle)
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(width: 178, alignment: .leading)
                .layoutPriority(2)

            Text(displayValue)
                .font(.body)
                .foregroundStyle(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .secondary : .primary)
                .lineLimit(1)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.45) {
            draftValue = value
            showingEditor = true
        }
        .sheet(isPresented: $showingEditor) {
            NavigationStack {
                Form {
                    Section {
                        Text(verbatim: help.appLocalized(language))
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    Section(localizedTitle) {
                        if multiline {
                            TextEditor(text: $draftValue)
                                .font(.system(.body, design: .monospaced))
                                .frame(minHeight: 160)
                        } else {
                            TextField(placeholder.appLocalized(language), text: $draftValue)
                                .routerTextInput()
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                    }
                }
                .navigationTitle(localizedTitle)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel".appLocalized(language)) { showingEditor = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("OK".appLocalized(language)) {
                            value = draftValue.trimmingCharacters(in: .whitespacesAndNewlines)
                            showingEditor = false
                        }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }

    private var localizedTitle: String {
        title.appLocalized(language)
    }

    private var displayValue: String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "-" }
        if multiline {
            return trimmed.components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: ", ")
        }
        return trimmed
    }
}

struct AttendedSysupgradeInfoControlRow<Control: View>: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var help: String
    @ViewBuilder var control: Control
    @State private var showingHelp = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(verbatim: localizedTitle)
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(width: 178, alignment: .leading)
                .layoutPriority(2)

            control
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Button {
                showingHelp = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.body)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("\(localizedTitle) \("description".appLocalized(language))")
        }
        .padding(.vertical, 6)
        .alert(localizedTitle, isPresented: $showingHelp) {
            Button("OK".appLocalized(language), role: .cancel) { }
        } message: {
            Text(verbatim: help.appLocalized(language))
        }
    }

    private var localizedTitle: String {
        title.appLocalized(language)
    }
}

struct BackupFlashPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var sysupgradeConfig = ""
    @State private var showingRestoreImporter = false
    @State private var showingFlashImporter = false
    @State private var showingBackupAlert = false
    @State private var showingRestoreActions = false
    @State private var showingConfigurationActions = false
    @State private var showingBackupFileList = false
    @State private var showingAddBackupPath = false
    @State private var pendingFirmwareURL: URL?
    @State private var keepSettings = true
    @State private var forceUpgrade = false
    @State private var skipUnchangedBackupFiles = false
    @State private var backupInstalledPackages = false
    @State private var backupPath = ""
    @State private var confirmingErase = false
    @State private var confirmingFlash = false

    var state: FirmwareState { viewModel.firmwareStates[device.guid] ?? FirmwareState() }

    var body: some View {
        Group {
            BackupFlashActionRow(title: "Backup", systemImage: "archivebox") {
                showingBackupAlert = true
            }
            BackupFlashActionRow(title: "Restore", systemImage: "arrow.uturn.backward.circle") {
                showingRestoreActions = true
            }
            BackupFlashActionRow(title: "Flash", systemImage: "bolt.trianglebadge.exclamationmark") {
                showingFlashImporter = true
            }
            BackupFlashActionRow(title: "Configuration", systemImage: "doc.text") {
                showingConfigurationActions = true
            }
        }
        .task {
            if state.rows.isEmpty {
                viewModel.loadFirmwareState(device)
            }
        }
        .onAppear { applyState(state) }
        .onChange(of: state) { _, newValue in applyState(newValue) }
        .fileImporter(isPresented: $showingRestoreImporter, allowedContentTypes: [.data], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    viewModel.restoreBackupArchive(device: device, fileURL: url)
                }
            case .failure(let error):
                viewModel.message = "Backup archive selection failed: \(error.localizedDescription)"
            }
        }
        .fileImporter(isPresented: $showingFlashImporter, allowedContentTypes: [.data], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                pendingFirmwareURL = urls.first
                confirmingFlash = pendingFirmwareURL != nil
            case .failure(let error):
                viewModel.message = "Firmware image selection failed: \(error.localizedDescription)"
            }
        }
        .alert("Backup".appLocalized(language), isPresented: $showingBackupAlert) {
            Button("OK".appLocalized(language)) {
                viewModel.createBackupArchive(device)
            }
            Button("Cancel".appLocalized(language), role: .cancel) {}
        } message: {
            Text(verbatim: "download a tar archive of the current configuration files.".appLocalized(language))
        }
        .sheet(isPresented: $showingRestoreActions) {
            BackupFlashRestoreSheet(
                onReset: {
                    showingRestoreActions = false
                    showAfterSheetDismissal {
                        confirmingErase = true
                    }
                },
                onRestore: {
                    showingRestoreActions = false
                    showAfterSheetDismissal {
                        showingRestoreImporter = true
                    }
                }
            )
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingConfigurationActions) {
            BackupFlashConfigurationSheet(
                onShow: {
                    showingConfigurationActions = false
                    showAfterSheetDismissal {
                        showingBackupFileList = true
                        viewModel.loadBackupFileList(device, showDetail: false)
                    }
                },
                onAdd: {
                    showingConfigurationActions = false
                    showAfterSheetDismissal {
                        backupPath = ""
                        showingAddBackupPath = true
                    }
                }
            )
            .presentationDetents([.medium, .large])
        }
        .alert("Add".appLocalized(language), isPresented: $showingAddBackupPath) {
            TextField("Path".appLocalized(language), text: $backupPath)
            Button("OK".appLocalized(language)) {
                addBackupPath()
            }
            Button("Cancel".appLocalized(language), role: .cancel) {}
        }
        .sheet(isPresented: $showingBackupFileList) {
            NavigationStack {
                ScrollView {
                    Text(verbatim: state.backupFileList.ifBlank("No data".appLocalized(language)))
                        .font(.system(.footnote, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .textSelection(.enabled)
                }
                .navigationTitle("Backup File List".appLocalized(language))
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done".appLocalized(language)) {
                            showingBackupFileList = false
                        }
                    }
                }
            }
        }
        .alert("Reset to defaults?".appLocalized(language), isPresented: $confirmingErase) {
            Button("Cancel".appLocalized(language), role: .cancel) {}
            Button("Confirm".appLocalized(language), role: .destructive) {
                viewModel.eraseConfigurationAndReboot(device)
            }
        } message: {
            Text(verbatim: "This will erase the configuration and reboot the device.".appLocalized(language))
        }
        .confirmationDialog("Flash selected firmware?".appLocalized(language), isPresented: $confirmingFlash, titleVisibility: .visible) {
            Button("Flash Firmware".appLocalized(language), role: .destructive) {
                if let pendingFirmwareURL {
                    viewModel.flashFirmwareImage(
                        device: device,
                        fileURL: pendingFirmwareURL,
                        keepSettings: keepSettings,
                        force: forceUpgrade,
                        skipUnchangedBackupFiles: skipUnchangedBackupFiles,
                        backupInstalledPackages: backupInstalledPackages
                    )
                }
            }
            Button("Cancel".appLocalized(language), role: .cancel) {}
        } message: {
            Text(verbatim: "The device will replace the running firmware. Do not power it off during sysupgrade.".appLocalized(language))
        }
    }

    private func applyState(_ state: FirmwareState) {
        sysupgradeConfig = state.sysupgradeConfig
    }

    private func addBackupPath() {
        let trimmed = backupPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let currentConfig = state.sysupgradeConfig.ifBlank(sysupgradeConfig).trimmingCharacters(in: .newlines)
        let updatedConfig = currentConfig.isEmpty ? trimmed : "\(currentConfig)\n\(trimmed)"
        viewModel.saveSysupgradeConfig(device: device, text: updatedConfig)
    }

    private func showAfterSheetDismissal(_ action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            action()
        }
    }
}

private struct BackupFlashActionRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var systemImage: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 24)
                Text(verbatim: title.appLocalized(language))
                    .foregroundStyle(Color.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct BackupFlashRestoreSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    var onReset: () -> Void
    var onRestore: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    BackupFlashSheetActionRow(
                        title: "Reset to defaults",
                        detail: "Perform reset",
                        systemImage: "arrow.counterclockwise",
                        role: .destructive,
                        action: onReset
                    )
                    BackupFlashSheetActionRow(
                        title: "Restore backup",
                        detail: "Upload archive...",
                        systemImage: "square.and.arrow.up",
                        action: onRestore
                    )
                } footer: {
                    Text(verbatim: "To restore configuration files, you can upload a previously generated backup archive here. To reset the firmware to its initial state, click \"Perform reset\" (only possible with squashfs images).\n\nCustom files (certificates, scripts) may remain on the system. To prevent this, perform a factory-reset first.".appLocalized(language))
                }
            }
            .navigationTitle("Restore".appLocalized(language))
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

private struct BackupFlashConfigurationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    var onShow: () -> Void
    var onAdd: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    BackupFlashSheetActionRow(
                        title: "Show",
                        detail: "Open list...",
                        systemImage: "list.bullet.rectangle",
                        action: onShow
                    )
                    BackupFlashSheetActionRow(
                        title: "Add",
                        detail: "Add backup file or directory pattern",
                        systemImage: "plus",
                        action: onAdd
                    )
                } footer: {
                    Text(verbatim: "This is a list of shell glob patterns for matching files and directories to include during sysupgrade. Modified files in /etc/config/ and certain other configurations are automatically preserved.".appLocalized(language))
                }
            }
            .navigationTitle("Configuration".appLocalized(language))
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

private struct BackupFlashSheetActionRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var detail: String
    var systemImage: String
    var role: ButtonRole?
    var action: () -> Void

    init(title: String, detail: String, systemImage: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.title = title
        self.detail = detail
        self.systemImage = systemImage
        self.role = role
        self.action = action
    }

    var body: some View {
        Button(role: role, action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: title.appLocalized(language))
                    Text(verbatim: detail.appLocalized(language))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct RebootPanel: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Restart the router.".appLocalized(language))
                .foregroundStyle(.secondary)
            Button("Perform reboot".appLocalized(language)) {
                viewModel.reboot(device)
            }
            .opmgrProminentButtonStyle()
        }
    }
}
