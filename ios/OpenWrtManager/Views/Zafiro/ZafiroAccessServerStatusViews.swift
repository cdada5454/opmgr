import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ZafiroAccessControlView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var sections: [ZafiroConfigSection]
    var nodes: [ZafiroNode]

    private var globalRows: [InfoRow] {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global") == .orderedSame }?.rows ?? []
    }

    private var aclRules: [ZafiroConfigSection] {
        sections.filter { $0.type.localizedCaseInsensitiveCompare("acl_rule") == .orderedSame }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("访问控制主开关", isOn: Binding(
                get: { rowValue(globalRows, "acl_enable").uciBool },
                set: { viewModel.setZafiroGlobalOption(device: device, option: "acl_enable", value: $0 ? "1" : "0") }
            ))

            ActionGrid {
                ActionButton("添加规则", "plus.circle") {
                    viewModel.addZafiroACLRule(device: device)
                }
                ActionButton("应用待提交", "checkmark.circle") {
                    viewModel.applyZafiroPendingChanges(device)
                }
            }

            if aclRules.isEmpty {
                Text(verbatim: "No ACL rules loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            } else {
                ForEach(aclRules) { rule in
                    ZafiroACLRuleEditor(device: device, section: rule, nodes: nodes)
                    Divider()
                }
            }
        }
    }

    private func rowValue(_ rows: [InfoRow], _ key: String, defaultValue: String = "") -> String {
        (rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }
}

