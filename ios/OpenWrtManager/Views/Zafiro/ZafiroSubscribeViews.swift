import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ZafiroSubscribeView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var sections: [ZafiroConfigSection]
    var nodes: [ZafiroNode]
    @State private var addingSubscribe = false

    private var globalSection: ZafiroConfigSection? {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global_subscribe") == .orderedSame }
    }

    private var subscribeSections: [ZafiroConfigSection] {
        sections.filter { $0.type.localizedCaseInsensitiveCompare("subscribe_list") == .orderedSame }
    }

    var body: some View {
        Group {
            if let globalSection {
                VStack(alignment: .leading, spacing: 12) {
                    Text("订阅设置")
                        .font(.subheadline.weight(.semibold))

                    Picker("过滤关键字模式", selection: Binding(
                        get: { rowValue(globalSection.rows, "filter_keyword_mode", defaultValue: "0") },
                        set: { setGlobal(globalSection, "filter_keyword_mode", $0) }
                    )) {
                        ForEach(zafiroFilterModeOptions(includeGlobal: false)) { option in
                            Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                        }
                    }
                    .pickerStyle(.menu)

                    ZafiroListSettingRow(title: "丢弃列表", value: rowValue(globalSection.rows, "filter_discard_list"), presets: zafiroDiscardListPresets()) {
                        setGlobal(globalSection, "filter_discard_list", $0, asList: true)
                    }

                    ZafiroListSettingRow(title: "保留列表", value: rowValue(globalSection.rows, "filter_keep_list"), presets: zafiroKeepListPresets()) {
                        setGlobal(globalSection, "filter_keep_list", $0, asList: true)
                    }

                    ZafiroSubscribeTypePicker(title: "Shadowsocks节点使用类型", value: rowValue(globalSection.rows, "ss_type"), options: zafiroTypeOptions(kind: .shadowsocks, includeGlobal: false)) {
                        setGlobal(globalSection, "ss_type", $0)
                    }
                    ZafiroSubscribeTypePicker(title: "Trojan节点使用类型", value: rowValue(globalSection.rows, "trojan_type"), options: zafiroTypeOptions(kind: .trojan, includeGlobal: false)) {
                        setGlobal(globalSection, "trojan_type", $0)
                    }
                    ZafiroSubscribeTypePicker(title: "VMess节点使用类型", value: rowValue(globalSection.rows, "vmess_type"), options: zafiroTypeOptions(kind: .vmess, includeGlobal: false)) {
                        setGlobal(globalSection, "vmess_type", $0)
                    }
                    ZafiroSubscribeTypePicker(title: "VLess节点使用类型", value: rowValue(globalSection.rows, "vless_type"), options: zafiroTypeOptions(kind: .vless, includeGlobal: false)) {
                        setGlobal(globalSection, "vless_type", $0)
                    }
                    ZafiroSubscribeTypePicker(title: "Hysteria节点使用类型", value: rowValue(globalSection.rows, "hysteria2_type"), options: zafiroTypeOptions(kind: .hysteria2, includeGlobal: false)) {
                        setGlobal(globalSection, "hysteria2_type", $0)
                    }
                }
            } else {
                Text(verbatim: "No global subscribe config loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            }

            ActionGrid {
                ActionButton("添加订阅", "plus.circle") {
                    addingSubscribe = true
                }
                ActionButton("删除全部", "trash") {
                    viewModel.deleteAllZafiroSubscribeNodes(device)
                }
                ActionButton("订阅全部", "arrow.triangle.2.circlepath") {
                    viewModel.updateZafiroSubscribeAll(device: device)
                }
            }

            if subscribeSections.isEmpty {
                Text(verbatim: "No subscribe list loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            } else {
                ForEach(subscribeSections) { section in
                    ZafiroSubscribeRow(device: device, section: section, nodes: nodes)
                }
            }
        }
        .sheet(isPresented: $addingSubscribe) {
            NavigationStack {
                ZafiroSubscribeEditorView(device: device, section: nil)
            }
        }
    }

    private func rowValue(_ rows: [InfoRow], _ key: String, defaultValue: String = "") -> String {
        (rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func setGlobal(_ section: ZafiroConfigSection, _ option: String, _ value: String, asList: Bool = false) {
        viewModel.setZafiroSectionOption(device: device, sectionName: section.name.ifBlank("@global_subscribe[0]"), option: option, value: value, asList: asList)
    }
}

struct ZafiroSubscribeRow: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var section: ZafiroConfigSection
    var nodes: [ZafiroNode]
    @State private var editing = false

    private var remark: String {
        rowValue("remark", defaultValue: section.name)
    }

    private var url: String {
        rowValue("url")
    }

    private var infoText: String {
        let count = zafiroSubscribeNodeCount(remark: remark, nodes: nodes)
        let remTraffic = rowValue("rem_traffic")
        let expiredDate = rowValue("expired_date")
        let countText = language == AppLanguage.chinese.rawValue ? "节点 \(count)" : "\(count) nodes"
        return [countText, remTraffic, expiredDate].filter { !$0.isEmpty }.joined(separator: " | ")
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(remark)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                if !url.isEmpty {
                    Text(url)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .textSelection(.enabled)
                }
                Text(infoText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Menu {
                Button("订阅") {
                    viewModel.updateZafiroSubscribe(device: device, sectionName: section.name, url: url)
                }
                Button("编辑") {
                    editing = true
                }
                Button("删除", role: .destructive) {
                    viewModel.deleteZafiroSubscribeNodes(device: device, remark: remark)
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .frame(width: 28, height: 28)
            }
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $editing) {
            NavigationStack {
                ZafiroSubscribeEditorView(device: device, section: section)
            }
        }
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (section.rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }
}

struct ZafiroSubscribeEditorView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    var device: Device
    var section: ZafiroConfigSection?

    @State private var values: [String: String]

    init(device: Device, section: ZafiroConfigSection?) {
        self.device = device
        self.section = section
        var initial = Dictionary(uniqueKeysWithValues: section?.rows.map { ($0.label, $0.value) } ?? [])
        initial["remark"] = (initial["remark"] ?? "").ifBlank(section?.name ?? "")
        initial["url"] = initial["url"] ?? ""
        initial["filter_keyword_mode"] = (initial["filter_keyword_mode"] ?? "").ifBlank("5")
        initial["filter_discard_list"] = zafiroListText(initial["filter_discard_list"] ?? "")
        initial["filter_keep_list"] = zafiroListText(initial["filter_keep_list"] ?? "")
        for key in ["ss_type", "trojan_type", "vmess_type", "vless_type", "hysteria2_type"] {
            initial[key] = (initial[key] ?? "").ifBlank("global")
        }
        self._values = State(initialValue: initial)
    }

    var body: some View {
        Form {
            Section("基础") {
                TextField("订阅备注", text: valueBinding("remark"))
                    .routerTextInput()

                TextField("订阅URL", text: valueBinding("url"), axis: .vertical)
                    .routerTextInput()
                    .lineLimit(5...10)
            }

            Section("过滤") {
                Picker("过滤关键字模式", selection: valueBinding("filter_keyword_mode")) {
                    ForEach(zafiroFilterModeOptions(includeGlobal: true)) { option in
                        Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                    }
                }
                .pickerStyle(.menu)

                ZafiroMultilineSettingField(title: "丢弃列表", text: valueBinding("filter_discard_list"), presets: zafiroDiscardListPresets())
                ZafiroMultilineSettingField(title: "保留列表", text: valueBinding("filter_keep_list"), presets: zafiroKeepListPresets())
            }

            Section("节点使用类型") {
                Picker("Shadowsocks", selection: valueBinding("ss_type")) {
                    ForEach(zafiroTypeOptions(kind: .shadowsocks, includeGlobal: true)) { option in
                        Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                    }
                }
                Picker("Trojan", selection: valueBinding("trojan_type")) {
                    ForEach(zafiroTypeOptions(kind: .trojan, includeGlobal: true)) { option in
                        Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                    }
                }
                Picker("VMess", selection: valueBinding("vmess_type")) {
                    ForEach(zafiroTypeOptions(kind: .vmess, includeGlobal: true)) { option in
                        Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                    }
                }
                Picker("VLess", selection: valueBinding("vless_type")) {
                    ForEach(zafiroTypeOptions(kind: .vless, includeGlobal: true)) { option in
                        Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                    }
                }
                Picker("Hysteria", selection: valueBinding("hysteria2_type")) {
                    ForEach(zafiroTypeOptions(kind: .hysteria2, includeGlobal: true)) { option in
                        Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                    }
                }
            }
        }
        .navigationTitle((section == nil ? "添加订阅" : "编辑订阅").appLocalized(language))
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("取消") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    if let section {
                        viewModel.setZafiroSectionOptions(
                            device: device,
                            sectionName: section.name,
                            values: cleanedValues,
                            listOptions: ["filter_discard_list", "filter_keep_list"]
                        )
                    } else {
                        viewModel.addZafiroSubscribe(device: device, values: cleanedValues)
                    }
                    dismiss()
                }
                .disabled(values["remark", default: ""].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || values["url", default: ""].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private var cleanedValues: [String: String] {
        values.reduce(into: [:]) { partial, item in
            guard !item.key.hasPrefix(".") else { return }
            partial[item.key] = item.value.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }

    private func valueBinding(_ key: String) -> Binding<String> {
        Binding(
            get: { values[key] ?? "" },
            set: { values[key] = $0 }
        )
    }
}

struct ZafiroSubscribeTypePicker: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    var options: [SettingOption]
    var onSave: (String) -> Void

    var body: some View {
        Picker(title.appLocalized(language), selection: Binding(get: { value }, set: onSave)) {
            ForEach(options) { option in
                Text(verbatim: option.title.appLocalized(language)).tag(option.value)
            }
        }
        .pickerStyle(.menu)
    }
}

struct ZafiroListSettingRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    var presets: [ZafiroListPreset]
    var onSave: (String) -> Void
    @State private var draft = ""
    @State private var edited = false

    private let customPresetTag = "__custom__"

    private var text: String {
        edited ? draft : zafiroListText(value)
    }

    private var selectedPreset: String {
        zafiroPresetTag(for: text, presets: presets) ?? customPresetTag
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(verbatim: title.appLocalized(language))
                Spacer()
                Picker("预设", selection: Binding(
                    get: { selectedPreset },
                    set: { tag in
                        guard let preset = presets.first(where: { $0.id == tag }) else { return }
                        draft = preset.text
                        edited = true
                        onSave(preset.text)
                    }
                )) {
                    ForEach(presets) { preset in
                        Text(verbatim: preset.title.appLocalized(language)).tag(preset.id)
                    }
                    Text("自定义").tag(customPresetTag)
                }
                .pickerStyle(.menu)
                Button {
                    onSave(text)
                    draft = text
                    edited = false
                } label: {
                    Image(systemName: "checkmark.circle.fill")
                }
                .buttonStyle(.borderless)
            }
            TextEditor(text: Binding(
                get: { text },
                set: {
                    draft = $0
                    edited = true
                }
            ))
            .font(.footnote)
            .frame(minHeight: 72)
            .scrollContentBackground(.hidden)
            .opmgrSurface()
        }
    }
}

struct ZafiroMultilineSettingField: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    @Binding var text: String
    var presets: [ZafiroListPreset] = []

    private let customPresetTag = "__custom__"

    private var selectedPreset: String {
        zafiroPresetTag(for: text, presets: presets) ?? customPresetTag
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(verbatim: title.appLocalized(language))
                Spacer()
                if !presets.isEmpty {
                    Picker("预设", selection: Binding(
                        get: { selectedPreset },
                        set: { tag in
                            guard let preset = presets.first(where: { $0.id == tag }) else { return }
                            text = preset.text
                        }
                    )) {
                        ForEach(presets) { preset in
                            Text(verbatim: preset.title.appLocalized(language)).tag(preset.id)
                        }
                        Text("自定义").tag(customPresetTag)
                    }
                    .pickerStyle(.menu)
                }
            }
            TextEditor(text: $text)
                .font(.footnote)
                .frame(minHeight: 86)
                .scrollContentBackground(.hidden)
                .opmgrSurface()
        }
    }
}

