import Foundation

final class SettingsStore {
    private let defaults = UserDefaults.standard

    var identities: [Identity] {
        get { readArray("identities") }
        set { writeArray(newValue, key: "identities") }
    }

    var devices: [Device] {
        get { readArray("devices") }
        set { writeArray(newValue, key: "devices") }
    }

    var overviewCards: [OverviewCard] {
        get { readArray("overviewCards") }
        set { writeArray(newValue, key: "overviewCards") }
    }

    var serviceAliases: [String: String] {
        get { readDictionary("serviceAliases") }
        set { writeDictionary(newValue, key: "serviceAliases") }
    }

    var autoRefresh: Bool {
        get { defaults.bool(forKey: "autoRefresh") }
        set { defaults.set(newValue, forKey: "autoRefresh") }
    }

    var autoRefreshSeconds: Int {
        get {
            let value = defaults.integer(forKey: "autoRefreshSeconds")
            return value > 0 ? value : 5
        }
        set { defaults.set(newValue, forKey: "autoRefreshSeconds") }
    }

    var selectedTag: String? {
        get { defaults.string(forKey: "selectedTag") }
        set { defaults.set(newValue, forKey: "selectedTag") }
    }

    var darkTheme: Bool {
        get { defaults.bool(forKey: "darkTheme") }
        set { defaults.set(newValue, forKey: "darkTheme") }
    }

    var appLanguage: String {
        get {
            let value = defaults.string(forKey: "appLanguage") ?? "en"
            return AppLocalization.normalizedLanguageID(value)
        }
        set {
            defaults.set(AppLocalization.normalizedLanguageID(newValue), forKey: "appLanguage")
        }
    }

    var zafiroNodeColumns: Int {
        get {
            let value = defaults.integer(forKey: "passwallNodeColumns")
            return (1...4).contains(value) ? value : 1
        }
        set { defaults.set(min(max(newValue, 1), 4), forKey: "passwallNodeColumns") }
    }

    var lastLoginDeviceGuid: String {
        get { defaults.string(forKey: "lastLoginDeviceGuid") ?? "" }
        set { defaults.set(newValue, forKey: "lastLoginDeviceGuid") }
    }

    var lastLoginIdentityGuid: String {
        get { defaults.string(forKey: "lastLoginIdentityGuid") ?? "" }
        set { defaults.set(newValue, forKey: "lastLoginIdentityGuid") }
    }

    var onboardingSeen: Bool {
        get { defaults.bool(forKey: "onboardingSeen") }
        set { defaults.set(newValue, forKey: "onboardingSeen") }
    }

    private func readArray<T: Decodable>(_ key: String) -> [T] {
        guard let data = defaults.data(forKey: key),
              let value = try? JSONDecoder().decode([T].self, from: data) else {
            return []
        }
        return value
    }

    private func writeArray<T: Encodable>(_ values: [T], key: String) {
        guard let data = try? JSONEncoder().encode(values) else { return }
        defaults.set(data, forKey: key)
    }

    private func readDictionary<T: Decodable>(_ key: String) -> [String: T] {
        guard let data = defaults.data(forKey: key),
              let value = try? JSONDecoder().decode([String: T].self, from: data) else {
            return [:]
        }
        return value
    }

    private func writeDictionary<T: Encodable>(_ values: [String: T], key: String) {
        guard let data = try? JSONEncoder().encode(values) else { return }
        defaults.set(data, forKey: key)
    }
}
