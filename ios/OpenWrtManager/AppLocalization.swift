import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case chinese = "zh-Hans"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .english: "English"
        case .chinese: "中文"
        }
    }
}

enum AppLocalization {
    static let supportedLanguageIDs = AppLanguage.allCases.map(\.rawValue)

    static func normalizedLanguageID(_ language: String) -> String {
        supportedLanguageIDs.contains(language) ? language : AppLanguage.english.rawValue
    }

    static func localized(_ key: String, language: String) -> String {
        let language = normalizedLanguageID(language)
        guard let path = Bundle.main.path(forResource: language, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return fallbackLocalized(key, language: language)
        }
        let value = bundle.localizedString(forKey: key, value: key, table: nil)
        return value == key ? fallbackLocalized(key, language: language) : value
    }

    private static func fallbackLocalized(_ key: String, language: String) -> String {
        guard language == AppLanguage.chinese.rawValue else { return key }
        if let value = zhHansFallback[key] {
            return value
        }
        return key
    }

    private static let zhHansFallback: [String: String] = [
        "OK": "确定",
        "Cancel": "取消",
        "Done": "完成",
        "Save": "保存",
        "Delete": "删除",
        "Edit": "编辑",
        "Add": "添加",
        "Remove": "移除",
        "Enable": "启用",
        "Disable": "禁用",
        "Enabled": "已启用",
        "Disabled": "已禁用",
        "Start": "启动",
        "Stop": "停止",
        "Restart": "重启",
        "Reload": "重新加载",
        "Update": "更新",
        "Upgrade": "升级",
        "Install": "安装",
        "Clear": "清除",
        "Service renamed": "服务已重命名",
        "Service rename cleared": "服务重命名已清除",
        "Original service": "原始服务",
        "Runtime": "运行状态",
        "Startup": "启动项",
        "Copy": "复制",
        "Check": "检查",
        "Load": "加载",
        "Name": "名称",
        "Type": "类型",
        "Status": "状态",
        "System": "系统",
        "Network": "网络",
        "Settings": "设置",
        "Services": "服务",
        "Device": "设备",
        "Devices": "设备",
        "Interface": "接口",
        "Interfaces": "接口",
        "Address": "地址",
        "Port": "端口",
        "Protocol": "协议",
        "Password": "密码",
        "Username": "用户名",
        "Description": "描述",
        "Version": "版本",
        "Size": "大小",
        "Owner": "所有者",
        "Command": "命令",
        "Memory": "内存",
        "Hostname": "主机名",
        "Model": "型号",
        "Kernel": "内核",
        "Uptime": "运行时间",
        "Swap": "交换分区",
        "Received": "已接收",
        "Sent": "已发送",
        "Carrier": "链路",
        "Connected": "已连接",
        "Disconnected": "已断开",
        "Active": "活动",
        "Inactive": "非活动",
        "Not loaded": "未加载",
        "No data": "无数据",
        "No log data": "无日志数据",
        "No Devices": "无设备",
        "No matching log data": "没有匹配的日志数据",
        "Authentication failed or permission denied": "认证失败或权限不足",
        "Connection timed out": "连接超时",
        "Network error": "网络错误",
        "Request failed": "请求失败",
        "TLS certificate validation failed": "TLS 证书验证失败",
        "Endpoint not found": "端点未找到"
    ]
}

private struct AppLanguageIDKey: EnvironmentKey {
    static let defaultValue = AppLanguage.english.rawValue
}

extension EnvironmentValues {
    var appLanguageID: String {
        get { self[AppLanguageIDKey.self] }
        set { self[AppLanguageIDKey.self] = AppLocalization.normalizedLanguageID(newValue) }
    }
}

extension String {
    func appLocalized(_ language: String) -> String {
        AppLocalization.localized(self, language: language)
    }
}

struct AppText: View {
    @Environment(\.appLanguageID) private var language
    var key: String

    init(_ key: String) {
        self.key = key
    }

    var body: some View {
        Text(verbatim: key.appLocalized(language))
    }
}

struct AppLabeledContent: View {
    @Environment(\.appLanguageID) private var language
    var label: String
    var value: String

    init(_ label: String, value: String) {
        self.label = label
        self.value = value
    }

    var body: some View {
        LabeledContent {
            Text(verbatim: value.appLocalized(language))
        } label: {
            Text(verbatim: label.appLocalized(language))
        }
    }
}