struct SettingOption: Identifiable {
    var value: String
    var title: String
    var id: String { value }
}

struct ZafiroListPreset: Identifiable {
    var id: String
    var title: String
    var values: [String]
    var text: String { values.joined(separator: "\n") }
}

func dnsOptions(for page: NetworkDnsPage, interfaceChoices: [SettingOption] = [], addressChoices: [SettingOption] = []) -> [DnsOption] {
    switch page {
    case .general:
        return [
            DnsOption(key: "local", title: "Resolve these locally", kind: .text, placeholder: "/internal.example.com/private.example.com/example.org", description: "Never forward these matching domains or subdomains; resolve from DHCP or hosts files only."),
            DnsOption(key: "domain", title: "Local domain", kind: .text, placeholder: "lan", description: "Local domain suffix appended to DHCP names and hosts file entries."),
            DnsOption(key: "expandhosts", title: "Expand hosts", kind: .toggle, description: "Add local domain suffix to names served from hosts files."),
            DnsOption(key: "address", title: "Addresses", kind: .multiline, placeholder: "/router.local/router.lan/192.168.0.1", description: "Resolve specified FQDNs to an IP.\n\nSyntax: /fqdn[/fqdn...]/[ipaddr]\n\n/example.com/ returns NXDOMAIN.\n\n/#/ matches any domain and returns NXDOMAIN.\n\n/example.com/# returns NULL addresses (0.0.0.0, ::) for example.com and its subdomains."),
            DnsOption(key: "allservers", title: "All servers", kind: .toggle, description: "Query all available upstream resolvers. First answer wins.")
        ]
    case .cache:
        return [
            DnsOption(key: "cache_rr", title: "Cache arbitrary RR", kind: .multiSelect(dnsRecordTypeOptions(), allowsCustom: true), placeholder: "Custom RR type", description: "By default, dnsmasq caches A, AAAA, CNAME and SRV DNS record types. This option adds additional record types to the cache.")
        ]
    case .devices:
        return [
            DnsOption(key: "nonwildcard", title: "Non-wildcard", kind: .toggle, description: "Bind only to configured interface addresses, instead of the wildcard address."),
            DnsOption(key: "interface", title: "Listen interfaces", kind: .multiSelect(interfaceChoices, allowsCustom: true), placeholder: "Custom interface", description: "Listen only on the specified interfaces, and loopback if not excluded explicitly."),
            DnsOption(key: "listen_address", title: "Listen addresses", kind: .multiSelect(addressChoices, allowsCustom: true), placeholder: "Custom address", description: "Listen only on the specified addresses."),
            DnsOption(key: "notinterface", title: "Exclude interfaces", kind: .multiSelect(interfaceChoices, allowsCustom: true), placeholder: "Custom interface", description: "Do not listen on the specified interfaces."),
            DnsOption(key: "port", title: "DNS server port", kind: .text, placeholder: "53", description: "Listening port for inbound DNS queries."),
            DnsOption(key: "queryport", title: "DNS query port", kind: .text, placeholder: "any", description: "Fixed source port for outbound DNS queries."),
            DnsOption(key: "minport", title: "Minimum source port #", kind: .text, placeholder: "1024", description: "Minimum valid source port. Min valid value 1024. Useful for systems behind firewalls."),
            DnsOption(key: "maxport", title: "Maximum source port #", kind: .text, placeholder: "50000", description: "Maximum valid source port. Max valid value 65535. Useful for systems behind firewalls.")
        ]
    case .records:
        return []
    case .dnssec:
        return [
            DnsOption(key: "dnssec", title: "DNSSEC", kind: .toggle, description: "Validate DNS replies and cache DNSSEC data, requires upstream to support DNSSEC."),
            DnsOption(key: "dnsseccheckunsigned", title: "DNSSEC check unsigned", kind: .toggle, description: "Verify unsigned domain responses really come from unsigned domains.")
        ]
    case .filter:
        return [
            DnsOption(key: "domainneeded", title: "Domain required", kind: .toggle, description: "Never forward DNS queries which lack dots or domain parts. Names not in /etc/hosts are answered not found."),
            DnsOption(key: "rebind_protection", title: "Rebind protection", kind: .toggle, description: "Discard upstream responses containing RFC1918 addresses. Also discard upstream responses containing RFC4193, Link-Local and private IPv4-Mapped RFC4291 IPv6 addresses."),
            DnsOption(key: "rebind_localhost", title: "Allow localhost", kind: .toggle, description: "Exempt 127.0.0.0/8 and ::1 from rebinding checks, e.g. for RBL services."),
            DnsOption(key: "rebind_domain", title: "Domain whitelist", kind: .multiline, placeholder: "ihost.netflix.com", description: "List of domains to allow RFC1918 responses for."),
            DnsOption(key: "localservice", title: "Local service only", kind: .toggle, description: "Accept DNS queries only from hosts whose address is on a local subnet."),
            DnsOption(key: "boguspriv", title: "Filter private", kind: .toggle, description: "Reject reverse lookups to RFC6303 IP ranges (reverse arpa) not in /etc/hosts."),
            DnsOption(key: "filterwin2k", title: "Filter SRV/SOA service discovery", kind: .toggle, description: "Filters SRV/SOA service discovery, to avoid triggering dial-on-demand links. May prevent VoIP or other services from working."),
            DnsOption(key: "filter_aaaa", title: "Filter IPv6 AAAA records", kind: .toggle, description: "Remove IPv6 addresses from the results and only return IPv4 addresses. Can be useful if ISP has IPv6 nameservers but does not provide IPv6 routing."),
            DnsOption(key: "filter_a", title: "Filter IPv4 A records", kind: .toggle, description: "Remove IPv4 addresses from the results and only return IPv6 addresses."),
            DnsOption(key: "filter_rr", title: "Filter arbitrary RR", kind: .multiline, placeholder: "HTTPS\nSVCB", description: "Removes records of the specified type(s) from answers."),
            DnsOption(key: "localise_queries", title: "Localise queries", kind: .toggle, description: "Limit response records from /etc/hosts to those that fall within the subnet of the querying interface. This prevents unreachable IPs in subnets not accessible to you. IPv4 only."),
            DnsOption(key: "nonegcache", title: "No negative cache", kind: .toggle, description: "Do not cache negative replies, e.g. for non-existent domains."),
            DnsOption(key: "bogusnxdomain", title: "IPs to override with NXDOMAIN", kind: .multiline, placeholder: "64.94.110.11", description: "Transform replies which contain the specified addresses or subnets into NXDOMAIN responses.")
        ]
    case .forwards:
        return [
            DnsOption(key: "server", title: "DNS Forwards", kind: .multiline, placeholder: "/*.example.org/10.1.2.3", description: "Forward specific domain queries to specific upstream servers."),
            DnsOption(key: "serversfile", title: "Additional servers file", kind: .text, placeholder: "/etc/dnsmasq.servers", description: "File listing upstream resolvers, optionally domain-specific, e.g. server=/example.org/1.1.1.1."),
            DnsOption(key: "addmac", title: "Add requestor MAC", kind: .picker([
                SettingOption(value: "", title: "off"),
                SettingOption(value: "1", title: "enabled"),
                SettingOption(value: "base64", title: "base64"),
                SettingOption(value: "text", title: "text")
            ]), description: "Add the MAC address of the requestor to DNS queries which are forwarded upstream. enabled uses the default MAC address format encoding; base64 uses an alternative encoding; text uses human-readable hex-and-colons."),
            DnsOption(key: "stripmac", title: "Remove MAC before forwarding", kind: .toggle, description: "Remove any MAC address information already in downstream queries before forwarding upstream."),
            DnsOption(key: "addsubnet", title: "Add subnet address to forwards", kind: .text, placeholder: "0,0", description: "Add a subnet address to DNS queries forwarded upstream. Empty disables the feature. If an address is specified, it will be used; otherwise, the requestor address will be used. Prefix length controls how much address is forwarded."),
            DnsOption(key: "stripsubnet", title: "Remove subnet before forwarding", kind: .toggle, description: "Remove any subnet address already present in a downstream query before forwarding it upstream.")
        ]
    case .limits:
        return [
            DnsOption(key: "ednspacket_max", title: "Max. EDNS0 packet size", kind: .text, placeholder: "1280", description: "Maximum allowed size of EDNS0 UDP packets."),
            DnsOption(key: "dnsforwardmax", title: "Max. concurrent queries", kind: .text, placeholder: "150", description: "Maximum allowed number of concurrent DNS queries."),
            DnsOption(key: "cachesize", title: "Size of DNS query cache", kind: .text, placeholder: "150", description: "Number of cached DNS entries, 10000 is maximum, 0 is no caching."),
            DnsOption(key: "min_cache_ttl", title: "Min cache TTL", kind: .text, placeholder: "60", description: "Extend short TTL values to the seconds value given when caching them. Use with caution. Max 1h == 3600."),
            DnsOption(key: "max_cache_ttl", title: "Max cache TTL", kind: .text, placeholder: "3600", description: "Set a maximum seconds TTL value for entries in the cache.")
        ]
    case .logging:
        return [
            DnsOption(key: "logqueries", title: "Log queries", kind: .toggle, description: "Write received DNS queries to syslog. Dump cache on SIGUSR1, include requesting IP."),
            DnsOption(key: "logfacility", title: "Log facility", kind: .picker(dnsLogFacilityOptions()), description: "Set log class/facility for syslog entries.")
        ]
    case .files:
        return [
            DnsOption(key: "noresolv", title: "Ignore resolv file", kind: .toggle, description: "Ignore resolv file."),
            DnsOption(key: "resolvfile", title: "Resolv file", kind: .text, placeholder: "/tmp/resolv.conf.d/resolv.conf.auto", description: "File with upstream resolvers."),
            DnsOption(key: "strictorder", title: "Strict order", kind: .toggle, description: "Query upstream resolvers in the order they appear in the resolv file."),
            DnsOption(key: "ignore_hosts_dir", title: "Ignore hosts files directory", kind: .toggle, description: "On: use instance specific hosts file only. Off: use all files in the directory including the instance specific hosts file."),
            DnsOption(key: "nohosts", title: "Ignore /etc/hosts file", kind: .toggle, description: "Ignore /etc/hosts file."),
            DnsOption(key: "addnhosts", title: "Additional hosts files", kind: .multiline, placeholder: "/etc/dnsmasq.hosts", description: "Additional hosts files.")
        ]
    case .ipsets:
        return []
    }
}

