import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ZafiroNodeListSettingsView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var sections: [ZafiroConfigSection]
    @State private var customURL = ""

    private let customURLTag = "__custom__"
    private let urlPresets: [(label: String, value: String)] = [
        ("Cloudflare", "https://cp.cloudflare.com/"),
        ("Gstatic", "https://www.gstatic.com/generate_204"),
        ("Google", "https://www.google.com/generate_204"),
        ("YouTube", "https://www.youtube.com/generate_204"),
        ("MIUI (CN)", "https://connect.rom.miui.com/generate_204"),
        ("HiCloud (CN)", "https://connectivitycheck.platform.hicloud.com/generate_204")
    ]

    private var rows: [InfoRow] {
        sections.first { $0.type.localizedCaseInsensitiveCompare("global_other") == .orderedSame }?.rows ?? []
    }

    private var currentURL: String {
        rowValue("url_test_url", defaultValue: "https://www.google.com/generate_204")
    }

    private var urlSelection: String {
        urlPresets.contains { $0.value == currentURL } ? currentURL : customURLTag
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("自动检测延迟", selection: Binding(
                get: { rowValue("auto_detection_time", defaultValue: "0") },
                set: { setGlobalOther("auto_detection_time", $0) }
            )) {
                Text(verbatim: "关闭".appLocalized(language)).tag("0")
                Text("Ping").tag("icmp")
                Text("TCP Ping").tag("tcping")
            }
            .pickerStyle(.menu)

            Picker("URL测试地址", selection: Binding(
                get: { urlSelection },
                set: { value in
                    if value == customURLTag {
                        customURL = urlPresets.contains { $0.value == currentURL } ? "" : currentURL
                    } else {
                        setGlobalOther("url_test_url", value)
                    }
                }
            )) {
                ForEach(urlPresets, id: \.value) { preset in
                    Text(preset.label).tag(preset.value)
                }
                Text(verbatim: "自定义".appLocalized(language)).tag(customURLTag)
            }
            .pickerStyle(.menu)

            if urlSelection == customURLTag {
                ZafiroTextSettingRow(title: "自定义URL", value: customURL.ifBlank(currentURL)) {
                    customURL = $0
                    setGlobalOther("url_test_url", $0)
                }
            }

            Picker("节点显示列数", selection: Binding(
                get: { viewModel.zafiroNodeColumns },
                set: { viewModel.setZafiroNodeColumns($0) }
            )) {
                Text(verbatim: "一列".appLocalized(language)).tag(1)
                Text(verbatim: "二列".appLocalized(language)).tag(2)
                Text(verbatim: "三列".appLocalized(language)).tag(3)
                Text(verbatim: "四列".appLocalized(language)).tag(4)
            }
            .pickerStyle(.menu)

            ActionGrid {
                ActionButton("Add Node", "plus.circle") {
                    viewModel.addZafiroNode(device)
                }
                ActionButton("Clear Nodes", "trash") {
                    viewModel.clearAllZafiroNodes(device)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func rowValue(_ key: String, defaultValue: String = "") -> String {
        (rows.first { $0.label == key }?.value ?? "").ifBlank(defaultValue)
    }

    private func setGlobalOther(_ option: String, _ value: String) {
        viewModel.setZafiroSectionOption(device: device, sectionName: "@global_other[0]", option: option, value: value)
    }
}

struct ZafiroNodeList: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var sections: [ZafiroConfigSection]
    var nodes: [ZafiroNode]
    @State private var expandedGroups: Set<String> = []
    @State private var initializedExpansion = false

    private var columns: [GridItem] {
        let spacing: CGFloat = viewModel.zafiroNodeColumns >= 3 ? 4 : 6
        return Array(repeating: GridItem(.flexible(minimum: 0, maximum: .infinity), spacing: spacing, alignment: .top), count: viewModel.zafiroNodeColumns)
    }

    private var spacing: CGFloat {
        viewModel.zafiroNodeColumns >= 3 ? 4 : 6
    }

    private var groups: [ZafiroNodeGroup] {
        makeZafiroNodeGroups(sections: sections, nodes: nodes)
    }

    var body: some View {
        if groups.isEmpty {
            Text(verbatim: "No nodes loaded".appLocalized(language))
                .foregroundStyle(.secondary)
        } else {
            ForEach(groups) { group in
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Button {
                            toggle(group.id)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .frame(width: 12)
                                    .rotationEffect(.degrees(isExpanded(group.id) ? 90 : 0))
                                    .animation(.easeOut(duration: 0.12), value: isExpanded(group.id))
                                Text(verbatim: group.title.appLocalized(language))
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                Text("\(group.nodes.count)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if isExpanded(group.id) {
                            if group.nodes.isEmpty {
                                Text(verbatim: "No nodes loaded".appLocalized(language))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 4)
                            } else {
                                LazyVGrid(columns: columns, alignment: .leading, spacing: spacing) {
                                    ForEach(group.nodes) { node in
                                        ZafiroNodeCard(
                                            device: device,
                                            section: sections.first { $0.name == node.id },
                                            node: node,
                                            columnCount: viewModel.zafiroNodeColumns
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .onAppear { initializeExpansionIfNeeded() }
            .onChange(of: groups.map(\.id).joined(separator: "|")) {
                initializeExpansionIfNeeded(force: true)
            }
        }
    }

    private func isExpanded(_ id: String) -> Bool {
        expandedGroups.contains(id)
    }

    private func toggle(_ id: String) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            if expandedGroups.contains(id) {
                expandedGroups.remove(id)
            } else {
                expandedGroups.insert(id)
            }
        }
    }

    private func initializeExpansionIfNeeded(force: Bool = false) {
        guard force || !initializedExpansion else { return }
        initializedExpansion = true
        let subscriptionGroupCount = groups.filter(\.isSubscription).count
        if subscriptionGroupCount == 1 {
            expandedGroups = Set(groups.map(\.id))
        } else if subscriptionGroupCount == 0 {
            expandedGroups = Set(groups.map(\.id))
        } else {
            expandedGroups.formIntersection(Set(groups.map(\.id)))
        }
    }
}

struct ZafiroNodeGroup: Identifiable {
    var id: String
    var title: String
    var isSubscription: Bool
    var nodes: [ZafiroNode]
}

func makeZafiroNodeGroups(sections: [ZafiroConfigSection], nodes: [ZafiroNode]) -> [ZafiroNodeGroup] {
    let sectionByNode = Dictionary(uniqueKeysWithValues: sections.map { ($0.name, $0) })
    let subscriptions = sections
        .filter { $0.type.localizedCaseInsensitiveCompare("subscribe_list") == .orderedSame }
        .map { section -> (id: String, remark: String) in
            let remark = section.rows.first { $0.label == "remark" }?.value.ifBlank(section.name) ?? section.name
            return (section.name, remark)
        }
        .filter { !$0.remark.isEmpty }

    if subscriptions.isEmpty {
        var groupOrder: [String] = []
        var grouped: [String: [ZafiroNode]] = [:]
        for node in nodes {
            let key = nodeGroupName(node: node, section: sectionByNode[node.id])
            if grouped[key] == nil {
                groupOrder.append(key)
            }
            grouped[key, default: []].append(node)
        }
        return groupOrder.map { key in
            ZafiroNodeGroup(
                id: "group:\(key)",
                title: key,
                isSubscription: false,
                nodes: grouped[key] ?? []
            )
        }
    }

    var usedNodeIds = Set<String>()
    var result: [ZafiroNodeGroup] = subscriptions.map { subscription in
        let groupNodes = nodes.filter { node in
            nodeGroupName(node: node, section: sectionByNode[node.id]).localizedCaseInsensitiveCompare(subscription.remark) == .orderedSame
        }
        usedNodeIds.formUnion(groupNodes.map(\.id))
        return ZafiroNodeGroup(
            id: "subscription:\(subscription.id)",
            title: subscription.remark,
            isSubscription: true,
            nodes: groupNodes
        )
    }

    let unmatched = nodes.filter { !usedNodeIds.contains($0.id) }
    var unmatchedOrder: [String] = []
    var groupedUnmatched: [String: [ZafiroNode]] = [:]
    for node in unmatched {
        let key = nodeGroupName(node: node, section: sectionByNode[node.id])
        if groupedUnmatched[key] == nil {
            unmatchedOrder.append(key)
        }
        groupedUnmatched[key, default: []].append(node)
    }
    result += unmatchedOrder.map { key in
        ZafiroNodeGroup(
            id: "group:\(key)",
            title: key == "default" ? "未分组" : key,
            isSubscription: false,
            nodes: groupedUnmatched[key] ?? []
        )
    }
    return result
}

func nodeGroupName(node: ZafiroNode, section: ZafiroConfigSection?) -> String {
    let rows = section?.rows ?? node.remarks
    return (rows.first { $0.label == "group" }?.value ?? "default").ifBlank("default")
}

struct ZafiroNodeCard: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
	var device: Device
	var section: ZafiroConfigSection?
	var node: ZafiroNode
	var columnCount: Int
	@State private var editing = false
    private let cardCornerRadius: CGFloat = 8

	private var detail: String {
        var items: [String] = []
        if node.selected {
            items.append("Active")
        }
        if !node.enabled {
            items.append("Disabled")
        }
        if !node.protocolName.isEmpty, node.protocolName != "-" {
            items.append(node.protocolName.uppercased())
        }
        return items.joined(separator: " | ")
	}

    private var endpoint: String {
        [displayAddress, displayPort].filter { !$0.isEmpty && $0 != "-" }.joined(separator: ":")
    }

    private var displayAddress: String {
        nodeValue(keys: ["full_address", "address", "server", "host", "server_address", "hostname"], fallback: node.address)
    }

    private var displayPort: String {
        nodeValue(keys: ["port", "server_port", "hysteria_hop", "hysteria2_hop", "listen_port"], fallback: node.port)
    }

    private var displayProtocol: String {
        nodeValue(keys: ["type", "protocol", "node_type", "transport", "network"], fallback: node.protocolName)
    }

    private var groupText: String {
        (node.remarks.first { $0.label == "group" }?.value ?? "").ifBlank("default")
    }

    private var extraRows: [String] {
        let rows = node.remarks
            .filter { row in
                let key = row.label.lowercased()
                return detailRowKeys.contains(key)
                    && !isPlaceholder(row.value)
            }
            .prefix(extraRowLimit)
            .map { "\($0.label): \($0.value)" }
        return Array(rows)
    }

    private var detailRowKeys: Set<String> {
        [
            "uuid", "alter_id", "encryption", "security", "tls", "transport", "network",
            "flow", "plugin", "obfs", "sni", "fingerprint", "alpn", "grpc_service_name",
            "ws_host", "ws_path", "path", "peer", "public_key", "short_id", "packet_encoding",
            "protocol", "type"
        ]
    }

	private var compact: Bool {
	    columnCount >= 3
	}

	private var cardHeight: CGFloat {
        columnCount >= 4 ? 60 : 68
	}

	private var cardPadding: CGFloat {
	    switch columnCount {
	    case 1: 8
	    case 2: 8
	    case 3: 6
	    default: 5
	    }
	}

    private var contentSpacing: CGFloat {
        columnCount >= 3 ? 2 : 4
    }

	private var menuSize: CGFloat {
	    columnCount >= 3 ? 18 : 20
	}

    private var titleFont: Font {
        switch columnCount {
        case 1: .body.weight(.semibold)
        default: .callout.weight(.semibold)
        }
    }

    private var metadataFont: Font {
        .caption
    }

    private var titleLineLimit: Int {
        switch columnCount {
        case 1, 2: 1
        default: 1
        }
    }

    private var extraRowLimit: Int {
        switch columnCount {
        case 1, 2: 0
        case 3: 1
        default: 0
        }
    }

    private func nodeValue(keys: [String], fallback: String) -> String {
        let candidates = [fallback] + keys.compactMap { key in
            node.remarks.first { $0.label.localizedCaseInsensitiveCompare(key) == .orderedSame }?.value
        }
        return candidates
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !isPlaceholder($0) } ?? "-"
    }

    private func isPlaceholder(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || trimmed == "-" || trimmed == "---" || trimmed.localizedCaseInsensitiveCompare("unknown") == .orderedSame
    }

	var body: some View {
	    VStack(alignment: .leading, spacing: contentSpacing) {
	        HStack(alignment: .top, spacing: compact ? 3 : 6) {
	            VStack(alignment: .leading, spacing: contentSpacing) {
		                Text(node.label)
	                        .font(titleFont)
		                    .lineLimit(titleLineLimit)
		                if !detail.isEmpty || !displayProtocol.isEmpty {
		                    Text(detail.ifBlank(displayProtocol.uppercased()))
		                        .font(metadataFont)
		                        .foregroundStyle(.secondary)
		                        .lineLimit(1)
		                }
	            }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 2)
                Menu {
                    Button("Use TCP".appLocalized(language)) { viewModel.setZafiroNode(device: device, nodeId: node.id, protocolName: "tcp") }
                    Button("Use UDP".appLocalized(language)) { viewModel.setZafiroNode(device: device, nodeId: node.id, protocolName: "udp") }
                    Divider()
                    Button("Ping") { viewModel.testZafiroNodePing(device: device, node: node, type: "icmp") }
                    Button("TCP Ping") { viewModel.testZafiroNodePing(device: device, node: node, type: "tcping") }
                    Divider()
                    Button("编辑") { editing = true }
                    Button("Copy".appLocalized(language)) { viewModel.copyZafiroNode(device: device, nodeId: node.id) }
                    Button("Delete".appLocalized(language), role: .destructive) { viewModel.deleteZafiroNode(device: device, nodeId: node.id) }
	        } label: {
	            Image(systemName: "ellipsis.circle")
	                .frame(width: menuSize, height: menuSize)
	        }
	    }

        if !endpoint.isEmpty {
	            Text(endpoint)
			                .font(metadataFont)
			                .foregroundStyle(.secondary)
			                .lineLimit(1)
        }

        ForEach(Array(extraRows.enumerated()), id: \.offset) { _, row in
	            Text(row)
	                .font(.caption2)
	                .foregroundStyle(.secondary)
	                .lineLimit(1)
        }
			}
				.frame(maxWidth: .infinity, minHeight: cardHeight, maxHeight: cardHeight, alignment: .topLeading)
				.padding(cardPadding)
            .background(Color(.systemGroupedBackground), in: RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous))
            .clipShape(RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous))
        .sheet(isPresented: $editing) {
            NavigationStack {
                ZafiroNodeEditorView(device: device, node: node, section: section)
            }
        }
    }
}