struct ZafiroACLRuleEditor: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var section: ZafiroConfigSection
    var nodes: [ZafiroNode]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(rowValue("remarks", defaultValue: section.name))
                        .font(.subheadline.weight(.semibold))
                    Text(rowValue("sources", defaultValue: "-"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                Spacer()
                Menu {
                    Button("删除", role: .destructive) {
                        viewModel.deleteZafiroACLRule(device: device, sectionName: section.name)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }

            Toggle("启用", isOn: toggleBinding("enabled"))
            ZafiroTextSettingRow(title: "备注", value: rowValue("remarks", defaultValue: section.name)) {
                set("remarks", $0)
            }
            ZafiroTextSettingRow(title: "来源", value: rowValue("sources")) {
                set("sources", $0)
            }
            ZafiroTextSettingRow(title: "来源接口", value: rowValue("interface")) {
                set("interface", $0)
            }

            Picker("TCP节点", selection: Binding(
                get: { rowValue("tcp_node") },
                set: { set("tcp_node", $0) }
            )) {
                Text("使用全局配置").tag("")
                ForEach(nodes) { node in
                    Text(node.label).tag(node.id)
                }
            }
            .pickerStyle(.menu)

            Picker("UDP节点", selection: Binding(
                get: { rowValue("udp_node") },
                set: { set("udp_node", $0) }
            )) {
                Text("关闭").tag("")
                Text("同TCP节点").tag("tcp")
                ForEach(nodes) { node in
                    Text(node.label).tag(node.id)
                }
            }
            .pickerStyle(.menu)

            Toggle("使用全局转发配置", isOn: toggleBinding("use_global_config"))
            ZafiroPortPresetRow(title: "TCP不转发端口", value: rowValue("tcp_no_redir_ports"), presets: [
                SettingOption(value: "", title: "使用全局配置"),
                SettingOption(value: "disable", title: "不使用"),
                SettingOption(value: "1:65535", title: "全部")
            ]) {
                set("tcp_no_redir_ports", $0)
            }
            ZafiroPortPresetRow(title: "UDP不转发端口", value: rowValue("udp_no_redir_ports"), presets: [
                SettingOption(value: "", title: "使用全局配置"),
                SettingOption(value: "disable", title: "不使用"),
                SettingOption(value: "1:65535", title: "全部")
            ]) {
                set("udp_no_redir_ports", $0)
            }
            ZafiroPortPresetRow(title: "TCP转发端口", value: rowValue("tcp_redir_ports"), presets: [
                SettingOption(value: "", title: "使用全局配置"),
                SettingOption(value: "1:65535", title: "全部"),
                SettingOption(value: "80,443", title: "80,443"),
                SettingOption(value: "80:65535", title: "80以上"),
                SettingOption(value: "1:443", title: "443以下")
            ]) {
                set("tcp_redir_ports", $0)
            }
            ZafiroPortPresetRow(title: "UDP转发端口", value: rowValue("udp_redir_ports"), presets: [
                SettingOption(value: "", title: "使用全局配置"),
                SettingOption(value: "1:65535", title: "全部"),
                SettingOption(value: "53", title: "53")
            ]) {
                set("udp_redir_ports", $0)
            }

            Toggle("使用直连列表", isOn: toggleBinding("use_direct_list"))
            Toggle("使用代理列表", isOn: toggleBinding("use_proxy_list"))
            Toggle("使用屏蔽列表", isOn: toggleBinding("use_block_list"))
            Toggle("使用GFW列表", isOn: toggleBinding("use_gfw_list"))

            Picker("中国列表", selection: Binding(
                get: { rowValue("chn_list", defaultValue: "direct") },
                set: { set("chn_list", $0) }
            )) {
                Text("关闭").tag("0")
                Text("直连").tag("direct")
                Text("代理").tag("proxy")
            }
            .pickerStyle(.menu)

            Picker("TCP代理模式", selection: Binding(
                get: { rowValue("tcp_proxy_mode", defaultValue: "proxy") },
                set: { set("tcp_proxy_mode", $0) }
            )) {
                Text("不代理").tag("disable")
                Text("代理").tag("proxy")
            }
            .pickerStyle(.menu)

            Picker("UDP代理模式", selection: Binding(
                get: { rowValue("udp_proxy_mode", defaultValue: "proxy") },
                set: { set("udp_proxy_mode", $0) }
            )) {
                Text("不代理").tag("disable")
                Text("代理").tag("proxy")
            }
            .pickerStyle(.menu)

            Picker("DNS分流", selection: Binding(
                get: { rowValue("dns_shunt", defaultValue: "chinadns-ng") },
                set: { set("dns_shunt", $0) }
            )) {
                Text("Dnsmasq").tag("dnsmasq")
                Text("ChinaDNS-NG").tag("chinadns-ng")
            }
            .pickerStyle(.menu)
        }
        .padding(.vertical, 4)
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (section.rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func set(_ option: String, _ value: String) {
        viewModel.setZafiroSectionOption(device: device, sectionName: section.name, option: option, value: value)
    }

    private func toggleBinding(_ option: String) -> Binding<Bool> {
        Binding(
            get: { rowValue(option).uciBool },
            set: { set(option, $0 ? "1" : "0") }
        )
    }
}

struct ZafiroServerSideView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var sections: [ZafiroConfigSection]

    private var globalRows: [InfoRow] {
        sections.first { $0.name == "global" || $0.type.localizedCaseInsensitiveCompare("global") == .orderedSame }?.rows ?? []
    }

    private var users: [ZafiroConfigSection] {
        sections.filter { $0.type.localizedCaseInsensitiveCompare("user") == .orderedSame }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("服务器端启用", isOn: Binding(
                get: { rowValue(globalRows, "enable").uciBool },
                set: { viewModel.setZafiroSectionOption(device: device, configName: "passwall_server", sectionName: "global", option: "enable", value: $0 ? "1" : "0") }
            ))

            ActionGrid {
                ActionButton("添加用户", "person.badge.plus") {
                    viewModel.addZafiroServerUser(device: device)
                }
                ActionButton("用户状态", "person.badge.key") {
                    viewModel.loadZafiroServerUserStatuses(device)
                }
                ActionButton("服务端日志", "terminal") {
                    viewModel.refreshZafiroServerLog(device)
                }
                ActionButton("清空日志", "trash") {
                    viewModel.clearZafiroLog(device, server: true)
                }
            }

            if users.isEmpty {
                Text(verbatim: "No server users loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            } else {
                ForEach(users) { user in
                    ZafiroServerUserEditor(device: device, section: user)
                    Divider()
                }
            }
        }
    }

    private func rowValue(_ rows: [InfoRow], _ key: String, defaultValue: String = "") -> String {
        (rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }
}

struct ZafiroServerUserEditor: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var section: ZafiroConfigSection

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(rowValue("remarks", defaultValue: section.name))
                        .font(.subheadline.weight(.semibold))
                    Text([rowValue("type"), rowValue("protocol"), rowValue("port")].filter { !$0.isEmpty }.joined(separator: " | "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("删除", role: .destructive) {
                        viewModel.deleteZafiroServerUser(device: device, sectionName: section.name)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }

            Toggle("启用", isOn: toggleBinding("enable"))
            ZafiroTextSettingRow(title: "备注", value: rowValue("remarks", defaultValue: section.name)) {
                set("remarks", $0)
            }
            Picker("类型", selection: Binding(
                get: { rowValue("type", defaultValue: "Xray") },
                set: { set("type", $0) }
            )) {
                Text("Xray").tag("Xray")
                Text("Sing-Box").tag("sing-box")
            }
            .pickerStyle(.menu)

            Picker("协议", selection: Binding(
                get: { rowValue("protocol", defaultValue: "vmess") },
                set: { set("protocol", $0) }
            )) {
                Text("Socks").tag("socks")
                Text("Shadowsocks").tag("shadowsocks")
                Text("VMess").tag("vmess")
                Text("VLESS").tag("vless")
                Text("Trojan").tag("trojan")
                Text("Hysteria2").tag("hysteria2")
                Text("AnyTLS").tag("anytls")
            }
            .pickerStyle(.menu)

            ZafiroTextSettingRow(title: "端口", value: rowValue("port")) {
                set("port", $0)
            }
            Toggle("日志", isOn: toggleBinding("log"))
        }
        .padding(.vertical, 4)
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (section.rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func set(_ option: String, _ value: String) {
        viewModel.setZafiroSectionOption(device: device, configName: "passwall_server", sectionName: section.name, option: option, value: value)
    }

    private func toggleBinding(_ option: String) -> Binding<Bool> {
        Binding(
            get: { rowValue(option).uciBool },
            set: { set(option, $0 ? "1" : "0") }
        )
    }
}

struct ZafiroRuntimeLogsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device

    private var logText: String {
        viewModel.zafiroRuntimeLogs[device.guid] ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZafiroRuntimeLogTextView(text: logText.ifBlank("No log data"))
                .frame(maxWidth: .infinity, minHeight: 560)
            .frame(minHeight: 560)
        }
        .task(id: device.guid) {
            if logText.isEmpty {
                viewModel.refreshZafiroLog(device)
            }
        }
    }
}

struct ZafiroRuntimeLogTextView: UIViewRepresentable {
    var text: String

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isEditable = false
        textView.isSelectable = true
        textView.alwaysBounceVertical = true
        textView.backgroundColor = .clear
        textView.textContainerInset = UIEdgeInsets(top: 6, left: 6, bottom: 6, right: 6)
        textView.textContainer.lineFragmentPadding = 0
        textView.font = UIFont.preferredFont(forTextStyle: .caption1)
        textView.adjustsFontForContentSizeCategory = true
        return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        guard textView.text != text else { return }
        let wasAtBottom = textView.contentOffset.y + textView.bounds.height >= textView.contentSize.height - 12
        textView.text = text
        if wasAtBottom || context.coordinator.didInitialScroll == false {
            context.coordinator.didInitialScroll = true
            let bottomRange = NSRange(location: max((text as NSString).length - 1, 0), length: 0)
            textView.scrollRangeToVisible(bottomRange)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        var didInitialScroll = false
    }
}

struct ZafiroStatusCheckGrid: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var checks: [ZafiroStatusCheck]
    var onCheck: ((String) -> Void)?

    var body: some View {
        if !checks.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: title.appLocalized(language))
                    .font(.subheadline.weight(.semibold))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 8)], spacing: 8) {
                    ForEach(checks) { check in
                        ZafiroStatusCheckCard(check: check) {
                            onCheck?(check.key)
                        }
                    }
                }
            }
        }
    }
}

struct ZafiroStatusCheckCard: View {
    @Environment(\.appLanguageID) private var language
    var check: ZafiroStatusCheck
    var onTap: () -> Void

    private var background: Color {
        switch check.level {
        case "ok": Color(red: 0.00, green: 0.78, blue: 0.24).opacity(0.34)
        case "warn": Color(red: 1.00, green: 0.58, blue: 0.00).opacity(0.38)
        default: Color(red: 1.00, green: 0.18, blue: 0.22).opacity(0.34)
        }
    }

    private var foreground: Color {
        switch check.level {
        case "ok": Color(red: 0.00, green: 0.68, blue: 0.20)
        case "warn": Color(red: 0.95, green: 0.42, blue: 0.00)
        default: Color(red: 0.92, green: 0.08, blue: 0.12)
        }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                Text(verbatim: check.label.appLocalized(language))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(verbatim: check.value.appLocalized(language))
                    .font(.caption)
                    .foregroundStyle(foreground)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(background, in: Capsule())
            .overlay(
                Capsule()
                    .stroke(foreground.opacity(0.45), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(onTapDisabled)
    }

    private var onTapDisabled: Bool {
        !["aliyun", "google", "github", "youtube"].contains(check.key)
    }
}
