import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ZafiroMainSettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var rows: [InfoRow]
    var nodes: [ZafiroNode]
    @State private var socksPort = ""
    @FocusState private var socksPortFocused: Bool

    private var tcpNode: String { rowValue("tcp_node") }
    private var udpNode: String { rowValue("udp_node") }
    private var currentSocksPort: String { rowValue("tcp_node_socks_port", defaultValue: "1070") }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("主开关", isOn: Binding(
                get: { rowValue("enabled").uciBool },
                set: { viewModel.setZafiroMainSwitch(device: device, enabled: $0) }
            ))

            Picker("TCP节点", selection: Binding(
                get: { tcpNode },
                set: { viewModel.setZafiroNode(device: device, nodeId: $0, protocolName: "tcp") }
            )) {
                Text("请选择").tag("")
                ForEach(nodes) { node in
                    Text(node.label).tag(node.id)
                }
            }

            Picker("UDP节点", selection: Binding(
                get: { udpNode },
                set: { viewModel.setZafiroNode(device: device, nodeId: $0, protocolName: "udp") }
            )) {
                Text("同TCP节点").tag("tcp")
                Text("请选择").tag("")
                ForEach(nodes) { node in
                    Text(node.label).tag(node.id)
                }
            }

            HStack {
                Text("TCP节点Socks监听端口")
                TextField("1070", text: Binding(
                    get: { socksPort.isEmpty ? currentSocksPort : socksPort },
                    set: { socksPort = $0 }
                ))
                .numericInput()
                .multilineTextAlignment(.trailing)
                .focused($socksPortFocused)
                Button {
                    saveSocksPort()
                } label: {
                    Image(systemName: "checkmark.circle.fill")
                }
                .buttonStyle(.borderless)
            }

            Toggle("TCP节点Socks绑定本机", isOn: Binding(
                get: { rowValue("tcp_node_socks_bind_local", defaultValue: "1").uciBool },
                set: { viewModel.setZafiroGlobalOption(device: device, option: "tcp_node_socks_bind_local", value: $0 ? "1" : "0") }
            ))

            Toggle("Socks主开关", isOn: Binding(
                get: { rowValue("socks_enabled").uciBool },
                set: { viewModel.setZafiroGlobalOption(device: device, option: "socks_enabled", value: $0 ? "1" : "0") }
            ))
        }
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        rows.first { $0.label == key }?.value ?? defaultValue
    }

    private func saveSocksPort() {
        viewModel.setZafiroGlobalOption(device: device, option: "tcp_node_socks_port", value: (socksPort.isEmpty ? currentSocksPort : socksPort))
        socksPortFocused = false
    }
}

