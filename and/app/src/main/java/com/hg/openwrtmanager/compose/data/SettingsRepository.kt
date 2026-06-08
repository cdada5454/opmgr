package com.hg.openwrtmanager.compose.data

import android.content.Context
import androidx.annotation.StringRes
import com.hg.openwrtmanager.compose.model.Device
import com.hg.openwrtmanager.compose.model.Identity
import com.hg.openwrtmanager.compose.model.OverviewCard
import com.hg.openwrtmanager.compose.model.OverviewType
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

class SettingsRepository(context: Context) {
    private val context = context.applicationContext
    private val prefs = context.getSharedPreferences("openwrt_manager_compose", Context.MODE_PRIVATE)
    private val appDataDir = File(context.applicationInfo.dataDir)

    init {
        migrateLegacyFlutterData()
    }

    var identities: List<Identity>
        get() = readArray("identities") { Identity.fromJson(it) }
        set(value) = writeArray("identities", value.map { it.toJson() })

    var devices: List<Device>
        get() = readArray("devices") { Device.fromJson(it) }
        set(value) = writeArray("devices", value.map { it.toJson() })

    var overviewCards: List<OverviewCard>
        get() = readArray("overviewCards") { OverviewCard.fromJson(it) }
        set(value) = writeArray("overviewCards", value.map { it.toJson() })

    var autoRefresh: Boolean
        get() = prefs.getBoolean("autoRefresh", false)
        set(value) = prefs.edit().putBoolean("autoRefresh", value).apply()

    var autoRefreshSeconds: Int
        get() = prefs.getInt("autoRefreshSeconds", 10)
        set(value) = prefs.edit().putInt("autoRefreshSeconds", value).apply()

    var selectedTag: String?
        get() = prefs.getString("selectedTag", null)
        set(value) = prefs.edit().putString("selectedTag", value).apply()

    var darkTheme: Boolean
        get() = prefs.getBoolean("darkTheme", false)
        set(value) = prefs.edit().putBoolean("darkTheme", value).apply()

    var onboardingSeen: Boolean
        get() = prefs.getBoolean("onboardingSeen", false)
        set(value) = prefs.edit().putBoolean("onboardingSeen", value).apply()

    var overviewConfig: Map<String, Set<String>>
        get() {
            val raw = prefs.getString("overviewConfig", "{}") ?: "{}"
            val json = runCatching { JSONObject(raw) }.getOrDefault(JSONObject())
            return json.keys().asSequence().associateWith { key ->
                val array = json.optJSONArray(key) ?: JSONArray()
                List(array.length()) { idx -> array.optString(idx) }.filter { it.isNotBlank() }.toSet()
            }
        }
        set(value) {
            val json = JSONObject()
            value.forEach { (key, selected) -> json.put(key, JSONArray(selected.toList())) }
            prefs.edit().putString("overviewConfig", json.toString()).apply()
        }

    private fun <T> readArray(key: String, mapper: (org.json.JSONObject) -> T): List<T> {
        val raw = prefs.getString(key, "[]") ?: "[]"
        val json = runCatching { JSONArray(raw) }.getOrDefault(JSONArray())
        return List(json.length()) { idx -> mapper(json.getJSONObject(idx)) }
    }

    private fun writeArray(key: String, values: List<org.json.JSONObject>) {
        prefs.edit().putString(key, JSONArray(values).toString()).apply()
    }

    private fun migrateLegacyFlutterData() {
        if (prefs.getBoolean("legacyMigrationDone", false)) return

        val legacyDir = File(appDataDir, "app_flutter")
        if (!legacyDir.exists()) {
            prefs.edit().putBoolean("legacyMigrationDone", true).apply()
            return
        }

        val editor = prefs.edit()
        val legacyIdentities = legacyDir.readJsonArray("identities.json")
        val legacyDevices = legacyDir.readJsonArray("devices.json")
        val legacyOverviews = legacyDir.readJsonArray("overviews.json")
        val legacyConfig = legacyDir.readJsonObject("overviewConfig.json")
        val legacySettings = legacyDir.readJsonObject("appSetting.json")

        if (legacyIdentities != null && identities.isEmpty()) {
            editor.putString("identities", legacyIdentities.toString())
        }

        if (legacyDevices != null && devices.isEmpty()) {
            editor.putString("devices", legacyDevices.toString())
        }

        if (legacyOverviews != null && overviewCards.isEmpty()) {
            val cards = JSONArray()
            for (idx in 0 until legacyOverviews.length()) {
                val old = legacyOverviews.optJSONObject(idx) ?: continue
                val type = legacyOverviewType(old.optString("overiviewItemGuid")) ?: continue
                cards.put(
                    OverviewCard(
                        guid = old.optString("guid"),
                        deviceGuid = old.optString("deviceGuid"),
                        type = type,
                    ).toJson(),
                )
            }
            editor.putString("overviewCards", cards.toString())
        }

        val oldConfigData = legacyConfig?.optJSONObject("data")
        if (oldConfigData != null && overviewConfig.isEmpty()) {
            val config = JSONObject()
            oldConfigData.keys().forEach { cardGuid ->
                val cardConfig = oldConfigData.optJSONObject(cardGuid) ?: return@forEach
                val enabled = JSONArray()
                cardConfig.keys().forEach { key ->
                    if (cardConfig.optBoolean(key, false)) enabled.put(key)
                }
                config.put(cardGuid, enabled)
            }
            editor.putString("overviewConfig", config.toString())
        }

        if (legacySettings != null) {
            if (!prefs.contains("autoRefresh")) editor.putBoolean("autoRefresh", legacySettings.optBoolean("autoRefresh", true))
            if (!prefs.contains("autoRefreshSeconds")) editor.putInt("autoRefreshSeconds", legacySettings.optInt("autoRefreshInterval", 5))
            if (!prefs.contains("selectedTag") && !legacySettings.isNull("SelectedDeviceTag")) {
                editor.putString("selectedTag", legacySettings.optString("SelectedDeviceTag"))
            }
            if (!prefs.contains("darkTheme")) editor.putBoolean("darkTheme", legacySettings.optBoolean("darkTheme", false))
        }

        editor.putBoolean("legacyMigrationDone", true).apply()
    }

    private fun File.readJsonArray(name: String): JSONArray? =
        runCatching {
            val file = File(this, name)
            if (file.exists()) JSONArray(file.readText()) else null
        }.getOrNull()

    private fun File.readJsonObject(name: String): JSONObject? =
        runCatching {
            val file = File(this, name)
            if (file.exists()) JSONObject(file.readText()) else null
        }.getOrNull()

    private fun legacyOverviewType(guid: String): OverviewType? = when (guid) {
        "1bad2951-ee53-4ee4-95b6-ced2ed816b32" -> OverviewType.SystemInfo
        "96630e65-4da2-4d1b-81d1-7f6716d0d0cf" -> OverviewType.NetworkStatus
        "db7b2fe8-cf9b-4a01-bce4-c56e293d458a" -> OverviewType.NetworkTraffic
        "25bafd01-816f-4d76-a88c-ef49a6120fa2" -> OverviewType.WifiStatus
        "892fdf21-0cce-4e58-b1d9-c35e456fdf3d" -> OverviewType.DhcpLeases
        "9aef9078-a8a6-4fdb-8b65-b6e2e8dd55e1" -> OverviewType.ActiveConnections
        else -> null
    }

    fun string(@StringRes resId: Int, vararg args: Any): String =
        if (args.isEmpty()) context.getString(resId) else context.getString(resId, *args)
}
