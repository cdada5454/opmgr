import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct PanelHeader: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var actionTitle: String
    var action: () -> Void

    var body: some View {
        HStack {
            Text(verbatim: title.appLocalized(language))
                .font(.headline)
            Spacer()
            Button(action: action) {
                Text(verbatim: actionTitle.appLocalized(language))
            }
        }
    }
}

struct OverviewRows: View {
    @Environment(\.appLanguageID) private var language
    var rows: [InfoRow]

    var body: some View {
        if rows.isEmpty {
            Text(verbatim: "No data".appLocalized(language))
                .foregroundStyle(.secondary)
        } else {
            ForEach(rows) { row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
            }
        }
    }
}

struct InterfaceRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: InterfaceItem
    var onEdit: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: interfaceSymbol)
                    .font(.title3)
                    .foregroundStyle(item.up ? Color.accentColor : Color.secondary)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                    Text(verbatim: [item.up ? "up".appLocalized(language) : "down".appLocalized(language), item.protocolName.appLocalized(language), item.deviceName].filter { !$0.isEmpty && $0 != "-" }.joined(separator: "  "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Start".appLocalized(language)) { viewModel.startInterface(device: device, interfaceName: item.name) }
                        .disabled(item.up)
                    Button("Restart".appLocalized(language)) { viewModel.restartInterface(device: device, interfaceName: item.name) }
                    Button("Stop".appLocalized(language)) { viewModel.stopInterface(device: device, interfaceName: item.name) }
                        .disabled(!item.up)
                    if let onEdit {
                        Button("Edit".appLocalized(language)) { onEdit() }
                    }
                    if onEdit != nil {
                        Button("Delete".appLocalized(language), role: .destructive) {
                            viewModel.deleteNetworkInterface(device: device, name: item.name)
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                }
            }

            ForEach(item.rows) { row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
            }
        }
        .padding(.vertical, 6)
    }

    private var interfaceSymbol: String {
        let normalized = item.name.lowercased()
        if normalized.contains("wan") { return "globe" }
        if normalized.contains("lan") { return "network" }
        if normalized.contains("wifi") || normalized.contains("wlan") { return "wifi" }
        return "cable.connector"
    }
}

struct NetworkDeviceRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: NetworkDeviceItem
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: deviceSymbol)
                    .font(.title3)
                    .foregroundStyle(item.configured ? Color.accentColor : Color.secondary)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                    Text(verbatim: [networkDeviceTypeTitle(item.type).appLocalized(language), item.configured ? "configured".appLocalized(language) : "runtime".appLocalized(language)].joined(separator: "  "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button((item.configured ? "Edit" : "Configure").appLocalized(language)) { onEdit() }
                    Button("Unconfigure".appLocalized(language), role: .destructive) {
                        viewModel.deleteNetworkDeviceConfig(device: device, sectionName: item.sectionName)
                    }
                    .disabled(!item.configured)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                }
            }

            ForEach(item.rows) { row in
                AppLabeledContent(row.label, value: row.value)
                    .font(.footnote)
            }
        }
        .padding(.vertical, 6)
    }

    private var deviceSymbol: String {
        switch item.type.lowercased() {
        case "bridge": return "point.3.connected.trianglepath.dotted"
        case "wifi": return "wifi"
        case "8021q", "8021ad", "vlan": return "tag"
        default: return "cable.connector"
        }
    }
}