struct ZafiroDNSSettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var rows: [InfoRow]

    private var dnsShunt: String { rowValue("dns_shunt", defaultValue: "dnsmasq") }
    private var dnsMode: String { rowValue("dns_mode", defaultValue: "tcp") }
    private var smartDNSMode: String { rowValue("smartdns_dns_mode", defaultValue: "socks") }
    private var v2rayDNSMode: String { rowValue("v2ray_dns_mode", defaultValue: "tcp") }
    private var effectiveDNSMode: String { dnsShunt == "smartdns" ? smartDNSMode : dnsMode }
    private var defaultDNSOptionKey: String { dnsShunt == "chinadns-ng" ? "chinadns_ng_default_tag" : "use_default_dns" }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("DNS分流", selection: Binding(
                get: { dnsShunt },
                set: { set("dns_shunt", $0) }
            )) {
                Text("Dnsmasq").tag("dnsmasq")
                Text("ChinaDNS-NG").tag("chinadns-ng")
                Text("SmartDNS").tag("smartdns")
            }

            if dnsShunt == "smartdns" {
                ZafiroTextSettingRow(title: "SmartDNS国内组名", value: rowValue("group_domestic", defaultValue: "local")) {
                    set("group_domestic", $0)
                }
            }

            if dnsShunt != "smartdns" {
                Picker("直连DNS请求协议", selection: Binding(
                    get: { rowValue("direct_dns_mode") },
                    set: { set("direct_dns_mode", $0) }
                )) {
                    Text("自动").tag("")
                    Text("UDP").tag("udp")
                    Text("TCP").tag("tcp")
                }
            }

            ZafiroTextSettingRow(title: "直连DNS", value: rowValue("direct_dns", defaultValue: "223.5.5.5")) {
                set("direct_dns", $0)
            }

            Toggle("过滤代理域名IPv6", isOn: Binding(
                get: { rowValue("filter_proxy_ipv6").uciBool },
                set: { set("filter_proxy_ipv6", $0 ? "1" : "0") }
            ))

            if dnsShunt == "smartdns" {
                Picker("过滤模式", selection: Binding(
                    get: { smartDNSMode },
                    set: { set("smartdns_dns_mode", $0) }
                )) {
                    Text("Socks").tag("socks")
                    Text("Sing-Box").tag("sing-box")
                    Text("Xray").tag("xray")
                }

                if smartDNSMode == "socks" {
                    ZafiroTextSettingRow(title: "远程DNS", value: rowValue("smartdns_remote_dns", defaultValue: "tcp://1.1.1.1")) {
                        set("smartdns_remote_dns", $0, asList: true)
                    }
                }
            } else {
                Picker("过滤模式", selection: Binding(
                    get: { dnsMode },
                    set: { set("dns_mode", $0) }
                )) {
                    Text("UDP").tag("udp")
                    Text("TCP").tag("tcp")
                    Text("dns2socks").tag("dns2socks")
                    Text("Sing-Box").tag("sing-box")
                    Text("Xray").tag("xray")
                }
            }

            if effectiveDNSMode == "xray" || effectiveDNSMode == "sing-box" {
                Picker("远程DNS请求协议", selection: Binding(
                    get: { v2rayDNSMode },
                    set: { set("v2ray_dns_mode", $0) }
                )) {
                    Text("TCP").tag("tcp")
                    Text("UDP").tag("udp")
                    Text("DoH").tag("doh")
                    if effectiveDNSMode == "sing-box" {
                        Text("HTTP3(DoH3)").tag("http3")
                    }
                }

                Toggle("FakeDNS", isOn: Binding(
                    get: { rowValue("remote_fakedns").uciBool },
                    set: { set("remote_fakedns", $0 ? "1" : "0") }
                ))

                ZafiroTextSettingRow(title: "EDNS Client Subnet", value: rowValue("remote_dns_client_ip")) {
                    set("remote_dns_client_ip", $0)
                }
            }

            if shouldShowRemoteDNS {
                ZafiroTextSettingRow(title: "远程DNS", value: rowValue("remote_dns", defaultValue: "1.1.1.1")) {
                    set("remote_dns", $0)
                }
            }

            if v2rayDNSMode == "doh" || v2rayDNSMode == "http3" {
                ZafiroTextSettingRow(title: "远程DNS DoH", value: rowValue("remote_dns_doh", defaultValue: "https://1.1.1.1/dns-query")) {
                    set("remote_dns_doh", $0)
                }
            }

            if dnsMode == "dns2socks", dnsShunt != "smartdns" {
                ZafiroTextSettingRow(title: "Socks Server", value: rowValue("socks_server", defaultValue: "127.0.0.1:1070")) {
                    set("socks_server", $0)
                }
            }

            Picker("默认DNS", selection: Binding(
                get: { rowValue(defaultDNSOptionKey, defaultValue: dnsShunt == "chinadns-ng" ? "none" : "direct") },
                set: { set(defaultDNSOptionKey, $0) }
            )) {
                if dnsShunt == "chinadns-ng" {
                    Text("远程DNS").tag("gfw")
                    Text("直连DNS").tag("chn")
                    Text("无IP时等待").tag("none")
                    Text("无IP时接受").tag("none_noip")
                } else {
                    Text("远程DNS").tag("remote")
                    Text("直连DNS").tag("direct")
                }
            }

            Toggle("强制HTTPS SOA", isOn: Binding(
                get: { rowValue("force_https_soa").uciBool },
                set: { set("force_https_soa", $0 ? "1" : "0") }
            ))

            Toggle("DNS重定向", isOn: Binding(
                get: { rowValue("dns_redirect", defaultValue: "1").uciBool },
                set: { set("dns_redirect", $0 ? "1" : "0") }
            ))

            Toggle("服务重启时清空IPSET/NFSET", isOn: Binding(
                get: { rowValue("flush_set_on_reboot").uciBool },
                set: { set("flush_set_on_reboot", $0 ? "1" : "0") }
            ))

            Button {
                viewModel.flushZafiroSet(device)
            } label: {
                Label("清空IPSET/NFSET", systemImage: "arrow.triangle.2.circlepath")
            }
            .buttonStyle(.borderless)
        }
    }

    private var shouldShowRemoteDNS: Bool {
        if dnsShunt == "smartdns", smartDNSMode == "socks" {
            return false
        }
        return dnsMode == "tcp" || dnsMode == "udp" || dnsMode == "dns2socks" || v2rayDNSMode == "tcp" || v2rayDNSMode == "udp"
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func set(_ option: String, _ value: String, asList: Bool = false) {
        viewModel.setZafiroSectionOption(device: device, sectionName: "@global[0]", option: option, value: value, asList: asList)
    }
}

