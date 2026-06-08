import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum ZafiroRulesPage: String, CaseIterable, Identifiable {
    case manage = "规则管理"
    case lists = "规则列表"

    var id: String { rawValue }
}

struct ZafiroRulesView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var sections: [ZafiroConfigSection]
    var listTexts: [String: String]
    var selectedPage: ZafiroRulesPage
    @State private var updateTargets: Set<String> = ["gfwlist", "chnroute", "chnroute6", "chnlist", "geoip", "geosite"]
    @State private var selectedListGroup = "direct_list"
    @State private var selectedList = "direct_host"
    @State private var draftListText = ""

    private var globalRules: ZafiroConfigSection? {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global_rules") == .orderedSame }
    }

    private var shuntRules: [ZafiroConfigSection] {
        sections.filter { $0.type.localizedCaseInsensitiveCompare("shunt_rules") == .orderedSame }
    }

    private var selectedText: String {
        draftListText.isEmpty ? (listTexts[selectedList] ?? "") : draftListText
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if selectedPage == .manage {
                rulesManagementContent
            } else {
                ruleListContent
            }
        }
    }

    @ViewBuilder
    private var rulesManagementContent: some View {
        if let globalRules {
            VStack(alignment: .leading, spacing: 12) {
                ZafiroRuleURLRow(title: "防火墙域名列表更新URL", value: rowValue(globalRules, "gfwlist_url"), presets: zafiroGFWListURLPresets()) {
                    setRule(globalRules, "gfwlist_url", $0, asList: true)
                }
                ZafiroRuleURLRow(title: "中国IP段更新URL", value: rowValue(globalRules, "chnroute_url"), presets: zafiroChnrouteURLPresets()) {
                    setRule(globalRules, "chnroute_url", $0, asList: true)
                }
                ZafiroRuleURLRow(title: "中国IPv6段更新URL", value: rowValue(globalRules, "chnroute6_url"), presets: zafiroChnroute6URLPresets()) {
                    setRule(globalRules, "chnroute6_url", $0, asList: true)
                }
                ZafiroRuleURLRow(title: "中国域名列表更新URL", value: rowValue(globalRules, "chnlist_url"), presets: zafiroChnlistURLPresets()) {
                    setRule(globalRules, "chnlist_url", $0, asList: true)
                }
                ZafiroRuleURLRow(title: "GeoIP更新URL", value: rowValue(globalRules, "geoip_url"), presets: zafiroGeoIPURLPresets()) {
                    setRule(globalRules, "geoip_url", $0)
                }
                ZafiroRuleURLRow(title: "Geosite更新URL", value: rowValue(globalRules, "geosite_url"), presets: zafiroGeositeURLPresets()) {
                    setRule(globalRules, "geosite_url", $0)
                }
                ZafiroTextSettingRow(title: "Geo规则文件目录", value: rowValue(globalRules, "v2ray_location_asset", defaultValue: "/usr/share/v2ray/")) {
                    setRule(globalRules, "v2ray_location_asset", $0)
                }

                Toggle("开机自动更新规则", isOn: Binding(
                    get: { rowValue(globalRules, "auto_update").uciBool },
                    set: { setRule(globalRules, "auto_update", $0 ? "1" : "0") }
                ))

                if rowValue(globalRules, "auto_update").uciBool {
                    ZafiroScheduleModeView(
                        title: "更新模式",
                        prefix: "update",
                        mode: rowValue(globalRules, "week_update", defaultValue: "7"),
                        time: rowValue(globalRules, "time_update", defaultValue: "0"),
                        interval: rowValue(globalRules, "interval_update", defaultValue: "2")
                    ) { option, value in
                        let mapped = option.replacingOccurrences(of: "update_week_mode", with: "week_update")
                            .replacingOccurrences(of: "update_time_mode", with: "time_update")
                            .replacingOccurrences(of: "update_interval_mode", with: "interval_update")
                        setRule(globalRules, mapped, value)
                    }
                }

                Text("更新选项")
                    .font(.footnote.weight(.semibold))
                ForEach(zafiroRuleUpdateOptions(), id: \.value) { option in
                    Toggle(option.title, isOn: Binding(
                        get: { updateTargets.contains(option.value) },
                        set: { enabled in
                            if enabled {
                                updateTargets.insert(option.value)
                            } else {
                                updateTargets.remove(option.value)
                            }
                        }
                    ))
                }
                Button("手动更新") {
                    viewModel.updateZafiroRule(device: device, rule: updateTargets.sorted().joined(separator: ","))
                }
                .disabled(updateTargets.isEmpty)
            }
        } else {
            Text(verbatim: "No rule settings loaded".appLocalized(language))
                .foregroundStyle(.secondary)
        }

        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: "Singbox/Xray分流规则".appLocalized(language))
                .font(.subheadline.weight(.semibold))
            if shuntRules.isEmpty {
                Text(verbatim: "No shunt rules loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            } else {
                ForEach(shuntRules) { section in
                    LabeledContent(section.name, value: rowValue(section, "remarks", defaultValue: section.name))
                        .font(.footnote)
                }
            }
        }
    }

    private var ruleListContent: some View {
        let listOptions = zafiroRuleListOptions(group: selectedListGroup)
        let metadata = zafiroRuleListMetadata(selectedList)
        let lineCount = selectedText.split(whereSeparator: \.isNewline).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count

        return VStack(alignment: .leading, spacing: 12) {
            Picker("列表类型", selection: Binding(
                get: { selectedListGroup },
                set: { group in
                    selectedListGroup = group
                    selectedList = zafiroRuleListOptions(group: group).first?.value ?? selectedList
                    draftListText = ""
                    viewModel.loadZafiroRuleList(device: device, key: selectedList)
                }
            )) {
                ForEach(zafiroRuleListGroups()) { option in
                    Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                }
            }
            .pickerStyle(.menu)

            Picker("控制列表", selection: Binding(
                get: { selectedList },
                set: {
                    selectedList = $0
                    draftListText = ""
                    viewModel.loadZafiroRuleList(device: device, key: $0)
                }
            )) {
                ForEach(listOptions) { option in
                    Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                }
            }
            .pickerStyle(.menu)

            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: metadata.description.appLocalized(language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack {
                    Text(verbatim: String(format: "行数: %lld".appLocalized(language), lineCount))
                    Spacer()
                    Text(verbatim: (metadata.readOnly ? "只读" : "可编辑").appLocalized(language))
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }

            TextEditor(text: Binding(
                get: { selectedText },
                set: { draftListText = $0 }
            ))
            .font(.footnote)
            .frame(minHeight: 240)
            .scrollContentBackground(.hidden)
            .opmgrSurface()
            .task(id: selectedList) {
                if (listTexts[selectedList] ?? "").isEmpty {
                    viewModel.loadZafiroRuleList(device: device, key: selectedList)
                }
            }

            HStack {
                Button("读取") {
                    draftListText = ""
                    viewModel.loadZafiroRuleList(device: device, key: selectedList)
                }
                if !metadata.readOnly {
                    Button("保存") {
                        viewModel.saveZafiroRuleList(device: device, key: selectedList, text: selectedText)
                    }
                    Button("清空", role: .destructive) {
                        draftListText = ""
                        viewModel.saveZafiroRuleList(device: device, key: selectedList, text: "")
                    }
                }
            }
        }
    }

    private func rowValue(_ section: ZafiroConfigSection, _ key: String, defaultValue: String = "") -> String {
        (section.rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func setRule(_ section: ZafiroConfigSection, _ option: String, _ value: String, asList: Bool = false) {
        viewModel.setZafiroSectionOption(device: device, sectionName: section.name, option: option, value: value, asList: asList)
    }
}

struct ZafiroRuleURLRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    var presets: [SettingOption]
    var onSave: (String) -> Void
    @State private var customValue = ""
    @State private var editingCustom = false

    private let customTag = "__custom__"

    private var currentValue: String {
        editingCustom ? customValue : zafiroFirstListValue(value).ifBlank(customValue)
    }

    private var selectedTag: String {
        presets.contains { $0.value == currentValue } ? currentValue : customTag
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Menu {
                ForEach(presets) { preset in
                    Button("\(preset.title.appLocalized(language))  \(preset.value)") {
                        editingCustom = false
                        customValue = preset.value
                        onSave(preset.value)
                    }
                }
                Button("自定义".appLocalized(language)) {
                    editingCustom = true
                    customValue = currentValue
                }
            } label: {
                HStack(spacing: 8) {
                    Text(verbatim: title.appLocalized(language))
                    Spacer(minLength: 12)
                    Text(verbatim: currentValue.ifBlank("未设置".appLocalized(language)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .contentShape(Rectangle())
            }
            .opmgrRowButtonStyle()

            if editingCustom || selectedTag == customTag {
                HStack {
                    Text(verbatim: "自定义".appLocalized(language))
                    TextField(currentValue, text: Binding(
                        get: { customValue.ifBlank(currentValue) },
                        set: { customValue = $0 }
                    ))
                    .routerTextInput()
                    .lineLimit(1)
                    .multilineTextAlignment(.trailing)
                    Button {
                        onSave(customValue.ifBlank(currentValue))
                    } label: {
                        Image(systemName: "checkmark.circle.fill")
                    }
                    .buttonStyle(.borderless)
                }
            }
        }
    }
}

struct ZafiroAdvancedView: View {
    @Environment(\.appLanguageID) private var language
    var device: Device
    var sections: [ZafiroConfigSection]

    private var delaySection: ZafiroConfigSection? {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global_delay") == .orderedSame }
    }

    private var forwardingSection: ZafiroConfigSection? {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global_forwarding") == .orderedSame }
    }

    private var xraySection: ZafiroConfigSection? {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global_xray") == .orderedSame }
    }

    private var noiseSections: [ZafiroConfigSection] {
        sections.filter { $0.type.localizedCaseInsensitiveCompare("xray_noise_packets") == .orderedSame }
    }

    var body: some View {
        Group {
            if let delaySection {
                ZafiroAdvancedDelayView(device: device, section: delaySection)
            } else {
                Text(verbatim: "No delay settings loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            }

            if let forwardingSection {
                ZafiroAdvancedForwardingView(device: device, section: forwardingSection)
            } else {
                Text(verbatim: "No forwarding settings loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            }

            if let xraySection {
                ZafiroAdvancedXrayView(device: device, section: xraySection, noiseSections: noiseSections)
            } else {
                Text(verbatim: "No Xray settings loaded".appLocalized(language))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct ZafiroAdvancedDelayView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var section: ZafiroConfigSection

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("定时设置")
                .font(.subheadline.weight(.semibold))

            Toggle("启动守护进程", isOn: toggleBinding("start_daemon", defaultValue: "1"))

            ZafiroTextSettingRow(title: "开机时延启动", value: rowValue("start_delay", defaultValue: "1")) {
                setOption("start_delay", $0)
            }

            ZafiroScheduleModeView(
                title: "定时关闭模式",
                prefix: "stop",
                mode: rowValue("stop_week_mode"),
                time: rowValue("stop_time_mode", defaultValue: "0"),
                interval: rowValue("stop_interval_mode", defaultValue: "2"),
                onSet: setOption
            )

            ZafiroScheduleModeView(
                title: "定时开启模式",
                prefix: "start",
                mode: rowValue("start_week_mode"),
                time: rowValue("start_time_mode", defaultValue: "0"),
                interval: rowValue("start_interval_mode", defaultValue: "2"),
                onSet: setOption
            )

            ZafiroScheduleModeView(
                title: "定时重启模式",
                prefix: "restart",
                mode: rowValue("restart_week_mode"),
                time: rowValue("restart_time_mode", defaultValue: "0"),
                interval: rowValue("restart_interval_mode", defaultValue: "2"),
                onSet: setOption
            )
        }
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (section.rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func toggleBinding(_ key: String, defaultValue: String = "0") -> Binding<Bool> {
        Binding(
            get: { rowValue(key, defaultValue: defaultValue).uciBool },
            set: { setOption(key, $0 ? "1" : "0") }
        )
    }

    private func setOption(_ option: String, _ value: String) {
        viewModel.setZafiroSectionOption(device: device, sectionName: section.name, option: option, value: value)
    }
}

struct ZafiroScheduleModeView: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var prefix: String
    var mode: String
    var time: String
    var interval: String
    var onSet: (String, String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker(title.appLocalized(language), selection: Binding(
                get: { mode },
                set: { onSet("\(prefix)_week_mode", $0) }
            )) {
                ForEach(zafiroScheduleModeOptions()) { option in
                    Text(verbatim: option.title.appLocalized(language)).tag(option.value)
                }
            }
            .pickerStyle(.menu)

            if mode == "8" {
                Picker(String(format: "%@间隔".appLocalized(language), title.appLocalized(language)), selection: Binding(
                    get: { interval },
                    set: { onSet("\(prefix)_interval_mode", $0) }
                )) {
                    ForEach(1...24, id: \.self) { hour in
                        Text(verbatim: String(format: "%lld 小时".appLocalized(language), hour)).tag(String(hour))
                    }
                }
                .pickerStyle(.menu)
            } else if !mode.isEmpty {
                Picker(String(format: "%@时间".appLocalized(language), title.appLocalized(language)), selection: Binding(
                    get: { time },
                    set: { onSet("\(prefix)_time_mode", $0) }
                )) {
                    ForEach(0...23, id: \.self) { hour in
                        Text("\(hour):00").tag(String(hour))
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }
}

struct ZafiroAdvancedForwardingView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var section: ZafiroConfigSection

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("转发配置")
                .font(.subheadline.weight(.semibold))

            ZafiroTextSettingRow(title: "TCP不转发端口", value: rowValue("tcp_no_redir_ports", defaultValue: "disable")) {
                setOption("tcp_no_redir_ports", zafiroPortText($0))
            }
            ZafiroTextSettingRow(title: "UDP不转发端口", value: rowValue("udp_no_redir_ports", defaultValue: "disable")) {
                setOption("udp_no_redir_ports", zafiroPortText($0))
            }
            ZafiroTextSettingRow(title: "TCP转发屏蔽端口", value: rowValue("tcp_proxy_drop_ports", defaultValue: "disable")) {
                setOption("tcp_proxy_drop_ports", zafiroPortText($0))
            }
            ZafiroPortPresetRow(title: "UDP转发屏蔽端口", value: rowValue("udp_proxy_drop_ports", defaultValue: "443"), presets: [
                SettingOption(value: "disable", title: "不使用"),
                SettingOption(value: "443", title: "QUIC")
            ]) {
                setOption("udp_proxy_drop_ports", zafiroPortText($0))
            }
            ZafiroPortPresetRow(title: "TCP转发端口", value: rowValue("tcp_redir_ports", defaultValue: "22,25,53,80,143,443,465,587,853,873,993,995,5222,8080,8443,9418"), presets: [
                SettingOption(value: "1:65535", title: "全部"),
                SettingOption(value: "22,25,53,80,143,443,465,587,853,873,993,995,5222,8080,8443,9418", title: "常用"),
                SettingOption(value: "80,443", title: "仅Web")
            ]) {
                setOption("tcp_redir_ports", zafiroPortText($0))
            }
            ZafiroPortPresetRow(title: "UDP转发端口", value: rowValue("udp_redir_ports", defaultValue: "1:65535"), presets: [
                SettingOption(value: "1:65535", title: "全部"),
                SettingOption(value: "53", title: "DNS")
            ]) {
                setOption("udp_redir_ports", zafiroPortText($0))
            }

            Picker("首选防火墙工具", selection: Binding(
                get: { rowValue("prefer_nft", defaultValue: "1") },
                set: { setOption("prefer_nft", $0) }
            )) {
                Text(verbatim: "Iptables".appLocalized(language)).tag("0")
                Text(verbatim: "Nftables".appLocalized(language)).tag("1")
            }
            .pickerStyle(.menu)

            Picker("TCP代理方式", selection: Binding(
                get: { rowValue("tcp_proxy_way", defaultValue: "redirect") },
                set: { setOption("tcp_proxy_way", $0) }
            )) {
                Text("REDIRECT").tag("redirect")
                Text("TPROXY").tag("tproxy")
            }
            .pickerStyle(.menu)

            Toggle("IPv6透明代理", isOn: toggleBinding("ipv6_tproxy"))
            Toggle("劫持ICMP", isOn: toggleBinding("accept_icmp"))
        }
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (section.rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func toggleBinding(_ key: String, defaultValue: String = "0") -> Binding<Bool> {
        Binding(
            get: { rowValue(key, defaultValue: defaultValue).uciBool },
            set: { setOption(key, $0 ? "1" : "0") }
        )
    }

    private func setOption(_ option: String, _ value: String) {
        viewModel.setZafiroSectionOption(device: device, sectionName: section.name, option: option, value: value)
    }
}

struct ZafiroPortPresetRow: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    var presets: [SettingOption]
    var onSave: (String) -> Void
    @State private var customValue = ""
    @State private var editingCustom = false

    private let customTag = "__custom__"

    private var currentValue: String {
        editingCustom ? customValue : value
    }

    private var selectedTag: String {
        presets.contains { $0.value == currentValue } ? currentValue : customTag
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Picker(title.appLocalized(language), selection: Binding(
                get: { selectedTag },
                set: { selected in
                    if selected == customTag {
                        customValue = currentValue
                        editingCustom = true
                    } else {
                        editingCustom = false
                        customValue = selected
                        onSave(selected)
                    }
                }
            )) {
                ForEach(presets) { preset in
                    Text(verbatim: preset.title.appLocalized(language)).tag(preset.value)
                }
                Text(verbatim: "自定义".appLocalized(language)).tag(customTag)
            }
            .pickerStyle(.menu)

            if selectedTag == customTag {
                ZafiroTextSettingRow(title: "自定义", value: currentValue) {
                    customValue = $0
                    editingCustom = true
                    onSave(zafiroPortText($0))
                }
            }
        }
    }
}

struct ZafiroAdvancedXrayView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    var device: Device
    var section: ZafiroConfigSection
    var noiseSections: [ZafiroConfigSection]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: "Xray设置".appLocalized(language))
                .font(.subheadline.weight(.semibold))

            Toggle("分片", isOn: toggleBinding("fragment"))

            if rowValue("fragment").uciBool {
                Picker("分片包", selection: Binding(
                    get: { rowValue("fragment_packets", defaultValue: "tlshello") },
                    set: { setOption("fragment_packets", $0) }
                )) {
                    ForEach(["tlshello", "1-1", "1-2", "1-3", "1-5"], id: \.self) { value in
                        Text(value).tag(value)
                    }
                }
                .pickerStyle(.menu)

                ZafiroTextSettingRow(title: "分片长度", value: rowValue("fragment_length", defaultValue: "100-200")) {
                    setOption("fragment_length", $0.trimmingCharacters(in: .whitespacesAndNewlines))
                }
                ZafiroTextSettingRow(title: "分片延迟", value: rowValue("fragment_delay", defaultValue: "10-20")) {
                    setOption("fragment_delay", $0.trimmingCharacters(in: .whitespacesAndNewlines))
                }
                ZafiroTextSettingRow(title: "最大分片", value: rowValue("fragment_maxSplit", defaultValue: "100-200")) {
                    setOption("fragment_maxSplit", $0.trimmingCharacters(in: .whitespacesAndNewlines))
                }
            }

            Toggle("噪声", isOn: toggleBinding("noise"))
            Toggle("覆盖连接目标地址", isOn: toggleBinding("sniffing_override_dest"))

            ZafiroTextSettingRow(title: "缓冲区大小", value: rowValue("buffer_size")) {
                setOption("buffer_size", $0)
            }

            ActionGrid {
                ActionButton("噪声数据包添加", "plus.circle") {
                    viewModel.addZafiroXrayNoisePacket(device)
                }
            }

            if !noiseSections.isEmpty {
                ForEach(noiseSections) { noise in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("噪声数据包")
                                .font(.footnote.weight(.semibold))
                            Spacer()
                            Text(noise.name)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        ForEach(noise.rows.filter { ["enabled", "type", "packet", "delay"].contains($0.label) }) { row in
                            AppLabeledContent(row.label, value: row.value)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (section.rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func toggleBinding(_ key: String, defaultValue: String = "0") -> Binding<Bool> {
        Binding(
            get: { rowValue(key, defaultValue: defaultValue).uciBool },
            set: { setOption(key, $0 ? "1" : "0") }
        )
    }

    private func setOption(_ option: String, _ value: String) {
        viewModel.setZafiroSectionOption(device: device, sectionName: section.name, option: option, value: value)
    }
}

func zafiroScheduleModeOptions() -> [SettingOption] {
    [
        SettingOption(value: "", title: "禁用"),
        SettingOption(value: "8", title: "循环模式"),
        SettingOption(value: "7", title: "每天"),
        SettingOption(value: "1", title: "每周一"),
        SettingOption(value: "2", title: "每周二"),
        SettingOption(value: "3", title: "每周三"),
        SettingOption(value: "4", title: "每周四"),
        SettingOption(value: "5", title: "每周五"),
        SettingOption(value: "6", title: "每周六"),
        SettingOption(value: "0", title: "每周日")
    ]
}

func zafiroRuleUpdateOptions() -> [SettingOption] {
    [
        SettingOption(value: "gfwlist", title: "gfwlist"),
        SettingOption(value: "chnroute", title: "chnroute"),
        SettingOption(value: "chnroute6", title: "chnroute6"),
        SettingOption(value: "chnlist", title: "chnlist"),
        SettingOption(value: "geoip", title: "geoip"),
        SettingOption(value: "geosite", title: "geosite")
    ]
}

struct ZafiroRuleListMetadata {
    var description: String
    var readOnly: Bool
}

func zafiroRuleListGroups() -> [SettingOption] {
    [
        SettingOption(value: "direct_list", title: "直连列表"),
        SettingOption(value: "proxy_list", title: "代理列表"),
        SettingOption(value: "block_list", title: "屏蔽列表"),
        SettingOption(value: "lan_ip_list", title: "LAN IP列表"),
        SettingOption(value: "route_hosts", title: "Route Hosts"),
        SettingOption(value: "generated", title: "生成列表")
    ]
}

func zafiroRuleListOptions(group: String) -> [SettingOption] {
    switch group {
    case "direct_list":
        return [
            SettingOption(value: "direct_host", title: "直连域名"),
            SettingOption(value: "direct_ip", title: "直连IP")
        ]
    case "proxy_list":
        return [
            SettingOption(value: "proxy_host", title: "代理域名"),
            SettingOption(value: "proxy_ip", title: "代理IP")
        ]
    case "block_list":
        return [
            SettingOption(value: "block_host", title: "屏蔽域名"),
            SettingOption(value: "block_ip", title: "屏蔽IP")
        ]
    case "lan_ip_list":
        return [
            SettingOption(value: "lanlist_ipv4", title: "LAN IPv4"),
            SettingOption(value: "lanlist_ipv6", title: "LAN IPv6")
        ]
    case "route_hosts":
        return [
            SettingOption(value: "route_hosts", title: "/etc/hosts")
        ]
    case "generated":
        return [
            SettingOption(value: "gfwlist", title: "GFW列表"),
            SettingOption(value: "chnlist", title: "中国域名列表"),
            SettingOption(value: "chnroute", title: "中国IP列表")
        ]
    default:
        return []
    }
}

func zafiroRuleListMetadata(_ key: String) -> ZafiroRuleListMetadata {
    switch key {
    case "direct_host":
        return ZafiroRuleListMetadata(description: "加入直连域名列表的域名不会走代理；每行一个域名，支持 geosite: 前缀。", readOnly: false)
    case "direct_ip":
        return ZafiroRuleListMetadata(description: "加入直连IP列表的地址不会走代理；每行一个 IPv4/IPv6 地址或网段，支持 geoip: 前缀。", readOnly: false)
    case "proxy_host":
        return ZafiroRuleListMetadata(description: "加入代理域名列表的网站会走代理；每行一个域名，支持 geosite: 前缀。", readOnly: false)
    case "proxy_ip":
        return ZafiroRuleListMetadata(description: "加入代理IP列表的地址会走代理；每行一个 IPv4/IPv6 地址或网段，支持 geoip: 前缀。", readOnly: false)
    case "block_host":
        return ZafiroRuleListMetadata(description: "加入屏蔽域名列表的网站会被阻止访问；每行一个域名。", readOnly: false)
    case "block_ip":
        return ZafiroRuleListMetadata(description: "加入屏蔽IP列表的地址会被阻止访问；每行一个 IP 地址或网段。", readOnly: false)
    case "lanlist_ipv4":
        return ZafiroRuleListMetadata(description: "IPv4 LAN IP列表代表局域网直连地址；如需在代理列表中使用对应地址，可从这里清除。", readOnly: false)
    case "lanlist_ipv6":
        return ZafiroRuleListMetadata(description: "IPv6 LAN IP列表代表局域网直连地址；默认不建议修改。", readOnly: false)
    case "route_hosts":
        return ZafiroRuleListMetadata(description: "对应路由器 /etc/hosts 文件；不了解内容含义时不建议修改。", readOnly: false)
    case "gfwlist":
        return ZafiroRuleListMetadata(description: "由规则更新生成的 GFW 域名列表；网页端为只读读取列表。", readOnly: true)
    case "chnlist":
        return ZafiroRuleListMetadata(description: "由规则更新生成的中国域名列表；网页端为只读读取列表。", readOnly: true)
    case "chnroute":
        return ZafiroRuleListMetadata(description: "由规则更新生成的中国 IP 列表；网页端为只读读取列表。", readOnly: true)
    default:
        return ZafiroRuleListMetadata(description: "", readOnly: true)
    }
}

func zafiroReadonlyRuleKeys() -> Set<String> {
    ["gfwlist", "chnlist", "chnroute"]
}

func zafiroGFWListURLPresets() -> [SettingOption] {
    [
        SettingOption(value: "https://cdn.jsdelivr.net/gh/YW5vbnltb3Vz/domain-list-community@release/gfwlist.txt", title: "v2fly/domain-list-community"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/gfw.txt", title: "Loyalsoldier/v2ray-rules-dat"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Loukky/gfwlist-by-loukky/gfwlist.txt", title: "Loukky/gfwlist-by-loukky"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/gfwlist/gfwlist/gfwlist.txt", title: "gfwlist/gfwlist")
    ]
}

func zafiroChnrouteURLPresets() -> [SettingOption] {
    [
        SettingOption(value: "https://cdn.jsdelivr.net/gh/gaoyifan/china-operator-ip@ip-lists/china.txt", title: "gaoyifan/china"),
        SettingOption(value: "https://ispip.clang.cn/all_cn.txt", title: "Clang.CN"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/soffchen/GeoIP2-CN@release/CN-ip-cidr.txt", title: "soffchen/GeoIP2-CN"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Hackl0us/GeoIP2-CN@release/CN-ip-cidr.txt", title: "Hackl0us/GeoIP2-CN"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/blackmatrix7/ios_rule_script@master/rule/Clash/ChinaMax/ChinaMax_IP_No_IPv6.txt", title: "ios_rule_script/ChinaMax_IP_No_IPv6")
    ]
}

func zafiroChnroute6URLPresets() -> [SettingOption] {
    [
        SettingOption(value: "https://cdn.jsdelivr.net/gh/gaoyifan/china-operator-ip@ip-lists/china6.txt", title: "gaoyifan/china6"),
        SettingOption(value: "https://ispip.clang.cn/all_cn_ipv6.txt", title: "Clang.CN.IPv6"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/blackmatrix7/ios_rule_script@master/rule/Clash/ChinaMax/ChinaMax_IP.txt", title: "ios_rule_script/ChinaMax_IP")
    ]
}

func zafiroChnlistURLPresets() -> [SettingOption] {
    [
        SettingOption(value: "https://cdn.jsdelivr.net/gh/felixonmars/dnsmasq-china-list/accelerated-domains.china.conf", title: "felixonmars/domains.china"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/felixonmars/dnsmasq-china-list/apple.china.conf", title: "felixonmars/apple.china"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/felixonmars/dnsmasq-china-list/google.china.conf", title: "felixonmars/google.china"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/china-list.txt", title: "Loyalsoldier/china-list"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/apple-cn.txt", title: "Loyalsoldier/apple-cn"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/google-cn.txt", title: "Loyalsoldier/google-cn"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/blackmatrix7/ios_rule_script@master/rule/Clash/ChinaMax/ChinaMax_Domain.txt", title: "ios_rule_script/ChinaMax_Domain")
    ]
}

func zafiroGeoIPURLPresets() -> [SettingOption] {
    [
        SettingOption(value: "https://github.com/Loyalsoldier/geoip/releases/latest/download/geoip.dat", title: "Loyalsoldier/geoip"),
        SettingOption(value: "https://github.com/MetaCubeX/meta-rules-dat/releases/latest/download/geoip.dat", title: "MetaCubeX/geoip"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Loyalsoldier/geoip@release/geoip.dat", title: "Loyalsoldier/geoip (CDN)"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geoip.dat", title: "MetaCubeX/geoip (CDN)")
    ]
}

func zafiroGeositeURLPresets() -> [SettingOption] {
    [
        SettingOption(value: "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat", title: "Loyalsoldier/geosite"),
        SettingOption(value: "https://github.com/MetaCubeX/meta-rules-dat/releases/latest/download/geosite.dat", title: "MetaCubeX/geosite"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release/geosite.dat", title: "Loyalsoldier/geosite (CDN)"),
        SettingOption(value: "https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geosite.dat", title: "MetaCubeX/geosite (CDN)")
    ]
}

func zafiroFirstListValue(_ value: String) -> String {
    zafiroListText(value)
        .split(whereSeparator: \.isNewline)
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .first { !$0.isEmpty } ?? value.trimmingCharacters(in: .whitespacesAndNewlines)
}

func zafiroPortText(_ value: String) -> String {
    value.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "-", with: ":")
}