struct NetworkInterfaceEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: InterfaceItem?
    @State private var name: String
    @State private var protocolName: String
    @State private var deviceName: String
    @State private var disabled: Bool
    @State private var autoStart: Bool

    init(device: Device, item: InterfaceItem?) {
        self.device = device
        self.item = item
        self._name = State(initialValue: item?.name ?? "")
        self._protocolName = State(initialValue: item?.protocolName ?? "none")
        self._deviceName = State(initialValue: item?.deviceName == "-" ? "" : item?.deviceName ?? "")
        self._disabled = State(initialValue: false)
        self._autoStart = State(initialValue: true)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("General Settings".appLocalized(language)) {
                    TextField("Name".appLocalized(language), text: $name)
                        .routerTextInput()
                        .disabled(item != nil)
                    Picker("Protocol".appLocalized(language), selection: $protocolName) {
                        ForEach(networkProtocolOptions(), id: \.value) { option in
                            Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                        }
                    }
                    TextField("Device".appLocalized(language), text: $deviceName)
                        .routerTextInput()
                    Toggle("Disable this interface".appLocalized(language), isOn: $disabled)
                    Toggle("Bring up on boot".appLocalized(language), isOn: $autoStart)
                }
            }
            .navigationTitle((item == nil ? "Add new interface" : "Edit interface").appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        if item == nil {
                            viewModel.addNetworkInterface(device: device, name: name, protocolName: protocolName, deviceName: deviceName)
                        } else {
                            viewModel.updateNetworkInterface(device: device, name: name, protocolName: protocolName, deviceName: deviceName, disabled: disabled, autoStart: autoStart)
                        }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct NetworkDeviceEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: NetworkDeviceItem
    @State private var name: String
    @State private var type: String
    @State private var mac: String
    @State private var mtu: String

    init(device: Device, item: NetworkDeviceItem) {
        self.device = device
        self.item = item
        self._name = State(initialValue: item.name)
        self._type = State(initialValue: item.type.isEmpty ? "ethernet" : item.type)
        self._mac = State(initialValue: networkRowValue(item.rows, "MAC"))
        self._mtu = State(initialValue: networkRowValue(item.rows, "MTU"))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section((item.configured ? "Device configuration" : "Add device configuration").appLocalized(language)) {
                    TextField("Device".appLocalized(language), text: $name)
                        .routerTextInput()
                    Picker("Type".appLocalized(language), selection: $type) {
                        ForEach(networkDeviceTypeOptions(), id: \.self) { value in
                            Text(verbatim: networkDeviceTypeTitle(value).appLocalized(language)).tag(value)
                        }
                    }
                    TextField("MAC Address".appLocalized(language), text: $mac)
                        .routerTextInput()
                    TextField("MTU".appLocalized(language), text: $mtu)
                        .numericInput()
                }
            }
            .navigationTitle((item.configured ? "Edit device" : "Configure device").appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.saveNetworkDeviceConfig(device: device, sectionName: item.sectionName, name: name, type: type, mac: mac, mtu: mtu)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct NetworkGlobalEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    private var hasDSL: Bool
    @State private var values: [String: String]

    init(device: Device, sections: [OverviewSection]) {
        self.device = device
        let globalRows = sections.first { $0.title == "Global network options" }?.rows ?? []
        let dslRows = sections.first { $0.title.hasPrefix("DSL") }?.rows ?? []
        self.hasDSL = !dslRows.isEmpty
        var initialValues: [String: String] = [
            "ula_prefix": networkRowValue(globalRows, "IPv6 ULA-Prefix"),
            "dhcp_default_duid": networkRowValue(globalRows, "Default DUID"),
            "multipath": networkRowValue(globalRows, "Multi-Path TCP"),
            "tcp_l3mdev": networkRowValue(globalRows, "TCP Layer 3 Master Device (tcp_l3mdev) accept"),
            "udp_l3mdev": networkRowValue(globalRows, "UDP Layer 3 Master Device (udp_l3mdev) accept"),
            "packet_steering": networkRowValue(globalRows, "Packet Steering", defaultValue: "1"),
            "steering_flows": networkRowValue(globalRows, "Steering flows (RPS)")
        ]
        if !dslRows.isEmpty {
            initialValues.merge([
                "annex": networkRowValue(dslRows, "Annex"),
                "tone": networkRowValue(dslRows, "Tone"),
                "xfer_mode": networkRowValue(dslRows, "Encapsulation mode"),
                "line_mode": networkRowValue(dslRows, "DSL line mode"),
                "ds_snr_offset": networkRowValue(dslRows, "Downstream SNR offset"),
                "firmware": networkRowValue(dslRows, "Firmware File")
            ]) { _, new in new }
        }
        self._values = State(initialValue: initialValues)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Global network options".appLocalized(language)) {
                    TextField("IPv6 ULA-Prefix".appLocalized(language), text: valueBinding("ula_prefix"))
                        .routerTextInput()
                    TextField("Default DUID".appLocalized(language), text: valueBinding("dhcp_default_duid"))
                        .routerTextInput()
                    Toggle("Multi-Path TCP".appLocalized(language), isOn: boolBinding("multipath"))
                    Toggle("TCP Layer 3 Master Device (tcp_l3mdev) accept".appLocalized(language), isOn: boolBinding("tcp_l3mdev"))
                    Toggle("UDP Layer 3 Master Device (udp_l3mdev) accept".appLocalized(language), isOn: boolBinding("udp_l3mdev"))
                    Picker("Packet Steering".appLocalized(language), selection: valueBinding("packet_steering")) {
                        Text(verbatim: "Disabled".appLocalized(language)).tag("0")
                        Text(verbatim: "Enabled".appLocalized(language)).tag("1")
                        Text(verbatim: "Enabled (all CPUs)".appLocalized(language)).tag("2")
                    }
                    if values["packet_steering"] == "1" || values["packet_steering"] == "2" {
                        TextField("Steering flows (RPS)".appLocalized(language), text: valueBinding("steering_flows"))
                            .numericInput()
                    }
                }
                if hasDSL {
                    Section("DSL".appLocalized(language)) {
                        Picker("Annex".appLocalized(language), selection: valueBinding("annex")) {
                            ForEach(dslAnnexOptions(), id: \.value) { option in
                                Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                            }
                        }
                        Picker("Tone".appLocalized(language), selection: valueBinding("tone")) {
                            ForEach(dslToneOptions(), id: \.value) { option in
                                Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                            }
                        }
                        Picker("Encapsulation mode".appLocalized(language), selection: valueBinding("xfer_mode")) {
                            Text(verbatim: "auto".appLocalized(language)).tag("")
                            Text(verbatim: "ATM (Asynchronous Transfer Mode)".appLocalized(language)).tag("atm")
                            Text(verbatim: "PTM/EFM (Packet Transfer Mode)".appLocalized(language)).tag("ptm")
                        }
                        Picker("DSL line mode".appLocalized(language), selection: valueBinding("line_mode")) {
                            Text(verbatim: "auto".appLocalized(language)).tag("")
                            Text("ADSL").tag("adsl")
                            Text("VDSL").tag("vdsl")
                        }
                        Picker("Downstream SNR offset".appLocalized(language), selection: valueBinding("ds_snr_offset")) {
                            ForEach(stride(from: -100, through: 100, by: 5).map { $0 }, id: \.self) { value in
                                Text(String(format: "%.1f dB", Double(value) / 10.0)).tag(String(value))
                            }
                        }
                        TextField("Firmware File".appLocalized(language), text: valueBinding("firmware"))
                            .routerTextInput()
                    }
                }
            }
            .navigationTitle("Global network options".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.updateNetworkGlobalOptions(device: device, values: values)
                        dismiss()
                    }
                }
            }
        }
    }

    private func valueBinding(_ key: String) -> Binding<String> {
        Binding(
            get: { values[key] ?? "" },
            set: { values[key] = $0 }
        )
    }

    private func boolBinding(_ key: String) -> Binding<Bool> {
        Binding(
            get: { (values[key] ?? "").uciBool },
            set: { values[key] = $0 ? "1" : "0" }
        )
    }
}