func dnsRecordOptions(for kind: DnsRecordKind) -> [DnsOption] {
    switch kind {
    case .domain:
        return [
            DnsOption(key: "name", title: "Hostname", kind: .text, placeholder: "router.lan", description: "Hostnames are used to bind a domain name to an IP address. This is redundant for hostnames already configured with static leases, but it can be useful to rebind an FQDN."),
            DnsOption(key: "ip", title: "IP address", kind: .text, placeholder: "192.168.1.1", description: "IP address returned for this hostname. LuCI validates this as an IP address without a network mask.")
        ]
    case .srvhost:
        return [
            DnsOption(key: "srv", title: "SRV", kind: .text, placeholder: "_sip._tcp.example.com.", description: "Syntax: _service._proto.example.com.\n\n_service examples: _sip, _ldap, _imap, _stun, _xmpp-client.\n_proto examples: _tcp, _udp, _sctp, _quic."),
            DnsOption(key: "target", title: "Target", kind: .text, placeholder: "sip.example.com.", description: "CNAME or fqdn."),
            DnsOption(key: "port", title: "Port", kind: .text, placeholder: "5060", description: "Service port for this SRV target."),
            DnsOption(key: "class", title: "Priority", kind: .text, placeholder: "10", description: "Ordinal: lower comes first."),
            DnsOption(key: "weight", title: "Weight", kind: .text, placeholder: "50", description: "Larger weights with the same priority are given a proportionately higher probability of being selected.")
        ]
    case .mxhost:
        return [
            DnsOption(key: "domain", title: "Domain", kind: .text, placeholder: "example.com.", description: "Domain name for this mail exchange record. You may add multiple records for the same domain."),
            DnsOption(key: "relay", title: "Relay", kind: .text, placeholder: "relay.example.com.", description: "Mail relay hostname."),
            DnsOption(key: "pref", title: "Priority", kind: .text, placeholder: "0", description: "Ordinal: lower comes first.")
        ]
    case .cname:
        return [
            DnsOption(key: "cname", title: "Domain", kind: .text, placeholder: "www.example.com.", description: "Alias domain name."),
            DnsOption(key: "target", title: "Target", kind: .text, placeholder: "example.com.", description: "Target hostname for the alias.")
        ]
    case .dnsrr:
        return [
            DnsOption(key: "rrname", title: "Resource Record Name", kind: .text, placeholder: "svcb.example.com.", description: "Name of the arbitrary resource record."),
            DnsOption(key: "rrnumber", title: "Resource Record Number", kind: .text, placeholder: "64", description: "Numeric DNS resource record type."),
            DnsOption(key: "_hexdata", title: "Raw Data", kind: .text, placeholder: "free-form string", description: "Raw data is encoded to hex data on save, matching LuCI behavior. This field is shown unless Resource Record Number is 65."),
            DnsOption(key: "hexdata", title: "Hex Data", kind: .text, placeholder: "68656c6c6f", description: "Hex data stored in UCI. Existing values are decoded into Raw Data when possible."),
            DnsOption(key: "_svc_priority", title: "Svc Priority", kind: .text, placeholder: "1", description: "SVCB priority. A value of 0 indicates AliasMode."),
            DnsOption(key: "_svc_target", title: "Svc Target", kind: .text, placeholder: "svc.example.com.", description: "SVCB target name. Use . for ServiceMode at the owner name."),
            DnsOption(key: "_svc_params", title: "Svc Parameters", kind: .multiline, placeholder: "alpn=h2,h3\nipv4hint=192.0.2.1,192.0.2.2\nipv6hint=2001:db8::1,2001:db8::2\nport=8000", description: "SVCB parameters, one per line. LuCI supports mandatory, alpn, no-default-alpn, port, ipv4hint, ipv6hint, ech, and keyNNNN.")
        ]
    }
}