struct ZafiroTextSettingRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    var onSave: (String) -> Void
    @State private var draft = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack {
            Text(verbatim: title.appLocalized(language))
            TextField(value, text: Binding(
                get: { draft.isEmpty ? value : draft },
                set: { draft = $0 }
            ))
            .routerTextInput()
            .multilineTextAlignment(.trailing)
            .focused($focused)
            Button {
                onSave(draft.isEmpty ? value : draft)
                focused = false
            } label: {
                Image(systemName: "checkmark.circle.fill")
            }
            .buttonStyle(.borderless)
        }
    }
}

struct ZafiroFAQView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DNS相关问题")
                .font(.subheadline.weight(.semibold))

            FAQItem(
                index: 1,
                text: "Chrome等浏览器内置安全DNS可能影响路由器DNS解析设置，可在浏览器隐私和安全设置中关闭安全DNS。"
            )

            FAQItem(
                index: 2,
                text: "重启后无法访问网络时，请先关闭浏览器窗口，再清理终端设备DNS缓存。Windows可运行 ipconfig /flushdns，macOS可运行 sudo killall -HUP mDNSResponder，移动设备可通过开关飞行模式或重新连接Wi-Fi刷新。"
            )

            FAQItem(
                index: 3,
                text: "请确认终端设备的DNS服务器和默认网关都指向这台路由器，确保DNS请求能被正确接管。"
            )

            Divider()

            Text("主菜单显示")
                .font(.subheadline.weight(.semibold))
            Text("对应 Passwall FAQ 模板里的 hide/show 入口。")
                .font(.footnote)
                .foregroundStyle(.secondary)

            ActionGrid {
                ActionButton("隐藏主菜单", "eye.slash") {
                    viewModel.setZafiroMenuVisible(device: device, visible: false)
                }
                ActionButton("显示主菜单", "eye") {
                    viewModel.setZafiroMenuVisible(device: device, visible: true)
                }
            }
        }
    }
}

struct FAQItem: View {
    @Environment(\.appLanguageID) private var language
    var index: Int
    var text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(index).")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(verbatim: text.appLocalized(language))
                .font(.footnote)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct ZafiroMaintainView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    @State private var showingRestoreImporter = false
    @State private var confirmingReset = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("维护")
                .font(.subheadline.weight(.semibold))

            ActionGrid {
                ActionButton("Apply", "checkmark.circle") {
                    viewModel.applyZafiroPendingChanges(device)
                }
                ActionButton("Flush Set", "arrow.triangle.2.circlepath") {
                    viewModel.flushZafiroSet(device)
                }
            }

            Divider()

            Text("备份与恢复")
                .font(.subheadline.weight(.semibold))
            Text("备份和恢复 Passwall 客户端、服务端配置及常用规则文件。跨版本恢复可能存在兼容性问题。")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            ActionGrid {
                ActionButton("下载备份", "archivebox") {
                    viewModel.createZafiroBackup(device)
                }
                ActionButton("恢复备份", "square.and.arrow.up") {
                    showingRestoreImporter = true
                }
            }

            Divider()

            Text("恢复默认配置")
                .font(.subheadline.weight(.semibold))
            Text("恢复客户端默认配置会重置 Passwall 设置。")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Button(role: .destructive) {
                confirmingReset = true
            } label: {
                Label("恢复默认配置", systemImage: "exclamationmark.arrow.triangle.2.circlepath")
            }
            .opmgrSecondaryButtonStyle()
        }
        .fileImporter(
            isPresented: $showingRestoreImporter,
            allowedContentTypes: [.data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    viewModel.restoreZafiroBackup(device: device, fileURL: url)
                }
            case .failure(let error):
                viewModel.message = "Backup file selection failed: \(error.localizedDescription)"
            }
        }
        .confirmationDialog("恢复默认配置？", isPresented: $confirmingReset, titleVisibility: .visible) {
            Button("恢复默认配置", role: .destructive) {
                viewModel.resetZafiroConfig(device)
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("该操作会把 Passwall 客户端恢复到默认设置。")
        }
    }
}