struct ZafiroNodeEditorView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguageID) private var language
    var device: Device
    var node: ZafiroNode
    var section: ZafiroConfigSection?

    @State private var values: [String: String]

    private let baseKeys = ["remarks", "group", "type", "protocol", "address", "port"]

    init(device: Device, node: ZafiroNode, section: ZafiroConfigSection?) {
        self.device = device
        self.node = node
        self.section = section
        let rows = section?.rows ?? node.remarks
        var initial = Dictionary(uniqueKeysWithValues: rows.map { ($0.label, $0.value) })
        initial["remarks"] = initial["remarks"] ?? node.label
        initial["type"] = initial["type"] ?? node.protocolName
        initial["protocol"] = initial["protocol"] ?? node.protocolName
        initial["address"] = initial["address"] ?? node.address
        initial["port"] = initial["port"] ?? node.port
        self._values = State(initialValue: initial)
    }

    var body: some View {
        Form {
            Section("基础") {
                TextField("节点备注", text: valueBinding("remarks"))
                    .routerTextInput()
                TextField("分组", text: valueBinding("group"))
                    .routerTextInput()

                Picker("类型", selection: valueBinding("type")) {
                    ForEach(nodeTypes, id: \.self) { type in
                        Text(nodeTypeTitle(type)).tag(type)
                    }
                }

                TextField("协议", text: valueBinding("protocol"))
                    .routerTextInput()
                TextField("地址", text: valueBinding("address"))
                    .routerTextInput()
                TextField("端口", text: valueBinding("port"))
                    .numericInput()
            }

            Section("高级字段") {
                ForEach(extraKeys, id: \.self) { key in
                    TextField(key, text: valueBinding(key))
                        .routerTextInput()
                }
            }
        }
        .navigationTitle("编辑节点".appLocalized(language))
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("取消") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    viewModel.setZafiroNodeOptions(device: device, nodeId: node.id, values: cleanedValues)
                    dismiss()
                }
                .disabled((values["remarks"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private var extraKeys: [String] {
        values.keys
            .filter { key in
                !key.hasPrefix(".") &&
                !baseKeys.contains(key) &&
                key != "remark" &&
                key != "server" &&
                key != "server_port"
            }
            .sorted()
    }

    private var cleanedValues: [String: String] {
        values.reduce(into: [:]) { partial, item in
            guard !item.key.hasPrefix(".") else { return }
            let value = item.value.trimmingCharacters(in: .whitespacesAndNewlines)
            partial[item.key] = value
        }
    }

    private var nodeTypes: [String] {
        let current = (values["type"] ?? "").ifBlank("Xray")
        return ([current] + ["Xray", "sing-box", "SS-Rust", "SSR", "Hysteria2", "Naiveproxy", "Socks"])
            .filter { !$0.isEmpty }
            .reduce(into: [String]()) { result, type in
                if !result.contains(type) {
                    result.append(type)
                }
            }
    }

    private func nodeTypeTitle(_ type: String) -> String {
        switch type {
        case "sing-box": return "Sing-Box"
        case "SS-Rust": return "Shadowsocks Rust"
        default: return type
        }
    }

    private func valueBinding(_ key: String) -> Binding<String> {
        Binding(
            get: { values[key] ?? "" },
            set: { values[key] = $0 }
        )
    }
}

struct ZafiroComponentList: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language
    var device: Device
    var sections: [ZafiroConfigSection]
    var versions: [String: String]
    var updateStatus: [String: String]

    var body: some View {
        let paths = Dictionary(uniqueKeysWithValues: sections.first { $0.type.lowercased() == "global_app" }?.rows.map { ($0.label, $0.value) } ?? [])
        let components = [
            ("passwall", "Passwall", ""),
            ("geoview", "Geoview", paths["geoview_file"] ?? "/usr/bin/geoview"),
            ("chinadns-ng", "ChinaDNS-NG", "/usr/bin/chinadns-ng"),
            ("xray", "Xray", paths["xray_file"] ?? "/usr/bin/xray"),
            ("sing-box", "Sing-Box", paths["sing_box_file"] ?? "/usr/bin/sing-box"),
            ("hysteria", "Hysteria", paths["hysteria_file"] ?? "/usr/bin/hysteria")
        ]
        ForEach(components, id: \.0) { item in
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.1)
                    Text(verbatim: String(format: "版本: %@".appLocalized(language), versions[item.0]?.ifBlank("-") ?? "-"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let status = updateStatus[item.0], !status.isEmpty {
                        Text(verbatim: String(format: "更新: %@".appLocalized(language), localizedComponentStatus(status)))
                            .font(.caption)
                            .foregroundStyle(componentStatusHasUpdate(status) ? Color.orange : Color.secondary)
                    }
                    if !item.2.isEmpty {
                        Text(verbatim: String(format: "路径: %@".appLocalized(language), item.2))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                Spacer()
                Menu {
                    Button("Check".appLocalized(language)) { viewModel.refreshZafiroComponentCheck(device: device, key: item.0) }
                    if item.0 != "passwall" {
                        Button("Update".appLocalized(language)) { viewModel.updateZafiroComponent(device: device, key: item.0) }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
    }

    private func localizedComponentStatus(_ status: String) -> String {
        let trimmed = status.trimmingCharacters(in: .whitespacesAndNewlines)
        for key in ["Update available", "Up to date", "No component data", "Check failed", "No update URL", "Download failed"] {
            if trimmed == key {
                return key.appLocalized(language)
            }
            if trimmed.hasPrefix("\(key):") {
                let suffix = String(trimmed.dropFirst(key.count))
                return "\(key.appLocalized(language))\(suffix)"
            }
        }
        return trimmed.appLocalized(language)
    }

    private func componentStatusHasUpdate(_ status: String) -> Bool {
        status.localizedCaseInsensitiveContains("Update available") || status.localizedCaseInsensitiveContains("有更新")
    }
}

struct ZafiroConfigSectionList: View {
    @Environment(\.appLanguageID) private var language
    var sections: [ZafiroConfigSection]

    var body: some View {
        if sections.isEmpty {
            Text(verbatim: "No config sections loaded".appLocalized(language))
                .foregroundStyle(.secondary)
        } else {
            ForEach(sections) { section in
                VStack(alignment: .leading, spacing: 8) {
                    Text("[\(section.type)] \(section.name)")
                        .font(.subheadline.weight(.semibold))
                    ForEach(section.rows) { row in
                        AppLabeledContent(row.label, value: row.value)
                            .font(.footnote)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
}