func networkRowValue(_ rows: [InfoRow], _ label: String, defaultValue: String = "") -> String {
    rows.first { $0.label == label }?.value ?? defaultValue
}

func networkProtocolOptions() -> [(value: String, title: String)] {
    [
        ("none", "Unmanaged"),
        ("static", "Static address"),
        ("dhcp", "DHCP client"),
        ("dhcpv6", "DHCPv6 client"),
        ("pppoe", "PPPoE")
    ]
}

func networkDeviceTypeOptions() -> [String] {
    ["ethernet", "bridge", "8021q", "8021ad", "bonding", "macvlan", "veth", "vrf", "tunnel"]
}

func networkDeviceTypeTitle(_ type: String) -> String {
    switch type.lowercased() {
    case "bridge": return "Bridge device"
    case "8021q", "vlan": return "VLAN (802.1q)"
    case "8021ad": return "VLAN (802.1ad)"
    case "bonding": return "Aggregation device"
    case "macvlan": return "MAC VLAN"
    case "veth": return "Virtual Ethernet"
    case "vrf": return "VRF"
    case "tunnel": return "Tunnel device"
    default: return "Network device"
    }
}

func dslAnnexOptions() -> [(value: String, title: String)] {
    [
        ("a", "ADSL Annex A/L/M + VDSL2 Annex A/B/C"),
        ("b", "ADSL Annex B + VDSL2 Annex A/B/C"),
        ("j", "ADSL Annex B/J + VDSL2 Annex A/B/C"),
        ("m", "ADSL Annex M"),
        ("at1", "ANSI T1.413"),
        ("admt", "ADSL (G.992.1) Annex A"),
        ("bdmt", "ADSL (G.992.1) Annex B"),
        ("alite", "Splitterless ADSL (G.992.2) Annex A"),
        ("a2", "ADSL2 (G.992.3) Annex A"),
        ("b2", "ADSL2 (G.992.3) Annex B"),
        ("l", "ADSL2 (G.992.3) Annex L"),
        ("m2", "ADSL2 (G.992.3) Annex M"),
        ("a2p", "ADSL2+ (G.992.5) Annex A"),
        ("b2p", "ADSL2+ (G.992.5) Annex B"),
        ("m2p", "ADSL2+ (G.992.5) Annex M")
    ]
}