struct ZafiroLogSettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var rows: [InfoRow]

    private var advancedLogEnabled: Bool {
        rowValue("advanced_log_feature").uciBool
    }

    private var systemLogEnabled: Bool {
        rowValue("sys_log").uciBool
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("日志")
                .font(.subheadline.weight(.semibold))

            Toggle("开启TCP节点日志", isOn: toggleBinding("log_tcp"))
            Toggle("开启UDP节点日志", isOn: toggleBinding("log_udp"))
            Toggle("开启ChinaDNS-NG日志", isOn: toggleBinding("log_chinadns_ng"))

            Picker("Sing-Box/Xray日志等级", selection: Binding(
                get: { rowValue("loglevel", defaultValue: "warning") },
                set: { set("loglevel", $0) }
            )) {
                Text("Debug").tag("debug")
                Text("Info").tag("info")
                Text("Warning").tag("warning")
                Text("Error").tag("error")
            }

            Toggle("高级日志功能", isOn: toggleBinding("advanced_log_feature"))

            if advancedLogEnabled {
                Toggle("记录到系统日志", isOn: toggleBinding("sys_log"))

                if !systemLogEnabled {
                    ZafiroTextSettingRow(title: "持久日志目录", value: rowValue("persist_log_path")) {
                        set("persist_log_path", $0)
                    }
                }

                ZafiroTextSettingRow(title: "日志事件过滤", value: rowValue("log_event_filter")) {
                    set("log_event_filter", $0)
                }

                ZafiroTextSettingRow(title: "Shell命令", value: rowValue("log_event_cmd")) {
                    set("log_event_cmd", $0)
                }
            }
        }
    }

    private func toggleBinding(_ key: String) -> Binding<Bool> {
        Binding(
            get: { rowValue(key).uciBool },
            set: { set(key, $0 ? "1" : "0") }
        )
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func set(_ option: String, _ value: String) {
        viewModel.setZafiroGlobalOption(device: device, option: option, value: value)
    }
}

struct ZafiroProxyModeSettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var rows: [InfoRow]

    private var selectedSwitchMode: ZafiroSwitchPreset? {
        ZafiroSwitchPreset.allCases.first { preset in
            preset.values.allSatisfy { key, value in rowValue(key, defaultValue: defaultValue(for: key)) == value }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("使用直连列表", isOn: toggleBinding("use_direct_list", defaultValue: "1"))
            Toggle("使用代理列表", isOn: toggleBinding("use_proxy_list", defaultValue: "1"))
            Toggle("使用屏蔽列表", isOn: toggleBinding("use_block_list", defaultValue: "1"))
            Toggle("使用GFW列表", isOn: toggleBinding("use_gfw_list", defaultValue: "1"))

            Picker("中国列表", selection: Binding(
                get: { rowValue("chn_list", defaultValue: "direct") },
                set: { set("chn_list", $0) }
            )) {
                Text("关闭").tag("0")
                Text("直连").tag("direct")
                Text("代理").tag("proxy")
            }

            Picker("TCP默认代理模式", selection: Binding(
                get: { rowValue("tcp_proxy_mode", defaultValue: "proxy") },
                set: { set("tcp_proxy_mode", $0) }
            )) {
                Text("不代理").tag("disable")
                Text("代理").tag("proxy")
            }

            Picker("UDP默认代理模式", selection: Binding(
                get: { rowValue("udp_proxy_mode", defaultValue: "proxy") },
                set: { set("udp_proxy_mode", $0) }
            )) {
                Text("不代理").tag("disable")
                Text("代理").tag("proxy")
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("切换模式")
                    .font(.subheadline.weight(.semibold))
                Picker("切换模式", selection: Binding(
                    get: { selectedSwitchMode },
                    set: { if let mode = $0 { viewModel.setZafiroGlobalOptions(device: device, values: mode.values) } }
                )) {
                    ForEach(ZafiroSwitchPreset.allCases) { preset in
                        Text(verbatim: preset.title.appLocalized(language)).tag(Optional(preset))
                    }
                }
                .pickerStyle(.segmented)
            }

            Toggle("路由器本机代理", isOn: toggleBinding("localhost_proxy", defaultValue: "1"))
            Toggle("客户端代理", isOn: toggleBinding("client_proxy", defaultValue: "1"))

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Socks配置")
                    .font(.subheadline.weight(.semibold))
                Toggle("SOCKS开关", isOn: toggleBinding("socks_enabled"))
                Button {
                    viewModel.addZafiroSocksConfig(device)
                } label: {
                    Label("添加Socks配置", systemImage: "plus.circle")
                }
                .buttonStyle(.borderless)
            }
        }
    }

    private func toggleBinding(_ key: String, defaultValue: String = "") -> Binding<Bool> {
        Binding(
            get: { rowValue(key, defaultValue: defaultValue).uciBool },
            set: { set(key, $0 ? "1" : "0") }
        )
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func defaultValue(for key: String) -> String {
        switch key {
        case "use_gfw_list", "use_direct_list", "use_proxy_list", "use_block_list":
            return "1"
        case "chn_list":
            return "direct"
        case "tcp_proxy_mode", "udp_proxy_mode":
            return "proxy"
        default:
            return ""
        }
    }

    private func set(_ option: String, _ value: String) {
        viewModel.setZafiroGlobalOption(device: device, option: option, value: value)
    }
}

