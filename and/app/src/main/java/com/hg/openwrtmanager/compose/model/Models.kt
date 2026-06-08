package com.hg.openwrtmanager.compose.model

import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

data class Identity(
    val guid: String = UUID.randomUUID().toString(),
    val displayName: String = "",
    val username: String = "",
    val password: String = "",
) {
    val name: String get() = displayName.ifBlank { username }

    fun toJson() = JSONObject()
        .put("guid", guid)
        .put("displayName", displayName)
        .put("username", username)
        .put("password", password)

    companion object {
        fun fromJson(json: JSONObject) = Identity(
            guid = json.optString("guid", UUID.randomUUID().toString()),
            displayName = json.optString("displayName"),
            username = json.optString("username"),
            password = json.optString("password"),
        )
    }
}

data class Device(
    val guid: String = UUID.randomUUID().toString(),
    val displayName: String = "",
    val address: String = "",
    val port: String = "",
    val identityGuid: String = "",
    val tag: String = "",
    val useSecureConnection: Boolean = false,
    val ignoreBadCertificate: Boolean = false,
    val pinnedCertificateHash: String? = null,
    val wifiDevices: List<String> = emptyList(),
) {
    val name: String get() = displayName.ifBlank { address }

    fun baseUrl(): String {
        val trimmedAddress = address.trim()
        val scheme = when {
            trimmedAddress.startsWith("https://", ignoreCase = true) -> "https"
            trimmedAddress.startsWith("http://", ignoreCase = true) -> "http"
            useSecureConnection -> "https"
            else -> "http"
        }
        val host = trimmedAddress
            .replace(Regex("^https?://", RegexOption.IGNORE_CASE), "")
            .substringBefore("/")
            .trimEnd('/')
        val addressHasPort = host.substringAfterLast(":", missingDelimiterValue = "").toIntOrNull() != null
        val portSuffix = if (port.isBlank() || addressHasPort) "" else ":${port.trim()}"
        return "$scheme://$host$portSuffix"
    }

    fun toJson() = JSONObject()
        .put("guid", guid)
        .put("displayName", displayName)
        .put("address", address)
        .put("port", port)
        .put("identityGuid", identityGuid)
        .put("tag", tag)
        .put("useSecureConnection", useSecureConnection)
        .put("ignoreBadCertificate", ignoreBadCertificate)
        .put("pinnedCertificateHash", pinnedCertificateHash)
        .put("wifiDevices", JSONArray(wifiDevices))

    companion object {
        fun fromJson(json: JSONObject): Device {
            val wifi = json.optJSONArray("wifiDevices")
            return Device(
                guid = json.optString("guid", UUID.randomUUID().toString()),
                displayName = json.optString("displayName"),
                address = json.optString("address"),
                port = json.optString("port"),
                identityGuid = json.optString("identityGuid"),
                tag = json.optString("tag"),
                useSecureConnection = json.optBoolean("useSecureConnection", false),
                ignoreBadCertificate = json.optBoolean("ignoreBadCertificate", false),
                pinnedCertificateHash = json.optString("pinnedCertificateHash").ifBlank { null },
                wifiDevices = List(wifi?.length() ?: 0) { idx -> wifi!!.optString(idx) },
            )
        }
    }
}

enum class OverviewType(val displayName: String) {
    SystemInfo("System Info"),
    NetworkStatus("Network Status"),
    NetworkTraffic("Network Traffic"),
    WifiStatus("WIFI Status"),
    DhcpLeases("DHCP Leases"),
    ActiveConnections("Active Connections"),
    Firewall("Firewall"),
    Routes("Routes"),
    SystemLog("System Log"),
    KernelLog("Kernel Log"),
    Processes("Processes"),
    ChannelAnalysis("Channel Analysis"),
    RealtimeLoad("Load"),
}

fun statusOverviewTypes(): List<OverviewType> = listOf(
    OverviewType.SystemInfo,
    OverviewType.Routes,
    OverviewType.Firewall,
    OverviewType.SystemLog,
    OverviewType.KernelLog,
    OverviewType.Processes,
    OverviewType.ChannelAnalysis,
    OverviewType.RealtimeLoad,
    OverviewType.NetworkTraffic,
    OverviewType.WifiStatus,
    OverviewType.ActiveConnections,
)

data class OverviewCard(
    val guid: String = UUID.randomUUID().toString(),
    val deviceGuid: String = "",
    val type: OverviewType = OverviewType.SystemInfo,
) {
    fun toJson() = JSONObject()
        .put("guid", guid)
        .put("deviceGuid", deviceGuid)
        .put("type", type.name)

    companion object {
        fun fromJson(json: JSONObject) = OverviewCard(
            guid = json.optString("guid", UUID.randomUUID().toString()),
            deviceGuid = json.optString("deviceGuid"),
            type = runCatching { OverviewType.valueOf(json.optString("type")) }
                .getOrDefault(OverviewType.SystemInfo),
        )
    }
}

enum class ReplyStatus {
    Ok,
    Forbidden,
    Timeout,
    NetworkError,
    Error,
    HandshakeError,
    NotFound,
}

data class AuthResult(
    val status: ReplyStatus,
    val session: String? = null,
)

data class UbusCommand(
    val objectName: String,
    val method: String,
    val params: JSONObject = JSONObject(),
)

data class UbusResult(
    val status: ReplyStatus,
    val json: JSONObject? = null,
) {
    val resultArray: JSONArray? get() = json?.optJSONArray("result")
    val resultCode: Int? get() = resultArray?.optInt(0)
    val payload: Any? get() = resultArray?.opt(1)
}