func dslToneOptions() -> [(value: String, title: String)] {
    [
        ("", "auto"),
        ("a", "A43C + J43 + A43"),
        ("av", "A43C + J43 + A43 + V43"),
        ("b", "B43 + B43C"),
        ("bv", "B43 + B43C + V43")
    ]
}

func wirelessModeLabel(_ mode: String) -> String {
    switch mode.lowercased() {
    case "ap", "master": return "AP"
    case "sta", "client": return "Client"
    case "adhoc": return "Ad-Hoc"
    case "mesh": return "Mesh"
    case "monitor": return "Monitor"
    default: return mode
    }
}

func normalizedWirelessMode(_ mode: String) -> String {
    switch mode.lowercased() {
    case "master": return "ap"
    case "client": return "sta"
    case "mesh", "adhoc", "sta", "ap": return mode.lowercased()
    default: return "ap"
    }
}

func normalizedWirelessEncryption(_ encryption: String) -> String {
    let lower = encryption.lowercased()
    if lower.contains("sae-mixed") || lower.contains("wpa2/wpa3") { return "sae-mixed" }
    if lower.contains("sae") || lower.contains("wpa3") { return "sae" }
    if lower.contains("psk-mixed") { return "psk-mixed" }
    if lower.contains("psk2") || lower.contains("wpa2") { return "psk2" }
    if lower.contains("none") || lower.isEmpty { return "none" }
    return encryption
}

enum WirelessTab: String, CaseIterable, Identifiable {
    case overview = "Overview"
    case clients = "Clients"
    case scan = "Scan"

    var id: String { rawValue }
}