enum ZafiroSwitchPreset: String, CaseIterable, Identifiable {
    case gfw
    case outsideChina
    case china

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gfw: "GFW列表"
        case .outsideChina: "中国列表以外"
        case .china: "中国列表"
        }
    }

    var values: [String: String] {
        switch self {
        case .gfw:
            [
                "use_gfw_list": "1",
                "chn_list": "0",
                "tcp_proxy_mode": "disable",
                "udp_proxy_mode": "disable"
            ]
        case .outsideChina:
            [
                "use_gfw_list": "1",
                "chn_list": "direct",
                "tcp_proxy_mode": "proxy",
                "udp_proxy_mode": "proxy"
            ]
        case .china:
            [
                "use_gfw_list": "0",
                "chn_list": "proxy",
                "tcp_proxy_mode": "disable",
                "udp_proxy_mode": "disable"
            ]
        }
    }
}

struct ZafiroConfigRowsView: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var rows: [InfoRow]

    var body: some View {
        if rows.isEmpty {
            Text(verbatim: String(format: "No %@ settings loaded".appLocalized(language), title.appLocalized(language)))
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else {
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

func zafiroBasicRows(_ rows: [InfoRow], for page: ZafiroBasicPage) -> [InfoRow] {
    let keys: Set<String>
    switch page {
    case .main:
        keys = [
            "enabled",
            "tcp_node",
            "udp_node",
            "shunt_udp_node",
            "tcp_node_socks_port",
            "tcp_node_http_port",
            "tcp_node_socks_bind_local",
            "socks_enabled"
        ]
    case .dns:
        keys = [
            "dns_shunt",
            "group_domestic",
            "direct_dns_mode",
            "direct_dns",
            "filter_proxy_ipv6",
            "dns_mode",
            "smartdns_dns_mode",
            "smartdns_remote_dns",
            "xray_dns_mode",
            "singbox_dns_mode",
            "v2ray_dns_mode",
            "socks_server",
            "remote_dns",
            "remote_dns_doh",
            "remote_dns_client_ip",
            "remote_fakedns",
            "chinadns_ng_default_tag",
            "use_default_dns",
            "force_https_soa",
            "dns_redirect",
            "flush_set_on_reboot",
            "clear_ipset"
        ]
    case .proxy:
        keys = [
            "use_direct_list",
            "use_proxy_list",
            "use_block_list",
            "use_gfw_list",
            "chn_list",
            "tcp_proxy_mode",
            "udp_proxy_mode",
            "switch_mode",
            "localhost_proxy",
            "client_proxy",
            "socks_enabled"
        ]
    case .log:
        keys = [
            "log_tcp",
            "log_udp",
            "loglevel",
            "advanced_log_feature",
            "sys_log",
            "persist_log_path",
            "log_event_filter",
            "log_event_cmd",
            "log_chinadns_ng"
        ]
    case .status, .faq, .maintain:
        keys = []
    }
    return rows.filter { keys.contains($0.label) }
}
