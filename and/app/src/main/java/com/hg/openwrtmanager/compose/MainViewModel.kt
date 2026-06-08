package com.hg.openwrtmanager.compose

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.hg.openwrtmanager.compose.data.SettingsRepository
import com.hg.openwrtmanager.compose.model.AuthResult
import com.hg.openwrtmanager.compose.model.Device
import com.hg.openwrtmanager.compose.model.Identity
import com.hg.openwrtmanager.compose.model.OverviewCard
import com.hg.openwrtmanager.compose.model.OverviewType
import com.hg.openwrtmanager.compose.model.ReplyStatus
import com.hg.openwrtmanager.compose.model.UbusCommand
import com.hg.openwrtmanager.compose.model.UbusResult
import com.hg.openwrtmanager.compose.model.statusOverviewTypes
import com.hg.openwrtmanager.compose.openwrt.OpenWrtClient
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import org.json.JSONTokener
import java.text.DateFormat
import java.util.Date

data class OverviewDisplay(
    val card: OverviewCard,
    val deviceName: String,
    val title: String,
    val status: ReplyStatus,
    val text: String,
    val configOptions: List<String> = emptyList(),
    val sections: List<OverviewSection> = emptyList(),
)

data class OverviewSection(
    val title: String,
    val rows: List<InfoRow>,
)

data class InfoRow(
    val label: String,
    val value: String,
    val key: String = label,
    val isList: Boolean = false,
)

data class ServiceItem(
    val name: String,
    val index: Int,
    val enabled: Boolean,
)

data class PasswallConfigSection(
    val name: String,
    val type: String,
    val rows: List<InfoRow>,
)

data class PasswallNode(
    val id: String,
    val remark: String,
    val protocol: String,
    val nodeType: String,
    val address: String,
    val port: String,
    val group: String,
    val activeTcp: Boolean = false,
    val activeUdp: Boolean = false,
    val testResult: String = "",
)

data class PasswallNodeDraft(
    val remarks: String,
    val address: String,
    val port: String,
    val username: String = "",
    val password: String = "",
    val group: String = "",
)

data class PasswallRuleList(
    val name: String,
    val content: String,
    val group: String = "",
    val path: String = "",
    val readOnly: Boolean = false,
)

data class PasswallSubscribeDraft(
    val remark: String,
    val url: String,
    val domainResolver: String = "",
    val domainResolverDns: String = "",
    val domainResolverDnsHttps: String = "",
    val domainStrategy: String = "",
    val allowInsecure: Boolean = false,
    val filterKeywordMode: String = "5",
    val filterDiscardList: String = "",
    val filterKeepList: String = "",
    val ssType: String = "global",
    val trojanType: String = "global",
    val vmessType: String = "global",
    val vlessType: String = "global",
    val hysteria2Type: String = "global",
    val hysteriaUpMbps: String = "100",
    val hysteriaDownMbps: String = "100",
    val bootUpdate: Boolean = false,
    val autoUpdate: Boolean = false,
    val weekUpdate: String = "7",
    val timeUpdate: String = "0",
    val intervalUpdate: String = "2",
    val accessMode: String = "",
    val userAgent: String = "passwall",
    val chainProxy: String = "",
    val preproxyNode: String = "",
    val toNode: String = "",
    val outboundIface: String = "",
)

data class PasswallStatusCheck(
    val key: String,
    val label: String,
    val value: String,
    val level: String,
)

data class PasswallComponent(
    val key: String,
    val name: String,
    val path: String,
    val version: String = "",
    val status: String = "",
)

data class PasswallPendingChange(
    val configName: String,
    val sectionName: String,
    val option: String,
    val value: String,
    val asList: Boolean = false,
)

data class SystemSettingsForm(
    val systemSection: String = "@system[0]",
    val ntpSection: String = "@timeserver[0]",
    val luciSection: String = "main",
    val values: Map<String, String> = emptyMap(),
    val timezoneOptions: List<Pair<String, String>> = emptyList(),
    val timezoneStrings: Map<String, String> = emptyMap(),
    val languageOptions: List<Pair<String, String>> = emptyList(),
    val themeOptions: List<Pair<String, String>> = emptyList(),
)

data class InterfaceItem(
    val name: String,
    val device: String,
    val protocol: String = "",
    val up: Boolean,
    val uptimeSeconds: Int,
    val address: String,
    val configured: Boolean = true,
    val dynamic: Boolean = false,
    val disabled: Boolean = false,
    val autoStart: Boolean = true,
    val rows: List<InfoRow> = emptyList(),
)

data class NetworkInterfaceDraft(
    val name: String,
    val protocol: String = "dhcp",
    val device: String = "",
    val ipaddr: String = "",
    val netmask: String = "",
    val gateway: String = "",
    val dns: String = "",
    val disabled: Boolean = false,
    val autoStart: Boolean = true,
)

data class NetworkDeviceItem(
    val sectionName: String = "",
    val name: String,
    val type: String = "",
    val up: Boolean = false,
    val carrier: Boolean = false,
    val configured: Boolean = false,
    val runtimeOnly: Boolean = false,
    val macaddr: String = "",
    val mtu: String = "",
    val txQueueLen: String = "",
    val ports: String = "",
    val rows: List<InfoRow> = emptyList(),
)

data class NetworkDeviceDraft(
    val sectionName: String = "",
    val name: String = "",
    val type: String = "ethernet",
    val macaddr: String = "",
    val mtu: String = "",
    val txQueueLen: String = "",
    val ports: String = "",
)

data class NetworkGlobalOptions(
    val sectionName: String = "globals",
    val ulaPrefix: String = "",
    val dhcpDefaultDuid: String = "",
    val multipath: Boolean = false,
    val tcpL3mdev: Boolean = false,
    val udpL3mdev: Boolean = false,
    val packetSteering: String = "1",
    val steeringFlows: String = "",
    val rows: List<InfoRow> = emptyList(),
)

data class WifiClientItem(
    val interfaceName: String,
    val mac: String,
    val hostname: String,
    val ipAddress: String,
    val signal: Int,
    val connectedSeconds: Int,
)

private data class TrafficSample(
    val rxBytes: Long,
    val txBytes: Long,
    val timestampMs: Long,
)

private data class SoftwarePackage(
    val name: String,
    val version: String = "",
    val description: String = "",
    val size: Long = 0L,
    val installedSize: Long = 0L,
    val installed: Boolean = false,
)

private data class PasswallConnectTarget(
    val key: String,
    val label: String,
    val url: String,
)

private data class SystemSettingsData(
    val info: JSONObject?,
    val unixtime: Any?,
    val timezones: JSONObject?,
    val ntpService: JSONObject?,
    val systemConfig: JSONObject?,
    val luciConfig: JSONObject?,
)

data class AppUiState(
    val identities: List<Identity> = emptyList(),
    val devices: List<Device> = emptyList(),
    val overviewCards: List<OverviewCard> = emptyList(),
    val overviews: Map<String, OverviewDisplay> = emptyMap(),
    val selectedSection: Section = Section.Overview,
    val loading: Boolean = false,
    val autoRefresh: Boolean = false,
    val autoRefreshSeconds: Int = 10,
    val selectedTag: String? = null,
    val darkTheme: Boolean = false,
    val overviewConfig: Map<String, Set<String>> = emptyMap(),
    val detailTitle: String = "",
    val detailText: String = "",
    val servicesDevice: Device? = null,
    val services: List<ServiceItem> = emptyList(),
    val passwallDeviceGuid: String = "",
    val passwallServices: List<ServiceItem> = emptyList(),
    val passwallRuntimeRows: List<InfoRow> = emptyList(),
    val passwallStatusChecks: List<PasswallStatusCheck> = emptyList(),
    val passwallCurrentNodeRows: List<InfoRow> = emptyList(),
    val passwallNodes: List<PasswallNode> = emptyList(),
    val passwallConfigSections: List<PasswallConfigSection> = emptyList(),
    val passwallServerConfigSections: List<PasswallConfigSection> = emptyList(),
    val passwallRuleLists: List<PasswallRuleList> = emptyList(),
    val passwallComponents: List<PasswallComponent> = emptyList(),
    val passwallConfigName: String = "",
    val passwallServerLog: String = "",
    val passwallServerUserStatuses: Map<String, Boolean> = emptyMap(),
    val passwallSummaryRows: List<InfoRow> = emptyList(),
    val passwallLog: String = "",
    val passwallStatus: String = "",
    val passwallPendingChanges: Map<String, PasswallPendingChange> = emptyMap(),
    val passwallApplying: Boolean = false,
    val systemSettings: Map<String, SystemSettingsForm> = emptyMap(),
    val interfacesDevice: Device? = null,
    val interfaces: List<InterfaceItem> = emptyList(),
    val networkDevices: List<NetworkDeviceItem> = emptyList(),
    val networkGlobalOptions: NetworkGlobalOptions? = null,
    val dhcpDnsDevice: Device? = null,
    val dhcpDnsSections: List<OverviewSection> = emptyList(),
    val wifiClientsDevice: Device? = null,
    val wifiClients: List<WifiClientItem> = emptyList(),
    val onboardingVisible: Boolean = false,
    val message: String = "",
)

enum class Section(val title: String) {
    Overview("Overview"),
    System("System"),
    Passwall("PassWall"),
    Settings("Settings"),
}

class MainViewModel(private val repository: SettingsRepository) : ViewModel() {
    private val _state = MutableStateFlow(loadState())
    val state: StateFlow<AppUiState> = _state.asStateFlow()
    private var autoRefreshJob: Job? = null
    private val trafficHistory = mutableMapOf<String, TrafficSample>()
    private val dhcpCache = mutableMapOf<String, Pair<String, String>>()

    init {
        configureAutoRefresh()
    }

    fun selectSection(section: Section) = _state.update { it.copy(selectedSection = section) }

    fun dismissOnboarding() {
        repository.onboardingSeen = true
        _state.update { it.copy(onboardingVisible = false) }
    }

    fun selectTag(tag: String?) {
        repository.selectedTag = tag
        _state.update { it.copy(selectedTag = tag) }
        refreshOverview()
    }

    fun saveIdentity(identity: Identity) {
        val updated = state.value.identities.upsert(identity) { it.guid == identity.guid }
        repository.identities = updated
        _state.update { it.copy(identities = updated, message = s(R.string.msg_identity_saved)) }
    }

    fun deleteIdentity(identity: Identity) {
        val updated = state.value.identities.filterNot { it.guid == identity.guid }
        repository.identities = updated
        _state.update { it.copy(identities = updated, message = s(R.string.msg_identity_deleted)) }
    }

    fun saveDevice(device: Device) {
        val updated = state.value.devices.upsert(device) { it.guid == device.guid }
        repository.devices = updated
        _state.update { it.copy(devices = updated, message = s(R.string.msg_device_saved)) }
    }

    fun deleteDevice(device: Device) {
        val devices = state.value.devices.filterNot { it.guid == device.guid }
        val cards = state.value.overviewCards.filterNot { it.deviceGuid == device.guid }
        repository.devices = devices
        repository.overviewCards = cards
        _state.update { it.copy(devices = devices, overviewCards = cards, message = s(R.string.msg_device_deleted)) }
    }

    fun addOverview(deviceGuid: String, type: OverviewType) {
        val cards = state.value.overviewCards + OverviewCard(deviceGuid = deviceGuid, type = type)
        repository.overviewCards = cards
        _state.update { it.copy(overviewCards = cards) }
        refreshOverview()
    }

    fun deleteOverview(card: OverviewCard) {
        val cards = state.value.overviewCards.filterNot { it.guid == card.guid }
        val config = state.value.overviewConfig - card.guid
        repository.overviewCards = cards
        repository.overviewConfig = config
        _state.update { it.copy(overviewCards = cards, overviewConfig = config, overviews = it.overviews - card.guid) }
    }

    fun setOverviewConfig(card: OverviewCard, selectedOptions: Set<String>) {
        val config = state.value.overviewConfig + (card.guid to selectedOptions)
        repository.overviewConfig = config
        _state.update { it.copy(overviewConfig = config) }
        refreshOverview()
    }

    fun setAutoRefresh(enabled: Boolean, seconds: Int = state.value.autoRefreshSeconds) {
        repository.autoRefresh = enabled
        repository.autoRefreshSeconds = seconds
        _state.update { it.copy(autoRefresh = enabled, autoRefreshSeconds = seconds) }
        configureAutoRefresh()
    }

    fun setDarkTheme(enabled: Boolean) {
        repository.darkTheme = enabled
        _state.update { it.copy(darkTheme = enabled) }
    }