struct WirelessView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var selectedTab: WirelessTab = .overview
    @State private var addingNetwork = false
    @State private var editingNetwork: WirelessNetworkItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Wireless section".appLocalized(language), selection: $selectedTab) {
                ForEach(WirelessTab.allCases) { tab in
                    Text(verbatim: tab.rawValue.appLocalized(language)).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            ActionGrid {
                ActionButton("Refresh", "arrow.clockwise") { viewModel.refreshWireless(device) }
                ActionButton("Reload", "arrow.triangle.2.circlepath") { viewModel.reloadWireless(device: device) }
                ActionButton("Add SSID", "plus.circle") { addingNetwork = true }
                ActionButton("Scan", "dot.radiowaves.left.and.right") { viewModel.scanWireless(device: device) }
                ActionButton("Clients", "person.2") { viewModel.openWifiClients(device) }
            }

            switch selectedTab {
            case .overview:
                wirelessOverview
            case .clients:
                wirelessClients
            case .scan:
                wirelessScanResults
            }
        }
        .task(id: device.guid) {
            if viewModel.wirelessRadios[device.guid]?.isEmpty != false,
               viewModel.wirelessNetworks[device.guid]?.isEmpty != false {
                viewModel.refreshWireless(device)
            }
        }
        .sheet(isPresented: $addingNetwork) {
            WirelessNetworkEditorView(device: device, item: nil)
        }
        .sheet(item: $editingNetwork) { item in
            WirelessNetworkEditorView(device: device, item: item)
        }
    }

    @ViewBuilder
    private var wirelessOverview: some View {
        let radios = viewModel.wirelessRadios[device.guid] ?? []
        let networks = viewModel.wirelessNetworks[device.guid] ?? []
        if radios.isEmpty && networks.isEmpty {
            Text(verbatim: "Refresh to load wireless configuration and runtime status.".appLocalized(language))
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else {
            ForEach(radios) { radio in
                WirelessRadioRow(device: device, item: radio)
            }
            ForEach(networks) { network in
                WirelessNetworkRow(device: device, item: network) {
                    editingNetwork = network
                }
            }
        }
    }

    @ViewBuilder
    private var wirelessClients: some View {
        let clients = viewModel.wifiClients[device.guid] ?? []
        if clients.isEmpty {
            Text(verbatim: "Open clients to load currently connected stations.".appLocalized(language))
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else {
            ForEach(clients) { client in
                WifiClientRow(device: device, item: client)
            }
        }
    }

    @ViewBuilder
    private var wirelessScanResults: some View {
        let scans = viewModel.wirelessScans[device.guid] ?? []
        if scans.isEmpty {
            Text(verbatim: "Run a scan to discover nearby wireless networks.".appLocalized(language))
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else {
            ForEach(scans) { item in
                WirelessScanRow(item: item)
            }
        }
    }
}

struct WirelessRadioRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: WirelessRadioItem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: item.up ? "wifi.router" : "wifi.router.fill")
                    .font(.title3)
                    .foregroundStyle(item.up ? Color.accentColor : Color.secondary)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                    Text([item.band, "ch \(item.channel)", item.htmode].filter { !$0.isEmpty }.joined(separator: "  "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button((item.disabled ? "Enable" : "Disable").appLocalized(language)) {
                        viewModel.setWirelessRadioEnabled(device: device, radioName: item.name, enabled: item.disabled)
                    }
                    Button("Restart".appLocalized(language)) {
                        viewModel.restartWirelessRadio(device: device, radioName: item.name)
                    }
                    Button("Scan".appLocalized(language)) {
                        viewModel.scanWireless(device: device, radioName: item.name)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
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

struct WirelessNetworkRow: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: WirelessNetworkItem
    var onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: item.up ? "wifi" : "wifi.slash")
                    .font(.title3)
                    .foregroundStyle(item.up ? Color.accentColor : Color.secondary)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.ssid)
                        .font(.subheadline.weight(.semibold))
                    Text(verbatim: [item.sectionName, item.radioName, wirelessModeLabel(item.mode).appLocalized(language), item.network].filter { !$0.isEmpty && $0 != "-" }.joined(separator: "  "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Edit".appLocalized(language)) { onEdit() }
                    Button((item.disabled ? "Enable" : "Disable").appLocalized(language)) {
                        viewModel.setWirelessNetworkEnabled(device: device, sectionName: item.sectionName, enabled: item.disabled)
                    }
                    Button("Delete".appLocalized(language), role: .destructive) {
                        viewModel.deleteWirelessNetwork(device: device, sectionName: item.sectionName)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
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

struct WirelessScanRow: View {
    @Environment(\.appLanguageID) private var language
    var item: WirelessScanItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.ssid)
                .font(.subheadline.weight(.semibold))
            Text(verbatim: [item.radioName, item.bssid, wirelessModeLabel(item.mode).appLocalized(language), String(format: "Channel %@".appLocalized(language), item.channel), item.signal, item.quality, item.encryption.appLocalized(language)].filter { !$0.isEmpty && $0 != "-" }.joined(separator: "  "))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 5)
    }
}

struct WirelessNetworkEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: WirelessNetworkItem?
    @State private var radioName: String
    @State private var ssid: String
    @State private var mode: String
    @State private var network: String
    @State private var encryption: String
    @State private var key: String = ""
    @State private var hidden: Bool
    @State private var disabled: Bool

    init(device: Device, item: WirelessNetworkItem?) {
        self.device = device
        self.item = item
        self._radioName = State(initialValue: item?.radioName == "-" ? "" : item?.radioName ?? "")
        self._ssid = State(initialValue: item?.ssid == "-" ? "" : item?.ssid ?? "OpenWrt")
        self._mode = State(initialValue: normalizedWirelessMode(item?.mode ?? "ap"))
        self._network = State(initialValue: item?.network == "-" ? "lan" : item?.network ?? "lan")
        self._encryption = State(initialValue: normalizedWirelessEncryption(item?.encryption ?? "none"))
        self._hidden = State(initialValue: item?.hidden ?? false)
        self._disabled = State(initialValue: item?.disabled ?? false)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Wireless Interface".appLocalized(language)) {
                    Picker("Radio".appLocalized(language), selection: $radioName) {
                        ForEach(radioOptions, id: \.self) { radio in
                            Text(verbatim: radio).tag(radio)
                        }
                    }
                    TextField("SSID", text: $ssid)
                        .routerTextInput()
                    Picker("Mode".appLocalized(language), selection: $mode) {
                        Text(verbatim: "Access Point".appLocalized(language)).tag("ap")
                        Text(verbatim: "Client".appLocalized(language)).tag("sta")
                        Text(verbatim: "Mesh".appLocalized(language)).tag("mesh")
                        Text(verbatim: "Ad-Hoc".appLocalized(language)).tag("adhoc")
                    }
                    TextField("Network".appLocalized(language), text: $network)
                        .routerTextInput()
                    Toggle("Hide SSID".appLocalized(language), isOn: $hidden)
                    Toggle("Disable this wireless network".appLocalized(language), isOn: $disabled)
                }
                Section("Encryption".appLocalized(language)) {
                    Picker("Encryption".appLocalized(language), selection: $encryption) {
                        Text(verbatim: "None".appLocalized(language)).tag("none")
                        Text(verbatim: "WPA2-PSK".appLocalized(language)).tag("psk2")
                        Text(verbatim: "WPA/WPA2-PSK mixed".appLocalized(language)).tag("psk-mixed")
                        Text(verbatim: "WPA3-SAE".appLocalized(language)).tag("sae")
                        Text(verbatim: "WPA2/WPA3 mixed".appLocalized(language)).tag("sae-mixed")
                    }
                    if encryption != "none" {
                        SecureField((item == nil ? "Key" : "New key (leave empty to keep)").appLocalized(language), text: $key)
                            .autocorrectionDisabled()
                    }
                }
            }
            .navigationTitle((item == nil ? "Add wireless network" : "Edit wireless network").appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel".appLocalized(language)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save".appLocalized(language)) {
                        viewModel.saveWirelessNetwork(
                            device: device,
                            item: item,
                            radioName: radioName,
                            ssid: ssid,
                            mode: mode,
                            network: network,
                            encryption: encryption,
                            key: key,
                            hidden: hidden,
                            disabled: disabled
                        )
                        dismiss()
                    }
                    .disabled(radioName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || ssid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private var radioOptions: [String] {
        let radios = viewModel.wirelessRadios[device.guid]?.map(\.name) ?? []
        let current = [radioName].filter { !$0.isEmpty }
        return Array(Set(radios + current)).sorted()
    }
}

struct WifiClientRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var item: WifiClientItem

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(item.hostname == "-" ? item.mac : item.hostname)
                Text([item.interfaceName, item.mac, item.signal, "rx \(item.rxRate)", "tx \(item.txRate)"].joined(separator: " | "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                viewModel.disconnectWifiClient(device: device, interfaceName: item.interfaceName, mac: item.mac)
            } label: {
                Image(systemName: "xmark.circle")
            }
        }
    }
}