func dnsLogFacilityOptions() -> [SettingOption] {
    ["", "KERN", "USER", "MAIL", "DAEMON", "AUTH", "LPR", "NEWS", "UUCP", "CRON", "LOCAL0", "LOCAL1", "LOCAL2", "LOCAL3", "LOCAL4", "LOCAL5", "LOCAL6", "LOCAL7", "-"].map {
        SettingOption(value: $0, title: $0.isEmpty ? "Default" : ($0 == "-" ? "stderr" : $0))
    }
}

func dnsRecordTypeOptions() -> [SettingOption] {
    ["ANY", "A", "AAAA", "ALIAS", "CAA", "CERT", "CNAME", "DS", "HINFO", "HIP", "HTTPS", "KEY", "LOC", "MX", "NAPTR", "NS", "OPENPGPKEY", "PTR", "RP", "SIG", "SOA", "SRV", "SSHFP", "SVCB", "TLSA", "TXT", "URI"].map {
        SettingOption(value: $0, title: $0)
    }
}

func dnsInterfaceOptions(_ interfaces: [InterfaceItem]) -> [SettingOption] {
    interfaces
        .map(\.name)
        .filter { !$0.isEmpty && $0 != "-" }
        .uniquedSorted()
        .map { SettingOption(value: $0, title: $0) }
}