    fun refreshOverview() {
        val snapshot = state.value
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val displays = mutableMapOf<String, OverviewDisplay>()
            val visibleCards = defaultOverviewCards(snapshot.devices, snapshot.selectedTag)
            visibleCards.groupBy { it.deviceGuid }.forEach { (deviceGuid, cards) ->
                val device = snapshot.devices.firstOrNull { it.guid == deviceGuid } ?: return@forEach
                val identity = snapshot.identities.firstOrNull { it.guid == device.identityGuid }
                val client = clientFor(device, identity)
                val auth = client.authenticate()
                if (auth.status != ReplyStatus.Ok || auth.session == null) {
                    cards.forEach { card ->
                        displays[card.guid] = OverviewDisplay(
                            card = card,
                            deviceName = device.name,
                            title = overviewName(card.type),
                            status = auth.status,
                            text = auth.status.displayError(),
                        )
                    }
                    return@forEach
                }

                cards.forEach { card ->
                    val results = client.callUbus(auth.session, commandsFor(card.type, device), timeoutSeconds = 15)
                    val rrdns = if (card.type == OverviewType.ActiveConnections) {
                        val ips = extractConnectionIps(results.firstOrNull()?.payload)
                        if (ips.isNotEmpty()) {
                            client.callUbus(
                                auth.session,
                                listOf(UbusCommand("network.rrdns", "lookup", JSONObject().put("addrs", JSONArray(ips)))),
                                timeoutSeconds = 15,
                            ).firstOrNull()?.payload as? JSONObject
                        } else {
                            null
                        }
                    } else {
                        null
                    }
                    val formatted = formatOverview(card.type, results, device, card, rrdns)
                    displays[card.guid] = OverviewDisplay(
                        card = card,
                        deviceName = device.name,
                        title = overviewName(card.type),
                        status = results.firstOrNull()?.status ?: ReplyStatus.Error,
                        text = formatted.first,
                        configOptions = formatted.second,
                        sections = formatted.third,
                    )
                }
            }
            _state.update { it.copy(loading = false, overviews = displays) }
        }
    }

    private fun defaultOverviewCards(devices: List<Device>, selectedTag: String?): List<OverviewCard> =
        devices
            .filter { selectedTag == null || it.tag == selectedTag }
            .flatMap { device ->
                statusOverviewTypes().map { type ->
                    OverviewCard(
                        guid = defaultOverviewCardGuid(device.guid, type),
                        deviceGuid = device.guid,
                        type = type,
                    )
                }
            }

    private fun defaultOverviewCardGuid(deviceGuid: String, type: OverviewType): String = "$deviceGuid:${type.name}"

    fun testDevice(device: Device) = runDeviceTask(device, s(R.string.title_connection_test)) { client, auth ->
        if (auth.status == ReplyStatus.Ok) s(R.string.msg_authentication_succeeded)
        else auth.status.displayError()
    }

    fun updateWifiDevices(device: Device) = runDeviceTask(device, s(R.string.title_update_wifi_interfaces)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val result = client.callUbus(auth.session, listOf(UbusCommand("luci-rpc", "getNetworkDevices")), 8).firstOrNull()
        val payload = result?.payload as? JSONObject ?: return@runDeviceTask s(R.string.msg_no_network_device_data)
        val wifi = payload.keys().asSequence()
            .filter { payload.optJSONObject(it)?.optBoolean("wireless") == true }
            .toList()
        val updated = device.copy(wifiDevices = wifi)
        val devices = state.value.devices.upsert(updated) { it.guid == updated.guid }
        repository.devices = devices
        _state.update { it.copy(devices = devices) }
        if (wifi.isEmpty()) s(R.string.msg_no_wifi_interfaces_short) else s(R.string.msg_saved_wifi_interfaces, wifi.joinToString())
    }

    fun loadBoardInfo(device: Device) = runDeviceTask(device, s(R.string.title_device_info)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val results = client.callUbus(auth.session, listOf(UbusCommand("system", "board")), 8)
        prettyPayload(results.firstOrNull()?.payload)
    }

    fun loadSystemSettings(device: Device) = runDeviceTask(device, s(R.string.system_page_system)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        formatSystemSettings(fetchSystemSettingsData(client, auth.session))
    }

    fun loadSystemGeneralSettings(device: Device) = runDeviceTask(device, s(R.string.system_general_settings)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        formatSystemGeneralSettings(fetchSystemSettingsData(client, auth.session))
    }

    fun loadSystemLoggingSettings(device: Device) = runDeviceTask(device, s(R.string.system_logging_settings)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        formatSystemLoggingSettings(fetchSystemSettingsData(client, auth.session))
    }

    fun loadSystemTimeSettings(device: Device) = runDeviceTask(device, s(R.string.system_time_sync_settings)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        formatSystemTimeSettings(fetchSystemSettingsData(client, auth.session))
    }

    fun loadSystemLanguageSettings(device: Device) = runDeviceTask(device, s(R.string.system_language_style_settings)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        formatSystemLanguageSettings(fetchSystemSettingsData(client, auth.session))
    }

    fun loadSystemSystemRaw(device: Device) = runDeviceTask(device, "UCI") { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val results = client.callUbus(
            auth.session,
            listOf(
                UbusCommand("uci", "get", JSONObject().put("config", "system")),
                UbusCommand("uci", "get", JSONObject().put("config", "luci")),
            ),
            8,
        )
        buildString {
            appendLine("[system]")
            appendLine(formatUciConfig("system", results.getOrNull(0)?.payload as? JSONObject))
            appendLine()
            appendLine("[luci]")
            appendLine(formatUciConfig("luci", results.getOrNull(1)?.payload as? JSONObject))
        }.trim()
    }

    fun syncSystemLocalTime(device: Device) = runDeviceTask(device, s(R.string.system_action_sync_browser_time)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val result = client.callUbus(
            auth.session,
            listOf(UbusCommand("luci", "setLocaltime", JSONObject().put("localtime", System.currentTimeMillis() / 1000L))),
            8,
        ).firstOrNull()
        if (result?.resultCode == 0) s(R.string.msg_service_action_accepted, "luci", "setLocaltime") else s(R.string.msg_service_action_failed, "luci", "setLocaltime", result?.json ?: "")
    }

    fun restartSystemNtp(device: Device) = runDeviceTask(device, s(R.string.system_action_sync_ntp)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val result = callInitAction(client, auth.session, "sysntpd", "restart")
        if (result?.resultCode == 0) s(R.string.msg_service_action_accepted, "sysntpd", localizedAction("restart")) else s(R.string.msg_service_action_failed, "sysntpd", localizedAction("restart"), result?.json ?: "")
    }

    fun refreshSystemSettings(device: Device) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, message = auth.status.displayError()) }
                return@launch
            }
            val form = systemSettingsForm(fetchSystemSettingsData(client, auth.session))
            _state.update { it.copy(loading = false, systemSettings = it.systemSettings + (device.guid to form)) }
        }
    }

    fun setSystemOption(
        device: Device,
        configName: String,
        sectionName: String,
        option: String,
        value: String,
        asList: Boolean = false,
    ) {
        setSystemOptions(
            device = device,
            configName = configName,
            sectionName = sectionName,
            values = mapOf(option to value),
            listOptions = if (asList) setOf(option) else emptySet(),
        )
    }

    fun setSystemOptions(
        device: Device,
        configName: String,
        sectionName: String,
        values: Map<String, String>,
        listOptions: Set<String> = emptySet(),
    ) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val jsonValues = JSONObject()
                values.forEach { (key, raw) ->
                    val value: Any = if (key in listOptions) {
                        JSONArray(raw.lineSequence().map { it.trim() }.filter { it.isNotBlank() }.toList())
                    } else {
                        raw
                    }
                    jsonValues.put(key, value)
                }
                val results = client.callUbus(
                    auth.session,
                    listOf(
                        UbusCommand(
                            "uci",
                            "set",
                            JSONObject()
                                .put("config", configName)
                                .put("section", sectionName)
                                .put("values", jsonValues),
                        ),
                        UbusCommand("uci", "commit", JSONObject().put("config", configName)),
                    ),
                    10,
                )
                if (results.any { it.resultCode != 0 }) {
                    s(R.string.msg_service_action_failed, configName, s(R.string.action_save), results.joinToString { it.json.toString() })
                } else {
                    s(R.string.msg_system_option_set, values.keys.joinToString(), values.values.joinToString())
                }
            }
            if (auth.session != null) {
                val form = systemSettingsForm(fetchSystemSettingsData(client, auth.session))
                _state.update { it.copy(loading = false, message = message, systemSettings = it.systemSettings + (device.guid to form)) }
            } else {
                _state.update { it.copy(loading = false, message = message) }
            }
        }
    }

    fun setSystemTimezone(device: Device, zone: String) {
        val form = state.value.systemSettings[device.guid]
        val tz = form?.timezoneStrings?.get(zone).orEmpty().ifBlank { if (zone == "UTC") "UTC" else "" }
        val section = form?.systemSection ?: "@system[0]"
        setSystemOptions(device, "system", section, mapOf("zonename" to zone, "timezone" to tz))
    }

    fun setSystemNtpEnabled(device: Device, enabled: Boolean) {
        val form = state.value.systemSettings[device.guid]
        val section = form?.ntpSection ?: "@timeserver[0]"
        setSystemOptions(device, "system", section, mapOf("enabled" to if (enabled) "1" else "0"))
        if (enabled) {
            viewModelScope.launch {
                val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
                val client = clientFor(device, identity)
                val auth = client.authenticate()
                if (auth.session != null) callInitAction(client, auth.session, "sysntpd", "enable")
            }
        }
    }

    fun loadSystemLog(device: Device) = runDeviceTask(device, s(R.string.action_system_log)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val results = client.callUbus(auth.session, systemLogCommands(lines = 1000), 10)
        formatSystemLog(results).first
    }

    fun loadKernelLog(device: Device) = runDeviceTask(device, s(R.string.action_kernel_log)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val results = client.callUbus(auth.session, listOf(fileExecCommand("/bin/dmesg", "-r")), 10)
        formatExecText(results, stripKernelPriority = false).first
    }

    fun reboot(device: Device) = runDeviceTask(device, s(R.string.action_reboot)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val command = UbusCommand(
            "file",
            "exec",
            JSONObject().put("command", "/sbin/reboot").put("params", JSONObject.NULL).put("env", JSONObject.NULL),
        )
        val result = client.callUbus(auth.session, listOf(command), 8).firstOrNull()
        if (result?.resultCode == 0) s(R.string.msg_reboot_accepted) else s(R.string.msg_reboot_failed, result?.json ?: "")
    }

    fun loadAvailableSoftware(device: Device, query: String = "") = runDeviceTask(device, s(R.string.software_available)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val raw = runPackageManagerText(client, auth.session, "list-available")
        val packages = parsePackageList(raw)
        formatSoftwarePackagesOrRaw(
            raw = raw,
            packages = packages.values,
            query = query,
            title = s(R.string.software_available),
            emptyText = s(R.string.software_no_available),
            client = client,
            session = auth.session,
        )
    }

    fun loadInstalledSoftware(device: Device, query: String = "") = runDeviceTask(device, s(R.string.software_installed)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val raw = runPackageManagerText(client, auth.session, "list-installed")
        val packages = parsePackageList(raw, defaultInstalled = true)
        formatSoftwarePackagesOrRaw(
            raw = raw,
            packages = packages.values,
            query = query,
            title = s(R.string.software_installed),
            emptyText = s(R.string.software_no_installed),
            client = client,
            session = auth.session,
        )
    }

    fun loadSoftwareUpdates(device: Device, query: String = "") = runDeviceTask(device, s(R.string.software_updates)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        formatSoftwareUpdates(client, auth.session, query)
    }

    fun checkSoftwareUpdates(device: Device, query: String = "") = runDeviceTask(device, s(R.string.software_check_updates)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val updateResult = formatPackageManagerResult(runPackageManagerExec(client, auth.session, "update"))
        val updates = formatSoftwareUpdates(client, auth.session, query)
        buildString {
            appendLine(s(R.string.software_update_lists))
            appendLine(updateResult)
            appendLine()
            appendLine(updates)
        }.trim()
    }

    fun updateSoftwareLists(device: Device) = runDeviceTask(device, s(R.string.software_update_lists)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        formatPackageManagerResult(runPackageManagerExec(client, auth.session, "update"))
    }

    fun installSoftwarePackage(device: Device, packageNameOrUrl: String) = runDeviceTask(device, s(R.string.software_install_package)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val target = packageNameOrUrl.trim()
        if (target.isBlank()) return@runDeviceTask s(R.string.software_enter_package)
        formatPackageManagerResult(runPackageManagerExec(client, auth.session, "install", target))
    }

    fun upgradeSoftwarePackage(device: Device, packageName: String) = runDeviceTask(device, s(R.string.software_upgrade_package)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val target = packageName.trim()
        if (target.isBlank()) return@runDeviceTask s(R.string.software_enter_package)
        formatPackageManagerResult(runPackageManagerExec(client, auth.session, "upgrade", target))
    }

    fun removeSoftwarePackage(device: Device, packageName: String) = runDeviceTask(device, s(R.string.software_remove_package)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val target = packageName.trim()
        if (target.isBlank()) return@runDeviceTask s(R.string.software_enter_package)
        formatPackageManagerResult(runPackageManagerExec(client, auth.session, "remove", target))
    }

    fun forceReinstallSoftwarePackage(device: Device, packageName: String) = runDeviceTask(device, s(R.string.software_force_reinstall_package)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val target = packageName.trim()
        if (target.isBlank()) return@runDeviceTask s(R.string.software_enter_package)
        val quoted = shellQuote(target)
        formatPackageManagerResult(
            runShellExec(
                client,
                auth.session,
                "APK=${'$'}(command -v apk 2>/dev/null); OPKG=${'$'}(command -v opkg 2>/dev/null); if [ -n \"${'$'}APK\" ]; then \"${'$'}APK\" fix $quoted; elif [ -n \"${'$'}OPKG\" ]; then \"${'$'}OPKG\" install --force-reinstall $quoted; else echo 'No apk/opkg command found'; exit 127; fi",
            ),
        )
    }

    fun loadPackageManagerConfig(device: Device) = runDeviceTask(device, s(R.string.software_configure_package_manager)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        client.executeCgiExec(
            auth.session,
            "if [ -x /usr/bin/apk ]; then for f in /etc/apk/repositories /etc/apk/repositories.d/distfeeds.list /etc/apk/repositories.d/customfeeds.list; do [ -f \"${'$'}f\" ] || continue; echo \"--- ${'$'}f\"; /bin/cat \"${'$'}f\"; done; else for f in /etc/opkg.conf /etc/opkg/*.conf; do [ -f \"${'$'}f\" ] || continue; echo \"--- ${'$'}f\"; /bin/cat \"${'$'}f\"; done; fi 2>&1",
        ).ifBlank { s(R.string.msg_no_data) }
    }

    fun loadLocalStartup(device: Device) = runDeviceTask(device, s(R.string.system_page_local_startup)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        readOpenWrtFile(client, auth.session, "/etc/rc.local")
            .ifBlank { s(R.string.msg_no_data) }
    }

    fun loadScheduledTasks(device: Device) = runDeviceTask(device, s(R.string.system_page_scheduled_tasks)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        readOpenWrtFile(client, auth.session, "/etc/crontabs/root")
            .ifBlank { s(R.string.msg_no_data) }
    }

    fun reloadCron(device: Device) = runDeviceTask(device, s(R.string.system_page_scheduled_tasks)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val result = client.callUbus(
            auth.session,
            listOf(UbusCommand("rc", "init", JSONObject().put("name", "cron").put("action", "reload"))),
            8,
        ).firstOrNull()
        if (result?.resultCode == 0) s(R.string.msg_service_action_accepted, "cron", "reload") else s(R.string.msg_service_action_failed, "cron", "reload", result?.json ?: "")
    }

    fun loadMountPoints(device: Device) = runDeviceTask(device, s(R.string.system_page_mount_points)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val results = client.callUbus(
            auth.session,
            listOf(
                UbusCommand("luci", "getBlockDevices"),
                UbusCommand("luci", "getMountPoints"),
                UbusCommand("uci", "get", JSONObject().put("config", "fstab")),
            ),
            8,
        )
        formatMountPoints(
            blockDevices = results.getOrNull(0)?.payload as? JSONObject,
            mountPoints = arrayFromPayload(results.getOrNull(1)?.payload),
            fstab = results.getOrNull(2)?.payload as? JSONObject,
            blockInfo = runShellText(client, auth.session, "/sbin/block info 2>&1"),
            filesystems = runShellText(client, auth.session, "/bin/cat /proc/filesystems /etc/filesystems 2>/dev/null"),
            df = runShellText(client, auth.session, "/bin/df -h / /overlay /tmp 2>&1"),
        )
    }

    fun detectMountConfiguration(device: Device) = runDeviceTask(device, s(R.string.system_page_mount_points)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val result = client.callUbus(
            auth.session,
            listOf(UbusCommand("luci", "setBlockDetect")),
            20,
        ).firstOrNull()
        if (result?.resultCode == 0) s(R.string.msg_service_action_accepted, "block", "detect") else s(R.string.msg_service_action_failed, "block", "detect", result?.json ?: "")
    }

    fun mountConfiguredFilesystems(device: Device) = runDeviceTask(device, s(R.string.system_page_mount_points)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val result = client.callUbus(
            auth.session,
            listOf(fileExecCommand("/sbin/block", "mount")),
            20,
        ).firstOrNull()
        val payload = result?.payload as? JSONObject
        val code = payload?.optInt("code", 0) ?: result?.resultCode
        if (code == 0) s(R.string.msg_service_action_accepted, "block", "mount") else s(R.string.msg_service_action_failed, "block", "mount", payload?.optString("stderr").orEmpty().ifBlank { result?.json ?: "" })
    }

    fun loadBackupFileList(device: Device) = runDeviceTask(device, s(R.string.system_page_backup_flash)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val board = client.callUbus(auth.session, listOf(UbusCommand("system", "board")), 8).firstOrNull()?.payload as? JSONObject
        val rootInfo = runShellText(
            client,
            auth.session,
            "echo '[mounts]'; /bin/grep -E 'rootfs_data|overlayfs:/overlay' /proc/mounts 2>/dev/null; echo '[mtd]'; /bin/cat /proc/mtd 2>/dev/null; echo '[partitions]'; /bin/cat /proc/partitions 2>/dev/null",
        )
        buildString {
            appendLine("[device]")
            appendLine(formatDeviceRelease(board))
            appendLine()
            appendLine("[backup file list]")
            appendLine(runShellText(client, auth.session, "/sbin/sysupgrade --list-backup 2>&1").ifBlank { s(R.string.msg_no_data) })
            appendLine()
            appendLine("[flash support]")
            appendLine(rootInfo.ifBlank { s(R.string.msg_no_data) })
            appendLine()
            appendLine("[storage]")
            appendLine(runShellText(client, auth.session, "/bin/df -h / /overlay /tmp 2>&1").ifBlank { s(R.string.msg_no_data) })
        }.trim()
    }

    fun loadRouterPasswordStatus(device: Device) = runDeviceTask(device, s(R.string.system_page_router_password)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        client.executeCgiExec(auth.session, "/bin/grep '^root:' /etc/shadow 2>/dev/null | /bin/cut -d: -f2")
            .trim()
            .let { hash ->
                when {
                    hash.isBlank() -> s(R.string.msg_no_data)
                    hash == "!" || hash == "*" || hash.startsWith("!") -> s(R.string.system_password_disabled)
                    hash.length < 10 -> s(R.string.system_password_unset)
                    else -> s(R.string.system_password_set)
                }
            }
    }

    fun loadSshAccess(device: Device) = runDeviceTask(device, s(R.string.system_page_ssh_access)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val payload = client.callUbus(
            auth.session,
            listOf(UbusCommand("uci", "get", JSONObject().put("config", "dropbear"))),
            8,
        ).firstOrNull()?.payload as? JSONObject
        formatUciConfig("dropbear", payload)
    }

    fun loadSshKeys(device: Device) = runDeviceTask(device, s(R.string.system_page_ssh_keys)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        client.executeCgiExec(auth.session, "/bin/cat /etc/dropbear/authorized_keys 2>&1")
            .ifBlank { s(R.string.msg_no_data) }
    }

    fun loadHttpAccess(device: Device) = runDeviceTask(device, s(R.string.system_page_http_access)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val payload = client.callUbus(
            auth.session,
            listOf(UbusCommand("uci", "get", JSONObject().put("config", "uhttpd"))),
            8,
        ).firstOrNull()?.payload as? JSONObject
        formatUciConfig("uhttpd", payload)
    }

    fun loadRepoKeys(device: Device) = runDeviceTask(device, s(R.string.system_page_repo_keys)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        client.executeCgiExec(
            auth.session,
            "for d in /etc/apk/keys /etc/opkg/keys; do [ -d \"${'$'}d\" ] || continue; echo \"[${'$'}d]\"; for f in \"${'$'}d\"/*; do [ -f \"${'$'}f\" ] || continue; echo \"--- ${'$'}(basename \"${'$'}f\")\"; /bin/cat \"${'$'}f\"; done; done 2>&1",
        ).ifBlank { s(R.string.msg_no_data) }
    }

    fun loadLedConfiguration(device: Device) = runDeviceTask(device, s(R.string.system_page_leds)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val results = client.callUbus(
            auth.session,
            listOf(
                UbusCommand("luci", "getLEDs"),
                UbusCommand("uci", "get", JSONObject().put("config", "system")),
            ),
            8,
        )
        formatLeds(
            available = results.getOrNull(0)?.payload as? JSONObject,
            systemConfig = results.getOrNull(1)?.payload as? JSONObject,
        )
    }

    fun loadDhcpDnsConfig(device: Device) = runDeviceTask(device, s(R.string.nav_dhcp_dns)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val payload = client.callUbus(
            auth.session,
            listOf(UbusCommand("uci", "get", JSONObject().put("config", "dhcp"))),
            8,
        ).firstOrNull()?.payload
        prettyPayload(payload)
    }

    fun loadHostnamesConfig(device: Device) = runDeviceTask(device, s(R.string.nav_hostnames)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val hints = client.callUbus(auth.session, listOf(UbusCommand("luci-rpc", "getHostHints")), 8).firstOrNull()?.payload
        prettyPayload(hints)
    }

    fun loadStaticRoutesConfig(device: Device) = runDeviceTask(device, s(R.string.nav_static_routes)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val payload = client.callUbus(
            auth.session,
            listOf(UbusCommand("uci", "get", JSONObject().put("config", "network"))),
            8,
        ).firstOrNull()?.payload
        prettyPayload(payload)
    }

    fun loadFirewallConfig(device: Device) = runDeviceTask(device, s(R.string.nav_firewall)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        val payload = client.callUbus(
            auth.session,
            listOf(UbusCommand("uci", "get", JSONObject().put("config", "firewall"))),
            8,
        ).firstOrNull()?.payload
        prettyPayload(payload)
    }

    fun runNetworkDiagnostics(device: Device) = runDeviceTask(device, s(R.string.nav_diagnostics)) { client, auth ->
        if (auth.session == null) return@runDeviceTask auth.status.displayError()
        client.executeCgiExec(
            auth.session,
            "/bin/ping -c 4 openwrt.org; /usr/bin/nslookup openwrt.org 2>&1; /usr/bin/traceroute openwrt.org 2>&1",
        ).ifBlank { s(R.string.msg_no_data) }
    }

    fun openServices(device: Device) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, servicesDevice = device, services = emptyList()) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, detailTitle = s(R.string.action_services), detailText = auth.status.displayError()) }
                return@launch
            }
            val services = loadServiceItems(client, auth.session)
            _state.update { it.copy(loading = false, services = services) }
        }
    }

    fun closeServices() = _state.update { it.copy(servicesDevice = null, services = emptyList()) }

    fun setServiceAction(device: Device, serviceName: String, action: String) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = callInitAction(client, auth.session, serviceName, action)
                if (result?.resultCode == 0) s(R.string.msg_service_action_accepted, serviceName, localizedAction(action)) else s(R.string.msg_service_action_failed, serviceName, localizedAction(action), result?.json ?: "")
            }
            val services = if (auth.session == null) state.value.services else loadServiceItems(client, auth.session)
            _state.update { it.copy(loading = false, services = services, message = message) }
        }
    }

    fun signalProcess(deviceGuid: String, pid: String, signal: Int) {
        val targetPid = pid.trim().toIntOrNull()
        val device = state.value.devices.firstOrNull { it.guid == deviceGuid }
        if (targetPid == null || device == null) {
            _state.update { it.copy(message = s(R.string.msg_process_signal_failed, pid, "invalid target")) }
            return
        }
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = client.callUbus(
                    auth.session,
                    listOf(fileExecCommand("/bin/kill", "-$signal", targetPid.toString())),
                    8,
                ).firstOrNull()
                val payload = result?.payload as? JSONObject
                val code = payload?.optInt("code", 0) ?: if (result?.status == ReplyStatus.Ok) 0 else -1
                if (code == 0) {
                    s(R.string.msg_process_signal_sent, signalName(signal), targetPid)
                } else {
                    val error = payload?.optString("stderr").orEmpty().ifBlank { result?.status?.displayError().orEmpty() }
                    s(R.string.msg_process_signal_failed, targetPid, error.ifBlank { "exit $code" })
                }
            }
            _state.update { it.copy(loading = false, message = message) }
            refreshOverview()
        }
    }

    fun refreshPasswall(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) {
            _state.update { it.copy(passwallServices = emptyList(), passwallRuntimeRows = emptyList(), passwallStatusChecks = emptyList(), passwallCurrentNodeRows = emptyList(), passwallNodes = emptyList(), passwallConfigSections = emptyList(), passwallServerConfigSections = emptyList(), passwallRuleLists = emptyList(), passwallComponents = emptyList(), passwallConfigName = "", passwallServerLog = "", passwallServerUserStatuses = emptyMap(), passwallSummaryRows = emptyList(), passwallLog = "", passwallStatus = s(R.string.create_device_first)) }
            return
        }
        viewModelScope.launch {
            _state.update { it.copy(loading = true, passwallDeviceGuid = guid, passwallStatus = "", passwallServices = emptyList(), passwallRuntimeRows = emptyList(), passwallStatusChecks = emptyList(), passwallCurrentNodeRows = emptyList(), passwallNodes = emptyList(), passwallConfigSections = emptyList(), passwallServerConfigSections = emptyList(), passwallRuleLists = emptyList(), passwallComponents = emptyList(), passwallConfigName = "", passwallServerLog = "", passwallServerUserStatuses = emptyMap(), passwallSummaryRows = emptyList(), passwallLog = "") }
            val device = state.value.devices.firstOrNull { it.guid == guid }
            if (device == null) {
                _state.update { it.copy(loading = false, passwallServices = emptyList(), passwallRuntimeRows = emptyList(), passwallStatusChecks = emptyList(), passwallCurrentNodeRows = emptyList(), passwallNodes = emptyList(), passwallConfigSections = emptyList(), passwallServerConfigSections = emptyList(), passwallRuleLists = emptyList(), passwallComponents = emptyList(), passwallConfigName = "", passwallServerLog = "", passwallServerUserStatuses = emptyMap(), passwallSummaryRows = emptyList(), passwallLog = "", passwallStatus = s(R.string.create_device_first)) }
                return@launch
            }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, passwallServices = emptyList(), passwallRuntimeRows = emptyList(), passwallStatusChecks = emptyList(), passwallCurrentNodeRows = emptyList(), passwallNodes = emptyList(), passwallConfigSections = emptyList(), passwallServerConfigSections = emptyList(), passwallRuleLists = emptyList(), passwallComponents = emptyList(), passwallConfigName = "", passwallServerLog = "", passwallServerUserStatuses = emptyMap(), passwallSummaryRows = emptyList(), passwallLog = "", passwallStatus = auth.status.displayError()) }
                return@launch
            }
            val services = loadServiceItems(client, auth.session).filter { it.name.contains("passwall", ignoreCase = true) }
            val configName = activePasswallConfigName(services)
            val luciBase = "admin/services/$configName"
            val indexStatusPayload = loadPasswallIndexStatus(client, auth.session, configName)
            val runtimeRows = passwallRuntimeRows(indexStatusPayload)
            val statusChecks = passwallRuntimeStatusChecks(indexStatusPayload) + passwallConnectPlaceholderChecks()
            val currentNodePayload = client.getLuciJson(auth.session, "$luciBase/get_now_use_node") as? JSONObject
            val nodePayload = client.getLuciJson(auth.session, "$luciBase/get_node")
            val log = loadPasswallLog(client, auth.session, configName)
            val configPayload = client.callUbus(
                auth.session,
                listOf(UbusCommand("uci", "get", JSONObject().put("config", configName))),
                8,
            ).firstOrNull()?.takeIf { it.status == ReplyStatus.Ok && it.resultCode == 0 }?.payload as? JSONObject
            val serverConfigPayload = client.callUbus(
                auth.session,
                listOf(UbusCommand("uci", "get", JSONObject().put("config", "passwall_server"))),
                8,
            ).firstOrNull()?.takeIf { it.status == ReplyStatus.Ok && it.resultCode == 0 }?.payload as? JSONObject
            val configSections = passwallConfigSectionsFromPayload(configPayload)
            val serverConfigSections = passwallConfigSectionsFromPayload(serverConfigPayload)
            val nodes = passwallNodesFromPayload(nodePayload, currentNodePayload)
                .ifEmpty { passwallNodesFromConfigPayload(configPayload, currentNodePayload) }
            val currentNodeRows = passwallCurrentNodeRows(currentNodePayload, nodes)
            val ruleLists = loadPasswallRuleLists(client, auth.session)
            val components = loadPasswallComponentVersions(
                client,
                auth.session,
                passwallComponentsFromSections(configSections),
            )
            val serverLog = loadPasswallServerLog(client, auth.session)
            val serverUserStatuses = loadPasswallServerUserStatuses(client, auth.session, serverConfigSections)
            val summaryRows = passwallSummaryRows(services, configSections)
            _state.update {
                it.copy(
                    loading = false,
                    passwallServices = services,
                    passwallRuntimeRows = runtimeRows,
                    passwallStatusChecks = statusChecks,
                    passwallCurrentNodeRows = currentNodeRows,
                    passwallNodes = nodes,
                    passwallConfigSections = configSections,
                    passwallServerConfigSections = serverConfigSections,
                    passwallRuleLists = ruleLists,
                    passwallComponents = components,
                    passwallConfigName = configName,
                    passwallServerLog = serverLog,
                    passwallServerUserStatuses = serverUserStatuses,
                    passwallSummaryRows = summaryRows,
                    passwallLog = log,
                    passwallStatus = when {
                        services.isEmpty() && configSections.isEmpty() && nodes.isEmpty() -> s(R.string.no_passwall_service_data)
                        configSections.isEmpty() && nodes.isEmpty() -> s(R.string.no_passwall_config_data)
                        else -> ""
                    },
                )
            }
        }
    }

    fun refreshPasswallLog(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) {
            _state.update { it.copy(passwallLog = "", passwallStatus = s(R.string.create_device_first)) }
            return
        }
        viewModelScope.launch {
            val device = state.value.devices.firstOrNull { it.guid == guid }
            if (device == null) {
                _state.update { it.copy(passwallLog = "", passwallStatus = s(R.string.create_device_first)) }
                return@launch
            }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(passwallStatus = auth.status.displayError()) }
                return@launch
            }
            val services = state.value.passwallServices.ifEmpty {
                loadServiceItems(client, auth.session).filter { it.name.contains("passwall", ignoreCase = true) }
            }
            val configName = activePasswallConfigName(services)
            val log = loadPasswallLog(client, auth.session, configName)
            _state.update { it.copy(passwallLog = log, passwallStatus = "") }
        }
    }

    fun refreshPasswallServerLog(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            val device = state.value.devices.firstOrNull { it.guid == guid } ?: return@launch
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) return@launch
            _state.update { it.copy(passwallServerLog = loadPasswallServerLog(client, auth.session)) }
        }
    }

    fun refreshPasswallComponentCheck(deviceGuid: String? = null, key: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        _state.update {
            it.copy(passwallComponents = it.passwallComponents.map { component ->
                if (component.key == key) component.copy(status = s(R.string.passwall_status_checking)) else component
            })
        }
        viewModelScope.launch {
            val device = state.value.devices.firstOrNull { it.guid == guid } ?: return@launch
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update {
                    it.copy(passwallComponents = it.passwallComponents.map { component ->
                        if (component.key == key) component.copy(status = auth.status.displayError()) else component
                    })
                }
                return@launch
            }
            val status = loadPasswallComponentCheck(client, auth.session, key)
            _state.update {
                it.copy(passwallComponents = it.passwallComponents.map { component ->
                    if (component.key == key) component.copy(status = status) else component
                })
            }
        }
    }

    fun refreshPasswallComponentVersion(deviceGuid: String? = null, key: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        _state.update {
            it.copy(passwallComponents = it.passwallComponents.map { component ->
                if (component.key == key) component.copy(version = s(R.string.passwall_status_checking)) else component
            })
        }
        viewModelScope.launch {
            val device = state.value.devices.firstOrNull { it.guid == guid } ?: return@launch
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update {
                    it.copy(passwallComponents = it.passwallComponents.map { component ->
                        if (component.key == key) component.copy(version = auth.status.displayError()) else component
                    })
                }
                return@launch
            }
            val current = state.value.passwallComponents.firstOrNull { it.key == key } ?: return@launch
            val version = loadPasswallComponentVersionsFromWeb(client, auth.session)[key]
                ?: loadPasswallComponentVersion(client, auth.session, current)
            _state.update {
                it.copy(passwallComponents = it.passwallComponents.map { component ->
                    if (component.key == key) component.copy(version = version) else component
                })
            }
        }
    }

    fun applyPasswallPendingChanges(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        val pending = state.value.passwallPendingChanges.values.toList()
        if (guid.isBlank() || pending.isEmpty() || state.value.passwallApplying) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, passwallApplying = true, message = "") }
            val result = withPasswallSession(guid) { client, session, _ ->
                val commands = mutableListOf<UbusCommand>()
                pending.groupBy { it.configName to it.sectionName }.forEach { (target, changes) ->
                    val values = JSONObject()
                    changes.filter { it.value.isBlank() }.forEach { change ->
                        commands += UbusCommand(
                            "uci",
                            "delete",
                            JSONObject()
                                .put("config", target.first)
                                .put("section", target.second)
                                .put("option", change.option),
                        )
                    }
                    changes.forEach { change ->
                        if (change.value.isBlank()) return@forEach
                        val optionValue: Any = if (change.asList) {
                            JSONArray(
                                change.value.lineSequence()
                                    .map { it.trim() }
                                    .filter { it.isNotBlank() }
                                    .toList(),
                            )
                        } else {
                            change.value
                        }
                        values.put(change.option, optionValue)
                    }
                    if (values.length() > 0) {
                        commands += UbusCommand(
                            "uci",
                            "set",
                            JSONObject()
                                .put("config", target.first)
                                .put("section", target.second)
                                .put("values", values),
                        )
                    }
                }
                pending.map { it.configName }.distinct().forEach { config ->
                    commands += UbusCommand("uci", "commit", JSONObject().put("config", config))
                }
                val uciResults = client.callUbus(session, commands, 15)
                if (uciResults.any { it.resultCode != 0 }) {
                    return@withPasswallSession s(R.string.msg_service_action_failed, "PassWall", s(R.string.action_apply), uciResults.joinToString { it.json.toString() })
                }
                val scripts = pending.map {
                    when (it.configName) {
                        "passwall_server" -> "passwall_server"
                        "passwall2" -> "passwall2"
                        else -> "passwall"
                    }
                }.distinct()
                scripts.forEach { initScript ->
                    client.callUbus(
                        session,
                        listOf(
                            UbusCommand(
                                "file",
                                "exec",
                                JSONObject()
                                    .put("command", "/bin/sh")
                                    .put("params", JSONArray().put("-c").put("/etc/init.d/$initScript restart >/dev/null 2>&1 &"))
                                    .put("env", JSONObject.NULL),
                            ),
                        ),
                        10,
                    )
                }
                s(R.string.msg_passwall_apply_done)
            }
            _state.update {
                it.copy(
                    loading = false,
                    passwallApplying = false,
                    passwallPendingChanges = if (result == s(R.string.msg_passwall_apply_done)) emptyMap() else it.passwallPendingChanges,
                    message = result,
                )
            }
            if (result == s(R.string.msg_passwall_apply_done)) refreshPasswall(guid)
        }
    }

    private fun stagePasswallOption(
        configName: String,
        sectionName: String,
        option: String,
        value: String,
        asList: Boolean = false,
    ) {
        val resolvedConfigName = resolvePasswallConfigName(configName)
        val change = PasswallPendingChange(resolvedConfigName, sectionName, option, value, asList)
        val key = passwallPendingKey(change)
        _state.update {
            val clientSections = if (resolvedConfigName == "passwall_server") {
                it.passwallConfigSections
            } else {
                updatePasswallSectionRows(it.passwallConfigSections, sectionName, option, value, asList)
            }
            val serverSections = if (resolvedConfigName == "passwall_server") {
                updatePasswallSectionRows(it.passwallServerConfigSections, sectionName, option, value, asList)
            } else {
                it.passwallServerConfigSections
            }
            it.copy(
                passwallPendingChanges = it.passwallPendingChanges + (key to change),
                passwallConfigSections = clientSections,
                passwallServerConfigSections = serverSections,
            )
        }
    }

    fun updatePasswallComponent(deviceGuid: String? = null, key: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || key.isBlank() || key == "passwall") return
        _state.update {
            it.copy(passwallComponents = it.passwallComponents.map { component ->
                if (component.key == key) component.copy(status = s(R.string.passwall_status_checking)) else component
            })
        }
        viewModelScope.launch {
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val check = client.getLuciJson(
                    session,
                    "$luciBase/check_$key",
                    params = mapOf("arch" to ""),
                    timeoutSeconds = 20,
                ) as? JSONObject ?: return@withPasswallSession s(R.string.msg_no_data)
                if (check.optInt("code", 0) != 0) {
                    return@withPasswallSession check.optString("error").ifBlank { s(R.string.msg_device_error) }
                }
                val data = check.optJSONObject("data")
                val url = data?.optString("browser_download_url").orEmpty()
                if (url.isBlank()) return@withPasswallSession s(R.string.msg_passwall_no_update_url)

                val download = client.getLuciJson(
                    session,
                    "$luciBase/update_$key",
                    params = mapOf(
                        "url" to url,
                        "size" to ((data?.optLong("size") ?: 0L) / 1024L).toString(),
                    ),
                    timeoutSeconds = 320,
                ) as? JSONObject ?: return@withPasswallSession s(R.string.msg_device_error)
                if (download.optInt("code", 0) != 0) {
                    return@withPasswallSession download.optString("error").ifBlank { s(R.string.msg_device_error) }
                }
                val downloadedFile = download.optString("file")
                val targetFile = if (download.optBoolean("zip")) {
                    val extracted = client.getLuciJson(
                        session,
                        "$luciBase/update_$key",
                        params = mapOf(
                            "task" to "extract",
                            "file" to downloadedFile,
                            "subfix" to check.optString("type"),
                        ),
                        timeoutSeconds = 120,
                    ) as? JSONObject ?: return@withPasswallSession s(R.string.msg_device_error)
                    if (extracted.optInt("code", 0) != 0) {
                        return@withPasswallSession extracted.optString("error").ifBlank { s(R.string.msg_device_error) }
                    }
                    extracted.optString("file")
                } else {
                    downloadedFile
                }
                val moved = client.getLuciJson(
                    session,
                    "$luciBase/update_$key",
                    params = mapOf("task" to "move", "file" to targetFile),
                    timeoutSeconds = 60,
                ) as? JSONObject ?: return@withPasswallSession s(R.string.msg_device_error)
                if (moved.optInt("code", 0) != 0) {
                    moved.optString("error").ifBlank { s(R.string.msg_device_error) }
                } else {
                    s(R.string.msg_passwall_component_updated, key)
                }
            }
            _state.update {
                it.copy(
                    loading = false,
                    message = result,
                    passwallComponents = it.passwallComponents.map { component ->
                        if (component.key == key) component.copy(status = result) else component
                    },
                )
            }
        }
    }

    fun refreshPasswallStatusChecks(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            val device = state.value.devices.firstOrNull { it.guid == guid } ?: return@launch
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) return@launch
            val services = state.value.passwallServices.ifEmpty {
                loadServiceItems(client, auth.session).filter { it.name.contains("passwall", ignoreCase = true) }
            }
            val configName = activePasswallConfigName(services)
            val indexStatusPayload = loadPasswallIndexStatus(client, auth.session, configName)
            val runtimeChecks = passwallRuntimeStatusChecks(indexStatusPayload)
            _state.update {
                it.copy(
                    passwallRuntimeRows = passwallRuntimeRows(indexStatusPayload),
                    passwallStatusChecks = mergePasswallStatusChecks(runtimeChecks, it.passwallStatusChecks),
                )
            }
        }
    }

    fun refreshPasswallConnectCheck(deviceGuid: String? = null, key: String) {
        val target = passwallConnectTarget(key) ?: return
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        _state.update {
            it.copy(passwallStatusChecks = upsertPasswallStatusCheck(it.passwallStatusChecks, PasswallStatusCheck(key, target.label, s(R.string.passwall_status_checking), "warn")))
        }
        viewModelScope.launch {
            val device = state.value.devices.firstOrNull { it.guid == guid } ?: return@launch
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update {
                    it.copy(passwallStatusChecks = upsertPasswallStatusCheck(it.passwallStatusChecks, PasswallStatusCheck(key, target.label, auth.status.displayError(), "error")))
                }
                return@launch
            }
            val services = state.value.passwallServices.ifEmpty {
                loadServiceItems(client, auth.session).filter { it.name.contains("passwall", ignoreCase = true) }
            }
            val configName = activePasswallConfigName(services)
            val check = loadPasswallConnectStatusCheck(client, auth.session, "admin/services/$configName", target)
            _state.update { it.copy(passwallStatusChecks = upsertPasswallStatusCheck(it.passwallStatusChecks, check)) }
        }
    }

    fun setPasswallNode(deviceGuid: String? = null, nodeId: String, protocol: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val normalizedProtocol = if (protocol.equals("udp", ignoreCase = true)) "udp" else "tcp"
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.postLuciText(
                    session,
                    "$luciBase/set_node",
                    params = mapOf("protocol" to normalizedProtocol, "section" to nodeId),
                    timeoutSeconds = 10,
                )
                s(R.string.msg_passwall_node_set, normalizedProtocol.uppercase(), nodeId.ifBlank { s(R.string.status_disabled) })
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun setPasswallMainSwitch(deviceGuid: String? = null, enabled: Boolean) {
        setPasswallGlobalOption(deviceGuid, "enabled", if (enabled) "1" else "0")
    }

    fun setPasswallGlobalOption(deviceGuid: String? = null, option: String, value: String) {
        setPasswallSectionOption(
            deviceGuid = deviceGuid,
            configName = "passwall",
            sectionName = "@global[0]",
            option = option,
            value = value,
        )
    }

    fun setPasswallGlobalOptions(deviceGuid: String? = null, values: Map<String, String>) {
        setPasswallSectionOptions(
            deviceGuid = deviceGuid,
            configName = "passwall",
            sectionName = "@global[0]",
            values = values,
        )
    }

    fun setPasswallSectionOption(
        deviceGuid: String? = null,
        configName: String = "passwall",
        sectionName: String,
        option: String,
        value: String,
        asList: Boolean = false,
        restart: Boolean = true,
    ) {
        stagePasswallOption(configName, sectionName, option, value, asList)
    }

    fun setPasswallSectionOptions(
        deviceGuid: String? = null,
        configName: String = "passwall",
        sectionName: String,
        values: Map<String, String>,
        restart: Boolean = true,
    ) {
        values.forEach { (key, value) -> stagePasswallOption(configName, sectionName, key, value) }
    }

    fun testPasswallNodePing(deviceGuid: String? = null, nodeId: String, address: String, port: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || nodeId.isBlank()) return
        updatePasswallNodeResult(nodeId, s(R.string.passwall_status_checking))
        viewModelScope.launch {
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val payload = client.postLuciJson(
                    session,
                    "$luciBase/ping_node",
                    params = mapOf(
                        "index" to nodeId,
                        "address" to address,
                        "port" to port,
                        "type" to if (port.isBlank()) "icmp" else "tcping",
                    ),
                    timeoutSeconds = 8,
                ) as? JSONObject
                payload?.optString("ping").orEmpty()
                    .takeIf { it.isNotBlank() }
                    ?.let { s(R.string.msg_passwall_ping_result, it) }
                    ?: s(R.string.passwall_status_problem)
            }
            updatePasswallNodeResult(nodeId, result)
        }
    }

    fun testPasswallNodeUrl(deviceGuid: String? = null, nodeId: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || nodeId.isBlank()) return
        updatePasswallNodeResult(nodeId, s(R.string.passwall_status_checking))
        viewModelScope.launch {
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val payload = client.postLuciJson(
                    session,
                    "$luciBase/urltest_node",
                    params = mapOf("index" to nodeId, "id" to nodeId),
                    timeoutSeconds = 20,
                ) as? JSONObject
                payload?.optString("use_time").orEmpty()
                    .takeIf { it.isNotBlank() }
                    ?.let { s(R.string.msg_passwall_urltest_result, it) }
                    ?: s(R.string.passwall_status_problem)
            }
            updatePasswallNodeResult(nodeId, result)
        }
    }

    fun deletePasswallNode(deviceGuid: String? = null, nodeId: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || nodeId.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.postLuciText(
                    session,
                    "$luciBase/delete_select_nodes",
                    params = mapOf("ids" to nodeId, "redirect" to "0"),
                    timeoutSeconds = 10,
                )
                s(R.string.msg_passwall_node_deleted, nodeId)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun addPasswallNode(deviceGuid: String? = null, draft: PasswallNodeDraft? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val addParams = mutableMapOf("redirect" to "0")
                draft?.group?.trim()?.takeIf { it.isNotBlank() && !it.equals("default", ignoreCase = true) }?.let {
                    addParams["group"] = it
                }
                val payload = client.postLuciJson(
                    session,
                    "$luciBase/add_node",
                    params = addParams,
                    timeoutSeconds = 10,
                ) as? JSONObject
                val nodeId = payload?.optString("result").orEmpty()
                if (nodeId.isBlank()) {
                    return@withPasswallSession s(R.string.msg_device_error)
                }
                if (draft != null) {
                    val data = JSONObject()
                        .put("remarks", draft.remarks.trim().ifBlank { draft.address.trim() })
                        .put("type", "Socks")
                        .put("address", draft.address.trim())
                        .put("port", draft.port.trim())
                    draft.username.trim().takeIf { it.isNotBlank() }?.let { data.put("username", it) }
                    draft.password.takeIf { it.isNotBlank() }?.let { data.put("password", it) }
                    draft.group.trim().takeIf { it.isNotBlank() && !it.equals("default", ignoreCase = true) }?.let {
                        data.put("group", it)
                    }
                    val updatePayload = client.postLuciJson(
                        session,
                        "$luciBase/update_node",
                        params = mapOf(
                            "id" to nodeId,
                            "data" to data.toString(),
                        ),
                        timeoutSeconds = 10,
                    ) as? JSONObject
                    if (updatePayload?.optInt("code", 0) != 1) {
                        return@withPasswallSession s(R.string.msg_device_error)
                    }
                }
                s(R.string.msg_passwall_node_added, nodeId)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun copyPasswallNode(deviceGuid: String? = null, nodeId: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || nodeId.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.postLuciText(
                    session,
                    "$luciBase/copy_node",
                    params = mapOf("section" to nodeId),
                    timeoutSeconds = 10,
                )
                s(R.string.msg_passwall_node_copied, nodeId)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun clearAllPasswallNodes(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.postLuciText(session, "$luciBase/clear_all_nodes", timeoutSeconds = 20)
                s(R.string.msg_passwall_nodes_cleared)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun updatePasswallRule(deviceGuid: String? = null, update: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || update.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val payload = client.postLuciJson(
                    session,
                    "$luciBase/update_rules",
                    params = mapOf("update" to update),
                    timeoutSeconds = 8,
                ) as? JSONObject
                if (payload?.optInt("code", 1) == 0) {
                    payload.optJSONObject("data")?.optString("message").orEmpty().ifBlank { s(R.string.msg_device_error) }
                } else {
                    s(R.string.msg_passwall_rule_update_started, update)
                }
            }
            _state.update { it.copy(loading = false, message = result) }
        }
    }

    fun savePasswallRuleList(deviceGuid: String? = null, path: String, content: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || path.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, _ ->
                val configName = activePasswallConfigName()
                val commands = listOf(
                    UbusCommand("file", "write", JSONObject().put("path", path).put("data", content.replace("\r\n", "\n"))),
                    UbusCommand("uci", "set", JSONObject().put("config", configName).put("section", "@global[0]").put("values", JSONObject().put("flush_set", "1"))),
                    UbusCommand("uci", "commit", JSONObject().put("config", configName)),
                )
                val results = client.callUbus(session, commands, 12)
                if (results.any { it.resultCode != 0 }) {
                    s(R.string.msg_service_action_failed, "PassWall", s(R.string.action_save), results.joinToString { it.json.toString() })
                } else {
                    s(R.string.passwall_action_save)
                }
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun updatePasswallSubscribe(deviceGuid: String? = null, sectionName: String, url: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || sectionName.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val payload = client.postLuciJson(
                    session,
                    "$luciBase/subscribe_manual",
                    params = mapOf("section" to sectionName, "url" to url),
                    timeoutSeconds = 8,
                ) as? JSONObject
                payload?.optString("msg").orEmpty().ifBlank {
                    s(R.string.msg_passwall_subscribe_started, sectionName)
                }
            }
            _state.update { it.copy(loading = false, message = result) }
        }
    }

    fun savePasswallSubscribe(deviceGuid: String? = null, sectionName: String? = null, draft: PasswallSubscribeDraft) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        val remark = draft.remark.trim()
        val url = draft.url.replace(Regex("\\s+"), "")
        if (guid.isBlank() || remark.isBlank() || url.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, _ ->
                val configName = activePasswallConfigName()
                val targetSection = sectionName?.takeIf { it.isNotBlank() }
                    ?: "sub_${System.currentTimeMillis().toString(36)}"
                val oldRemark = state.value.passwallConfigSections
                    .firstOrNull { it.name == targetSection }
                    ?.rows
                    ?.firstOrNull { it.key == "remark" }
                    ?.value
                    .orEmpty()
                val values = passwallSubscribeValues(draft, remark, url)
                val commands = mutableListOf<UbusCommand>()
                if (sectionName.isNullOrBlank()) {
                    commands += UbusCommand(
                        "uci",
                        "add",
                        JSONObject()
                            .put("config", configName)
                            .put("type", "subscribe_list")
                            .put("name", targetSection)
                            .put("values", values),
                    )
                } else {
                    commands += UbusCommand(
                        "uci",
                        "set",
                        JSONObject()
                            .put("config", configName)
                            .put("section", targetSection)
                            .put("values", values),
                    )
                }
                if (oldRemark.isNotBlank() && !oldRemark.equals(remark, ignoreCase = true)) {
                    state.value.passwallNodes
                        .filter { it.group.equals(oldRemark, ignoreCase = true) }
                        .forEach { node ->
                            commands += UbusCommand(
                                "uci",
                                "set",
                                JSONObject()
                                    .put("config", configName)
                                    .put("section", node.id)
                                    .put("values", JSONObject().put("group", remark)),
                            )
                        }
                }
                commands += UbusCommand("uci", "commit", JSONObject().put("config", configName))
                val uciResults = client.callUbus(session, commands, 15)
                if (uciResults.any { it.resultCode != 0 }) {
                    s(R.string.msg_service_action_failed, "PassWall", s(R.string.action_save), uciResults.joinToString { it.json.toString() })
                } else {
                    s(R.string.msg_passwall_subscribe_saved, remark)
                }
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun deletePasswallSubscribe(deviceGuid: String? = null, sectionName: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || sectionName.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, _ ->
                val configName = activePasswallConfigName()
                val uciResults = client.callUbus(
                    session,
                    listOf(
                        UbusCommand("uci", "delete", JSONObject().put("config", configName).put("section", sectionName)),
                        UbusCommand("uci", "commit", JSONObject().put("config", configName)),
                    ),
                    12,
                )
                if (uciResults.any { it.resultCode != 0 }) {
                    s(R.string.msg_service_action_failed, "PassWall", s(R.string.action_delete), uciResults.joinToString { it.json.toString() })
                } else {
                    s(R.string.msg_passwall_subscribe_deleted, sectionName)
                }
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun deletePasswallSubscribeNodes(deviceGuid: String? = null, remark: String) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank() || remark.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.getLuciText(
                    session,
                    "$luciBase/subscribe_del_node",
                    params = mapOf("remark" to remark),
                    timeoutSeconds = 12,
                )
                s(R.string.msg_passwall_subscribe_nodes_deleted, remark)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun deleteAllPasswallSubscribeNodes(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.getLuciText(session, "$luciBase/subscribe_del_all", timeoutSeconds = 20)
                s(R.string.msg_passwall_subscribe_nodes_all_deleted)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun updatePasswallSubscribeAll(deviceGuid: String? = null, sections: List<PasswallConfigSection>) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        val items = sections.filter { it.type.equals("subscribe_list", ignoreCase = true) }
        if (guid.isBlank() || items.isEmpty()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val payload = client.postLuciJson(
                    session,
                    "$luciBase/subscribe_manual_all",
                    params = mapOf(
                        "sections" to items.joinToString(",") { it.name },
                        "urls" to items.joinToString(",") { section -> section.rows.firstOrNull { it.key == "url" }?.value.orEmpty() },
                    ),
                    timeoutSeconds = 8,
                ) as? JSONObject
                payload?.optString("msg").orEmpty().ifBlank { s(R.string.msg_passwall_subscribe_all_started) }
            }
            _state.update { it.copy(loading = false, message = result) }
        }
    }

    private fun passwallSubscribeValues(draft: PasswallSubscribeDraft, remark: String, url: String): JSONObject {
        val values = JSONObject()
            .put("remark", remark)
            .put("url", url)
            .put("domain_resolver", draft.domainResolver)
            .put("domain_strategy", draft.domainStrategy)
            .put("allowInsecure", if (draft.allowInsecure) "1" else "0")
            .put("filter_keyword_mode", draft.filterKeywordMode)
            .put("ss_type", draft.ssType.ifBlank { "global" })
            .put("trojan_type", draft.trojanType.ifBlank { "global" })
            .put("vmess_type", draft.vmessType.ifBlank { "global" })
            .put("vless_type", draft.vlessType.ifBlank { "global" })
            .put("hysteria2_type", draft.hysteria2Type.ifBlank { "global" })
            .put("hysteria_up_mbps", draft.hysteriaUpMbps.ifBlank { "100" })
            .put("hysteria_down_mbps", draft.hysteriaDownMbps.ifBlank { "100" })
            .put("boot_update", if (draft.bootUpdate) "1" else "0")
            .put("auto_update", if (draft.autoUpdate) "1" else "0")
            .put("week_update", draft.weekUpdate)
            .put("time_update", draft.timeUpdate)
            .put("interval_update", draft.intervalUpdate)
            .put("access_mode", draft.accessMode)
            .put("user_agent", draft.userAgent.ifBlank { "passwall" })
            .put("chain_proxy", draft.chainProxy)
            .put("preproxy_node", draft.preproxyNode)
            .put("to_node", draft.toNode)
            .put("outbound_iface", draft.outboundIface)
            .put("md5", "")
        if (draft.domainResolver == "tcp" || draft.domainResolver == "udp") {
            values.put("domain_resolver_dns", draft.domainResolverDns.ifBlank { "114.114.114.114" })
        }
        if (draft.domainResolver == "https") {
            values.put("domain_resolver_dns_https", draft.domainResolverDnsHttps.ifBlank { "https://120.53.53.53/dns-query" })
        }
        if (draft.filterKeywordMode in setOf("1", "3", "4")) {
            values.put("filter_discard_list", JSONArray(passwallSubscribeListValues(draft.filterDiscardList)))
        }
        if (draft.filterKeywordMode in setOf("2", "3", "4")) {
            values.put("filter_keep_list", JSONArray(passwallSubscribeListValues(draft.filterKeepList)))
        }
        return values
    }

    private fun passwallSubscribeListValues(value: String): List<String> =
        value.split('\n', ',')
            .map { it.trim() }
            .filter { it.isNotBlank() }

    fun clearPasswallLog(deviceGuid: String? = null, server: Boolean = false) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.postLuciText(
                    session,
                    if (server) "$luciBase/server_clear_log" else "$luciBase/clear_log",
                    timeoutSeconds = 8,
                )
                s(R.string.msg_passwall_log_cleared)
            }
            _state.update {
                if (server) it.copy(passwallServerLog = "", message = result) else it.copy(passwallLog = "", message = result)
            }
        }
    }

    fun flushPasswallSet(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.postLuciText(
                    session,
                    "$luciBase/flush_set",
                    params = mapOf("reload" to "1", "redirect" to "0"),
                    timeoutSeconds = 10,
                )
                s(R.string.msg_passwall_flush_set_done)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun resetPasswallConfig(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.postLuciText(session, "$luciBase/reset_config", timeoutSeconds = 15)
                s(R.string.msg_passwall_reset_done)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    fun createPasswallBackup(deviceGuid: String? = null) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                val payload = client.postLuciText(session, "$luciBase/create_backup", timeoutSeconds = 20)
                if (payload.isNotBlank()) s(R.string.msg_passwall_backup_created) else s(R.string.msg_device_error)
            }
            _state.update { it.copy(loading = false, message = result) }
        }
    }

    fun setPasswallMenuVisible(deviceGuid: String? = null, visible: Boolean) {
        val guid = deviceGuid ?: state.value.passwallDeviceGuid.ifBlank { state.value.devices.firstOrNull()?.guid.orEmpty() }
        if (guid.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val result = withPasswallSession(guid) { client, session, luciBase ->
                client.getLuciText(session, if (visible) "$luciBase/show" else "$luciBase/hide", timeoutSeconds = 12)
                s(if (visible) R.string.msg_passwall_menu_shown else R.string.msg_passwall_menu_hidden)
            }
            _state.update { it.copy(loading = false, message = result) }
            refreshPasswall(guid)
        }
    }

    private suspend fun loadPasswallLog(client: OpenWrtClient, session: String, preferredConfigName: String): String {
        val luciNames = listOf("passwall", preferredConfigName, "passwall2").distinct()
        luciNames.forEach { name ->
            val text = client.getLuciText(session, "admin/services/$name/get_log", timeoutSeconds = 8)
            if (text.isNotBlank() && !text.contains("<html", ignoreCase = true)) return text
        }

        val logPaths = listOf("/tmp/log/passwall.log", "/tmp/log/passwall2.log")
        logPaths.forEach { path ->
            val payload = client.callUbus(
                session,
                listOf(UbusCommand("file", "read", JSONObject().put("path", path))),
                8,
            ).firstOrNull()?.takeIf { it.status == ReplyStatus.Ok && it.resultCode == 0 }?.payload as? JSONObject
            val data = payload?.optString("data").orEmpty().ifBlank { payload?.optString("content").orEmpty() }
            if (data.isNotBlank()) return data
        }
        return ""
    }

    private suspend fun loadPasswallRuleLists(client: OpenWrtClient, session: String): List<PasswallRuleList> {
        val fileLists = listOf(
            Triple(s(R.string.passwall_rule_direct_hosts), "/usr/share/passwall/rules/direct_host", "direct_list"),
            Triple(s(R.string.passwall_rule_direct_ip), "/usr/share/passwall/rules/direct_ip", "direct_list"),
            Triple(s(R.string.passwall_rule_proxy_hosts), "/usr/share/passwall/rules/proxy_host", "proxy_list"),
            Triple(s(R.string.passwall_rule_proxy_ip), "/usr/share/passwall/rules/proxy_ip", "proxy_list"),
            Triple(s(R.string.passwall_rule_block_hosts), "/usr/share/passwall/rules/block_host", "block_list"),
            Triple(s(R.string.passwall_rule_block_ip), "/usr/share/passwall/rules/block_ip", "block_list"),
            Triple(s(R.string.passwall_rule_lan_ipv4), "/usr/share/passwall/rules/lanlist_ipv4", "lan_ip_list"),
            Triple(s(R.string.passwall_rule_lan_ipv6), "/usr/share/passwall/rules/lanlist_ipv6", "lan_ip_list"),
            Triple(s(R.string.passwall_rule_route_hosts), "/etc/hosts", "route_hosts"),
        ).mapNotNull { (name, path, group) ->
            val content = readOpenWrtFile(client, session, path)
            PasswallRuleList(name, content, group, path = path, readOnly = false)
        }
        val builtInLists = listOf(
            Triple(s(R.string.passwall_rule_gfw), "gfw", "gfw_list"),
            Triple(s(R.string.passwall_rule_chn), "chn", "chn_list"),
            Triple(s(R.string.passwall_rule_chnroute), "chnroute", "chnroute_list"),
        ).mapNotNull { (name, type, group) ->
            val content = client.getLuciText(
                session,
                "admin/services/passwall/read_rulelist",
                params = mapOf("type" to type),
                timeoutSeconds = 12,
            )
            if (content.isBlank()) null else PasswallRuleList(name, content, group, readOnly = true)
        }
        return fileLists + builtInLists
    }

    private suspend fun loadPasswallServerLog(client: OpenWrtClient, session: String): String {
        val text = client.getLuciText(session, "admin/services/passwall/server_get_log", timeoutSeconds = 8)
        if (text.isNotBlank() && !text.contains("<html", ignoreCase = true)) return text
        return readOpenWrtFile(client, session, "/tmp/log/passwall_server.log")
    }

    private suspend fun loadPasswallServerUserStatuses(
        client: OpenWrtClient,
        session: String,
        sections: List<PasswallConfigSection>,
    ): Map<String, Boolean> {
        val users = sections.filter { it.type.equals("user", ignoreCase = true) }
        return users.mapIndexedNotNull { index, section ->
            val payload = client.getLuciJson(
                session,
                "admin/services/passwall/server_user_status",
                params = mapOf("index" to index.toString(), "id" to section.name),
                timeoutSeconds = 5,
            ) as? JSONObject
            payload?.let { section.name to it.optBoolean("status") }
        }.toMap()
    }

    private suspend fun loadPasswallComponentCheck(
        client: OpenWrtClient,
        session: String,
        key: String,
    ): String {
        val payload = client.getLuciJson(
            session,
            "admin/services/passwall/check_$key",
            params = mapOf("arch" to ""),
            timeoutSeconds = 12,
        ) as? JSONObject ?: return s(R.string.msg_no_data)
        val error = payload.optString("error")
        if (payload.optBoolean("code") && error.isNotBlank()) return error
        val remote = payload.optString("remote_version")
        return when {
            payload.optBoolean("has_update") && remote.isNotBlank() -> "发现新版本：$remote"
            payload.optBoolean("has_update") -> "发现新版本"
            else -> "已是最新版本"
        }
    }

    private suspend fun loadPasswallLocalVersion(client: OpenWrtClient, session: String): String {
        val control = listOf(
            "/usr/lib/opkg/info/luci-app-passwall.control",
            "/usr/lib/opkg/info/luci-app-passwall2.control",
        ).firstNotNullOfOrNull { path ->
            readOpenWrtFile(client, session, path).takeIf { it.isNotBlank() }
        }
        return control
            ?.lineSequence()
            ?.firstOrNull { it.startsWith("Version:", ignoreCase = true) }
            ?.substringAfter(':')
            ?.trim()
            .orEmpty()
    }

    private suspend fun loadPasswallComponentVersions(
        client: OpenWrtClient,
        session: String,
        components: List<PasswallComponent>,
    ): List<PasswallComponent> {
        val htmlVersions = loadPasswallComponentVersionsFromWeb(client, session)
        return components.map { component ->
            component.copy(
                version = htmlVersions[component.key]
                    ?: loadPasswallComponentVersion(client, session, component),
            )
        }
    }

    private suspend fun loadPasswallComponentVersion(
        client: OpenWrtClient,
        session: String,
        component: PasswallComponent,
    ): String {
        val webVersion = runPasswallVersionScript(client, session, passwallLuaVersionScript(component.key))
        if (webVersion.isNotBlank()) return webVersion
        if (component.key == "passwall") {
            return loadPasswallLocalVersion(client, session).ifBlank { s(R.string.msg_no_data) }
        }
        return runPasswallVersionScript(client, session, passwallComponentVersionScript(component))
            .ifBlank { s(R.string.msg_no_data) }
    }

    private suspend fun loadPasswallComponentVersionsFromWeb(
        client: OpenWrtClient,
        session: String,
    ): Map<String, String> {
        val configName = activePasswallConfigName()
        val html = client.getLuciText(session, "admin/services/$configName/app_update", timeoutSeconds = 12)
        if (html.isBlank()) return emptyMap()
        val keys = listOf("passwall", "geoview", "chinadns-ng", "xray", "sing-box", "hysteria")
        return keys.mapNotNull { key ->
            val version = parsePasswallComponentVersionHtml(html, key)
            if (version.isBlank()) null else key to version
        }.toMap()
    }

    private fun parsePasswallComponentVersionHtml(html: String, key: String): String {
        val marker = if (key == "passwall") {
            "id=\"passwall-check_btn\""
        } else {
            "id=\"_$key-check_btn\""
        }
        val markerIndex = html.indexOf(marker)
        if (markerIndex < 0) return ""
        val closeIndex = html.lastIndexOf("</span>", markerIndex)
        if (closeIndex < 0) return ""
        val openIndex = html.lastIndexOf("<span", closeIndex)
        if (openIndex < 0) return ""
        val valueStart = html.indexOf('>', openIndex).takeIf { it >= 0 && it < closeIndex } ?: return ""
        return html.substring(valueStart + 1, closeIndex)
            .replace(Regex("<[^>]*>"), "")
            .replace("&nbsp;", " ")
            .replace("&#160;", " ")
            .replace("&amp;", "&")
            .trim { it <= ' ' || it == '\u3000' }
            .takeUnless { it.equals("null", ignoreCase = true) }
            .orEmpty()
    }

    private suspend fun runPasswallVersionScript(client: OpenWrtClient, session: String, script: String): String {
        val result = client.callUbus(session, listOf(fileExecCommand("/bin/sh", "-c", script)), 8)
        return execText(result.firstOrNull())
            .lineSequence()
            .map { it.trim() }
            .firstOrNull { it.isNotBlank() && !it.startsWith("exit ") }
            ?.trim()
            .orEmpty()
    }

    private fun passwallLuaVersionScript(key: String): String {
        val expression = if (key == "passwall") {
            """local api=require "luci.passwall.api"; io.write(api.get_version() or "")"""
        } else {
            """local api=require "luci.passwall.api"; io.write(api.get_app_version("${key.replace("\"", "\\\"")}") or "")"""
        }
        val quoted = shellSingleQuoted(expression)
        return "lua -e $quoted 2>/dev/null"
    }

    private fun passwallComponentVersionScript(component: PasswallComponent): String {
        val path = shellSingleQuoted(component.path.ifBlank { passwallComponentDefaultPath(component.key) })
        val command = when (component.key) {
            "geoview" -> "-version 2>/dev/null | awk 'NR==1 && \$1==\"Geoview\" {print \$2}'"
            "chinadns-ng" -> "-V 2>/dev/null | awk '{print \$2}'"
            "xray" -> "version 2>/dev/null | awk '{print \$2}' | sed -n 1P"
            "sing-box" -> "version 2>/dev/null | awk '{print \$3}' | sed -n 1P"
            "hysteria" -> "version 2>/dev/null | awk '/^Version:/ {print \$2}'"
            else -> "--version 2>/dev/null | sed -n 1P"
        }
        return "[ -x $path ] && $path $command"
    }

    private fun shellSingleQuoted(value: String): String =
        "'${value.replace("'", "'\"'\"'")}'"

    private suspend fun readOpenWrtFile(client: OpenWrtClient, session: String, path: String): String {
        val payload = client.callUbus(
            session,
            listOf(UbusCommand("file", "read", JSONObject().put("path", path))),
            8,
        ).firstOrNull()?.takeIf { it.status == ReplyStatus.Ok && it.resultCode == 0 }?.payload as? JSONObject
        return payload?.optString("data").orEmpty().ifBlank { payload?.optString("content").orEmpty() }
    }

    private suspend fun withPasswallSession(
        deviceGuid: String,
        block: suspend (OpenWrtClient, String, String) -> String,
    ): String {
        val device = state.value.devices.firstOrNull { it.guid == deviceGuid }
            ?: return s(R.string.create_device_first)
        val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
        val client = clientFor(device, identity)
        val auth = client.authenticate()
        if (auth.session == null) return auth.status.displayError()
        val services = state.value.passwallServices.ifEmpty {
            loadServiceItems(client, auth.session).filter { it.name.contains("passwall", ignoreCase = true) }
        }
        val configName = activePasswallConfigName(services)
        return block(client, auth.session, "admin/services/$configName")
    }

    private fun activePasswallConfigName(services: List<ServiceItem> = state.value.passwallServices): String {
        if (services.isNotEmpty()) {
            return when {
                services.any { it.name.equals("passwall2", ignoreCase = true) } -> "passwall2"
                services.any { it.name.contains("passwall2", ignoreCase = true) } -> "passwall2"
                else -> "passwall"
            }
        }
        return state.value.passwallConfigName.ifBlank { "passwall" }
    }

    private fun resolvePasswallConfigName(configName: String): String =
        if (configName == "passwall") activePasswallConfigName() else configName

    private fun updatePasswallNodeResult(nodeId: String, result: String) {
        _state.update {
            it.copy(passwallNodes = it.passwallNodes.map { node ->
                if (node.id == nodeId) node.copy(testResult = result) else node
            })
        }
    }

    fun setPasswallServiceAction(device: Device, serviceName: String, action: String) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = callInitAction(client, auth.session, serviceName, action)
                if (result?.resultCode == 0) s(R.string.msg_service_action_accepted, serviceName, localizedAction(action)) else s(R.string.msg_service_action_failed, serviceName, localizedAction(action), result?.json ?: "")
            }
            val services = if (auth.session == null) {
                state.value.passwallServices
            } else {
                loadServiceItems(client, auth.session).filter { it.name.contains("passwall", ignoreCase = true) }
            }
            _state.update {
                it.copy(
                    loading = false,
                    passwallServices = services,
                    passwallSummaryRows = passwallSummaryRows(services, state.value.passwallConfigSections),
                    passwallStatus = if (services.isEmpty()) s(R.string.no_passwall_service_data) else "",
                    message = message,
                )
            }
        }
    }

    fun openInterfaces(device: Device) {
        loadInterfaces(device, showDialog = true)
    }

    fun refreshInterfaces(device: Device) {
        loadInterfaces(device, showDialog = false)
    }

    private fun loadInterfaces(device: Device, showDialog: Boolean) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, interfacesDevice = if (showDialog) device else null, interfaces = emptyList()) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, detailTitle = s(R.string.action_interfaces), detailText = auth.status.displayError()) }
                return@launch
            }
            _state.update { it.copy(loading = false, interfaces = loadInterfaceItems(client, auth.session)) }
        }
    }

    fun closeInterfaces() = _state.update { it.copy(interfacesDevice = null, interfaces = emptyList()) }

    fun restartInterface(device: Device, interfaceName: String) {
        setInterfaceAction(device, interfaceName, "/sbin/ifup", s(R.string.action_restart))
    }

    fun startInterface(device: Device, interfaceName: String) {
        setInterfaceAction(device, interfaceName, "/sbin/ifup", s(R.string.action_start))
    }

    fun stopInterface(device: Device, interfaceName: String) {
        setInterfaceAction(device, interfaceName, "/sbin/ifdown", s(R.string.action_stop))
    }

    fun saveNetworkInterface(device: Device, originalName: String?, draft: NetworkInterfaceDraft) {
        val name = draft.name.trim()
        if (name.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = saveNetworkInterfaceConfig(client, auth.session, originalName, draft.copy(name = name))
                reloadNetworkConfig(client, auth.session)
                result
            }
            val interfaces = if (auth.session == null) state.value.interfaces else loadInterfaceItems(client, auth.session)
            _state.update { it.copy(loading = false, interfaces = interfaces, message = message) }
        }
    }

    fun deleteNetworkInterface(device: Device, interfaceName: String) {
        if (interfaceName.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val commands = listOf(
                    UbusCommand("uci", "delete", JSONObject().put("config", "network").put("section", interfaceName)),
                    UbusCommand("uci", "commit", JSONObject().put("config", "network")),
                    UbusCommand("uci", "delete", JSONObject().put("config", "dhcp").put("section", interfaceName)),
                    UbusCommand("uci", "commit", JSONObject().put("config", "dhcp")),
                )
                val results = client.callUbus(auth.session, commands, 10)
                reloadNetworkConfig(client, auth.session)
                if (results.firstOrNull()?.resultCode == 0) {
                    s(R.string.msg_network_interface_deleted, interfaceName)
                } else {
                    s(R.string.msg_service_action_failed, interfaceName, s(R.string.action_delete), results.firstOrNull()?.json ?: "")
                }
            }
            val interfaces = if (auth.session == null) state.value.interfaces else loadInterfaceItems(client, auth.session)
            _state.update { it.copy(loading = false, interfaces = interfaces, message = message) }
        }
    }

    fun setNetworkInterfaceDisabled(device: Device, interfaceName: String, disabled: Boolean) {
        val current = state.value.interfaces.firstOrNull { it.name == interfaceName } ?: return
        saveNetworkInterface(
            device = device,
            originalName = interfaceName,
            draft = current.toNetworkInterfaceDraft().copy(disabled = disabled),
        )
    }

    fun refreshNetworkDevices(device: Device) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, networkDevices = emptyList()) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, detailTitle = s(R.string.nav_devices), detailText = auth.status.displayError()) }
                return@launch
            }
            _state.update { it.copy(loading = false, networkDevices = loadNetworkDeviceItems(client, auth.session)) }
        }
    }

    fun saveNetworkDevice(device: Device, draft: NetworkDeviceDraft) {
        val name = draft.name.trim()
        if (name.isBlank()) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = saveNetworkDeviceConfig(client, auth.session, draft.copy(name = name))
                reloadNetworkConfig(client, auth.session)
                result
            }
            val devices = if (auth.session == null) state.value.networkDevices else loadNetworkDeviceItems(client, auth.session)
            _state.update { it.copy(loading = false, networkDevices = devices, message = message) }
        }
    }

    fun deleteNetworkDeviceConfig(device: Device, item: NetworkDeviceItem) {
        if (item.sectionName.isBlank() || item.runtimeOnly) return
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val commands = mutableListOf<UbusCommand>()
                commands += UbusCommand("uci", "delete", JSONObject().put("config", "network").put("section", item.sectionName))
                state.value.networkDevices.firstOrNull { it.name == item.name }?.takeIf { it.type == "bridge" }?.let {
                    loadNetworkBridgeVlanSections(client, auth.session, item.name).forEach { sectionName ->
                        commands += UbusCommand("uci", "delete", JSONObject().put("config", "network").put("section", sectionName))
                    }
                }
                commands += UbusCommand("uci", "commit", JSONObject().put("config", "network"))
                val results = client.callUbus(auth.session, commands, 12)
                reloadNetworkConfig(client, auth.session)
                if (results.firstOrNull()?.resultCode == 0) {
                    s(R.string.msg_network_device_unconfigured, item.name)
                } else {
                    s(R.string.msg_service_action_failed, item.name, s(R.string.network_action_unconfigure), results.firstOrNull()?.json ?: "")
                }
            }
            val devices = if (auth.session == null) state.value.networkDevices else loadNetworkDeviceItems(client, auth.session)
            _state.update { it.copy(loading = false, networkDevices = devices, message = message) }
        }
    }

    fun refreshNetworkGlobalOptions(device: Device) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, networkGlobalOptions = null) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, detailTitle = s(R.string.network_global_options), detailText = auth.status.displayError()) }
                return@launch
            }
            _state.update { it.copy(loading = false, networkGlobalOptions = loadNetworkGlobalOptions(client, auth.session)) }
        }
    }

    fun saveNetworkGlobalOptions(device: Device, options: NetworkGlobalOptions) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, message = "") }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = saveNetworkGlobalOptionsConfig(client, auth.session, options)
                reloadNetworkConfig(client, auth.session)
                result
            }
            val globalOptions = if (auth.session == null) state.value.networkGlobalOptions else loadNetworkGlobalOptions(client, auth.session)
            _state.update { it.copy(loading = false, networkGlobalOptions = globalOptions, message = message) }
        }
    }

    private fun setInterfaceAction(device: Device, interfaceName: String, command: String, action: String) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = client.callUbus(
                    auth.session,
                    listOf(UbusCommand("file", "exec", JSONObject().put("command", command).put("params", JSONArray().put(interfaceName)).put("env", JSONObject.NULL))),
                    8,
                ).firstOrNull()
                if (result?.resultCode == 0) s(R.string.msg_service_action_accepted, interfaceName, action) else s(R.string.msg_service_action_failed, interfaceName, action, result?.json ?: "")
            }
            val interfaces = if (auth.session == null) state.value.interfaces else loadInterfaceItems(client, auth.session)
            _state.update { it.copy(loading = false, interfaces = interfaces, message = message) }
        }
    }

    fun refreshDhcpDns(device: Device) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, dhcpDnsDevice = device, dhcpDnsSections = emptyList()) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, detailTitle = s(R.string.nav_dhcp_dns), detailText = auth.status.displayError()) }
                return@launch
            }
            _state.update { it.copy(loading = false, dhcpDnsSections = loadDhcpDnsSections(client, auth.session)) }
        }
    }

    fun openWifiClients(device: Device) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, wifiClientsDevice = device, wifiClients = emptyList()) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            if (auth.session == null) {
                _state.update { it.copy(loading = false, detailTitle = s(R.string.action_wifi_clients), detailText = auth.status.displayError()) }
                return@launch
            }
            _state.update { it.copy(loading = false, wifiClients = loadWifiClientItems(client, auth.session, device)) }
        }
    }

    fun closeWifiClients() = _state.update { it.copy(wifiClientsDevice = null, wifiClients = emptyList()) }

    fun disconnectWifiClient(device: Device, interfaceName: String, mac: String) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val message = if (auth.session == null) {
                auth.status.displayError()
            } else {
                val result = client.callUbus(
                    auth.session,
                    listOf(
                        UbusCommand(
                            "hostapd.$interfaceName",
                            "del_client",
                            JSONObject()
                                .put("addr", mac)
                                .put("deauth", true)
                                .put("reason", 1)
                                .put("ban_time", 3000),
                        ),
                    ),
                    8,
                ).firstOrNull()
                if (result?.resultCode == 0) s(R.string.msg_disconnect_accepted, mac) else s(R.string.msg_disconnect_failed, result?.json ?: "")
            }
            delay(1000)
            val clients = if (auth.session == null) state.value.wifiClients else loadWifiClientItems(client, auth.session, device)
            _state.update { it.copy(loading = false, wifiClients = clients, message = message) }
        }
    }

    fun clearDetail() = _state.update { it.copy(detailTitle = "", detailText = "") }

    fun clearMessage() = _state.update { it.copy(message = "") }

    private fun runDeviceTask(device: Device, title: String, block: suspend (OpenWrtClient, AuthResult) -> String) {
        viewModelScope.launch {
            _state.update { it.copy(loading = true, detailTitle = title, detailText = s(R.string.msg_loading)) }
            val identity = state.value.identities.firstOrNull { it.guid == device.identityGuid }
            val client = clientFor(device, identity)
            val auth = client.authenticate()
            val text = if (auth.status == ReplyStatus.Ok) block(client, auth) else auth.status.displayError()
            _state.update { it.copy(loading = false, detailTitle = title, detailText = text) }
        }
    }

    private fun clientFor(device: Device, identity: Identity?): OpenWrtClient =
        OpenWrtClient(device, identity) { hash ->
            val updated = device.copy(pinnedCertificateHash = hash)
            val devices = state.value.devices.upsert(updated) { it.guid == updated.guid }
            repository.devices = devices
            _state.update { it.copy(devices = devices) }
        }

    private fun configureAutoRefresh() {
        autoRefreshJob?.cancel()
        if (!state.value.autoRefresh) return
        autoRefreshJob = viewModelScope.launch {
            while (isActive) {
                delay(state.value.autoRefreshSeconds.coerceAtLeast(3) * 1000L)
                refreshOverview()
            }
        }
    }

    private fun loadState() = AppUiState(
        identities = repository.identities,
        devices = repository.devices,
        overviewCards = repository.overviewCards,
        autoRefresh = repository.autoRefresh,
        autoRefreshSeconds = repository.autoRefreshSeconds,
        selectedTag = repository.selectedTag,
        darkTheme = repository.darkTheme,
        overviewConfig = repository.overviewConfig,
        onboardingVisible = !repository.onboardingSeen,
    )

    private fun s(resId: Int, vararg args: Any): String = repository.string(resId, *args)

    private fun overviewName(type: OverviewType): String = when (type) {
        OverviewType.SystemInfo -> s(R.string.overview_system_info)
        OverviewType.NetworkStatus -> s(R.string.overview_network_status)
        OverviewType.NetworkTraffic -> s(R.string.overview_network_traffic)
        OverviewType.WifiStatus -> s(R.string.overview_wifi_status)
        OverviewType.DhcpLeases -> s(R.string.overview_dhcp_leases)
        OverviewType.ActiveConnections -> s(R.string.overview_active_connections)
        OverviewType.Firewall -> s(R.string.overview_firewall)
        OverviewType.Routes -> s(R.string.overview_routes)
        OverviewType.SystemLog -> s(R.string.overview_system_log)
        OverviewType.KernelLog -> s(R.string.overview_kernel_log)
        OverviewType.Processes -> s(R.string.overview_processes)
        OverviewType.ChannelAnalysis -> s(R.string.overview_channel_analysis)
        OverviewType.RealtimeLoad -> s(R.string.overview_realtime_load)
    }

    private fun localizedAction(action: String): String = when (action) {
        "enable" -> s(R.string.action_enable)
        "disable" -> s(R.string.action_disable)
        "start" -> s(R.string.action_start)
        "restart" -> s(R.string.action_restart)
        "reload" -> s(R.string.action_reload)
        "stop" -> s(R.string.action_stop)
        else -> action
    }

    private fun signalName(signal: Int): String = when (signal) {
        1 -> "HUP"
        2 -> "INT"
        9 -> "KILL"
        15 -> "TERM"
        18 -> "CONT"
        19 -> "STOP"
        else -> signal.toString()
    }

    private suspend fun loadServiceItems(client: OpenWrtClient, session: String): List<ServiceItem> {
        val luciPayload = client.callUbus(session, listOf(UbusCommand("luci", "getInitList")), 8)
            .firstOrNull()
            ?.takeIf { it.status == ReplyStatus.Ok && it.resultCode == 0 }
            ?.payload as? JSONObject
        val rcPayload = client.callUbus(session, listOf(UbusCommand("rc", "list")), 8)
            .firstOrNull()
            ?.takeIf { it.status == ReplyStatus.Ok && it.resultCode == 0 }
            ?.payload as? JSONObject

        return (serviceItemsFromPayload(luciPayload) + serviceItemsFromPayload(rcPayload))
            .distinctBy { it.name }
            .sortedWith(compareBy<ServiceItem> { it.index }.thenBy { it.name })
    }

    private suspend fun callInitAction(client: OpenWrtClient, session: String, serviceName: String, action: String): UbusResult? =
        client.callUbus(
            session,
            listOf(UbusCommand("rc", "init", JSONObject().put("name", serviceName).put("action", action))),
            8,
        ).firstOrNull()

    private fun serviceItemsFromPayload(payload: JSONObject?): List<ServiceItem> {
        if (payload == null) return emptyList()
        return payload.keys().asSequence().map { name ->
            val svc = payload.optJSONObject(name)
            ServiceItem(
                name = name,
                index = (svc?.opt("index") ?: svc?.opt("start") ?: 0).toString().toIntOrNull() ?: 0,
                enabled = svc?.optBooleanCompat("enabled") == true,
            )
        }.filter { it.name.isNotBlank() }.toList()
    }

    private fun passwallRuntimeRows(payload: JSONObject?): List<InfoRow> {
        if (payload == null) return emptyList()
        return buildList {
            add(InfoRow("TCP", passwallRunningText(payload.optBooleanCompat("tcp_node_status"))))
            add(InfoRow("UDP", passwallRunningText(payload.optBooleanCompat("udp_node_status"))))
            add(InfoRow("DNS", passwallRunningText(payload.optBooleanCompat("dns_mode_status"))))
            val haproxy = payload.optString("haproxy_status")
            if (haproxy.isNotBlank()) {
                add(
                    InfoRow(
                        "HAPROXY",
                        when (haproxy) {
                            "-1" -> s(R.string.status_uninstalled)
                            "0" -> s(R.string.status_running)
                            else -> s(R.string.status_not_running)
                        },
                    ),
                )
            }
        }
    }

    private suspend fun loadPasswallIndexStatus(
        client: OpenWrtClient,
        session: String,
        preferredConfigName: String,
    ): JSONObject? {
        listOf("passwall", preferredConfigName, "passwall2").distinct().forEach { name ->
            val payload = client.getLuciJson(session, "admin/services/$name/index_status", timeoutSeconds = 5) as? JSONObject
            if (payload != null && payload.length() > 0) return payload
        }
        return null
    }

    private fun passwallRuntimeStatusChecks(indexStatusPayload: JSONObject?): List<PasswallStatusCheck> =
        buildList {
            if (indexStatusPayload == null) {
                add(PasswallStatusCheck("tcp", "TCP", s(R.string.passwall_status_checking), "warn"))
                add(PasswallStatusCheck("udp", "UDP", s(R.string.passwall_status_checking), "warn"))
                add(PasswallStatusCheck("dns", "DNS", s(R.string.passwall_status_checking), "warn"))
                add(PasswallStatusCheck("haproxy", "HAPROXY", s(R.string.passwall_status_checking), "warn"))
                return@buildList
            }
            add(runningStatusCheck("tcp", "TCP", indexStatusPayload?.optBooleanCompat("tcp_node_status") == true))
            add(runningStatusCheck("udp", "UDP", indexStatusPayload?.optBooleanCompat("udp_node_status") == true))
            add(runningStatusCheck("dns", "DNS", indexStatusPayload?.optBooleanCompat("dns_mode_status") == true))
            val haproxy = indexStatusPayload?.optString("haproxy_status").orEmpty()
            add(
                when (haproxy) {
                    "-1" -> PasswallStatusCheck("haproxy", "HAPROXY", s(R.string.status_uninstalled), "error")
                    "0" -> PasswallStatusCheck("haproxy", "HAPROXY", s(R.string.status_running), "ok")
                    else -> PasswallStatusCheck("haproxy", "HAPROXY", s(R.string.status_not_running), "error")
                },
            )
        }

    private fun passwallConnectPlaceholderChecks(): List<PasswallStatusCheck> =
        passwallConnectTargets().map {
            PasswallStatusCheck(it.key, it.label, s(R.string.passwall_status_touch_check), "error")
        }

    private suspend fun loadPasswallConnectStatusChecks(
        client: OpenWrtClient,
        session: String,
        luciBase: String,
    ): List<PasswallStatusCheck> =
        passwallConnectTargets().map { loadPasswallConnectStatusCheck(client, session, luciBase, it) }

    private suspend fun loadPasswallConnectStatusCheck(
        client: OpenWrtClient,
        session: String,
        luciBase: String,
        target: PasswallConnectTarget,
    ): PasswallStatusCheck {
        val payload = listOf("admin/services/passwall", luciBase, "admin/services/passwall2")
            .distinct()
            .firstNotNullOfOrNull { base ->
                client.getLuciJson(
                    session,
                    "$base/connect_status",
                    mapOf("type" to target.key, "url" to target.url),
                    8,
                ) as? JSONObject
            }
        val useTime = payload?.optString("use_time").orEmpty().toDoubleOrNull()
        return when {
            useTime != null -> PasswallStatusCheck(
                target.key,
                target.label,
                "%.2f ms".format(useTime),
                when {
                    useTime < 1000 -> "ok"
                    useTime < 2000 -> "warn"
                    else -> "error"
                },
            )
            payload?.optBooleanCompat("status") == true -> PasswallStatusCheck(
                target.key,
                target.label,
                s(R.string.status_running),
                "ok",
            )
            else -> PasswallStatusCheck(target.key, target.label, s(R.string.passwall_status_problem), "error")
        }
    }

    private fun passwallConnectTarget(key: String): PasswallConnectTarget? =
        passwallConnectTargets().firstOrNull { it.key == key }

    private fun passwallConnectTargets(): List<PasswallConnectTarget> = listOf(
        PasswallConnectTarget("aliyun", "AliCloud", "https://www.aliyun.com"),
        PasswallConnectTarget("google", "Google", "https://www.google.com/generate_204"),
        PasswallConnectTarget("github", "GitHub", "https://github.com"),
        PasswallConnectTarget("youtube", "YouTube", "https://www.youtube.com"),
    )

    private fun mergePasswallStatusChecks(
        runtimeChecks: List<PasswallStatusCheck>,
        otherChecks: List<PasswallStatusCheck>,
    ): List<PasswallStatusCheck> {
        val runtimeKeys = setOf("tcp", "udp", "dns", "haproxy")
        val nonRuntimeChecks = otherChecks.filterNot { it.key in runtimeKeys }
        val missingConnectChecks = passwallConnectPlaceholderChecks()
            .filterNot { placeholder -> nonRuntimeChecks.any { it.key == placeholder.key } }
        return runtimeChecks + nonRuntimeChecks + missingConnectChecks
    }

    private fun upsertPasswallStatusCheck(
        checks: List<PasswallStatusCheck>,
        check: PasswallStatusCheck,
    ): List<PasswallStatusCheck> {
        val current = checks.ifEmpty { passwallRuntimeStatusChecks(null) + passwallConnectPlaceholderChecks() }
        return if (current.any { it.key == check.key }) {
            current.map { if (it.key == check.key) check else it }
        } else {
            current + check
        }
    }

    private fun runningStatusCheck(key: String, label: String, running: Boolean): PasswallStatusCheck =
        PasswallStatusCheck(
            key = key,
            label = label,
            value = if (running) s(R.string.status_running) else s(R.string.status_not_running),
            level = if (running) "ok" else "error",
        )

    private fun passwallCurrentNodeRows(payload: JSONObject?, nodes: List<PasswallNode>): List<InfoRow> {
        if (payload == null) return emptyList()
        fun currentNodeName(value: String): String {
            val raw = value.trim()
            if (raw.isBlank()) return raw
            return nodes.firstOrNull { node ->
                node.id.equals(raw, ignoreCase = true) || node.remark.equals(raw, ignoreCase = true)
            }?.remark.orEmpty().ifBlank { raw }
        }
        return buildList {
            payload.optString("TCP").takeIf { it.isNotBlank() }?.let { add(InfoRow("TCP", currentNodeName(it))) }
            payload.optString("UDP").takeIf { it.isNotBlank() }?.let { add(InfoRow("UDP", currentNodeName(it))) }
        }
    }

    private fun passwallNodesFromPayload(payload: Any?, currentPayload: JSONObject?): List<PasswallNode> {
        val currentTcp = currentPayload?.optString("TCP").orEmpty()
        val currentUdp = currentPayload?.optString("UDP").orEmpty()
        val array = when (payload) {
            is JSONArray -> payload
            is JSONObject -> payload.optJSONArray("nodes")
                ?: payload.optJSONArray("data")
                ?: payload.optJSONArray("result")
                ?: JSONArray().put(payload)
            else -> JSONArray()
        }
        return List(array.length()) { idx -> array.optJSONObject(idx) }
            .filterNotNull()
            .map { passwallNodeFromJson(it, currentTcp, currentUdp) }
            .filter { it.id.isNotBlank() }
    }

    private fun passwallNodesFromConfigPayload(payload: JSONObject?, currentPayload: JSONObject?): List<PasswallNode> {
        val values = payload?.optJSONObject("values") ?: payload ?: return emptyList()
        val currentTcp = currentPayload?.optString("TCP").orEmpty()
        val currentUdp = currentPayload?.optString("UDP").orEmpty()
        return values.keys().asSequence()
            .mapNotNull { name ->
                val section = values.optJSONObject(name) ?: return@mapNotNull null
                val type = section.optString(".type").ifBlank { section.optString("type") }
                if (!type.equals("nodes", ignoreCase = true) && !type.equals("node", ignoreCase = true)) {
                    return@mapNotNull null
                }
                passwallNodeFromJson(section, currentTcp, currentUdp, fallbackId = name)
            }
            .filter { it.id.isNotBlank() }
            .sortedWith(compareBy<PasswallNode> { it.group }.thenBy { it.remark }.thenBy { it.id })
            .toList()
    }

    private fun passwallNodeFromJson(
        node: JSONObject,
        currentTcp: String,
        currentUdp: String,
        fallbackId: String = "",
    ): PasswallNode {
        val id = node.optString(".name")
            .ifBlank { node.optString("id") }
            .ifBlank { node.optString("name") }
            .ifBlank { fallbackId }
        val remark = node.optString("remarks")
            .ifBlank { node.optString("remark") }
            .ifBlank { node.optString("label") }
            .ifBlank { id }
        return PasswallNode(
            id = id,
            remark = remark,
            protocol = node.optString("protocol").ifBlank { node.optString("type") },
            nodeType = node.optString("node_type").ifBlank { node.optString("core") },
            address = node.optString("address").ifBlank { node.optString("server") },
            port = node.optString("port").ifBlank { node.optString("server_port") },
            group = node.optString("group").ifBlank { "default" },
            activeTcp = id.isNotBlank() && (id == currentTcp || remark == currentTcp),
            activeUdp = id.isNotBlank() && (id == currentUdp || remark == currentUdp),
        )
    }

    private fun passwallRunningText(running: Boolean): String =
        if (running) s(R.string.status_running) else s(R.string.status_not_running)

    private fun passwallConfigSectionsFromPayload(payload: JSONObject?): List<PasswallConfigSection> {
        val values = payload?.optJSONObject("values") ?: payload ?: return emptyList()
        return values.keys().asSequence().mapNotNull { name ->
            val section = values.optJSONObject(name) ?: return@mapNotNull null
            val type = section.optString(".type").ifBlank { section.optString("type") }
            val rows = section.keys().asSequence()
                .filterNot { it.startsWith(".") }
                .mapNotNull { key ->
                    val value = passwallValueText(section.opt(key))
                    if (value.isBlank()) null else InfoRow(passwallFieldLabel(key), value, key, section.opt(key) is JSONArray)
                }
                .toList()
            PasswallConfigSection(
                name = name,
                type = type.ifBlank { "-" },
                rows = rows,
            )
        }.sortedWith(compareBy<PasswallConfigSection> { passwallSectionOrder(it.type) }.thenBy { it.name }).toList()
    }

    private fun passwallPendingKey(change: PasswallPendingChange): String =
        "${change.configName}|${change.sectionName}|${change.option}"

    private fun updatePasswallSectionRows(
        sections: List<PasswallConfigSection>,
        sectionName: String,
        option: String,
        value: String,
        asList: Boolean,
    ): List<PasswallConfigSection> {
        return sections.map { section ->
            if (!section.matchesPasswallSection(sectionName)) {
                section
            } else {
                val displayValue = value
                val rows = if (section.rows.any { it.key == option }) {
                    section.rows.map { row ->
                        if (row.key == option) row.copy(value = displayValue) else row
                    }
                } else {
                    section.rows + InfoRow(passwallFieldLabel(option), displayValue, option, asList)
                }
                section.copy(rows = rows)
            }
        }
    }

    private fun PasswallConfigSection.matchesPasswallSection(sectionName: String): Boolean {
        if (name == sectionName) return true
        val normalized = sectionName.removePrefix("@").substringBefore("[")
        return normalized.isNotBlank() && type.equals(normalized, ignoreCase = true)
    }

    private fun passwallComponentsFromSections(sections: List<PasswallConfigSection>): List<PasswallComponent> {
        val appRows = sections.firstOrNull { it.type.equals("global_app", ignoreCase = true) }?.rows.orEmpty()
        val paths = appRows.associate { it.key to it.value }
        return listOf(
            PasswallComponent("passwall", "Passwall", passwallComponentDefaultPath("passwall")),
            PasswallComponent("geoview", "Geoview", paths["geoview_file"].orEmpty().ifBlank { passwallComponentDefaultPath("geoview") }),
            PasswallComponent("chinadns-ng", "ChinaDNS-NG", passwallComponentDefaultPath("chinadns-ng")),
            PasswallComponent("xray", "Xray", paths["xray_file"].orEmpty().ifBlank { passwallComponentDefaultPath("xray") }),
            PasswallComponent("sing-box", "Sing-Box", paths["sing_box_file"].orEmpty().ifBlank { passwallComponentDefaultPath("sing-box") }),
            PasswallComponent("hysteria", "Hysteria", paths["hysteria_file"].orEmpty().ifBlank { passwallComponentDefaultPath("hysteria") }),
        )
    }

    private fun passwallComponentDefaultPath(key: String): String = when (key) {
        "passwall" -> "/usr/lib/lua/luci/passwall"
        "geoview" -> "/usr/bin/geoview"
        "chinadns-ng" -> "/usr/bin/chinadns-ng"
        "xray" -> "/usr/bin/xray"
        "sing-box" -> "/usr/bin/sing-box"
        "hysteria" -> "/usr/bin/hysteria"
        else -> "/usr/bin/$key"
    }

    private fun passwallSummaryRows(services: List<ServiceItem>, sections: List<PasswallConfigSection>): List<InfoRow> {
        val enabledServices = services.count { it.enabled }
        val nodeCount = sections.count { it.type.contains("node", ignoreCase = true) || it.rows.any { row -> row.label.equals("type", ignoreCase = true) } }
        val ruleCount = sections.count {
            it.type.contains("rule", ignoreCase = true) ||
                it.name.contains("rule", ignoreCase = true) ||
                it.name.startsWith("acl", ignoreCase = true)
        }
        val globalRows = sections.firstOrNull {
            it.type.equals("global", ignoreCase = true) ||
                it.name.equals("global", ignoreCase = true)
        }?.rows.orEmpty()
        return buildList {
            add(InfoRow(s(R.string.label_services), "${services.size} / $enabledServices ${s(R.string.status_enabled)}"))
            add(InfoRow(s(R.string.label_nodes), nodeCount.toString()))
            add(InfoRow(s(R.string.label_rules), ruleCount.toString()))
            globalRows.firstOrNull { it.label.contains("enabled", ignoreCase = true) || it.label == s(R.string.status_enabled) }?.let { add(it) }
            globalRows.firstOrNull { it.label.contains("tcp", ignoreCase = true) }?.let { add(it) }
            globalRows.firstOrNull { it.label.contains("udp", ignoreCase = true) }?.let { add(it) }
            globalRows.firstOrNull { it.label.contains("mode", ignoreCase = true) }?.let { add(it) }
        }
    }

    private fun passwallValueText(value: Any?): String {
        return when (value) {
            null, JSONObject.NULL -> ""
            is JSONArray -> List(value.length()) { idx -> value.opt(idx).toString() }.filter { it.isNotBlank() }.joinToString(", ")
            is JSONObject -> value.keys().asSequence().joinToString(", ") { key -> "$key=${value.opt(key)}" }
            else -> value.toString()
        }
    }

    private fun passwallFieldLabel(key: String): String = when (key) {
        "enabled", "enable" -> s(R.string.status_enabled)
        "tcp_node" -> s(R.string.label_tcp_node)
        "udp_node" -> s(R.string.label_udp_node)
        "tcp_proxy_mode", "proxy_mode", "mode" -> s(R.string.label_mode)
        "remarks", "remark" -> s(R.string.label_remark)
        "address", "server" -> s(R.string.field_address)
        "port", "server_port" -> s(R.string.field_port)
        "protocol" -> s(R.string.label_protocol)
        "type" -> "type"
        "acl_enable" -> "主开关"
        "sources" -> "源"
        "interface" -> "源接口"
        "filter_keyword_mode" -> "过滤关键词模式"
        "filter_discard_list" -> "排除列表"
        "filter_keep_list" -> "保留列表"
        "url" -> "订阅 URL"
        "ss_type" -> "Shadowsocks 节点使用类型"
        "trojan_type" -> "Trojan 节点使用类型"
        "vmess_type" -> "VMess 节点使用类型"
        "vless_type" -> "VLESS 节点使用类型"
        "hysteria2_type" -> "Hysteria2 节点使用类型"
        "hysteria_up_mbps" -> "Hy/Hy2 最大上传 Mbps"
        "hysteria_down_mbps" -> "Hy/Hy2 最大下载 Mbps"
        "domain_resolver" -> "域名 DNS 解析"
        "domain_resolver_dns", "domain_resolver_dns_https" -> "DNS"
        "domain_strategy" -> "域名策略"
        "allowInsecure" -> "允许不安全连接"
        "boot_update" -> "启动时更新一次"
        "access_mode" -> "订阅 URL 访问方式"
        "user_agent" -> "User-Agent"
        "chain_proxy" -> "链式代理"
        "preproxy_node" -> "前置代理节点"
        "to_node" -> "落地节点"
        "outbound_iface" -> "出口接口"
        "gfwlist_url" -> "GFW 域名(gfwlist)更新 URL"
        "chnroute_url" -> "中国 IP(chnroute)更新 URL"
        "chnroute6_url" -> "中国 IPv6(chnroute6)更新 URL"
        "chnlist_url" -> "中国列表(chnlist)更新 URL"
        "geoip_url" -> "GeoIP 更新 URL"
        "geosite_url" -> "Geosite 更新 URL"
        "v2ray_location_asset" -> "Geo 规则文件位置"
        "auto_update" -> "启用自动更新规则"
        "week_update" -> "更新模式"
        "time_update" -> "更新时间(每天)"
        "interval_update" -> "更新间隔(小时)"
        "start_daemon" -> "开启/关闭守护进程"
        "start_delay" -> "延迟启动"
        "tcp_no_redir_ports" -> "TCP 不转发端口"
        "udp_no_redir_ports" -> "UDP 不转发端口"
        "tcp_proxy_drop_ports" -> "TCP 代理丢弃端口"
        "udp_proxy_drop_ports" -> "UDP 代理丢弃端口"
        "tcp_redir_ports" -> "TCP 转发端口"
        "udp_redir_ports" -> "UDP 转发端口"
        "prefer_nft" -> "优先防火墙工具"
        "tcp_proxy_way" -> "TCP 代理方式"
        "ipv6_tproxy" -> "IPv6 TProxy"
        "accept_icmp" -> "劫持 ICMP(PING)"
        "accept_icmpv6" -> "劫持 ICMPv6(IPv6 PING)"
        "fragment" -> "分片"
        "fragment_packets" -> "分片包"
        "fragment_length" -> "分片长度"
        "fragment_delay" -> "分片间隔"
        "fragment_maxSplit" -> "最大分片数"
        "noise" -> "噪声"
        "sniffing_override_dest" -> "覆盖连接目标地址"
        "excluded_domains" -> "排除域名"
        "buffer_size" -> "缓冲区大小"
        "record_fragment" -> "TLS Record 分片"
        "log", "loglevel" -> "日志"
        "sys_log" -> "系统日志"
        "persist_log_path" -> "持久化日志路径"
        "log_event_filter" -> "日志事件过滤"
        "log_event_cmd" -> "日志事件命令"
        "log_chinadns_ng" -> "ChinaDNS-NG 日志"
        else -> key.replace("_", " ")
    }

    private fun passwallSectionOrder(type: String): Int = when {
        type.equals("global", ignoreCase = true) -> 0
        type.contains("node", ignoreCase = true) -> 1
        type.contains("rule", ignoreCase = true) -> 2
        type.contains("acl", ignoreCase = true) -> 3
        else -> 4
    }

    private suspend fun saveNetworkInterfaceConfig(
        client: OpenWrtClient,
        session: String,
        originalName: String?,
        draft: NetworkInterfaceDraft,
    ): String {
        val values = networkInterfaceValues(draft)
        val cleanupOptions = listOf("proto", "device", "ifname", "ipaddr", "netmask", "gateway", "dns", "disabled", "auto")
        val commands = mutableListOf<UbusCommand>()
        if (!originalName.isNullOrBlank() && originalName != draft.name) {
            commands += UbusCommand(
                "uci",
                "add",
                JSONObject()
                    .put("config", "network")
                    .put("type", "interface")
                    .put("name", draft.name)
                    .put("values", values),
            )
            commands += UbusCommand("uci", "delete", JSONObject().put("config", "network").put("section", originalName))
        } else if (originalName.isNullOrBlank()) {
            commands += UbusCommand(
                "uci",
                "add",
                JSONObject()
                    .put("config", "network")
                    .put("type", "interface")
                    .put("name", draft.name)
                    .put("values", values),
            )
        } else {
            cleanupOptions.forEach { option ->
                commands += UbusCommand(
                    "uci",
                    "delete",
                    JSONObject().put("config", "network").put("section", draft.name).put("option", option),
                )
            }
            commands += UbusCommand(
                "uci",
                "set",
                JSONObject()
                    .put("config", "network")
                    .put("section", draft.name)
                    .put("values", values),
            )
        }
        commands += UbusCommand("uci", "commit", JSONObject().put("config", "network"))
        val results = client.callUbus(session, commands, 12)
        val importantResults = if (originalName.isNullOrBlank() || originalName != draft.name) {
            results.take(2)
        } else {
            results.drop(cleanupOptions.size).take(1)
        }
        return if (importantResults.all { it.resultCode == 0 }) {
            s(R.string.msg_network_interface_saved, draft.name)
        } else {
            s(R.string.msg_service_action_failed, draft.name, s(R.string.action_save), importantResults.joinToString { it.json.toString() })
        }
    }

    private fun networkInterfaceValues(draft: NetworkInterfaceDraft): JSONObject {
        val values = JSONObject()
            .put("proto", draft.protocol.ifBlank { "dhcp" })
            .put("auto", if (draft.autoStart) "1" else "0")
        if (draft.disabled) values.put("disabled", "1")
        draft.device.trim().takeIf { it.isNotBlank() }?.let { values.put("device", it) }
        if (draft.protocol == "static") {
            draft.ipaddr.trim().takeIf { it.isNotBlank() }?.let { values.put("ipaddr", it) }
            draft.netmask.trim().takeIf { it.isNotBlank() }?.let { values.put("netmask", it) }
            draft.gateway.trim().takeIf { it.isNotBlank() }?.let { values.put("gateway", it) }
            val dns = draft.dns.split(',', '\n', ' ')
                .map { it.trim() }
                .filter { it.isNotBlank() }
            if (dns.isNotEmpty()) values.put("dns", JSONArray(dns))
        }
        return values
    }

    private suspend fun reloadNetworkConfig(client: OpenWrtClient, session: String) {
        client.callUbus(
            session,
            listOf(UbusCommand("rc", "init", JSONObject().put("name", "network").put("action", "reload"))),
            12,
        )
    }

    private suspend fun saveNetworkGlobalOptionsConfig(
        client: OpenWrtClient,
        session: String,
        options: NetworkGlobalOptions,
    ): String {
        val sectionName = options.sectionName.ifBlank { "globals" }
        val values = JSONObject()
            .put("multipath", if (options.multipath) "1" else "0")
            .put("tcp_l3mdev", if (options.tcpL3mdev) "1" else "0")
            .put("udp_l3mdev", if (options.udpL3mdev) "1" else "0")
            .put("packet_steering", options.packetSteering.ifBlank { "1" })
        options.ulaPrefix.trim().takeIf { it.isNotBlank() }?.let { values.put("ula_prefix", it) }
        options.dhcpDefaultDuid.trim().takeIf { it.isNotBlank() }?.let { values.put("dhcp_default_duid", it) }
        options.steeringFlows.trim().takeIf { it.isNotBlank() }?.let { values.put("steering_flows", it) }

        val existing = options.sectionName.takeIf { it.isNotBlank() }
        val commands = mutableListOf<UbusCommand>()
        if (existing.isNullOrBlank()) {
            commands += UbusCommand(
                "uci",
                "add",
                JSONObject()
                    .put("config", "network")
                    .put("type", "globals")
                    .put("name", sectionName)
                    .put("values", values),
            )
        } else {
            networkGlobalOptionKeys().forEach { option ->
                commands += UbusCommand(
                    "uci",
                    "delete",
                    JSONObject().put("config", "network").put("section", existing).put("option", option),
                )
            }
            commands += UbusCommand(
                "uci",
                "set",
                JSONObject()
                    .put("config", "network")
                    .put("section", existing)
                    .put("values", values),
            )
        }
        commands += UbusCommand("uci", "commit", JSONObject().put("config", "network"))
        val results = client.callUbus(session, commands, 12)
        val importantResults = if (existing.isNullOrBlank()) results.take(1) else results.drop(networkGlobalOptionKeys().size).take(1)
        return if (importantResults.all { it.resultCode == 0 }) {
            s(R.string.msg_network_global_options_saved)
        } else {
            s(R.string.msg_service_action_failed, s(R.string.network_global_options), s(R.string.action_save), importantResults.joinToString { it.json.toString() })
        }
    }

    private suspend fun saveNetworkDeviceConfig(
        client: OpenWrtClient,
        session: String,
        draft: NetworkDeviceDraft,
    ): String {
        val sectionName = draft.sectionName.takeIf { it.isNotBlank() }
        val values = networkDeviceValues(draft)
        val cleanupOptions = listOf("name", "type", "macaddr", "mtu", "txqueuelen", "ports")
        val commands = mutableListOf<UbusCommand>()
        if (sectionName.isNullOrBlank()) {
            commands += UbusCommand(
                "uci",
                "add",
                JSONObject()
                    .put("config", "network")
                    .put("type", "device")
                    .put("name", networkDeviceSectionName(draft.name))
                    .put("values", values),
            )
        } else {
            cleanupOptions.forEach { option ->
                commands += UbusCommand(
                    "uci",
                    "delete",
                    JSONObject().put("config", "network").put("section", sectionName).put("option", option),
                )
            }
            commands += UbusCommand(
                "uci",
                "set",
                JSONObject()
                    .put("config", "network")
                    .put("section", sectionName)
                    .put("values", values),
            )
        }
        commands += UbusCommand("uci", "commit", JSONObject().put("config", "network"))
        val results = client.callUbus(session, commands, 12)
        val importantResults = if (sectionName.isNullOrBlank()) results.take(1) else results.drop(cleanupOptions.size).take(1)
        return if (importantResults.all { it.resultCode == 0 }) {
            s(R.string.msg_network_device_saved, draft.name)
        } else {
            s(R.string.msg_service_action_failed, draft.name, s(R.string.action_save), importantResults.joinToString { it.json.toString() })
        }
    }

    private fun networkDeviceValues(draft: NetworkDeviceDraft): JSONObject {
        val values = JSONObject().put("name", draft.name.trim())
        draft.type.trim().takeIf { it.isNotBlank() && it != "ethernet" }?.let { values.put("type", it) }
        draft.macaddr.trim().takeIf { it.isNotBlank() }?.let { values.put("macaddr", it) }
        draft.mtu.trim().takeIf { it.isNotBlank() }?.let { values.put("mtu", it) }
        draft.txQueueLen.trim().takeIf { it.isNotBlank() }?.let { values.put("txqueuelen", it) }
        val ports = draft.ports.split(',', '\n', ' ')
            .map { it.trim() }
            .filter { it.isNotBlank() }
        if (ports.isNotEmpty() && draft.type == "bridge") values.put("ports", JSONArray(ports))
        return values
    }

    private fun networkDeviceSectionName(name: String): String =
        "dev_${name.lowercase().replace(Regex("[^a-z0-9_]+"), "_").trim('_').ifBlank { "device" }}"

    private suspend fun loadNetworkDeviceItems(client: OpenWrtClient, session: String): List<NetworkDeviceItem> {
        val results = client.callUbus(
            session,
            listOf(
                UbusCommand("luci-rpc", "getNetworkDevices"),
                UbusCommand("uci", "get", JSONObject().put("config", "network")),
            ),
            8,
        )
        val devices = results.getOrNull(0)?.payload as? JSONObject
        val configPayload = results.getOrNull(1)?.payload as? JSONObject
        val deviceConfigs = networkConfigSectionsByType(configPayload, "device")
        val interfaceConfigs = networkConfigSectionsByType(configPayload, "interface")
        val bridgeVlans = networkConfigSectionsByType(configPayload, "bridge-vlan")
        val configuredNames = deviceConfigs.mapNotNull { (sectionName, section) ->
            section.optString("name")
                .ifBlank { if (!sectionName.startsWith("@") && !sectionName.startsWith("cfg")) sectionName else "" }
                .takeIf { it.isNotBlank() }
        }.toSet()
        val bridgeInterfaceDevices = interfaceConfigs.values
            .filter { it.optString("type") == "bridge" }
            .mapNotNull { it.optString("device").ifBlank { it.optString("ifname") }.takeIf { name -> name.isNotBlank() } }
            .toSet()
        val names = buildList {
            configuredNames.sorted().forEach { add(it) }
            devices?.keys()?.asSequence()?.sorted()?.forEach { name ->
                if (name !in configuredNames && name !in bridgeInterfaceDevices) add(name)
            }
        }
        return names.distinct().map { name ->
            val runtime = devices?.optJSONObject(name)
            val configEntry = deviceConfigs.entries.firstOrNull { (sectionName, section) ->
                section.optString("name") == name || sectionName == name
            }
            val config = configEntry?.value
            val stats = runtime?.optJSONObject("stats")
            val type = config?.optString("type").orEmpty()
                .ifBlank { runtime?.optString("type").orEmpty() }
                .ifBlank { if (runtime?.optBooleanCompat("bridge") == true) "bridge" else "" }
            val ports = jsonValueText(config?.opt("ports"))
                .ifBlank { jsonValueText(runtime?.opt("ports")) }
                .ifBlank { jsonValueText(runtime?.opt("bridge-members")) }
            val macaddr = jsonValueText(config?.opt("macaddr")).ifBlank { jsonValueText(runtime?.opt("macaddr")) }
            val mtu = jsonValueText(config?.opt("mtu")).ifBlank { jsonValueText(runtime?.opt("mtu")) }
            val txQueueLen = jsonValueText(config?.opt("txqueuelen")).ifBlank { jsonValueText(runtime?.opt("txqueuelen")) }
            val vlanRows = bridgeVlans.values
                .filter { it.optString("device") == name }
                .joinToString("\n") { vlan ->
                    listOfNotNull(
                        vlan.optString("vlan").takeIf { it.isNotBlank() }?.let { "vlan $it" },
                        jsonValueText(vlan.opt("ports")).takeIf { it.isNotBlank() },
                    ).joinToString(": ")
                }
            val rows = buildList {
                add(InfoRow(s(R.string.label_type), networkDeviceTypeText(type)))
                add(InfoRow(s(R.string.label_status), if (runtime?.optBooleanCompat("up") == true) s(R.string.status_up) else s(R.string.status_down)))
                add(InfoRow(s(R.string.label_carrier), if (runtime?.optBooleanCompat("carrier") == true) s(R.string.status_present) else s(R.string.status_absent)))
                add(InfoRow(s(R.string.label_mac), macaddr))
                add(InfoRow(s(R.string.network_label_mtu), mtu))
                add(InfoRow(s(R.string.network_label_tx_queue_len), txQueueLen))
                add(InfoRow("IPv6", jsonValueText(runtime?.opt("ipv6")).ifBlank { jsonValueText(config?.opt("ipv6")) }))
                add(InfoRow(s(R.string.network_label_ports), ports))
                add(InfoRow(s(R.string.network_label_bridge_vlans), vlanRows))
                if (stats != null) {
                    add(InfoRow(s(R.string.label_received), "${formatBytes(stats.optLong("rx_bytes"))} (${stats.optLong("rx_packets")} ${s(R.string.label_packets)})"))
                    add(InfoRow(s(R.string.label_sent), "${formatBytes(stats.optLong("tx_bytes"))} (${stats.optLong("tx_packets")} ${s(R.string.label_packets)})"))
                }
                configEntry?.key?.takeIf { it.isNotBlank() }?.let { add(InfoRow("UCI", it)) }
            }.filter { it.value.isNotBlank() && it.value != "0" }
            NetworkDeviceItem(
                sectionName = configEntry?.key.orEmpty(),
                name = name,
                type = type.ifBlank { "ethernet" },
                up = runtime?.optBooleanCompat("up") == true,
                carrier = runtime?.optBooleanCompat("carrier") == true,
                configured = config != null,
                runtimeOnly = config == null,
                macaddr = macaddr,
                mtu = mtu,
                txQueueLen = txQueueLen,
                ports = ports,
                rows = rows,
            )
        }
    }

    private suspend fun loadNetworkBridgeVlanSections(client: OpenWrtClient, session: String, deviceName: String): List<String> {
        val payload = client.callUbus(
            session,
            listOf(UbusCommand("uci", "get", JSONObject().put("config", "network"))),
            8,
        ).firstOrNull()?.payload as? JSONObject
        return networkConfigSectionsByType(payload, "bridge-vlan")
            .filterValues { it.optString("device") == deviceName }
            .keys
            .toList()
    }

    private fun networkDeviceTypeText(type: String): String = when (type) {
        "" -> s(R.string.network_device_not_present)
        "8021q" -> s(R.string.network_device_vlan_8021q)
        "8021ad" -> s(R.string.network_device_vlan_8021ad)
        "bonding" -> s(R.string.network_device_bonding)
        "bridge" -> s(R.string.network_device_bridge)
        "tunnel" -> s(R.string.network_device_tunnel)
        "macvlan" -> s(R.string.network_device_macvlan)
        "veth" -> s(R.string.network_device_veth)
        "vrf" -> s(R.string.network_device_vrf)
        else -> s(R.string.network_device_ethernet)
    }

    private suspend fun loadNetworkGlobalOptions(client: OpenWrtClient, session: String): NetworkGlobalOptions {
        val result = client.callUbus(
            session,
            listOf(UbusCommand("uci", "get", JSONObject().put("config", "network"))),
            8,
        ).firstOrNull()
        val (sectionName, section) = networkGlobalConfigSection(result?.payload as? JSONObject)
        val options = NetworkGlobalOptions(
            sectionName = sectionName,
            ulaPrefix = jsonValueText(section?.opt("ula_prefix")),
            dhcpDefaultDuid = jsonValueText(section?.opt("dhcp_default_duid")),
            multipath = section?.optBooleanCompat("multipath") == true,
            tcpL3mdev = section?.optBooleanCompat("tcp_l3mdev") == true,
            udpL3mdev = section?.optBooleanCompat("udp_l3mdev") == true,
            packetSteering = jsonValueText(section?.opt("packet_steering")).ifBlank { "1" },
            steeringFlows = jsonValueText(section?.opt("steering_flows")),
        )
        val rows = buildList {
            add(InfoRow(s(R.string.network_label_ula_prefix), options.ulaPrefix))
            add(InfoRow(s(R.string.network_label_dhcp_default_duid), options.dhcpDefaultDuid))
            add(InfoRow(s(R.string.network_label_multipath), enabledText(options.multipath)))
            add(InfoRow(s(R.string.network_label_tcp_l3mdev), enabledText(options.tcpL3mdev)))
            add(InfoRow(s(R.string.network_label_udp_l3mdev), enabledText(options.udpL3mdev)))
            add(InfoRow(s(R.string.network_label_packet_steering), packetSteeringText(options.packetSteering)))
            add(InfoRow(s(R.string.network_label_steering_flows), options.steeringFlows))
            section?.keys()?.asSequence()
                ?.filterNot { it.startsWith(".") || it in networkGlobalOptionKeys() }
                ?.forEach { key -> add(InfoRow(key, jsonValueText(section.opt(key)))) }
        }.filter { it.value.isNotBlank() }
        return options.copy(rows = rows)
    }

    private fun networkGlobalOptionKeys(): Set<String> = setOf(
        "ula_prefix",
        "dhcp_default_duid",
        "multipath",
        "tcp_l3mdev",
        "udp_l3mdev",
        "packet_steering",
        "steering_flows",
    )

    private fun packetSteeringText(value: String): String = when (value) {
        "0" -> s(R.string.status_disabled)
        "2" -> s(R.string.network_packet_steering_all_cpus)
        else -> s(R.string.status_enabled)
    }

    private suspend fun loadInterfaceItems(client: OpenWrtClient, session: String): List<InterfaceItem> {
        val results = client.callUbus(
            session,
            listOf(
                UbusCommand("network.interface", "dump"),
                UbusCommand("luci-rpc", "getNetworkDevices"),
                UbusCommand("uci", "get", JSONObject().put("config", "network")),
            ),
            8,
        )
        val payload = results.getOrNull(0)?.payload as? JSONObject ?: return emptyList()
        val devices = results.getOrNull(1)?.payload as? JSONObject
        val configs = networkInterfaceConfigSections(results.getOrNull(2)?.payload as? JSONObject)
        val interfaces = payload.optJSONArray("interface") ?: return emptyList()
        val runtimeItems = List(interfaces.length()) { idx ->
            val item = interfaces.getJSONObject(idx)
            val name = item.optString("interface")
            val config = configs[name]
            val deviceName = item.optString("l3_device").ifBlank { item.optString("device") }
                .ifBlank { config?.optString("device").orEmpty() }
                .ifBlank { config?.optString("ifname").orEmpty() }
            val device = devices?.optJSONObject(deviceName)
            val stats = device?.optJSONObject("stats")
            val ipv4 = addressListText(item.optJSONArray("ipv4-address"), "address", "mask")
            val ipv6 = addressListText(item.optJSONArray("ipv6-address"), "address", "mask")
            val ipv6pd = addressListText(item.optJSONArray("ipv6-prefix"), "address", "mask")
                .ifBlank { addressListText(item.optJSONArray("ipv6-prefix-assignment"), "address", "mask") }
            val rows = buildList {
                add(InfoRow(s(R.string.label_protocol), protocolText(item.optString("proto")).ifBlank { item.optString("proto") }))
                add(InfoRow(s(R.string.label_device), deviceName.ifBlank { item.optString("device") }))
                add(InfoRow(s(R.string.label_carrier), if (device?.optBoolean("carrier") == false) s(R.string.status_absent) else s(R.string.status_present)))
                if (item.optInt("uptime") > 0) add(InfoRow(s(R.string.label_up), formatDuration(item.optInt("uptime"))))
                add(InfoRow(s(R.string.label_mac), deviceMacAddress(deviceName, item, device, emptyMap())))
                if (stats != null) {
                    add(InfoRow(s(R.string.label_received), "${formatBytes(stats.optLong("rx_bytes"))} (${stats.optLong("rx_packets")} ${s(R.string.label_packets)})"))
                    add(InfoRow(s(R.string.label_sent), "${formatBytes(stats.optLong("tx_bytes"))} (${stats.optLong("tx_packets")} ${s(R.string.label_packets)})"))
                }
                add(InfoRow("IPv4", ipv4))
                add(InfoRow("IPv6", ipv6))
                add(InfoRow("IPv6-PD", ipv6pd))
                val dns = item.optJSONArray("dns-server")
                if (dns != null && dns.length() > 0) add(InfoRow(s(R.string.label_dns), jsonValueText(dns)))
                config?.opt("dns")?.let { dnsConfig ->
                    val dnsText = jsonValueText(dnsConfig)
                    if (dnsText.isNotBlank() && dns == null) add(InfoRow(s(R.string.label_dns), dnsText))
                }
                defaultGateway(item.optJSONArray("route")).takeIf { it.isNotBlank() }?.let {
                    add(InfoRow(s(R.string.label_gateway), it))
                }
                if (item.optBoolean("dynamic")) add(InfoRow(s(R.string.label_information), s(R.string.network_dynamic_interface)))
                if (item.optBoolean("disabled") || config?.optString("disabled") == "1") add(InfoRow(s(R.string.label_information), s(R.string.network_interface_disabled)))
                if (config?.optString("auto") == "0") add(InfoRow(s(R.string.label_information), s(R.string.network_not_started_on_boot)))
            }.filter { it.value.isNotBlank() && it.value != "0" }
            InterfaceItem(
                name = name,
                device = deviceName,
                protocol = config?.optString("proto").orEmpty().ifBlank { item.optString("proto") },
                up = item.optBoolean("up"),
                uptimeSeconds = item.optInt("uptime"),
                address = ipv4.lineSequence().firstOrNull().orEmpty(),
                configured = config != null,
                dynamic = item.optBoolean("dynamic"),
                disabled = item.optBoolean("disabled") || config?.optString("disabled") == "1",
                autoStart = config?.optString("auto") != "0",
                rows = rows,
            )
        }
        val runtimeNames = runtimeItems.map { it.name }.toSet()
        val configOnlyItems = configs
            .filterKeys { it !in runtimeNames && it != "loopback" }
            .map { (name, config) ->
                val deviceName = config.optString("device").ifBlank { config.optString("ifname") }
                val rows = buildList {
                    add(InfoRow(s(R.string.label_protocol), protocolText(config.optString("proto")).ifBlank { config.optString("proto") }))
                    add(InfoRow(s(R.string.label_device), deviceName))
                    config.optString("ipaddr").takeIf { it.isNotBlank() }?.let { add(InfoRow("IPv4", it)) }
                    config.optString("netmask").takeIf { it.isNotBlank() }?.let { add(InfoRow(s(R.string.network_label_netmask), it)) }
                    config.optString("gateway").takeIf { it.isNotBlank() }?.let { add(InfoRow(s(R.string.label_gateway), it)) }
                    jsonValueText(config.opt("dns")).takeIf { it.isNotBlank() }?.let { add(InfoRow(s(R.string.label_dns), it)) }
                    if (config.optString("disabled") == "1") add(InfoRow(s(R.string.label_information), s(R.string.network_interface_disabled)))
                    if (config.optString("auto") == "0") add(InfoRow(s(R.string.label_information), s(R.string.network_not_started_on_boot)))
                }.filter { it.value.isNotBlank() && it.value != "0" }
                InterfaceItem(
                    name = name,
                    device = deviceName,
                    protocol = config.optString("proto"),
                    up = false,
                    uptimeSeconds = 0,
                    address = config.optString("ipaddr"),
                    configured = true,
                    dynamic = false,
                    disabled = config.optString("disabled") == "1",
                    autoStart = config.optString("auto") != "0",
                    rows = rows,
                )
            }
        return (runtimeItems + configOnlyItems).sortedBy { it.name }
    }

    private fun networkInterfaceConfigSections(payload: JSONObject?): Map<String, JSONObject> {
        return networkConfigSectionsByType(payload, "interface")
    }

    private fun networkConfigSectionsByType(payload: JSONObject?, typeName: String): Map<String, JSONObject> {
        val values = payload?.optJSONObject("values") ?: payload ?: return emptyMap()
        return values.keys().asSequence().mapNotNull { name ->
            val section = values.optJSONObject(name) ?: return@mapNotNull null
            val type = section.optString(".type").ifBlank { section.optString("type") }
            if (!type.equals(typeName, ignoreCase = true)) return@mapNotNull null
            name to section
        }.toMap()
    }

    private fun networkGlobalConfigSection(payload: JSONObject?): Pair<String, JSONObject?> {
        val values = payload?.optJSONObject("values") ?: payload ?: return "" to null
        return values.keys().asSequence().firstNotNullOfOrNull { name ->
            val section = values.optJSONObject(name) ?: return@firstNotNullOfOrNull null
            val type = section.optString(".type").ifBlank { section.optString("type") }
            if (type.equals("globals", ignoreCase = true) || name.equals("globals", ignoreCase = true)) {
                name to section
            } else {
                null
            }
        } ?: ("" to null)
    }

    private fun InterfaceItem.toNetworkInterfaceDraft(): NetworkInterfaceDraft {
        val rowsByKey = rows.associateBy { it.label }
        return NetworkInterfaceDraft(
            name = name,
            protocol = protocol.ifBlank { "dhcp" },
            device = device,
            ipaddr = rowsByKey["IPv4"]?.value?.lineSequence()?.firstOrNull()?.substringBefore("/")?.trim().orEmpty(),
            gateway = rowsByKey[s(R.string.label_gateway)]?.value.orEmpty(),
            dns = rowsByKey[s(R.string.label_dns)]?.value.orEmpty(),
            disabled = disabled,
            autoStart = autoStart,
        )
    }

    private suspend fun loadDhcpDnsSections(client: OpenWrtClient, session: String): List<OverviewSection> {
        val results = client.callUbus(
            session,
            listOf(
                UbusCommand("luci-rpc", "getDHCPLeases"),
                UbusCommand("uci", "get", JSONObject().put("config", "dhcp")),
                UbusCommand("service", "list"),
            ),
            10,
        )
        val leasesPayload = results.getOrNull(0)?.payload
        val dhcpConfig = results.getOrNull(1)?.payload as? JSONObject
        val servicePayload = results.getOrNull(2)?.payload as? JSONObject
        val sections = mutableListOf<OverviewSection>()
        dhcpLeaseSections(dhcpLeasesFromPayload(leasesPayload), dhcp6LeasesFromPayload(leasesPayload)).forEach { sections += it }
        dhcpConfigSections(dhcpConfig, servicePayload).forEach { sections += it }
        return sections
    }

    private suspend fun loadWifiClientItems(client: OpenWrtClient, session: String, device: Device): List<WifiClientItem> {
        val hostHints = client.callUbus(session, listOf(UbusCommand("luci-rpc", "getHostHints")), 8)
            .firstOrNull()?.payload as? JSONObject ?: JSONObject()
        val leases = client.callUbus(session, listOf(UbusCommand("luci-rpc", "getDHCPLeases")), 8)
            .firstOrNull()?.payload
        updateDhcpCache(dhcpLeasesFromPayload(leases))
        val interfaces = if (device.wifiDevices.isEmpty()) listOf("") else device.wifiDevices
        return interfaces.flatMap { ifname ->
            val command = if (ifname.isBlank()) UbusCommand("iwinfo", "assoclist") else UbusCommand("iwinfo", "assoclist", JSONObject().put("device", ifname))
            val payload = client.callUbus(session, listOf(command), 8).firstOrNull()?.payload as? JSONObject ?: return@flatMap emptyList()
            val results = payload.optJSONArray("results") ?: JSONArray()
            List(results.length()) { idx ->
                val item = results.getJSONObject(idx)
                val mac = item.optString("mac")
                val hint = hostHints.optJSONObject(mac)
                val ipaddrs = hint?.optJSONArray("ipaddrs")
                val ip = if (ipaddrs != null && ipaddrs.length() > 0) ipaddrs.optString(0) else ""
                WifiClientItem(
                    interfaceName = ifname.ifBlank { item.optString("ifname").ifBlank { "wlan0" } },
                    mac = mac,
                    hostname = hint?.optString("name").orEmpty(),
                    ipAddress = ip,
                    signal = item.optInt("signal"),
                    connectedSeconds = item.optInt("connected_time"),
                )
            }
        }.sortedWith(compareBy<WifiClientItem> { it.interfaceName }.thenBy { it.mac })
    }

    private fun commandsFor(type: OverviewType, device: Device): List<UbusCommand> = when (type) {
        OverviewType.SystemInfo -> listOf(
            UbusCommand("system", "info"),
            UbusCommand("system", "board"),
            UbusCommand("luci-rpc", "getDHCPLeases"),
            UbusCommand("luci", "getVersion"),
            UbusCommand("luci", "getUnixtime"),
            UbusCommand("luci", "getMountPoints"),
            UbusCommand("luci", "getBuiltinEthernetPorts"),
            UbusCommand("luci-rpc", "getNetworkDevices"),
            UbusCommand("luci-rpc", "getWirelessDevices"),
            UbusCommand("network.interface", "dump"),
            UbusCommand("luci", "getOdhcp6cStats"),
            fileReadCommand("/proc/sys/net/netfilter/nf_conntrack_count"),
            fileReadCommand("/proc/sys/net/netfilter/nf_conntrack_max"),
            fileExecCommand("/bin/sh", "-c", "for d in /sys/class/net/*; do n=${'$'}{d##*/}; [ \"${'$'}n\" = lo ] && continue; a=${'$'}(/bin/cat \"${'$'}d/address\" 2>/dev/null); [ -n \"${'$'}a\" ] && printf '%s %s\\n' \"${'$'}n\" \"${'$'}a\"; done"),
        )
        OverviewType.NetworkStatus -> listOf(UbusCommand("network.interface", "dump"))
        OverviewType.NetworkTraffic -> listOf(UbusCommand("luci-rpc", "getNetworkDevices"), UbusCommand("network.interface", "dump"))
        OverviewType.WifiStatus -> buildList {
            add(UbusCommand("luci-rpc", "getHostHints"))
            add(UbusCommand("luci-rpc", "getWirelessDevices"))
            add(UbusCommand("luci-rpc", "getDHCPLeases"))
            if (device.wifiDevices.isEmpty()) {
                add(UbusCommand("iwinfo", "assoclist"))
            } else {
                device.wifiDevices.forEach { add(UbusCommand("iwinfo", "assoclist", JSONObject().put("device", it))) }
            }
        }
        OverviewType.DhcpLeases -> listOf(UbusCommand("luci-rpc", "getDHCPLeases"))
        OverviewType.ActiveConnections -> listOf(UbusCommand("luci", "getConntrackList"))
        OverviewType.Firewall -> listOf(
            UbusCommand("uci", "get", JSONObject().put("config", "firewall")),
            fileExecCommand("/usr/sbin/nft", "--terse", "--json", "list", "ruleset"),
            fileExecCommand("/bin/sh", "-c", "if [ -x /usr/sbin/iptables-legacy-save ]; then /usr/sbin/iptables-legacy-save; elif [ -x /usr/sbin/iptables-save ]; then /usr/sbin/iptables-save; fi"),
            fileExecCommand("/bin/sh", "-c", "if [ -x /usr/sbin/ip6tables-legacy-save ]; then /usr/sbin/ip6tables-legacy-save; elif [ -x /usr/sbin/ip6tables-save ]; then /usr/sbin/ip6tables-save; fi"),
            fileExecCommand("/bin/sh", "-c", "for t in filter nat mangle raw; do echo \"## table ${'$'}t\"; /usr/sbin/iptables -w -nvxL -t \"${'$'}t\" 2>/dev/null; done"),
            fileExecCommand("/bin/sh", "-c", "if [ -x /usr/sbin/ip6tables ]; then for t in filter nat mangle raw; do echo \"## table ${'$'}t\"; /usr/sbin/ip6tables -w -nvxL -t \"${'$'}t\" 2>/dev/null; done; fi"),
        )
        OverviewType.Routes -> listOf(
            UbusCommand("network.interface", "dump"),
            fileExecCommand("/sbin/ip", "-4", "neigh", "show"),
            fileExecCommand("/sbin/ip", "-4", "route", "show", "table", "all"),
            fileExecCommand("/sbin/ip", "-4", "rule", "show"),
            fileExecCommand("/sbin/ip", "-6", "neigh", "show"),
            fileExecCommand("/sbin/ip", "-6", "route", "show", "table", "all"),
            fileExecCommand("/sbin/ip", "-6", "rule", "show"),
        )
        OverviewType.SystemLog -> systemLogCommands(lines = 1000)
        OverviewType.KernelLog -> listOf(fileExecCommand("/bin/dmesg", "-r"))
        OverviewType.Processes -> listOf(UbusCommand("luci", "getProcessList"), fileExecCommand("/bin/ps", "w"))
        OverviewType.ChannelAnalysis -> buildList {
            add(UbusCommand("luci-rpc", "getWirelessDevices"))
            if (device.wifiDevices.isEmpty()) {
                add(UbusCommand("iwinfo", "scan"))
            } else {
                device.wifiDevices.forEach { add(UbusCommand("iwinfo", "scan", JSONObject().put("device", it))) }
            }
        }
        OverviewType.RealtimeLoad -> listOf(UbusCommand("system", "info"))
    }

    private fun fileExecCommand(command: String, vararg params: String): UbusCommand =
        UbusCommand(
            "file",
            "exec",
            JSONObject()
                .put("command", command)
                .put("params", JSONArray(params.toList()))
                .put("env", JSONObject.NULL),
        )

    private fun systemLogCommands(lines: Int): List<UbusCommand> = listOf(
        UbusCommand("log", "read", JSONObject().put("lines", lines).put("oneshot", true).put("stream", false)),
        fileExecCommand("/bin/sh", "-c", syslogFallbackScript()),
    )

    private fun syslogFallbackScript(): String =
        "log_file=\$(uci -q get system.@system[0].log_file 2>/dev/null); " +
            "if [ -n \"\$log_file\" ] && [ -f \"\$log_file\" ]; then /bin/cat \"\$log_file\"; " +
            "elif [ -x /usr/libexec/syslog-wrapper ]; then /usr/libexec/syslog-wrapper; " +
            "elif [ -x /sbin/logread ]; then /sbin/logread -e ^; " +
            "else /usr/sbin/logread -e ^; fi"

    private fun fileReadCommand(path: String): UbusCommand =
        UbusCommand("file", "read", JSONObject().put("path", path))

    private fun formatOverview(
        type: OverviewType,
        results: List<UbusResult>,
        device: Device,
        card: OverviewCard,
        rrdns: JSONObject? = null,
    ): Triple<String, List<String>, List<OverviewSection>> {
        if (type != OverviewType.SystemLog && results.any { it.status != ReplyStatus.Ok }) {
            return Triple(results.first { it.status != ReplyStatus.Ok }.status.displayError(), emptyList(), emptyList())
        }
        val content = when (type) {
            OverviewType.SystemInfo -> {
                val info = results.getOrNull(0)?.payload as? JSONObject
                val board = results.getOrNull(1)?.payload as? JSONObject
                val memory = info?.optJSONObject("memory")
                val swap = info?.optJSONObject("swap")
                val total = memory?.optLong("total") ?: 0L
                val free = memory?.optLong("free") ?: 0L
                val buffered = memory?.optLong("buffered") ?: 0L
                val cached = memory?.optLong("cached") ?: 0L
                val available = memory?.optLong("available")?.takeIf { it > 0 } ?: (free + buffered)
                val used = total - free
                val load = info?.optJSONArray("load")
                val leases = dhcpLeasesFromPayload(results.getOrNull(2)?.payload)
                val leases6 = dhcp6LeasesFromPayload(results.getOrNull(2)?.payload)
                updateDhcpCache(leases)
                val luciVersion = results.getOrNull(3)?.payload as? JSONObject
                val unixTime = results.getOrNull(4)?.payload
                val mounts = arrayFromPayload(results.getOrNull(5)?.payload)
                val builtinPorts = arrayFromPayload(results.getOrNull(6)?.payload)
                val devices = results.getOrNull(7)?.payload as? JSONObject
                val wireless = results.getOrNull(8)?.payload as? JSONObject
                val interfaces = (results.getOrNull(9)?.payload as? JSONObject)?.optJSONArray("interface")
                val conntrackCount = fileReadText(results.getOrNull(11)).trim().toLongOrNull()
                val conntrackMax = fileReadText(results.getOrNull(12)).trim().toLongOrNull()
                val sysfsMacs = parseSysfsMacs(execText(results.getOrNull(13)))
                val loadText = if (load != null) {
                    List(load.length()) { idx -> "%.2f".format(load.optDouble(idx) / 65536.0) }.joinToString(" , ")
                } else ""
                val release = board?.optJSONObject("release")
                val luciVersionText = luciVersion?.let { version ->
                    listOf(version.optString("branch"), version.optString("revision"))
                        .filter { it.isNotBlank() }
                        .joinToString(" ")
                }.orEmpty()
                val firmware = listOf(release?.optString("description").orEmpty(), luciVersionText)
                    .filter { it.isNotBlank() }
                    .joinToString(" / ")
                val systemRows = buildList {
                    add(InfoRow(s(R.string.label_hostname), board?.optString("hostname").orEmpty()))
                    add(InfoRow(s(R.string.label_model), board?.optString("model").orEmpty()))
                    add(InfoRow(s(R.string.label_architecture), board?.optString("system").orEmpty()))
                    add(InfoRow(s(R.string.label_target), release?.optString("target").orEmpty()))
                    add(InfoRow(s(R.string.label_firmware), firmware))
                    add(InfoRow(s(R.string.label_kernel), board?.optString("kernel").orEmpty()))
                    add(InfoRow(s(R.string.label_local_time), formatUnixTime(unixTime)))
                    add(InfoRow(s(R.string.label_up), formatDuration(info?.optInt("uptime") ?: 0)))
                    if (loadText.isNotBlank()) add(InfoRow(s(R.string.label_load), loadText))
                }.filter { it.value.isNotBlank() }
                val memoryRows = buildList {
                    add(InfoRow(s(R.string.label_total_available), usageText(available, total)))
                    add(InfoRow(s(R.string.label_used), usageText(used, total)))
                    if (buffered > 0) add(InfoRow(s(R.string.label_buffered), usageText(buffered, total)))
                    if (cached > 0) add(InfoRow(s(R.string.label_cached), usageText(cached, total)))
                    val swapTotal = swap?.optLong("total") ?: 0L
                    val swapFree = swap?.optLong("free") ?: 0L
                    if (swapTotal > 0) add(InfoRow(s(R.string.label_swap_free), usageText(swapFree, swapTotal)))
                }.filter { it.value.isNotBlank() }
                val storageRows = storageRows(info, mounts)
                val networkRows = networkStatusRows(interfaces, devices, sysfsMacs, conntrackCount, conntrackMax)
                val sections = mutableListOf<OverviewSection>()
                if (systemRows.isNotEmpty()) sections += OverviewSection(s(R.string.label_system), systemRows)
                if (memoryRows.isNotEmpty()) sections += OverviewSection(s(R.string.label_memory), memoryRows)
                if (storageRows.isNotEmpty()) sections += OverviewSection(s(R.string.label_storage), storageRows)
                portSections(builtinPorts, devices).forEach { sections += it }
                if (networkRows.isNotEmpty()) sections += OverviewSection(s(R.string.overview_network_status), networkRows)
                dhcpLeaseSections(leases, leases6).forEach { sections += it }
                wirelessSummarySections(wireless).forEach { sections += it }
                sectionsToContent(sections)
            }
            OverviewType.NetworkStatus -> formatNetworkStatus(card, results)
            OverviewType.NetworkTraffic -> formatNetworkTraffic(card, results)
            OverviewType.WifiStatus -> formatWifiStatus(results, device)
            OverviewType.DhcpLeases -> {
                val leases = dhcpLeasesFromPayload(results.firstOrNull()?.payload)
                val leases6 = dhcp6LeasesFromPayload(results.firstOrNull()?.payload)
                updateDhcpCache(leases)
                if (leases == null && leases6 == null) {
                    sectionsToContent(emptyList(), s(R.string.msg_no_dhcp_lease_data))
                } else {
                    val sections = mutableListOf<OverviewSection>()
                    leases?.let { leaseArray ->
                        for (idx in 0 until leaseArray.length()) {
                            val item = leaseArray.getJSONObject(idx)
                        val expires = item.optInt("expires", -1)
                            sections += OverviewSection(
                                item.optString("hostname").ifBlank { item.optString("ipaddr") },
                                listOf(
                                    InfoRow(s(R.string.label_interface), item.optString("interface")),
                                    InfoRow("IPv4", item.optString("ipaddr")),
                                    InfoRow(s(R.string.label_mac), item.optString("macaddr")),
                                    InfoRow("DUID", item.optString("duid")),
                                    InfoRow("IAID", item.optString("iaid")),
                                    InfoRow(s(R.string.label_expires), leaseExpiryText(item.opt("expires"))),
                                ).filter { it.value.isNotBlank() },
                            )
                        }
                    }
                    leases6?.let { leaseArray ->
                        for (idx in 0 until leaseArray.length()) {
                            val item = leaseArray.getJSONObject(idx)
                            sections += OverviewSection(
                                item.optString("hostname").ifBlank { item.optString("ip6addr") },
                                listOf(
                                    InfoRow(s(R.string.label_interface), item.optString("interface")),
                                    InfoRow("IPv6", jsonValueText(item.optJSONArray("ip6addrs") ?: item.opt("ip6addr"))),
                                    InfoRow(s(R.string.label_mac), item.optString("macaddr")),
                                    InfoRow("DUID", item.optString("duid")),
                                    InfoRow("IAID", item.optString("iaid")),
                                    InfoRow(s(R.string.label_expires), leaseExpiryText(item.opt("expires"))),
                                ).filter { it.value.isNotBlank() },
                            )
                        }
                    }
                    sectionsToContent(sections)
                }
            }
            OverviewType.ActiveConnections -> formatActiveConnections(card, results, rrdns)
            OverviewType.Firewall -> formatFirewall(results)
            OverviewType.Routes -> formatRoutes(results)
            OverviewType.SystemLog -> formatSystemLog(results)
            OverviewType.KernelLog -> formatExecText(results, stripKernelPriority = false)
            OverviewType.Processes -> formatProcesses(results)
            OverviewType.ChannelAnalysis -> formatChannelAnalysis(results, device)
            OverviewType.RealtimeLoad -> formatRealtimeLoad(results)
        }
        val text = content.first.ifBlank { s(R.string.msg_no_data) }
        return Triple(text, configOptionsFor(type, results), content.second)
    }

    private fun formatNetworkStatus(card: OverviewCard, results: List<UbusResult>): Pair<String, List<OverviewSection>> {
        val list = (results.firstOrNull()?.payload as? JSONObject)?.optJSONArray("interface") ?: return sectionsToContent(emptyList(), s(R.string.no_interface_data))
        val selected = state.value.overviewConfig[card.guid].orEmpty()
        val sections = List(list.length()) { idx -> list.getJSONObject(idx) }
            .filter { it.optBoolean("up") && it.optString("proto") != "none" && it.optString("device") != "lo" }
            .filter { selected.isEmpty() || it.optString("interface") in selected }
            .map { item ->
                val name = item.optString("interface")
                val dev = item.optString("device").ifBlank { item.optString("l3_device") }
                val rows = buildList {
                    add(InfoRow(s(R.string.label_device), dev))
                    add(InfoRow(s(R.string.label_up), formatDuration(item.optInt("uptime"))))
                    addAddressRows("IPv4", item.optJSONArray("ipv4-address"))
                    addAddressRows("IPv6", item.optJSONArray("ipv6-address"))
                    addAddressRows("IPv6-PD", item.optJSONArray("ipv6-prefix"))
                    addAddressRows("IPv6", item.optJSONArray("ipv6-prefix-assignment"))
                    val dns = item.optJSONArray("dns-server")
                    if (dns != null && dns.length() > 0) add(InfoRow(s(R.string.label_dns), List(dns.length()) { dns.optString(it) }.joinToString()))
                }
                OverviewSection(name, rows)
            }
        return sectionsToContent(sections, s(R.string.msg_no_visible_interfaces))
    }

    private fun formatNetworkTraffic(card: OverviewCard, results: List<UbusResult>): Pair<String, List<OverviewSection>> {
        val devices = results.getOrNull(0)?.payload as? JSONObject ?: return sectionsToContent(emptyList(), s(R.string.msg_no_network_device_data))
        val selected = state.value.overviewConfig[card.guid].orEmpty()
        val names = devices.keys().asSequence().toList()
        val visible = if (selected.isEmpty()) names else names.filter { it in selected }
        val now = System.currentTimeMillis()
        val sections = visible.mapNotNull { name ->
            val item = devices.optJSONObject(name) ?: return@mapNotNull null
            if (!item.optBoolean("up") || item.optJSONObject("flags")?.optBoolean("loopback") == true) return@mapNotNull null
            val stats = item.optJSONObject("stats") ?: JSONObject()
            val rx = stats.optLong("rx_bytes")
            val tx = stats.optLong("tx_bytes")
            val key = "${card.guid}:$name"
            val previous = trafficHistory[key]
            val rates = if (previous != null && now > previous.timestampMs) {
                val seconds = (now - previous.timestampMs) / 1000.0
                formatBytes(((rx - previous.rxBytes) / seconds).toLong()) + "/s" to
                    (formatBytes(((tx - previous.txBytes) / seconds).toLong()) + "/s")
            } else {
                s(R.string.msg_calculating_speed) to s(R.string.msg_calculating_speed)
            }
            trafficHistory[key] = TrafficSample(rx, tx, now)
            OverviewSection(
                name,
                listOf(
                    InfoRow(s(R.string.label_received), "${formatBytes(rx)}  ${rates.first}"),
                    InfoRow(s(R.string.label_sent), "${formatBytes(tx)}  ${rates.second}"),
                ),
            )
        }
        return sectionsToContent(sections, s(R.string.msg_no_visible_interfaces))
    }

    private fun formatActiveConnections(card: OverviewCard, results: List<UbusResult>, rrdns: JSONObject?): Pair<String, List<OverviewSection>> {
        val payload = results.firstOrNull()?.payload as? JSONObject ?: return sectionsToContent(emptyList(), s(R.string.msg_no_connection_data))
        val list = payload.optJSONArray("result") ?: return sectionsToContent(emptyList(), s(R.string.msg_no_connection_data))
        if (list.length() == 0) return sectionsToContent(emptyList(), s(R.string.msg_no_active_connections))
        val sections = List(list.length()) { idx -> list.getJSONObject(idx) }
            .filterNot { item ->
                (item.optString("src") == "127.0.0.1" && item.optString("dst") == "127.0.0.1") ||
                    (item.optString("src") == "::1" && item.optString("dst") == "::1")
            }
            .sortedByDescending { it.optLong("bytes") }
            .take(50)
            .map { item ->
                val network = item.optString("layer3").uppercase()
                val protocol = item.optString("layer4").uppercase()
                val src = endpointText(item, "src", "sport", rrdns)
                val dst = endpointText(item, "dst", "dport", rrdns)
                OverviewSection(
                    "$network / $protocol",
                    listOf(
                        InfoRow(s(R.string.label_network), network),
                        InfoRow(s(R.string.label_protocol), protocol),
                        InfoRow(s(R.string.label_source), src),
                        InfoRow(s(R.string.label_destination), dst),
                        InfoRow(s(R.string.label_transfer), formatConnectionTransfer(item)),
                    ),
                )
        }
        return sectionsToContent(sections, s(R.string.msg_no_active_connections))
    }

    private fun formatConnectionTransfer(item: JSONObject): String {
        val bytes = item.optLong("bytes")
        val packets = item.optLong("packets")
        return if (packets > 0) {
            "${formatBytes(bytes)} ($packets ${s(R.string.label_packets)})"
        } else {
            formatBytes(bytes)
        }
    }

    private fun formatFirewall(results: List<UbusResult>): Pair<String, List<OverviewSection>> {
        val config = results.getOrNull(0)?.payload as? JSONObject
        val values = config?.optJSONObject("values") ?: config
        val sections = mutableListOf<OverviewSection>()
        val firewallSections = if (values != null) {
            values.keys().asSequence()
                .mapNotNull { key -> values.optJSONObject(key)?.let { key to it } }
                .toList()
        } else {
            emptyList()
        }
        if (values != null) {
            fun count(type: String) = firewallSections.count { (_, item) -> item.optString(".type").ifBlank { item.optString("type") } == type }
            sections += OverviewSection(
                s(R.string.label_summary),
                listOf(
                    InfoRow(s(R.string.label_zones), count("zone").toString()),
                    InfoRow(s(R.string.label_forwardings), count("forwarding").toString()),
                    InfoRow(s(R.string.label_rules), count("rule").toString()),
                    InfoRow(s(R.string.label_redirects), count("redirect").toString()),
                ),
            )
            firewallSections
                .firstOrNull { (_, item) -> item.optString(".type").ifBlank { item.optString("type") } == "defaults" }
                ?.let { (_, item) ->
                    sections += OverviewSection(
                        s(R.string.label_firewall_defaults),
                        listOf(
                            InfoRow("input", item.optString("input")),
                            InfoRow("output", item.optString("output")),
                            InfoRow("forward", item.optString("forward")),
                            InfoRow("synflood_protect", item.optString("synflood_protect")),
                            InfoRow("drop_invalid", item.optString("drop_invalid")),
                            InfoRow("flow_offloading", item.optString("flow_offloading")),
                            InfoRow("flow_offloading_hw", item.optString("flow_offloading_hw")),
                        ).filter { it.value.isNotBlank() },
                    )
                }
            firewallSections
                .filter { (_, item) -> item.optString(".type").ifBlank { item.optString("type") } == "zone" }
                .sortedBy { (_, item) -> item.optString("name") }
                .forEach { (key, item) ->
                    val name = item.optString("name").ifBlank { key }
                    sections += OverviewSection(
                        name,
                        listOf(
                            InfoRow(s(R.string.label_network), jsonValueText(item.opt("network"))),
                            InfoRow("input", item.optString("input")),
                            InfoRow("output", item.optString("output")),
                            InfoRow("forward", item.optString("forward")),
                            InfoRow("masq", item.optString("masq")),
                            InfoRow("mtu_fix", item.optString("mtu_fix")),
                            InfoRow("family", item.optString("family")),
                            InfoRow("log", item.optString("log")),
                        ).filter { it.value.isNotBlank() },
                    )
                }
            firewallRuleSections(firewallSections).forEach { sections += it }
        }
        nftRulesetSections(execText(results.getOrNull(1))).forEach { sections += it }
        val iptables = execText(results.getOrNull(2)).trim()
        if (iptables.isNotBlank() && !iptables.startsWith("exit")) {
            sections += OverviewSection(
                s(R.string.label_legacy_ipv4_firewall),
                legacySaveRows(iptables).ifEmpty { listOf(InfoRow(s(R.string.label_output), iptables.lineSequence().take(80).joinToString("\n"))) },
            )
        }
        val ip6tables = execText(results.getOrNull(3)).trim()
        if (ip6tables.isNotBlank() && !ip6tables.startsWith("exit")) {
            sections += OverviewSection(
                s(R.string.label_legacy_ipv6_firewall),
                legacySaveRows(ip6tables).ifEmpty { listOf(InfoRow(s(R.string.label_output), ip6tables.lineSequence().take(80).joinToString("\n"))) },
            )
        }
        val iptablesCounters = execText(results.getOrNull(4)).trim()
        if (iptablesCounters.isNotBlank() && !iptablesCounters.startsWith("exit")) {
            sections += OverviewSection(s(R.string.label_ipv4_firewall_counters), legacyCounterRows(iptablesCounters))
        }
        val ip6tablesCounters = execText(results.getOrNull(5)).trim()
        if (ip6tablesCounters.isNotBlank() && !ip6tablesCounters.startsWith("exit")) {
            sections += OverviewSection(s(R.string.label_ipv6_firewall_counters), legacyCounterRows(ip6tablesCounters))
        }
        return sectionsToContent(sections, s(R.string.msg_no_data))
    }

    private fun firewallRuleSections(firewallSections: List<Pair<String, JSONObject>>): List<OverviewSection> {
        fun sectionType(item: JSONObject) = item.optString(".type").ifBlank { item.optString("type") }
        fun sectionName(key: String, item: JSONObject): String = item.optString("name").ifBlank {
            item.optString(".name").ifBlank { key }
        }
        fun protocolPorts(item: JSONObject): String = listOf(
            jsonValueText(item.opt("proto")).takeIf { it.isNotBlank() }?.let { "${s(R.string.label_protocol)} $it" },
            jsonValueText(item.opt("src_port")).takeIf { it.isNotBlank() }?.let { "src $it" },
            jsonValueText(item.opt("dest_port")).takeIf { it.isNotBlank() }?.let { "dest $it" },
        ).filterNotNull().joinToString(" / ")

        val forwardings = firewallSections
            .filter { (_, item) -> sectionType(item) == "forwarding" }
            .map { (key, item) ->
                InfoRow(
                    sectionName(key, item),
                    "${item.optString("src")} -> ${item.optString("dest")}".trim(),
                )
            }
        val redirects = firewallSections
            .filter { (_, item) -> sectionType(item) == "redirect" }
            .map { (key, item) ->
                val target = listOf(
                    item.optString("src").ifBlank { "*" },
                    item.optString("src_dport").ifBlank { "*" },
                    "->",
                    item.optString("dest").ifBlank { "*" },
                    item.optString("dest_ip"),
                    item.optString("dest_port"),
                ).filter { it.isNotBlank() }.joinToString(" ")
                InfoRow(sectionName(key, item), listOf(target, protocolPorts(item)).filter { it.isNotBlank() }.joinToString(" / "))
            }
        val rules = firewallSections
            .filter { (_, item) -> sectionType(item) == "rule" }
            .map { (key, item) ->
                val route = listOf(
                    item.optString("src").ifBlank { "*" },
                    "->",
                    item.optString("dest").ifBlank { "*" },
                    item.optString("target").ifBlank { "ACCEPT" },
                ).joinToString(" ")
                InfoRow(sectionName(key, item), listOf(route, protocolPorts(item)).filter { it.isNotBlank() }.joinToString(" / "))
            }

        return buildList {
            if (forwardings.isNotEmpty()) add(OverviewSection(s(R.string.label_forwardings), forwardings))
            if (redirects.isNotEmpty()) add(OverviewSection(s(R.string.label_redirects), redirects))
            if (rules.isNotEmpty()) add(OverviewSection(s(R.string.label_traffic_rules), rules))
        }
    }

    private fun nftRulesetSections(text: String): List<OverviewSection> {
        val trimmed = text.trim()
        if (trimmed.isBlank() || trimmed.startsWith("exit")) return emptyList()
        val parsed = runCatching { JSONTokener(trimmed).nextValue() as? JSONObject }.getOrNull()
        val nftables = parsed?.optJSONArray("nftables")
        if (nftables == null) {
            return listOf(OverviewSection(s(R.string.label_active_ruleset), listOf(InfoRow("nft", trimmed.lineSequence().take(100).joinToString("\n")))))
        }

        data class ChainKey(val family: String, val table: String, val chain: String)
        val tableRows = mutableListOf<InfoRow>()
        val chainRows = mutableListOf<InfoRow>()
        val ruleCounts = mutableMapOf<ChainKey, Int>()

        for (idx in 0 until nftables.length()) {
            val item = nftables.optJSONObject(idx) ?: continue
            val rule = item.optJSONObject("rule")
            if (rule != null) {
                val key = ChainKey(rule.optString("family"), rule.optString("table"), rule.optString("chain"))
                ruleCounts[key] = (ruleCounts[key] ?: 0) + 1
            }
        }
        for (idx in 0 until nftables.length()) {
            val item = nftables.optJSONObject(idx) ?: continue
            item.optJSONObject("table")?.let { table ->
                val family = table.optString("family")
                val name = table.optString("name")
                val chainCount = (0 until nftables.length()).count { chainIdx ->
                    val chain = nftables.optJSONObject(chainIdx)?.optJSONObject("chain")
                    chain?.optString("family") == family && chain.optString("table") == name
                }
                val ruleCount = ruleCounts.filterKeys { it.family == family && it.table == name }.values.sum()
                tableRows += InfoRow("$family $name", "$chainCount ${s(R.string.label_chains)} / $ruleCount ${s(R.string.label_rules)}")
            }
            item.optJSONObject("chain")?.let { chain ->
                val key = ChainKey(chain.optString("family"), chain.optString("table"), chain.optString("name"))
                val details = listOf(
                    chain.optString("type").takeIf { it.isNotBlank() }?.let { "${s(R.string.label_type)} $it" },
                    chain.optString("hook").takeIf { it.isNotBlank() }?.let { "${s(R.string.label_hook)} $it" },
                    chain.optString("policy").takeIf { it.isNotBlank() }?.let { "${s(R.string.label_policy)} $it" },
                    chain.opt("prio")?.toString()?.takeIf { it.isNotBlank() && it != "null" }?.let { "${s(R.string.label_priority)} $it" },
                    "${ruleCounts[key] ?: 0} ${s(R.string.label_rules)}",
                )
                chainRows += InfoRow("${key.family}/${key.table}/${key.chain}", details.filterNotNull().joinToString(" / "))
            }
        }

        return buildList {
            if (tableRows.isNotEmpty()) add(OverviewSection(s(R.string.label_nftables_tables), tableRows))
            if (chainRows.isNotEmpty()) add(OverviewSection(s(R.string.label_nftables_chains), chainRows))
        }
    }

    private fun legacySaveRows(text: String): List<InfoRow> {
        val tables = linkedMapOf<String, Pair<Int, Int>>()
        var table = ""
        text.lineSequence().forEach { line ->
            when {
                line.startsWith("*") -> {
                    table = line.drop(1).trim()
                    tables.putIfAbsent(table, 0 to 0)
                }
                line.startsWith(":") && table.isNotBlank() -> {
                    val current = tables[table] ?: (0 to 0)
                    tables[table] = current.first + 1 to current.second
                }
                line.startsWith("-A ") && table.isNotBlank() -> {
                    val current = tables[table] ?: (0 to 0)
                    tables[table] = current.first to current.second + 1
                }
            }
        }
        return tables.map { (name, counts) ->
            InfoRow(name, "${counts.first} ${s(R.string.label_chains)} / ${counts.second} ${s(R.string.label_rules)}")
        }
    }

    private fun legacyCounterRows(text: String): List<InfoRow> {
        val rows = mutableListOf<InfoRow>()
        var table = ""
        text.lineSequence().forEach { line ->
            val trimmed = line.trim()
            when {
                trimmed.startsWith("## table ") -> table = trimmed.removePrefix("## table ").trim()
                trimmed.startsWith("Chain ") -> {
                    val policy = Regex("""^Chain\s+(.+?)\s+\(policy\s+(\S+)\s+(\d+)\s+packets,\s+(\d+)\s+bytes\)""").find(trimmed)
                    val refs = Regex("""^Chain\s+(.+?)\s+\((\d+)\s+references\)""").find(trimmed)
                    when {
                        policy != null -> {
                            val chain = policy.groupValues[1]
                            val verdict = policy.groupValues[2]
                            val packets = policy.groupValues[3]
                            val bytes = policy.groupValues[4].toLongOrNull() ?: 0L
                            rows += InfoRow("$table/$chain", "${s(R.string.label_policy)} $verdict / $packets packets / ${formatBytes(bytes)}")
                        }
                        refs != null -> {
                            rows += InfoRow("$table/${refs.groupValues[1]}", "${refs.groupValues[2]} references")
                        }
                    }
                }
            }
        }
        return rows
    }

    private fun formatRoutes(results: List<UbusResult>): Pair<String, List<OverviewSection>> {
        val interfaces = (results.firstOrNull()?.payload as? JSONObject)?.optJSONArray("interface")
            ?: return sectionsToContent(emptyList(), s(R.string.no_interface_data))
        val sections = mutableListOf<OverviewSection>()
        val ipv4Rows = mutableListOf<InfoRow>()
        val ipv6Rows = mutableListOf<InfoRow>()
        for (idx in 0 until interfaces.length()) {
            val iface = interfaces.optJSONObject(idx) ?: continue
            val name = iface.optString("interface")
            val routes = iface.optJSONArray("route") ?: continue
            for (routeIdx in 0 until routes.length()) {
                val route = routes.optJSONObject(routeIdx) ?: continue
                val target = route.optString("target").ifBlank { "::" }
                val mask = route.opt("mask")?.toString().orEmpty()
                val destination = if (mask.isBlank()) target else "$target/$mask"
                val details = listOf(
                    route.optString("nexthop").takeIf { it.isNotBlank() }?.let { "${s(R.string.label_gateway)} $it" },
                    route.optString("source").takeIf { it.isNotBlank() }?.let { "${s(R.string.label_source)} $it" },
                    route.opt("metric")?.toString()?.takeIf { it.isNotBlank() && it != "null" }?.let { "${s(R.string.label_metric)} $it" },
                    route.opt("table")?.toString()?.takeIf { it.isNotBlank() && it != "null" }?.let { "${s(R.string.label_table)} $it" },
                ).filterNotNull().joinToString(" / ")
                val row = InfoRow(
                    label = "$name $destination",
                    value = details.ifBlank { destination },
                )
                if (target.contains(":") || route.optString("nexthop").contains(":") || route.optString("source").contains(":")) {
                    ipv6Rows += row
                } else {
                    ipv4Rows += row
                }
            }
        }
        val routeTextSections = listOf(
            "IPv4 neighbors" to emptyList<InfoRow>() to execText(results.getOrNull(1)),
            "IPv4 routes" to ipv4Rows to execText(results.getOrNull(2)),
            "IPv4 rules" to emptyList<InfoRow>() to execText(results.getOrNull(3)),
            "IPv6 neighbors" to emptyList<InfoRow>() to execText(results.getOrNull(4)),
            "IPv6 routes" to ipv6Rows to execText(results.getOrNull(5)),
            "IPv6 rules" to emptyList<InfoRow>() to execText(results.getOrNull(6)),
        )
        routeTextSections.forEach { (sectionData, text) ->
            val (title, leadingRows) = sectionData
            val normalized = text.lineSequence().filter { it.isNotBlank() }.take(80).joinToString("\n")
            val rows = leadingRows + if (normalized.isNotBlank() && !normalized.startsWith("exit")) {
                listOf(InfoRow(s(R.string.label_output), normalized))
            } else {
                emptyList()
            }
            if (rows.isNotEmpty()) {
                sections += OverviewSection(title, rows)
            }
        }
        return sectionsToContent(sections, s(R.string.msg_no_route_data))
    }

    private fun formatSystemLog(results: List<UbusResult>): Pair<String, List<OverviewSection>> {
        if (results.isNotEmpty() && results.all { it.status != ReplyStatus.Ok }) {
            return results.first().status.displayError() to emptyList()
        }
        val payload = results.firstOrNull()?.payload as? JSONObject
        val text = payload?.optJSONArray("log")?.let { log ->
            List(log.length()) { idx ->
                val item = log.optJSONObject(idx) ?: JSONObject()
                val priority = item.optInt("priority", -1)
                val facility = syslogFacilityName(priority)
                val severity = syslogSeverityName(priority)
                val prefix = if (facility.isNotBlank() && severity.isNotBlank()) "$facility.$severity: " else ""
                "[${formatSyslogTime(item.opt("time"))}] $prefix${item.optString("msg")}"
            }.joinToString("\n")
        }.orEmpty().ifBlank {
            val fallback = results.getOrNull(1)
            if (fallback?.payload is JSONObject) execText(fallback) else ""
        }
        return text.lineSequence()
            .filter { it.isNotBlank() }
            .take(1000)
            .joinToString("\n")
            .ifBlank { s(R.string.msg_no_data) } to emptyList()
    }

    private fun formatSyslogTime(value: Any?): String {
        val raw = when (value) {
            is Number -> value.toLong()
            is String -> value.toLongOrNull()
            else -> null
        } ?: return ""
        val millis = if (raw in 1..9_999_999_999L) raw * 1000L else raw
        return DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.LONG).format(Date(millis))
    }

    private fun syslogFacilityName(priority: Int): String {
        val names = listOf(
            "kern", "user", "mail", "daemon", "auth", "syslog", "lpr", "news",
            "uucp", "cron", "authpriv", "ftp", "ntp", "security", "console", "cron",
            "local0", "local1", "local2", "local3", "local4", "local5", "local6", "local7",
        )
        return if (priority >= 0) names.getOrNull(priority / 8).orEmpty() else ""
    }

    private fun syslogSeverityName(priority: Int): String {
        val names = listOf("emerg", "alert", "crit", "err", "warn", "notice", "info", "debug")
        return if (priority >= 0) names.getOrNull(priority % 8).orEmpty() else ""
    }

    private fun formatExecText(results: List<UbusResult>, stripKernelPriority: Boolean = false): Pair<String, List<OverviewSection>> {
        val text = execText(results.firstOrNull())
            .lineSequence()
            .map { line -> if (stripKernelPriority) line.substringAfter(">", line) else line }
            .filter { it.isNotBlank() }
            .take(1000)
            .joinToString("\n")
        return text.ifBlank { s(R.string.msg_no_data) } to emptyList()
    }

    private fun formatProcesses(results: List<UbusResult>): Pair<String, List<OverviewSection>> {
        val payload = results.firstOrNull()?.payload
        val processArray = when (payload) {
            is JSONArray -> payload
            is JSONObject -> payload.optJSONArray("result") ?: payload.optJSONArray("processes")
            else -> null
        }
        if (processArray != null) {
            val sections = List(processArray.length()) { idx -> processArray.optJSONObject(idx) }
                .filterNotNull()
                .sortedBy { it.optInt("PID", it.optInt("pid")) }
                .take(80)
                .map { proc ->
                    val pid = proc.opt("PID")?.toString().orEmpty().ifBlank { proc.opt("pid")?.toString().orEmpty() }
                    val command = proc.optString("COMMAND").ifBlank { proc.optString("command") }.ifBlank { pid }
                    OverviewSection(
                        command.take(80),
                        listOf(
                            InfoRow("PID", pid),
                            InfoRow(s(R.string.label_user), proc.optString("USER").ifBlank { proc.optString("user") }),
                            InfoRow("CPU", proc.optString("%CPU").ifBlank { proc.optString("cpu") }),
                            InfoRow("MEM", proc.optString("%MEM").ifBlank { proc.optString("mem") }),
                            InfoRow(s(R.string.label_command), command),
                        ).filter { it.value.isNotBlank() },
                    )
                }
            return sectionsToContent(sections, s(R.string.msg_no_data))
        }
        val text = execText(results.getOrNull(1)).ifBlank { return s(R.string.msg_no_data) to emptyList() }
        val lines = text.lineSequence().filter { it.isNotBlank() }.toList()
        val sections = lines.drop(1).take(60).mapNotNull { line ->
            val parts = line.trim().split(Regex("\\s+"), limit = 5)
            if (parts.size < 5) return@mapNotNull null
            OverviewSection(
                parts[4].take(80),
                listOf(
                    InfoRow("PID", parts[0]),
                    InfoRow(s(R.string.label_user), parts[1]),
                    InfoRow("VSZ", parts[2]),
                    InfoRow(s(R.string.label_status), parts[3]),
                    InfoRow(s(R.string.label_command), parts[4]),
                ),
            )
        }
        return sectionsToContent(sections, text)
    }

    private fun formatChannelAnalysis(results: List<UbusResult>, device: Device): Pair<String, List<OverviewSection>> {
        val radios = results.firstOrNull()?.payload as? JSONObject ?: JSONObject()
        val sections = mutableListOf<OverviewSection>()
        radios.keys().forEach { radio ->
            val interfaces = radios.optJSONObject(radio)?.optJSONArray("interfaces") ?: return@forEach
            for (idx in 0 until interfaces.length()) {
                val iface = interfaces.optJSONObject(idx) ?: continue
                val ifname = iface.optString("ifname")
                val iwinfo = iface.optJSONObject("iwinfo")
                val config = iface.optJSONObject("config")
                sections += OverviewSection(
                    ifname.ifBlank { radio },
                    listOf(
                        InfoRow(s(R.string.label_ssid), iwinfo?.optString("ssid").orEmpty()),
                        InfoRow(s(R.string.label_channel), iwinfo?.opt("channel")?.toString().orEmpty()),
                        InfoRow(s(R.string.label_band), iwinfo?.optDouble("frequency")?.let { if (it > 0) "%.3f GHz".format(it / 1000.0) else "" }.orEmpty()),
                        InfoRow(s(R.string.label_mode), config?.optString("mode").orEmpty()),
                        InfoRow(s(R.string.label_signal), listOfNotNull(iwinfo?.opt("signal"), iwinfo?.opt("noise")?.let { "${s(R.string.label_noise)} $it" }).joinToString(" / ")),
                    ).filter { it.value.isNotBlank() && it.value != "0.000 GHz" },
                )
            }
        }
        val scanNames = if (device.wifiDevices.isEmpty()) listOf("") else device.wifiDevices
        scanNames.forEachIndexed { idx, fallbackName ->
            val scanPayload = results.getOrNull(idx + 1)?.payload as? JSONObject ?: return@forEachIndexed
            val resultsArray = scanPayload.optJSONArray("results") ?: scanPayload.optJSONArray("scan") ?: JSONArray()
            for (scanIdx in 0 until resultsArray.length().coerceAtMost(40)) {
                val ap = resultsArray.optJSONObject(scanIdx) ?: continue
                val ssid = ap.optString("ssid").ifBlank { ap.optString("bssid").ifBlank { fallbackName } }
                sections += OverviewSection(
                    ssid,
                    listOf(
                        InfoRow(s(R.string.label_bssid), ap.optString("bssid").ifBlank { ap.optString("mac") }),
                        InfoRow(s(R.string.label_channel), ap.opt("channel")?.toString().orEmpty()),
                        InfoRow(s(R.string.label_signal), ap.opt("signal")?.toString().orEmpty()),
                        InfoRow(s(R.string.label_quality), ap.opt("quality")?.toString().orEmpty()),
                        InfoRow(s(R.string.label_encryption), ap.opt("encryption")?.toString().orEmpty()),
                    ).filter { it.value.isNotBlank() && it.value != "null" },
                )
            }
        }
        return sectionsToContent(sections, s(R.string.msg_no_wifi_interfaces))
    }

    private fun formatRealtimeLoad(results: List<UbusResult>): Pair<String, List<OverviewSection>> {
        val info = results.firstOrNull()?.payload as? JSONObject ?: return sectionsToContent(emptyList(), s(R.string.msg_no_data))
        val load = info.optJSONArray("load")
        val memory = info.optJSONObject("memory")
        val total = memory?.optLong("total") ?: 0L
        val used = total -
            (memory?.optLong("free") ?: 0L) -
            (memory?.optLong("cached") ?: 0L) -
            (memory?.optLong("buffered") ?: 0L)
        val sections = listOf(
            OverviewSection(
                s(R.string.overview_realtime_load),
                listOf(
                    InfoRow("1m / 5m / 15m", load?.let { List(it.length()) { idx -> "%.2f".format(it.optDouble(idx) / 65536.0) }.joinToString(" / ") }.orEmpty()),
                    InfoRow(s(R.string.label_up), formatDuration(info.optInt("uptime"))),
                    InfoRow(s(R.string.label_memory), if (total > 0) "${formatBytes(used)} / ${formatBytes(total)}" else ""),
                ).filter { it.value.isNotBlank() },
            ),
        )
        return sectionsToContent(sections)
    }

    private fun formatWifiStatus(results: List<UbusResult>, device: Device): Pair<String, List<OverviewSection>> {
        val hostHints = results.getOrNull(0)?.payload as? JSONObject ?: JSONObject()
        val radios = results.getOrNull(1)?.payload as? JSONObject ?: JSONObject()
        updateDhcpCache(dhcpLeasesFromPayload(results.getOrNull(2)?.payload))
        val apData = mutableMapOf<String, List<InfoRow>>()
        radios.keys().forEach { radio ->
            val interfaces = radios.optJSONObject(radio)?.optJSONArray("interfaces") ?: return@forEach
            for (idx in 0 until interfaces.length()) {
                val iface = interfaces.optJSONObject(idx) ?: continue
                val ifname = iface.optString("ifname")
                if (ifname.isBlank()) continue
                val iwinfo = iface.optJSONObject("iwinfo")
                val config = iface.optJSONObject("config")
                apData[ifname] = listOf(
                    InfoRow(s(R.string.label_ssid), iwinfo?.optString("ssid").orEmpty()),
                    InfoRow(s(R.string.label_band), iwinfo?.optDouble("frequency")?.let { if (it > 0) "%.3f GHz".format(it / 1000.0) else "" }.orEmpty()),
                    InfoRow(s(R.string.label_channel), iwinfo?.opt("channel")?.toString().orEmpty()),
                    InfoRow(s(R.string.label_mode), config?.optString("mode").orEmpty()),
                    InfoRow(s(R.string.label_encryption), config?.optString("encryption").orEmpty()),
                    InfoRow(s(R.string.label_signal), listOfNotNull(iwinfo?.opt("signal"), iwinfo?.opt("noise")?.let { "${s(R.string.label_noise)} $it" }).joinToString(" / ")),
                ).filter { it.value.isNotBlank() && it.value != "0.000 GHz" }
            }
        }

        val interfaces = if (device.wifiDevices.isEmpty()) listOf("") else device.wifiDevices
        val sections = mutableListOf<OverviewSection>()
        interfaces.forEachIndexed { index, configuredIfname ->
            val payload = results.getOrNull(index + 3)?.payload as? JSONObject ?: JSONObject()
            val clients = payload.optJSONArray("results") ?: JSONArray()
            val ifname = configuredIfname.ifBlank { apData.keys.firstOrNull().orEmpty() }
            val apRows = apData[ifname].orEmpty() + InfoRow(s(R.string.label_clients), clients.length().toString())
            if (ifname.isNotBlank()) sections += OverviewSection(ifname, apRows)
            for (clientIdx in 0 until clients.length()) {
                val item = clients.optJSONObject(clientIdx) ?: continue
                val mac = item.optString("mac")
                val hint = hostHints.optJSONObject(mac)
                val cached = dhcpCache[mac.lowercase()]
                val host = hint?.optString("name").orEmpty().ifBlank { cached?.second.orEmpty() }.ifBlank { mac }
                val ipaddrs = hint?.optJSONArray("ipaddrs")
                val ip = if (ipaddrs != null && ipaddrs.length() > 0) ipaddrs.optString(0) else cached?.first.orEmpty()
                val rx = item.optJSONObject("rx")
                val tx = item.optJSONObject("tx")
                sections += OverviewSection(
                    host,
                    listOf(
                        InfoRow(s(R.string.label_interface), ifname.ifBlank { item.optString("ifname") }),
                        InfoRow(s(R.string.label_mac), mac),
                        InfoRow(s(R.string.label_ip), ip),
                        InfoRow(s(R.string.label_signal), "${item.optInt("signal")} dBm"),
                        InfoRow(s(R.string.label_connected), formatDuration(item.optInt("connected_time"))),
                        InfoRow(s(R.string.label_rate), "${(rx?.optLong("rate") ?: 0L) / 1000}/${(tx?.optLong("rate") ?: 0L) / 1000} Mbit/s"),
                        InfoRow(s(R.string.label_traffic), "${s(R.string.label_received)} ${formatBytes(rx?.optLong("bytes") ?: 0L)} / ${s(R.string.label_sent)} ${formatBytes(tx?.optLong("bytes") ?: 0L)}"),
                    ).filter { it.value.isNotBlank() },
                )
            }
        }
        return sectionsToContent(sections, s(R.string.msg_no_wifi_interfaces))
    }

    private fun storageRows(info: JSONObject?, mounts: JSONArray?): List<InfoRow> {
        val rows = mutableListOf<InfoRow>()
        val root = info?.optJSONObject("root")
        val tmp = info?.optJSONObject("tmp")
        fun addKilobyteUsage(label: String, usage: JSONObject?) {
            val used = usage?.optLong("used") ?: 0L
            val total = usage?.optLong("total") ?: 0L
            if (total > 0) rows += InfoRow(label, usageText(used * 1024L, total * 1024L))
        }
        addKilobyteUsage(s(R.string.label_disk_space), root)
        addKilobyteUsage(s(R.string.label_temp_space), tmp)
        val skip = setOf("/rom", "/tmp", "/dev", "/overlay", "/")
        if (mounts != null) {
            for (idx in 0 until mounts.length()) {
                val mount = mounts.optJSONObject(idx) ?: continue
                val mountPoint = mount.optString("mount")
                if (mountPoint in skip) continue
                val size = mount.optLong("size")
                val free = mount.optLong("free")
                if (size <= 0) continue
                val device = mount.optString("device").ifBlank { mountPoint }
                rows += InfoRow("$device ($mountPoint)", usageText(size - free, size))
            }
        }
        return rows
    }

    private fun portSections(builtinPorts: JSONArray?, devices: JSONObject?): List<OverviewSection> {
        if (devices == null) return emptyList()
        val portNames = buildList {
            if (builtinPorts != null) {
                for (idx in 0 until builtinPorts.length()) {
                    val name = builtinPorts.optJSONObject(idx)?.optString("device").orEmpty()
                    if (name.isNotBlank()) add(name)
                }
            }
            if (isEmpty()) {
                devices.keys().asSequence()
                    .filter { name -> devices.optJSONObject(name)?.optJSONObject("flags")?.optBoolean("loopback") != true }
                    .sorted()
                    .forEach(::add)
            }
        }.distinct()
        if (portNames.isEmpty()) return emptyList()
        val rows = portNames.mapNotNull { name ->
            val dev = devices.optJSONObject(name) ?: return@mapNotNull null
            val stats = dev.optJSONObject("stats") ?: JSONObject()
            val carrier = dev.opt("carrier")?.toString().orEmpty().ifBlank {
                if (dev.optBoolean("up")) s(R.string.status_up) else s(R.string.status_down)
            }
            InfoRow(
                name,
                listOf(
                    carrier,
                    dev.opt("speed")?.toString()?.takeIf { it.isNotBlank() && it != "0" }?.let { "$it Mbit/s" },
                    dev.optString("duplex").takeIf { it.isNotBlank() },
                    "${s(R.string.label_received)} ${formatBytes(stats.optLong("rx_bytes"))}",
                    "${s(R.string.label_sent)} ${formatBytes(stats.optLong("tx_bytes"))}",
                ).filterNotNull().joinToString(" / "),
            )
        }
        return if (rows.isEmpty()) emptyList() else listOf(OverviewSection(s(R.string.label_port_status), rows))
    }

    private fun networkStatusRows(
        interfaces: JSONArray?,
        devices: JSONObject?,
        sysfsMacs: Map<String, String>,
        conntrackCount: Long?,
        conntrackMax: Long?,
    ): List<InfoRow> {
        val rows = mutableListOf<InfoRow>()
        if (conntrackCount != null) {
            rows += InfoRow(
                s(R.string.overview_active_connections),
                if (conntrackMax != null && conntrackMax > 0) usageText(conntrackCount, conntrackMax, bytes = false) else conntrackCount.toString(),
            )
        }
        if (interfaces == null) return rows
        val items = List(interfaces.length()) { idx -> interfaces.optJSONObject(idx) }
            .filterNotNull()
            .filter { it.optBoolean("up") && it.optString("proto") != "none" }
            .filter { iface ->
                val name = iface.optString("interface")
                name.equals("wan", true) ||
                    name.equals("wan6", true) ||
                    hasDefaultRoute(iface.optJSONArray("route"))
            }
        items.forEach { iface ->
            val name = iface.optString("interface")
            val upstreamLabel = if (name == "wan6" || iface.optJSONArray("ipv4-address") == null) "IPv6 ${s(R.string.label_upstream)}" else "IPv4 ${s(R.string.label_upstream)}"
            rows += InfoRow(upstreamLabel, iface.optString("interface").ifBlank { iface.optString("l3_device") })
            rows += InfoRow(s(R.string.label_protocol), protocolText(iface.optString("proto")))
            rows.addAddressRowsTo(s(R.string.label_address), iface.optJSONArray("ipv4-address"))
            rows.addAddressRowsTo(s(R.string.label_address), iface.optJSONArray("ipv6-address"))
            rows.addAddressRowsTo("IPv6-PD", iface.optJSONArray("ipv6-prefix"))
            val gateway = defaultGateway(iface.optJSONArray("route"))
            if (gateway.isNotBlank()) rows += InfoRow(s(R.string.label_gateway), gateway)
            val dns = iface.optJSONArray("dns-server")
            if (dns != null && dns.length() > 0) rows += InfoRow(s(R.string.label_dns), List(dns.length()) { dns.optString(it) }.joinToString())
            val expires = iface.optInt("expires", -1)
            if (expires > 0) rows += InfoRow(s(R.string.label_expires), formatDuration(expires))
            if (iface.optInt("uptime") > 0) rows += InfoRow(s(R.string.label_connected), formatDuration(iface.optInt("uptime")))
            val deviceName = iface.optString("l3_device").ifBlank { iface.optString("device") }
            val device = devices?.optJSONObject(deviceName)
            val deviceText = networkDeviceText(deviceName, device)
            if (deviceText.isNotBlank()) rows += InfoRow(s(R.string.label_device), deviceText)
            val mac = deviceMacAddress(deviceName, iface, device, sysfsMacs)
            if (mac.isNotBlank()) rows += InfoRow(s(R.string.label_mac_address), mac)
        }
        return rows.filter { it.value.isNotBlank() && it.value != "0s" }
    }

    private fun dhcpLeaseSections(leases: JSONArray?, leases6: JSONArray?): List<OverviewSection> {
        val sections = mutableListOf<OverviewSection>()
        if (leases != null) {
            val rows = mutableListOf<InfoRow>()
            for (idx in 0 until leases.length()) {
                val item = leases.optJSONObject(idx) ?: continue
                val name = item.optString("hostname").ifBlank { item.optString("ipaddr") }.ifBlank { item.optString("macaddr") }
                rows += InfoRow(name, listOf(
                    item.optString("interface").takeIf { it.isNotBlank() },
                    item.optString("ipaddr").takeIf { it.isNotBlank() },
                    item.optString("macaddr").takeIf { it.isNotBlank() },
                    leaseExpiryText(item.opt("expires")).takeIf { it.isNotBlank() },
                ).filterNotNull().joinToString(" / "))
            }
            if (rows.isNotEmpty()) sections += OverviewSection(s(R.string.label_active_dhcpv4_leases), rows)
        }
        if (leases6 != null) {
            val rows = mutableListOf<InfoRow>()
            for (idx in 0 until leases6.length()) {
                val item = leases6.optJSONObject(idx) ?: continue
                val name = item.optString("hostname").ifBlank { item.optString("ip6addr") }.ifBlank { item.optString("duid") }
                val addresses = jsonValueText(item.optJSONArray("ip6addrs") ?: item.opt("ip6addr"))
                rows += InfoRow(name, listOf(
                    item.optString("interface").takeIf { it.isNotBlank() },
                    addresses.takeIf { it.isNotBlank() },
                    item.optString("duid").takeIf { it.isNotBlank() }?.let { "DUID $it" },
                    item.optString("iaid").takeIf { it.isNotBlank() }?.let { "IAID $it" },
                    leaseExpiryText(item.opt("expires")).takeIf { it.isNotBlank() },
                ).filterNotNull().joinToString(" / "))
            }
            if (rows.isNotEmpty()) sections += OverviewSection(s(R.string.label_active_dhcpv6_leases), rows)
        }
        return sections
    }

    private fun dhcpConfigSections(dhcpConfig: JSONObject?, services: JSONObject?): List<OverviewSection> {
        if (dhcpConfig == null) return emptyList()
        val sections = mutableListOf<OverviewSection>()
        dhcpConfig.keys().asSequence().sorted().forEach { name ->
            val section = dhcpConfig.optJSONObject(name) ?: return@forEach
            val type = section.optString(".type")
            when (type) {
                "dnsmasq" -> {
                    val rows = mutableListOf<InfoRow>()
                    rows += InfoRow(s(R.string.label_status), serviceStatusText(services, "dnsmasq"))
                    rows += InfoRow(s(R.string.network_label_resolve_local), jsonValueText(section.opt("local")).ifBlank { "/lan/" })
                    rows += InfoRow(s(R.string.network_label_local_domain), jsonValueText(section.opt("domain")).ifBlank { "lan" })
                    rows += InfoRow(s(R.string.network_label_expand_hosts), enabledText(section.optBooleanCompat("expandhosts")))
                    rows += InfoRow(s(R.string.network_label_authoritative), enabledText(section.optBooleanCompat("authoritative")))
                    rows += InfoRow(s(R.string.network_label_read_ethers), enabledText(section.optBooleanCompat("readethers")))
                    rows += InfoRow(s(R.string.network_label_dns_forwardings), jsonValueText(section.opt("server")))
                    rows += InfoRow(s(R.string.network_label_lease_file), jsonValueText(section.opt("leasefile")))
                    rows += InfoRow(s(R.string.network_label_resolv_file), jsonValueText(section.opt("resolvfile")))
                    rows += InfoRow(s(R.string.network_label_ignore_resolv), enabledText(section.optBooleanCompat("noresolv")))
                    rows += InfoRow(s(R.string.network_label_dns_cache_size), jsonValueText(section.opt("cachesize")))
                    sections += OverviewSection(dnsmasqLabel(name, section), rows.filter { it.value.isNotBlank() })
                }
                "dhcp" -> {
                    val rows = mutableListOf<InfoRow>()
                    rows += InfoRow(s(R.string.label_interface), jsonValueText(section.opt("interface")))
                    rows += InfoRow(s(R.string.label_status), if (section.optBooleanCompat("ignore")) s(R.string.status_disabled) else s(R.string.status_enabled))
                    rows += InfoRow(s(R.string.network_label_start), jsonValueText(section.opt("start")))
                    rows += InfoRow(s(R.string.network_label_limit), jsonValueText(section.opt("limit")))
                    rows += InfoRow(s(R.string.network_label_leasetime), jsonValueText(section.opt("leasetime")))
                    rows += InfoRow("DHCPv4", jsonValueText(section.opt("dhcpv4")))
                    rows += InfoRow("DHCPv6", jsonValueText(section.opt("dhcpv6")))
                    rows += InfoRow("RA", jsonValueText(section.opt("ra")))
                    rows += InfoRow("NDP", jsonValueText(section.opt("ndp")))
                    rows += InfoRow(s(R.string.network_label_dhcp_options), jsonValueText(section.opt("dhcp_option")))
                    sections += OverviewSection("${s(R.string.label_dhcp_leases)} ${section.optString("interface").ifBlank { name }}", rows.filter { it.value.isNotBlank() })
                }
                "host" -> {
                    val rows = listOf(
                        InfoRow(s(R.string.label_hostname), jsonValueText(section.opt("name"))),
                        InfoRow(s(R.string.label_mac), jsonValueText(section.opt("mac"))),
                        InfoRow("IPv4", jsonValueText(section.opt("ip"))),
                        InfoRow("IPv6", jsonValueText(section.opt("ip6"))),
                        InfoRow("DUID", jsonValueText(section.opt("duid"))),
                        InfoRow("Tag", jsonValueText(section.opt("tag"))),
                    ).filter { it.value.isNotBlank() }
                    if (rows.isNotEmpty()) sections += OverviewSection("${s(R.string.network_label_static_lease)} ${jsonValueText(section.opt("name")).ifBlank { name }}", rows)
                }
            }
        }
        if (sections.none { it.title.startsWith("dnsmasq") }) {
            sections += OverviewSection("dnsmasq", listOf(InfoRow(s(R.string.label_status), serviceStatusText(services, "dnsmasq"))))
        }
        val odhcpd = serviceStatusText(services, "odhcpd")
        if (odhcpd.isNotBlank()) sections += OverviewSection("odhcpd", listOf(InfoRow(s(R.string.label_status), odhcpd)))
        return sections
    }

    private fun wirelessSummarySections(radios: JSONObject?): List<OverviewSection> {
        if (radios == null) return emptyList()
        val sections = mutableListOf<OverviewSection>()
        radios.keys().asSequence().sorted().forEach { radio ->
            val radioObj = radios.optJSONObject(radio) ?: return@forEach
            val interfaces = radioObj.optJSONArray("interfaces") ?: JSONArray()
            val rows = mutableListOf<InfoRow>()
            rows += InfoRow(s(R.string.label_status), if (radioObj.optBoolean("up", true)) s(R.string.status_enabled) else s(R.string.status_disabled))
            rows += InfoRow(s(R.string.label_interface), interfaces.length().toString())
            for (idx in 0 until interfaces.length()) {
                val iface = interfaces.optJSONObject(idx) ?: continue
                val iwinfo = iface.optJSONObject("iwinfo")
                val config = iface.optJSONObject("config")
                val ifname = iface.optString("ifname").ifBlank { config?.optString("ifname").orEmpty() }.ifBlank { radio }
                val parts = listOf(
                    iwinfo?.optString("ssid").orEmpty().ifBlank { config?.optString("ssid").orEmpty() },
                    config?.optString("mode").orEmpty(),
                    iwinfo?.opt("channel")?.toString()?.takeIf { it.isNotBlank() }?.let { "ch $it" },
                    iwinfo?.optDouble("frequency")?.takeIf { it > 0 }?.let { "%.3f GHz".format(it / 1000.0) },
                    iwinfo?.opt("signal")?.toString()?.takeIf { it.isNotBlank() }?.let { "$it dBm" },
                    iwinfo?.opt("txpower")?.toString()?.takeIf { it.isNotBlank() }?.let { "${s(R.string.label_tx_power)} $it dBm" },
                ).filterNotNull().filter { it.isNotBlank() }
                rows += InfoRow(ifname, parts.joinToString(" / "))
            }
            if (rows.any { it.value.isNotBlank() }) sections += OverviewSection("$radio ${s(R.string.overview_wifi_status)}", rows.filter { it.value.isNotBlank() })
        }
        return sections
    }

    private fun MutableList<InfoRow>.addAddressRowsTo(label: String, addresses: JSONArray?) {
        if (addresses == null) return
        for (idx in 0 until addresses.length()) {
            val addr = addresses.optJSONObject(idx) ?: continue
            val address = addr.optString("address")
            val mask = addr.opt("mask")?.toString().orEmpty()
            if (address.isNotBlank()) add(InfoRow(label, if (mask.isBlank()) address else "$address/$mask"))
        }
    }

    private fun addressListText(addresses: JSONArray?, addressKey: String, maskKey: String): String {
        if (addresses == null) return ""
        val values = mutableListOf<String>()
        for (idx in 0 until addresses.length()) {
            val addr = addresses.optJSONObject(idx) ?: continue
            val address = addr.optString(addressKey)
            val mask = addr.opt(maskKey)?.toString().orEmpty()
            if (address.isNotBlank()) values += if (mask.isBlank()) address else "$address/$mask"
        }
        return values.joinToString("\n")
    }

    private fun protocolText(proto: String): String = when (proto.lowercase()) {
        "dhcp" -> "DHCP client"
        "dhcpv6" -> "DHCPv6 client"
        "static" -> "Static address"
        "pppoe" -> "PPPoE"
        "none" -> ""
        else -> proto
    }

    private fun networkDeviceText(name: String, device: JSONObject?): String {
        if (name.isBlank()) return ""
        val type = device?.optString("type").orEmpty()
        val label = when {
            type.contains("ethernet", ignoreCase = true) -> "Ethernet Adapter"
            type.contains("bridge", ignoreCase = true) -> "Bridge"
            type.contains("wifi", ignoreCase = true) || type.contains("wireless", ignoreCase = true) -> "Wireless Adapter"
            name.startsWith("eth") || name.startsWith("en") || name.startsWith("wan") || name.startsWith("lan") -> "Ethernet Adapter"
            name.startsWith("br-") || name.startsWith("br_") -> "Bridge"
            name.startsWith("wlan") || name.startsWith("phy") -> "Wireless Adapter"
            else -> device?.optString("devtype").orEmpty().ifBlank { "Device" }
        }
        return "$label: \"$name\""
    }

    private fun deviceMacAddress(
        deviceName: String,
        iface: JSONObject,
        device: JSONObject?,
        sysfsMacs: Map<String, String>,
    ): String {
        val candidates = listOf(
            device?.optString("macaddr").orEmpty(),
            device?.optString("mac").orEmpty(),
            device?.optString("address").orEmpty(),
            iface.optString("macaddr"),
            iface.optString("mac"),
            sysfsMacs[deviceName].orEmpty(),
            sysfsMacs[iface.optString("device")].orEmpty(),
            sysfsMacs[iface.optString("l3_device")].orEmpty(),
        )
        return candidates.firstOrNull { it.isLikelyMacAddress() }.orEmpty()
    }

    private fun hasDefaultRoute(routes: JSONArray?): Boolean {
        if (routes == null) return false
        for (idx in 0 until routes.length()) {
            val route = routes.optJSONObject(idx) ?: continue
            val target = route.optString("target")
            val mask = route.opt("mask")?.toString().orEmpty()
            if ((target == "0.0.0.0" || target == "::") && (mask.isBlank() || mask == "0")) return true
        }
        return false
    }

    private fun defaultGateway(routes: JSONArray?): String {
        if (routes == null) return ""
        for (idx in 0 until routes.length()) {
            val route = routes.optJSONObject(idx) ?: continue
            if (hasDefaultRoute(JSONArray().put(route))) {
                return route.optString("nexthop").ifBlank { route.optString("gateway") }
            }
        }
        return ""
    }

    private fun serviceStatusText(services: JSONObject?, name: String): String {
        val service = services?.optJSONObject(name) ?: return ""
        val instances = service.optJSONObject("instances")
        val enabled = service.optBooleanCompat("enabled")
        val running = instances?.keys()?.asSequence()?.any { key ->
            instances.optJSONObject(key)?.optBooleanCompat("running") == true
        } == true
        return when {
            running -> s(R.string.status_running)
            enabled -> s(R.string.status_enabled)
            else -> s(R.string.status_disabled)
        }
    }

    private fun enabledText(enabled: Boolean): String =
        if (enabled) s(R.string.status_enabled) else s(R.string.status_disabled)

    private fun dnsmasqLabel(name: String, section: JSONObject): String {
        val index = section.optString(".index")
        val anonymous = section.optBooleanCompat(".anonymous")
        return when {
            !anonymous && name.isNotBlank() -> "dnsmasq $name"
            index.isNotBlank() -> "dnsmasq[$index]"
            else -> "dnsmasq"
        }
    }

    private fun usageText(value: Long, max: Long, bytes: Boolean = true): String {
        if (max <= 0) return ""
        val percent = ((value.coerceAtLeast(0).toDouble() / max) * 100).toInt().coerceIn(0, 100)
        val usedText = if (bytes) formatBytes(value) else value.toString()
        val maxText = if (bytes) formatBytes(max) else max.toString()
        return "$usedText / $maxText ($percent%)"
    }

    private fun formatUnixTime(value: Any?): String {
        val seconds = when (value) {
            is Number -> value.toLong()
            is String -> value.toLongOrNull()
            is JSONObject -> value.optLong("result").takeIf { it > 0 } ?: value.optLong("time")
            else -> null
        } ?: return ""
        if (seconds <= 0) return ""
        return DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.MEDIUM).format(Date(seconds * 1000L))
    }

    private fun leaseExpiryText(value: Any?): String = when (value) {
        is Boolean -> if (value) "" else s(R.string.status_unlimited)
        is Number -> if (value.toLong() <= 0) s(R.string.status_expired) else formatDuration(value.toInt())
        is String -> value.toLongOrNull()?.let { if (it <= 0) s(R.string.status_expired) else formatDuration(it.toInt()) } ?: value
        else -> ""
    }

    private fun configOptionsFor(type: OverviewType, results: List<UbusResult>): List<String> {
        return when (type) {
            OverviewType.NetworkTraffic -> {
                val devices = results.firstOrNull()?.payload as? JSONObject ?: return emptyList()
                devices.keys().asSequence().filter { name ->
                    val item = devices.optJSONObject(name)
                    item?.optJSONObject("flags")?.optBoolean("loopback") != true
                }.sorted().toList()
            }
            OverviewType.NetworkStatus -> {
                val interfaces = (results.firstOrNull()?.payload as? JSONObject)?.optJSONArray("interface") ?: return emptyList()
                List(interfaces.length()) { idx -> interfaces.getJSONObject(idx) }
                    .filter { it.optBoolean("up") && it.optString("proto") != "none" && it.optString("device") != "lo" }
                    .map { it.optString("interface") }
                    .filter { it.isNotBlank() }
                    .sorted()
            }
            else -> emptyList()
        }
    }

    private fun extractConnectionIps(payload: Any?): Set<String> {
        val list = (payload as? JSONObject)?.optJSONArray("result") ?: return emptySet()
        return buildSet {
            for (idx in 0 until list.length().coerceAtMost(50)) {
                val item = list.optJSONObject(idx) ?: continue
                item.optString("src").takeIf { it.isNotBlank() }?.let(::add)
                item.optString("dst").takeIf { it.isNotBlank() }?.let(::add)
            }
        }
    }

    private fun endpointText(item: JSONObject, ipKey: String, portKey: String, rrdns: JSONObject?): String {
        val ip = item.optString(ipKey)
        val resolved = rrdns?.optString(ip)?.takeIf { it.isNotBlank() }
        val name = resolved ?: if (item.optString("layer3").equals("ipv6", ignoreCase = true) && ip.isNotBlank()) "[$ip]" else ip
        val port = item.opt(portKey)?.toString()?.takeIf { it.isNotBlank() && it != "null" }
        return if (port == null) name else "$name:$port"
    }

    private fun sectionsToContent(sections: List<OverviewSection>, fallback: String = s(R.string.msg_no_data)): Pair<String, List<OverviewSection>> {
        if (sections.isEmpty()) return fallback to emptyList()
        return sections.joinToString("\n\n") { section ->
            buildString {
                appendLine(section.title)
                section.rows.forEach { row -> appendLine("${row.label}: ${row.value}") }
            }.trim()
        } to sections
    }

    private fun MutableList<InfoRow>.addAddressRows(label: String, addresses: JSONArray?) {
        if (addresses == null) return
        for (idx in 0 until addresses.length()) {
            val addr = addresses.optJSONObject(idx) ?: continue
            add(InfoRow(label, "${addr.optString("address")}/${addr.optString("mask")}"))
        }
    }

    private fun updateDhcpCache(leases: JSONArray?) {
        if (leases == null) return
        for (idx in 0 until leases.length()) {
            val lease = leases.optJSONObject(idx) ?: continue
            val mac = lease.optString("macaddr").lowercase()
            if (mac.isNotBlank()) {
                dhcpCache[mac] = lease.optString("ipaddr") to lease.optString("hostname")
            }
        }
    }

    private fun StringBuilder.appendAddresses(label: String, addresses: JSONArray?) {
        if (addresses == null) return
        for (idx in 0 until addresses.length()) {
            val addr = addresses.optJSONObject(idx) ?: continue
            appendLine("$label: ${addr.optString("address")}/${addr.optString("mask")}")
        }
    }

    private suspend fun fetchSystemSettingsData(client: OpenWrtClient, session: String): SystemSettingsData {
        val results = client.callUbus(
            session,
            listOf(
                UbusCommand("system", "info"),
                UbusCommand("luci", "getUnixtime"),
                UbusCommand("luci", "getTimezones"),
                UbusCommand("rc", "list", JSONObject().put("name", "sysntpd")),
                UbusCommand("uci", "get", JSONObject().put("config", "system")),
                UbusCommand("uci", "get", JSONObject().put("config", "luci")),
            ),
            8,
        )
        return SystemSettingsData(
            info = results.getOrNull(0)?.payload as? JSONObject,
            unixtime = results.getOrNull(1)?.payload,
            timezones = results.getOrNull(2)?.payload as? JSONObject,
            ntpService = results.getOrNull(3)?.payload as? JSONObject,
            systemConfig = results.getOrNull(4)?.payload as? JSONObject,
            luciConfig = results.getOrNull(5)?.payload as? JSONObject,
        )
    }

    private fun formatSystemSettings(data: SystemSettingsData): String =
        listOf(
            formatSystemGeneralSettings(data),
            formatSystemLoggingSettings(data),
            formatSystemTimeSettings(data),
            formatSystemLanguageSettings(data),
        ).joinToString("\n\n").trim().ifBlank { s(R.string.msg_no_data) }

    private fun systemSettingsForm(data: SystemSettingsData): SystemSettingsForm {
        val system = uciSections(data.systemConfig, "system").firstOrNull()
        val ntp = uciSection(data.systemConfig, "ntp") ?: uciSections(data.systemConfig, "timeserver").firstOrNull()
        val luciMain = uciSection(data.luciConfig, "main") ?: uciSections(data.luciConfig, "core").firstOrNull()
        val ntpService = data.ntpService?.keys()?.asSequence()?.mapNotNull { data.ntpService.optJSONObject(it) }?.firstOrNull()
        val timezoneStrings = data.timezones?.keys()?.asSequence()
            ?.associateWith { zone -> data.timezones.optJSONObject(zone)?.optString("tzstring").orEmpty() }
            .orEmpty()
        val timezoneOptions = (listOf("UTC") + timezoneStrings.keys.sorted())
            .distinct()
            .map { it to it }
        val languageOptions = buildList {
            add("auto" to "auto")
            add("en" to "English")
            val languages = uciSection(data.luciConfig, "languages")
            languages?.keys()?.asSequence()
                ?.filterNot { it.startsWith(".") }
                ?.sorted()
                ?.forEach { key -> add(key to languages.optString(key).ifBlank { key }) }
        }.distinctBy { it.first }
        val themeOptions = buildList {
            val themes = uciSection(data.luciConfig, "themes")
            themes?.keys()?.asSequence()
                ?.filterNot { it.startsWith(".") }
                ?.sorted()
                ?.forEach { key ->
                    val path = themes.optString(key)
                    if (path.isNotBlank()) add(path to key)
                }
            luciMain?.optString("mediaurlbase")?.takeIf { it.isNotBlank() && none { option -> option.first == it } }?.let {
                add(it to it)
            }
        }
        return SystemSettingsForm(
            systemSection = uciSectionName(system, "@system[0]"),
            ntpSection = uciSectionName(ntp, "@timeserver[0]"),
            luciSection = uciSectionName(luciMain, "main"),
            values = mapOf(
                "localtime" to formatUnixTime(extractResult(data.unixtime)?.toString()?.toLongOrNull()),
                "hostname" to system?.optString("hostname").orEmpty().ifBlank { data.info?.optString("hostname").orEmpty() },
                "description" to system?.optString("description").orEmpty(),
                "notes" to system?.optString("notes").orEmpty(),
                "zonename" to system?.optString("zonename").orEmpty().ifBlank { "UTC" },
                "clock_timestyle" to jsonValueText(system?.opt("clock_timestyle")).ifBlank { "0" },
                "clock_hourcycle" to system?.optString("clock_hourcycle").orEmpty(),
                "log_size" to jsonValueText(system?.opt("log_size")).ifBlank { "128" },
                "log_ip" to system?.optString("log_ip").orEmpty(),
                "log_port" to jsonValueText(system?.opt("log_port")).ifBlank { "514" },
                "log_proto" to system?.optString("log_proto").orEmpty().ifBlank { "udp" },
                "log_file" to system?.optString("log_file").orEmpty(),
                "conloglevel" to jsonValueText(system?.opt("conloglevel")).ifBlank { "8" },
                "cronloglevel" to jsonValueText(system?.opt("cronloglevel")).ifBlank { "7" },
                "ntp_enabled" to if (ntpService?.optBooleanCompat("enabled") == true && jsonValueText(ntp?.opt("enabled")) != "0") "1" else "0",
                "enable_server" to jsonValueText(ntp?.opt("enable_server")).ifBlank { "0" },
                "interface" to ntp?.optString("interface").orEmpty(),
                "use_dhcp" to jsonValueText(ntp?.opt("use_dhcp")).ifBlank { "1" },
                "server" to jsonArrayLines(ntp?.opt("server")),
                "lang" to luciMain?.optString("lang").orEmpty().ifBlank { "auto" },
                "mediaurlbase" to luciMain?.optString("mediaurlbase").orEmpty(),
                "tablefilters" to jsonValueText(luciMain?.opt("tablefilters")).ifBlank { "0" },
                "zram_size_mb" to jsonValueText(system?.opt("zram_size_mb")),
                "zram_comp_algo" to system?.optString("zram_comp_algo").orEmpty().ifBlank { "lzo" },
            ),
            timezoneOptions = timezoneOptions,
            timezoneStrings = timezoneStrings,
            languageOptions = languageOptions,
            themeOptions = themeOptions,
        )
    }

    private fun formatSystemGeneralSettings(data: SystemSettingsData): String {
        val system = uciSections(data.systemConfig, "system").firstOrNull()
        val epoch = extractResult(data.unixtime)?.toString()?.toLongOrNull()
        return buildString {
            appendLine("[system properties]")
            appendLine("Local Time: ${formatUnixTime(epoch)}")
            appendLine("Hostname: ${system?.optString("hostname").orEmpty().ifBlank { data.info?.optString("hostname").orEmpty() }}")
            appendOptional("Description", system?.optString("description"))
            appendOptional("Notes", system?.optString("notes"))
            appendOptional("Timezone", system?.optString("zonename"))
            appendOptional("Timezone String", system?.optString("timezone"))
            appendOptional("Time Format", system?.optString("clock_hourcycle"))
            appendOptional("Full TimeZone Name", system?.optString("clock_timestyle"))
            appendOptional("Kernel", data.info?.optString("kernel"))
            appendOptional("Model", data.info?.optString("model"))
            appendOptional("Architecture", data.info?.optString("system"))
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun formatSystemLoggingSettings(data: SystemSettingsData): String {
        val system = uciSections(data.systemConfig, "system").firstOrNull()
        return buildString {
            appendLine("[logging]")
            appendOptionOrDefault("System log buffer size", system, "log_size", "128 KiB")
            appendOptionOrDefault("External system log server", system, "log_ip", "0.0.0.0")
            appendOptionOrDefault("External system log server port", system, "log_port", "514")
            appendOptionOrDefault("External system log server protocol", system, "log_proto", "udp")
            appendOptionOrDefault("Write system log to file", system, "log_file", "/tmp/system.log")
            appendOptionOrDefault("Log output level", system, "conloglevel", "8")
            appendOptionOrDefault("Cron Log Level", system, "cronloglevel", "7")
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun formatSystemTimeSettings(data: SystemSettingsData): String {
        val timeserver = uciSections(data.systemConfig, "timeserver").firstOrNull()
        val ntp = data.ntpService?.keys()?.asSequence()?.mapNotNull { data.ntpService.optJSONObject(it) }?.firstOrNull()
        return buildString {
            appendLine("[time synchronization]")
            appendLine("sysntpd: ${if (ntp?.optBooleanCompat("enabled") == true) "enabled" else "disabled"}")
            appendOptionOrDefault("NTP client", timeserver, "enabled", "1")
            appendOptionOrDefault("Provide NTP server", timeserver, "enable_server", "0")
            appendOptional("Bind NTP server", timeserver?.optString("interface"))
            appendOptionOrDefault("Use DHCP advertised servers", timeserver, "use_dhcp", "1")
            appendOptional("NTP servers", jsonValueText(timeserver?.opt("server")))
            appendLine("Available timezones: ${data.timezones?.length() ?: 0}")
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun formatSystemLanguageSettings(data: SystemSettingsData): String {
        val system = uciSections(data.systemConfig, "system").firstOrNull()
        val luciMain = uciSection(data.luciConfig, "main") ?: uciSections(data.luciConfig, "core").firstOrNull()
        return buildString {
            appendLine("[language and style]")
            appendOptionOrDefault("Language", luciMain, "lang", "auto")
            appendOptional("Design", luciMain?.optString("mediaurlbase"))
            appendOptionOrDefault("Table Filters", luciMain, "tablefilters", "0")

            val zram = listOf("zram_size_mb", "zram_comp_algo").mapNotNull { key ->
                system?.optString(key)?.takeIf { it.isNotBlank() }?.let { key to it }
            }
            if (zram.isNotEmpty()) {
                appendLine()
                appendLine("[zram]")
                zram.forEach { (key, value) -> appendLine("$key: $value") }
            }
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun formatMountPoints(
        blockDevices: JSONObject?,
        mountPoints: JSONArray?,
        fstab: JSONObject?,
        blockInfo: String,
        filesystems: String,
        df: String,
    ): String {
        val globals = uciSections(fstab, "global")
        val mounts = uciSections(fstab, "mount")
        val swaps = uciSections(fstab, "swap")
        return buildString {
            appendLine("[global settings]")
            if (globals.isEmpty()) {
                appendLine(s(R.string.msg_no_data))
            } else {
                globals.forEach { section ->
                    appendUciSection(section, skipType = true)
                    appendLine()
                }
            }

            appendLine("[mounted file systems]")
            if (mountPoints == null || mountPoints.length() == 0) {
                appendLine(s(R.string.msg_no_data))
            } else {
                for (idx in 0 until mountPoints.length()) {
                    val item = mountPoints.optJSONObject(idx) ?: continue
                    val size = item.optLongCompat("size")
                    val free = item.optLongCompat("free")
                    val used = (size - free).coerceAtLeast(0)
                    val percent = if (size > 0) "%.1f%%".format(used * 100.0 / size) else ""
                    appendLine("${item.optString("device")}: ${item.optString("mount")}")
                    appendLine("  Available: ${formatBytes(item.optLongCompat("avail").takeIf { it > 0 } ?: free)} / ${formatBytes(size)}")
                    appendLine("  Used: ${listOf(percent, formatBytes(used)).filter { it.isNotBlank() }.joinToString(" ")}")
                }
            }

            appendLine()
            appendLine("[configured mount points]")
            if (mounts.isEmpty()) {
                appendLine(s(R.string.msg_no_data))
            } else {
                mounts.forEach { section ->
                    appendUciSection(section, skipType = true)
                    appendLine()
                }
            }

            appendLine("[configured swap]")
            if (swaps.isEmpty()) {
                appendLine(s(R.string.msg_no_data))
            } else {
                swaps.forEach { section ->
                    appendUciSection(section, skipType = true)
                    appendLine()
                }
            }

            appendLine()
            appendLine("[available block devices]")
            appendBlockDevices(blockDevices)

            appendLine()
            appendLine("[supported filesystems]")
            appendLine(formatFilesystemList(filesystems).ifBlank { s(R.string.msg_no_data) })

            appendShellBlock("block info", blockInfo)
            appendShellBlock("df", df)
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun formatDeviceRelease(board: JSONObject?): String {
        if (board == null) return s(R.string.msg_no_data)
        val release = board.optJSONObject("release")
        return buildString {
            appendOptional("Hostname", board.optString("hostname"))
            appendOptional("Model", board.optString("model"))
            appendOptional("Architecture", board.optString("system"))
            appendOptional("Kernel", board.optString("kernel"))
            appendOptional("Release", release?.optString("description"))
            appendOptional("Version", release?.optString("version"))
            appendOptional("Target", release?.optString("target"))
            appendOptional("Revision", release?.optString("revision"))
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun formatUciConfig(configName: String, payload: JSONObject?): String {
        val values = uciValues(payload) ?: return s(R.string.msg_no_data)
        return buildString {
            appendLine("[$configName]")
            values.keys().asSequence().sorted().forEach { sectionName ->
                val section = values.optJSONObject(sectionName) ?: return@forEach
                appendLine()
                appendLine("${section.optString(".name").ifBlank { sectionName }}  type=${section.optString(".type").ifBlank { "section" }}")
                appendUciSection(section, skipType = true)
            }
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun formatLeds(available: JSONObject?, systemConfig: JSONObject?): String {
        val configured = uciSections(systemConfig, "led")
        return buildString {
            appendLine("[configured LED actions]")
            if (configured.isEmpty()) {
                appendLine(s(R.string.msg_no_data))
            } else {
                configured.forEach { section ->
                    appendUciSection(section, skipType = true)
                    appendLine()
                }
            }

            appendLine("[available LEDs]")
            if (available == null || available.length() == 0) {
                appendLine(s(R.string.msg_no_data))
            } else {
                available.keys().asSequence().sorted().forEach { name ->
                    val led = available.optJSONObject(name)
                    appendLine(name)
                    appendOptional("  triggers", jsonValueText(led?.optJSONArray("triggers")))
                    appendOptional("  brightness", led?.optString("brightness"))
                    appendOptional("  max_brightness", led?.optString("max_brightness"))
                }
            }
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun uciValues(payload: JSONObject?): JSONObject? =
        payload?.optJSONObject("values") ?: payload?.optJSONObject("config") ?: payload

    private fun uciSections(payload: JSONObject?, type: String): List<JSONObject> {
        val values = uciValues(payload) ?: return emptyList()
        return values.keys().asSequence()
            .mapNotNull { values.optJSONObject(it) }
            .filter { it.optString(".type") == type }
            .toList()
    }

    private fun uciSection(payload: JSONObject?, name: String): JSONObject? {
        val values = uciValues(payload) ?: return null
        return values.optJSONObject(name) ?: values.keys().asSequence()
            .mapNotNull { values.optJSONObject(it) }
            .firstOrNull { it.optString(".name") == name }
    }

    private fun uciSectionName(section: JSONObject?, fallback: String): String =
        section?.optString(".name").orEmpty().ifBlank { fallback }

    private fun jsonArrayLines(value: Any?): String = when (value) {
        is JSONArray -> List(value.length()) { idx -> value.optString(idx) }.filter { it.isNotBlank() }.joinToString("\n")
        is JSONObject -> jsonValueText(value)
        null, JSONObject.NULL -> ""
        else -> value.toString()
    }

    private fun StringBuilder.appendUciSection(section: JSONObject, skipType: Boolean) {
        val keys = section.keys().asSequence()
            .filter { key -> !key.startsWith(".") || (!skipType && key == ".type") }
            .sorted()
            .toList()
        if (keys.isEmpty()) {
            appendLine("  ${s(R.string.msg_no_data)}")
            return
        }
        keys.forEach { key ->
            appendLine("  $key: ${jsonValueText(section.opt(key)).ifBlank { s(R.string.msg_no_data) }}")
        }
    }

    private fun StringBuilder.appendBlockDevices(blockDevices: JSONObject?) {
        if (blockDevices == null || blockDevices.length() == 0) {
            appendLine(s(R.string.msg_no_data))
            return
        }
        blockDevices.keys().asSequence().sorted().forEach { key ->
            val device = blockDevices.optJSONObject(key)
            if (device == null) {
                appendLine("$key: ${jsonValueText(blockDevices.opt(key))}")
                return@forEach
            }
            val dev = device.optString("dev").ifBlank { key }
            val details = listOfNotNull(
                device.optString("uuid").takeIf { it.isNotBlank() }?.let { "uuid=$it" },
                device.optString("label").takeIf { it.isNotBlank() }?.let { "label=$it" },
                device.optString("type").takeIf { it.isNotBlank() }?.let { "type=$it" },
                device.optLongCompat("size").takeIf { it > 0 }?.let { "size=${formatBytes(it)}" },
            )
            appendLine(if (details.isEmpty()) dev else "$dev (${details.joinToString(", ")})")
        }
    }

    private fun StringBuilder.appendShellBlock(title: String, text: String) {
        appendLine()
        appendLine("[$title]")
        appendLine(text.trim().ifBlank { s(R.string.msg_no_data) })
    }

    private fun StringBuilder.appendOptional(label: String, value: String?) {
        val text = value.orEmpty().trim()
        if (text.isNotBlank()) appendLine("$label: $text")
    }

    private fun StringBuilder.appendOptionOrDefault(label: String, section: JSONObject?, key: String, defaultValue: String) {
        val text = jsonValueText(section?.opt(key)).trim().ifBlank { defaultValue }
        appendLine("$label: $text")
    }

    private fun extractResult(value: Any?): Any? =
        if (value is JSONObject && value.has("result")) value.opt("result") else value

    private fun formatUnixTime(epoch: Long?): String =
        if (epoch == null || epoch <= 0) s(R.string.msg_no_data) else DateFormat.getDateTimeInstance().format(Date(epoch * 1000))

    private fun formatFilesystemList(text: String): String =
        text.lineSequence()
            .map { it.trim() }
            .filter { it.isNotBlank() && !it.startsWith("nodev") }
            .map { it.substringAfterLast('\t').trim() }
            .distinct()
            .sorted()
            .joinToString("\n")

    private fun JSONObject.optLongCompat(key: String): Long {
        val value = opt(key)
        return when (value) {
            is Number -> value.toLong()
            is String -> value.toLongOrNull() ?: 0L
            else -> 0L
        }
    }

    private fun prettyPayload(value: Any?): String = when (value) {
        null, JSONObject.NULL -> s(R.string.msg_no_data)
        is JSONObject -> value.keys().asSequence().joinToString("\n") { key -> "$key: ${value.opt(key)}" }
        is JSONArray -> List(value.length()) { idx -> value.opt(idx).toString() }.joinToString("\n")
        else -> value.toString()
    }

    private fun jsonValueText(value: Any?): String = when (value) {
        null, JSONObject.NULL -> ""
        is JSONArray -> List(value.length()) { idx -> value.opt(idx).toString() }.filter { it.isNotBlank() }.joinToString(", ")
        is JSONObject -> value.keys().asSequence().joinToString(", ") { key -> "$key=${value.opt(key)}" }
        else -> value.toString()
    }

    private fun execText(result: UbusResult?): String {
        if (result == null) return ""
        val payload = result.payload as? JSONObject ?: return if (result.status == ReplyStatus.Ok) "" else result.status.displayError()
        val stdout = payload.optString("stdout")
        val stderr = payload.optString("stderr")
        val code = payload.opt("code")?.toString()?.toIntOrNull()
        return when {
            stdout.isNotBlank() -> stdout
            stderr.isNotBlank() && code != null -> "exit $code\n$stderr"
            stderr.isNotBlank() -> stderr
            code != null && code != 0 -> "exit $code"
            else -> ""
        }
    }

    private fun fileReadText(result: UbusResult?): String {
        if (result == null) return ""
        return when (val payload = result.payload) {
            is JSONObject -> payload.optString("data")
                .ifBlank { payload.optString("content") }
                .ifBlank { payload.optString("stdout") }
            is String -> payload
            else -> ""
        }
    }

    private fun parseSysfsMacs(text: String): Map<String, String> {
        return text.lineSequence()
            .map { it.trim().split(Regex("\\s+"), limit = 2) }
            .filter { it.size == 2 && it[1].isLikelyMacAddress() }
            .associate { it[0] to it[1] }
    }

    private suspend fun runPackageManagerText(client: OpenWrtClient, session: String, action: String): String {
        val payload = runPackageManagerExec(client, session, action)
        val stdout = payload?.optString("stdout").orEmpty()
        if (stdout.isNotBlank()) return stdout
        val code = payload?.optInt("code", -1) ?: -1
        return when (action) {
            "list-installed" -> runShellText(
                client,
                session,
                "APK=${'$'}(command -v apk 2>/dev/null); OPKG=${'$'}(command -v opkg 2>/dev/null); if [ -n \"${'$'}APK\" ]; then \"${'$'}APK\" query --fields all --format json --installed --from system '*' 2>/dev/null || \"${'$'}APK\" list -I --full 2>/dev/null; elif [ -f /usr/lib/opkg/status ]; then /bin/cat /usr/lib/opkg/status; elif [ -n \"${'$'}OPKG\" ]; then \"${'$'}OPKG\" list-installed 2>/dev/null; else echo 'No apk/opkg command found'; fi",
            )
            "list-available" -> runShellText(
                client,
                session,
                "APK=${'$'}(command -v apk 2>/dev/null); OPKG=${'$'}(command -v opkg 2>/dev/null); if [ -n \"${'$'}APK\" ]; then \"${'$'}APK\" query --fields all --format json --available '*' 2>/dev/null || \"${'$'}APK\" list --full 2>/dev/null; elif [ -n \"${'$'}OPKG\" ]; then \"${'$'}OPKG\" list 2>/dev/null; else lists_dir=${'$'}(/bin/sed -rne 's#^lists_dir \\S+ (\\S+)#\\1#p' /etc/opkg.conf /etc/opkg/*.conf 2>/dev/null | /usr/bin/tail -n 1); /usr/bin/find \"${'$'}{lists_dir:-/usr/lib/opkg/lists}\" -type f '!' -name '*.sig' 2>/dev/null | /usr/bin/xargs -r /bin/gzip -cd; fi",
            )
            else -> if (code == 127) "" else payload?.optString("stderr").orEmpty()
        }
    }

    private suspend fun runPackageManagerExec(client: OpenWrtClient, session: String, vararg args: String): JSONObject? {
        val wrapped = client.callUbus(
            session,
            listOf(fileExecCommand("/usr/libexec/package-manager-call", *args)),
            120,
        ).firstOrNull()?.payload as? JSONObject
        if (wrapped != null && wrapped.optInt("code", -1) != 127) return wrapped

        val fallback = when (args.firstOrNull()) {
            "update" -> "APK=${'$'}(command -v apk 2>/dev/null); OPKG=${'$'}(command -v opkg 2>/dev/null); if [ -n \"${'$'}APK\" ]; then \"${'$'}APK\" update; elif [ -n \"${'$'}OPKG\" ]; then \"${'$'}OPKG\" update; else echo 'No apk/opkg command found'; exit 127; fi"
            "install" -> {
                val target = args.getOrNull(1)?.let(::shellQuote) ?: return wrapped
                "APK=${'$'}(command -v apk 2>/dev/null); OPKG=${'$'}(command -v opkg 2>/dev/null); if [ -n \"${'$'}APK\" ]; then \"${'$'}APK\" add $target; elif [ -n \"${'$'}OPKG\" ]; then \"${'$'}OPKG\" install $target; else echo 'No apk/opkg command found'; exit 127; fi"
            }
            "upgrade" -> {
                val targets = args.drop(1).joinToString(" ") { shellQuote(it) }
                val suffix = targets.takeIf { it.isNotBlank() }?.let { " $it" }.orEmpty()
                "APK=${'$'}(command -v apk 2>/dev/null); OPKG=${'$'}(command -v opkg 2>/dev/null); if [ -n \"${'$'}APK\" ]; then \"${'$'}APK\" upgrade$suffix; elif [ -n \"${'$'}OPKG\" ]; then \"${'$'}OPKG\" upgrade$suffix; else echo 'No apk/opkg command found'; exit 127; fi"
            }
            "remove" -> {
                val targets = args.drop(1).joinToString(" ") { shellQuote(it) }
                if (targets.isBlank()) return wrapped
                "APK=${'$'}(command -v apk 2>/dev/null); OPKG=${'$'}(command -v opkg 2>/dev/null); if [ -n \"${'$'}APK\" ]; then \"${'$'}APK\" del $targets; elif [ -n \"${'$'}OPKG\" ]; then \"${'$'}OPKG\" remove $targets; else echo 'No apk/opkg command found'; exit 127; fi"
            }
            else -> return wrapped
        }
        return runShellExec(client, session, "$fallback 2>&1")
    }

    private suspend fun runShellText(client: OpenWrtClient, session: String, script: String): String {
        val payload = runShellExec(client, session, script)
        val stdout = payload.optString("stdout")
        val stderr = payload.optString("stderr")
        return stdout.ifBlank { stderr }
    }

    private suspend fun runShellExec(client: OpenWrtClient, session: String, script: String): JSONObject {
        val payload = client.callUbus(
            session,
            listOf(fileExecCommand("/bin/sh", "-c", script)),
            120,
        ).firstOrNull()?.payload as? JSONObject
        if (payload != null) return payload
        val text = client.executeCgiExec(session, "$script 2>&1")
        return JSONObject()
            .put("code", if (text.startsWith("Error running command")) 1 else 0)
            .put("stdout", text)
    }

    private fun formatPackageManagerResult(payload: JSONObject?): String {
        if (payload == null) return s(R.string.msg_no_data)
        val code = payload.optInt("code", 0)
        val command = payload.optString("pkmcmd")
        val stdout = payload.optString("stdout")
        val stderr = payload.optString("stderr")
        return buildString {
            if (command.isNotBlank()) {
                appendLine(command)
                appendLine()
            }
            if (stdout.isNotBlank()) appendLine(stdout.trim())
            if (stderr.isNotBlank()) {
                if (isNotBlank()) appendLine()
                appendLine(stderr.trim())
            }
            if (code != 0) {
                if (isNotBlank()) appendLine()
                appendLine("exit $code")
            }
        }.trim().ifBlank { s(R.string.msg_no_data) }
    }

    private fun parsePackageList(text: String, defaultInstalled: Boolean = false): Map<String, SoftwarePackage> {
        if (text.trimStart().startsWith("[")) {
            parseApkPackageJson(text, defaultInstalled).takeIf { it.isNotEmpty() }?.let { return it }
        }

        val result = linkedMapOf<String, SoftwarePackage>()
        var fields = linkedMapOf<String, String>()
        var currentKey: String? = null
        var sawFieldBlocks = false

        fun flush() {
            val name = fields["package"] ?: return
            sawFieldBlocks = true
            val status = fields["status"].orEmpty()
            result[name] = SoftwarePackage(
                name = name,
                version = fields["version"].orEmpty(),
                description = fields["description"].orEmpty().lineSequence().firstOrNull().orEmpty(),
                size = fields["size"]?.toLongOrNull() ?: 0L,
                installedSize = fields["installed-size"]?.toLongOrNull() ?: 0L,
                installed = defaultInstalled || status.split(Regex("\\s+")).contains("installed") || fields.containsKey("installed-time"),
            )
        }

        text.lineSequence().forEach { line ->
            when {
                line.isBlank() -> {
                    flush()
                    fields = linkedMapOf()
                    currentKey = null
                }
                line.startsWith(" ") && currentKey != null -> {
                    fields[currentKey!!] = fields[currentKey!!].orEmpty() + "\n" + line.trim()
                }
                else -> {
                    val idx = line.indexOf(':')
                    if (idx > 0) {
                        currentKey = line.substring(0, idx).trim().lowercase()
                        fields[currentKey!!] = line.substring(idx + 1).trim()
                    }
                }
            }
        }
        flush()
        if (!sawFieldBlocks) {
            text.lineSequence()
                .mapNotNull { parsePackageLine(it, defaultInstalled) }
                .forEach { pkg -> result[pkg.name] = pkg }
        }
        return result
    }

    private fun parseApkPackageJson(text: String, defaultInstalled: Boolean = false): Map<String, SoftwarePackage> {
        val array = runCatching { JSONTokener(text).nextValue() as? JSONArray }.getOrNull() ?: return emptyMap()
        val result = linkedMapOf<String, SoftwarePackage>()
        for (index in 0 until array.length()) {
            val item = array.optJSONObject(index) ?: continue
            val name = item.optString("name").trim()
            if (name.isBlank()) continue
            val status = item.opt("status")
            val installed = when (status) {
                is JSONArray -> (0 until status.length()).any { status.optString(it) == "installed" }
                is String -> status.split(Regex("\\s+")).contains("installed")
                else -> false
            }
            result[name] = SoftwarePackage(
                name = name,
                version = item.optString("version"),
                description = item.optString("description").lineSequence().firstOrNull().orEmpty(),
                size = item.optLong("file-size", item.optLong("size", 0L)),
                installedSize = item.optLong("installed-size", item.optLong("install-size", 0L)),
                installed = defaultInstalled || installed || item.has("installed-time"),
            )
        }
        return result
    }

    private fun parsePackageLine(line: String, defaultInstalled: Boolean = false): SoftwarePackage? {
        val trimmed = line.trim()
        if (trimmed.isBlank() || trimmed.startsWith("Error running command")) return null
        val opkgParts = trimmed.split(" - ", limit = 3)
        if (opkgParts.size >= 2) {
            return SoftwarePackage(
                name = opkgParts[0].trim(),
                version = opkgParts[1].trim(),
                description = opkgParts.getOrNull(2).orEmpty().trim(),
                installed = defaultInstalled,
            ).takeIf { it.name.isNotBlank() }
        }

        val firstToken = trimmed.substringBefore(' ')
        val rest = trimmed.substringAfter(' ', "")
        val versionStart = apkVersionStart(firstToken)
        if (versionStart != null && versionStart > 0) {
            return SoftwarePackage(
                name = firstToken.substring(0, versionStart),
                version = firstToken.substring(versionStart + 1),
                description = rest.removeSuffix("[installed]").trim(),
                installed = defaultInstalled || trimmed.contains("[installed]"),
            ).takeIf { it.name.isNotBlank() }
        }
        return null
    }

    private fun apkVersionStart(token: String): Int? {
        val revisionStart = Regex("-r\\d+$").find(token)?.range?.first ?: return null
        val candidates = Regex("-(?=git-|\\d|v\\d)").findAll(token)
            .map { it.range.first }
            .filter { it < revisionStart }
            .toList()
        val numericStart = candidates.firstOrNull { index ->
            val firstSegment = token.substring(index + 1, revisionStart).substringBefore('-')
            firstSegment == "git" ||
                firstSegment.any { it == '.' || it == '~' } ||
                firstSegment.all { it.isDigit() } ||
                (firstSegment.startsWith('v') && firstSegment.drop(1).all { it.isDigit() || it == '.' })
        }
        return numericStart ?: candidates.lastOrNull()
    }

    private fun formatSoftwarePackages(
        packages: Iterable<SoftwarePackage>,
        query: String,
        title: String,
        emptyText: String,
        installedVersions: Map<String, String> = emptyMap(),
    ): String {
        val q = query.trim()
        val filtered = packages
            .filter { pkg ->
                q.isBlank() ||
                    pkg.name.contains(q, ignoreCase = true) ||
                    pkg.description.contains(q, ignoreCase = true)
            }
            .sortedBy { it.name }
            .take(100)
            .toList()
        if (filtered.isEmpty()) return emptyText
        return buildString {
            appendLine(title)
            if (q.isNotBlank()) appendLine("${s(R.string.label_filter)}: $q")
            appendLine("${s(R.string.label_line_count, filtered.size)}")
            appendLine()
            filtered.forEach { pkg ->
                val installedVersion = installedVersions[pkg.name]
                append(pkg.name)
                if (pkg.version.isNotBlank()) {
                    append("  ")
                    append(if (installedVersion != null) "$installedVersion -> ${pkg.version}" else pkg.version)
                }
                val size = (pkg.installedSize.takeIf { it > 0 } ?: pkg.size)
                if (size > 0) append("  ${formatBytes(size)}")
                appendLine()
                if (pkg.description.isNotBlank()) appendLine("  ${pkg.description}")
                appendLine()
            }
        }.trim()
    }

    private suspend fun formatSoftwareUpdates(client: OpenWrtClient, session: String, query: String): String {
        val availableRaw = runPackageManagerText(client, session, "list-available")
        val installedRaw = runPackageManagerText(client, session, "list-installed")
        val available = parsePackageList(availableRaw)
        val installed = parsePackageList(installedRaw, defaultInstalled = true)
        val updates = installed.values.mapNotNull { pkg ->
            val newer = available[pkg.name] ?: return@mapNotNull null
            if (compareSoftwareVersion(newer.version, pkg.version) > 0) {
                newer.copy(description = newer.description.ifBlank { pkg.description }, installed = true)
            } else {
                null
            }
        }
        val raw = buildString {
            appendLine("[available]")
            appendLine(availableRaw.take(2000))
            appendLine()
            appendLine("[installed]")
            appendLine(installedRaw.take(2000))
        }
        return formatSoftwarePackagesOrRaw(
            raw = raw,
            packages = updates,
            query = query,
            title = s(R.string.software_updates),
            emptyText = s(R.string.software_no_updates),
            installedVersions = installed.mapValues { it.value.version },
            showRawWhenEmpty = false,
            client = client,
            session = session,
        )
    }

    private suspend fun formatSoftwarePackagesOrRaw(
        raw: String,
        packages: Iterable<SoftwarePackage>,
        query: String,
        title: String,
        emptyText: String,
        installedVersions: Map<String, String> = emptyMap(),
        showRawWhenEmpty: Boolean = true,
        client: OpenWrtClient,
        session: String,
    ): String {
        val formatted = formatSoftwarePackages(packages, query, title, emptyText, installedVersions)
        if (formatted != emptyText) return formatted
        val trimmed = raw.trim()
        if (showRawWhenEmpty && trimmed.isNotBlank()) {
            return buildString {
                appendLine(emptyText)
                appendLine()
                appendLine(s(R.string.software_raw_output))
                appendLine(trimmed.take(8000))
            }.trim()
        }
        val probe = runShellText(
            client,
            session,
            "echo PATH=${'$'}PATH; echo apk=${'$'}(command -v apk 2>/dev/null); echo opkg=${'$'}(command -v opkg 2>/dev/null); ls -l /usr/libexec/package-manager-call /usr/lib/opkg/status /usr/lib/opkg/lists 2>&1",
        ).trim()
        return buildString {
            appendLine(emptyText)
            if (probe.isNotBlank()) {
                appendLine()
                appendLine(s(R.string.software_probe_output))
                appendLine(probe.take(8000))
            }
        }.trim()
    }

    private fun compareSoftwareVersion(value: String, reference: String): Int {
        var vi = 0
        var ri = 0
        fun orderOf(c: Char?): Int = when {
            c == null -> 0
            c == '~' -> -1
            c in '0'..'9' -> 0
            c in 'a'..'z' || c in 'A'..'Z' -> c.code
            else -> c.code + 256
        }
        if (value == reference) return 0
        while (vi < value.length || ri < reference.length) {
            var firstDiff = 0
            while ((vi < value.length && !value[vi].isDigit()) || (ri < reference.length && !reference[ri].isDigit())) {
                val diff = orderOf(value.getOrNull(vi)) - orderOf(reference.getOrNull(ri))
                if (diff != 0) return diff
                vi++
                ri++
            }
            while (value.getOrNull(vi) == '0') vi++
            while (reference.getOrNull(ri) == '0') ri++
            while (value.getOrNull(vi)?.isDigit() == true && reference.getOrNull(ri)?.isDigit() == true) {
                if (firstDiff == 0) firstDiff = value[vi].code - reference[ri].code
                vi++
                ri++
            }
            if (value.getOrNull(vi)?.isDigit() == true) return 1
            if (reference.getOrNull(ri)?.isDigit() == true) return -1
            if (firstDiff != 0) return firstDiff
        }
        return 0
    }

    private fun shellQuote(value: String): String =
        "'" + value.replace("'", "'\"'\"'") + "'"

    private fun dhcpLeasesFromPayload(payload: Any?): JSONArray? {
        return when (payload) {
            is JSONArray -> payload
            is JSONObject -> payload.optJSONArray("dhcp_leases")
            else -> null
        }
    }

    private fun dhcp6LeasesFromPayload(payload: Any?): JSONArray? {
        return when (payload) {
            is JSONObject -> payload.optJSONArray("dhcp6_leases")
            else -> null
        }
    }

    private fun arrayFromPayload(payload: Any?): JSONArray? {
        return when (payload) {
            is JSONArray -> payload
            is JSONObject -> payload.optJSONArray("result")
            else -> null
        }
    }

    private fun formatBytes(value: Long): String {
        val units = listOf("B", "KB", "MB", "GB", "TB")
        var amount = value.coerceAtLeast(0).toDouble()
        var unit = 0
        while (amount >= 1024 && unit < units.lastIndex) {
            amount /= 1024
            unit++
        }
        val decimals = if (amount >= 10 || unit == 0) 0 else 1
        return "%.${decimals}f %s".format(amount, units[unit])
    }

    private fun formatDuration(seconds: Int): String {
        val days = seconds / 86400
        val hours = (seconds % 86400) / 3600
        val minutes = (seconds % 3600) / 60
        val secs = seconds % 60
        return buildList {
            if (days > 0) add(s(R.string.duration_days, days))
            if (hours > 0) add(s(R.string.duration_hours, hours))
            if (minutes > 0) add(s(R.string.duration_minutes, minutes))
            if (isEmpty()) add(s(R.string.duration_seconds, secs))
        }.joinToString(" ")
    }

    private fun JSONObject.optBooleanCompat(key: String): Boolean {
        return when (val value = opt(key)) {
            is Boolean -> value
            is Number -> value.toInt() != 0
            is String -> value.equals("true", ignoreCase = true) || value == "1" || value.equals("yes", ignoreCase = true)
            else -> false
        }
    }

    private fun String.isLikelyMacAddress(): Boolean =
        matches(Regex("(?i)^[0-9a-f]{2}(:[0-9a-f]{2}){5}$")) && this != "00:00:00:00:00:00"

    private fun ReplyStatus.displayError(): String = when (this) {
        ReplyStatus.Ok -> "OK"
        ReplyStatus.Forbidden -> s(R.string.msg_authentication_failed)
        ReplyStatus.Timeout -> s(R.string.msg_connection_timeout)
        ReplyStatus.NetworkError -> s(R.string.msg_network_error)
        ReplyStatus.Error -> s(R.string.msg_device_error)
        ReplyStatus.HandshakeError -> s(R.string.msg_tls_error)
        ReplyStatus.NotFound -> s(R.string.msg_luci_not_found)
    }

    private fun <T> List<T>.upsert(item: T, same: (T) -> Boolean): List<T> =
        if (any(same)) map { if (same(it)) item else it } else this + item

    class Factory(private val repository: SettingsRepository) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T = MainViewModel(repository) as T
    }
}