func dnsAddressOptions(_ interfaces: [InterfaceItem]) -> [SettingOption] {
    interfaces
        .flatMap { item in
            dnsListValues(item.addresses) + dnsListValues(item.rows.first { $0.label == "IPv6" }?.value ?? "")
        }
        .map { $0.components(separatedBy: "/").first ?? $0 }
        .filter { !$0.isEmpty }
        .uniquedSorted()
        .map { SettingOption(value: $0, title: $0) }
}

func dnsListValues(_ text: String) -> [String] {
    text
        .split { $0 == "\n" || $0 == "," }
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
}

enum ZafiroSubscribeNodeType {
    case shadowsocks
    case trojan
    case vmess
    case vless
    case hysteria2
}

func zafiroFilterModeOptions(includeGlobal: Bool) -> [SettingOption] {
    var options = [
        SettingOption(value: "0", title: "关闭"),
        SettingOption(value: "1", title: "丢弃列表"),
        SettingOption(value: "2", title: "保留列表"),
        SettingOption(value: "3", title: "丢弃列表，保留优先"),
        SettingOption(value: "4", title: "保留列表，丢弃优先")
    ]
    if includeGlobal {
        options.append(SettingOption(value: "5", title: "使用全局配置"))
    }
    return options
}

func zafiroTypeOptions(kind: ZafiroSubscribeNodeType, includeGlobal: Bool) -> [SettingOption] {
    var options: [SettingOption] = includeGlobal
        ? [SettingOption(value: "global", title: "使用全局配置")]
        : [SettingOption(value: "", title: "Auto")]

    switch kind {
    case .shadowsocks:
        options += [
            SettingOption(value: "shadowsocks-rust", title: "Shadowsocks Rust"),
            SettingOption(value: "sing-box", title: "Sing-Box"),
            SettingOption(value: "xray", title: "Xray")
        ]
    case .trojan, .vmess, .vless:
        options += [
            SettingOption(value: "sing-box", title: "Sing-Box"),
            SettingOption(value: "xray", title: "Xray")
        ]
    case .hysteria2:
        options += [
            SettingOption(value: "sing-box", title: "Sing-Box"),
            SettingOption(value: "xray", title: "Xray"),
            SettingOption(value: "hysteria2", title: "Hysteria2")
        ]
    }
    return options
}

func zafiroDiscardListPresets() -> [ZafiroListPreset] {
    [
        ZafiroListPreset(id: "empty", title: "清空", values: []),
        ZafiroListPreset(id: "trial", title: "过滤试用/官网", values: ["试用", "官网", "套餐", "流量", "剩余", "过期", "到期", "Traffic", "Expire"]),
        ZafiroListPreset(id: "low_rate", title: "过滤低倍率", values: ["0.1x", "0.2x", "0.5x", "低倍率", "倍率:0.1", "倍率:0.2", "倍率:0.5"]),
        ZafiroListPreset(id: "unavailable", title: "过滤不可用", values: ["失效", "不可用", "维护", "禁止", "重置", "Expire", "Invalid"])
    ]
}

func zafiroKeepListPresets() -> [ZafiroListPreset] {
    [
        ZafiroListPreset(id: "empty", title: "清空", values: []),
        ZafiroListPreset(id: "asia", title: "亚洲常用", values: ["香港", "HK", "台湾", "TW", "日本", "JP", "新加坡", "SG"]),
        ZafiroListPreset(id: "hk_tw_jp", title: "港台日", values: ["香港", "HK", "台湾", "TW", "日本", "JP"]),
        ZafiroListPreset(id: "global", title: "常用地区", values: ["香港", "HK", "台湾", "TW", "日本", "JP", "新加坡", "SG", "美国", "US", "韩国", "KR"])
    ]
}

func zafiroPresetTag(for text: String, presets: [ZafiroListPreset]) -> String? {
    let normalized = zafiroNormalizedListText(text)
    return presets.first { zafiroNormalizedListText($0.text) == normalized }?.id
}

func zafiroNormalizedListText(_ text: String) -> String {
    zafiroListText(text)
        .split(whereSeparator: \.isNewline)
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
        .joined(separator: "\n")
}

func zafiroListText(_ value: String) -> String {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.hasPrefix("["),
          let data = trimmed.data(using: .utf8),
          let array = try? JSONSerialization.jsonObject(with: data) as? [Any] else {
        return trimmed
    }
    return array.map { "\($0)" }.joined(separator: "\n")
}

func zafiroSubscribeNodeCount(remark: String, nodes: [ZafiroNode]) -> Int {
    nodes.filter { node in
        (node.remarks.first { $0.label == "group" }?.value ?? "")
            .localizedCaseInsensitiveCompare(remark) == .orderedSame
    }.count
}
