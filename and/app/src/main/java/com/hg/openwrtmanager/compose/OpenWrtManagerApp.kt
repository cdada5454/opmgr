package com.hg.openwrtmanager.compose

import android.os.Build
import android.widget.Toast
import androidx.activity.compose.BackHandler
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.enableEdgeToEdge
import androidx.annotation.ChecksSdkIntAtLeast
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.clickable
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items as gridItems
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ElevatedCard
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Slider
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.hg.openwrtmanager.compose.model.Device
import com.hg.openwrtmanager.compose.model.Identity
import com.hg.openwrtmanager.compose.model.OverviewCard
import com.hg.openwrtmanager.compose.model.OverviewType
import com.hg.openwrtmanager.compose.model.ReplyStatus
import com.hg.openwrtmanager.compose.model.statusOverviewTypes
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

private val nextPlayerLightColorScheme = lightColorScheme(
    primary = Color(0xFF006A68),
    onPrimary = Color(0xFFFFFFFF),
    primaryContainer = Color(0xFF9CF1EE),
    onPrimaryContainer = Color(0xFF00504E),
    secondary = Color(0xFF4A6362),
    onSecondary = Color(0xFFFFFFFF),
    secondaryContainer = Color(0xFFCCE8E6),
    onSecondaryContainer = Color(0xFF324B4A),
    tertiary = Color(0xFF4A607B),
    onTertiary = Color(0xFFFFFFFF),
    tertiaryContainer = Color(0xFFD2E4FF),
    onTertiaryContainer = Color(0xFF324863),
    error = Color(0xFFBA1A1A),
    onError = Color(0xFFFFFFFF),
    errorContainer = Color(0xFFFFDAD6),
    onErrorContainer = Color(0xFF93000A),
    background = Color(0xFFF4FBF9),
    onBackground = Color(0xFF161D1C),
    surface = Color(0xFFF4FBF9),
    onSurface = Color(0xFF161D1C),
    surfaceVariant = Color(0xFFDAE5E3),
    onSurfaceVariant = Color(0xFF3F4948),
    outline = Color(0xFF6F7978),
    outlineVariant = Color(0xFFBEC9C7),
    scrim = Color(0xFF000000),
    inverseSurface = Color(0xFF2B3231),
    inverseOnSurface = Color(0xFFECF2F1),
    inversePrimary = Color(0xFF80D5D2),
    surfaceDim = Color(0xFFD5DBDA),
    surfaceBright = Color(0xFFF4FBF9),
    surfaceContainerLowest = Color(0xFFFFFFFF),
    surfaceContainerLow = Color(0xFFEFF5F4),
    surfaceContainer = Color(0xFFE9EFEE),
    surfaceContainerHigh = Color(0xFFE3E9E8),
    surfaceContainerHighest = Color(0xFFDDE4E3),
)

private val nextPlayerDarkColorScheme = darkColorScheme(
    primary = Color(0xFF80D5D2),
    onPrimary = Color(0xFF003736),
    primaryContainer = Color(0xFF00504E),
    onPrimaryContainer = Color(0xFF9CF1EE),
    secondary = Color(0xFFB0CCCA),
    onSecondary = Color(0xFF1B3534),
    secondaryContainer = Color(0xFF324B4A),
    onSecondaryContainer = Color(0xFFCCE8E6),
    tertiary = Color(0xFFB1C8E8),
    onTertiary = Color(0xFF1B324B),
    tertiaryContainer = Color(0xFF324863),
    onTertiaryContainer = Color(0xFFD2E4FF),
    error = Color(0xFFFFB4AB),
    onError = Color(0xFF690005),
    errorContainer = Color(0xFF93000A),
    onErrorContainer = Color(0xFFFFDAD6),
    background = Color(0xFF0E1514),
    onBackground = Color(0xFFDDE4E3),
    surface = Color(0xFF0E1514),
    onSurface = Color(0xFFDDE4E3),
    surfaceVariant = Color(0xFF3F4948),
    onSurfaceVariant = Color(0xFFBEC9C7),
    outline = Color(0xFF889392),
    outlineVariant = Color(0xFF3F4948),
    scrim = Color(0xFF000000),
    inverseSurface = Color(0xFFDDE4E3),
    inverseOnSurface = Color(0xFF2B3231),
    inversePrimary = Color(0xFF006A68),
    surfaceDim = Color(0xFF0E1514),
    surfaceBright = Color(0xFF343A3A),
    surfaceContainerLowest = Color(0xFF090F0F),
    surfaceContainerLow = Color(0xFF161D1C),
    surfaceContainer = Color(0xFF1A2120),
    surfaceContainerHigh = Color(0xFF252B2B),
    surfaceContainerHighest = Color(0xFF2F3635),
)

private val nextPlayerBackgroundPureBlack = Color(0xFF000000)
private val nextPlayerSurfacePureBlack = Color(0xFF000000)
private val nextPlayerSurfaceDimPureBlack = Color(0xFF000000)
private val nextPlayerSurfaceBrightPureBlack = Color(0xFF1A1A1A)
private val nextPlayerSurfaceContainerLowestPureBlack = Color(0xFF000000)
private val nextPlayerSurfaceContainerLowPureBlack = Color(0xFF0A0A0A)
private val nextPlayerSurfaceContainerPureBlack = Color(0xFF121212)
private val nextPlayerSurfaceContainerHighPureBlack = Color(0xFF1A1A1A)
private val nextPlayerSurfaceContainerHighestPureBlack = Color(0xFF222222)

@Composable
private fun nextPlayerOptionContainerColor(): Color {
    return MaterialTheme.colorScheme.surface
}

@Composable
private fun nextPlayerSelectedOptionContainerColor(): Color {
    return MaterialTheme.colorScheme.secondaryContainer
}

@Composable
private fun NextPlayerTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    highContrastDarkTheme: Boolean = false,
    dynamicColor: Boolean = true,
    content: @Composable () -> Unit,
) {
    val colorScheme = when {
        dynamicColor && supportsDynamicTheming() -> {
            val context = LocalContext.current
            when {
                darkTheme && highContrastDarkTheme -> dynamicDarkColorScheme(context).copy(
                    background = nextPlayerBackgroundPureBlack,
                    surface = nextPlayerSurfacePureBlack,
                    surfaceDim = nextPlayerSurfaceDimPureBlack,
                    surfaceBright = nextPlayerSurfaceBrightPureBlack,
                    surfaceContainerLowest = nextPlayerSurfaceContainerLowestPureBlack,
                    surfaceContainerLow = nextPlayerSurfaceContainerLowPureBlack,
                    surfaceContainer = nextPlayerSurfaceContainerPureBlack,
                    surfaceContainerHigh = nextPlayerSurfaceContainerHighPureBlack,
                    surfaceContainerHighest = nextPlayerSurfaceContainerHighestPureBlack,
                )
                darkTheme -> dynamicDarkColorScheme(context)
                else -> dynamicLightColorScheme(context)
            }
        }

        darkTheme && highContrastDarkTheme -> nextPlayerDarkColorScheme.copy(
            background = nextPlayerBackgroundPureBlack,
            surface = nextPlayerSurfacePureBlack,
            surfaceDim = nextPlayerSurfaceDimPureBlack,
            surfaceBright = nextPlayerSurfaceBrightPureBlack,
            surfaceContainerLowest = nextPlayerSurfaceContainerLowestPureBlack,
            surfaceContainerLow = nextPlayerSurfaceContainerLowPureBlack,
            surfaceContainer = nextPlayerSurfaceContainerPureBlack,
            surfaceContainerHigh = nextPlayerSurfaceContainerHighPureBlack,
            surfaceContainerHighest = nextPlayerSurfaceContainerHighestPureBlack,
        )
        darkTheme -> nextPlayerDarkColorScheme
        else -> nextPlayerLightColorScheme
    }

    MaterialTheme(colorScheme = colorScheme, content = content)
}

@ChecksSdkIntAtLeast(api = Build.VERSION_CODES.S)
private fun supportsDynamicTheming() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S

@Composable
fun OpenWrtManagerApp(viewModel: MainViewModel) {
    val context = LocalContext.current
    val state by viewModel.state.collectAsStateWithLifecycle()
    val dark = state.darkTheme || isSystemInDarkTheme()
    SideEffect {
        (context as? ComponentActivity)?.enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.auto(
                lightScrim = android.graphics.Color.TRANSPARENT,
                darkScrim = android.graphics.Color.TRANSPARENT,
                detectDarkMode = { dark },
            ),
            navigationBarStyle = SystemBarStyle.auto(
                lightScrim = android.graphics.Color.TRANSPARENT,
                darkScrim = android.graphics.Color.TRANSPARENT,
                detectDarkMode = { dark },
            ),
        )
    }
    NextPlayerTheme(darkTheme = dark, dynamicColor = true) {
        Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.surfaceContainer) {
            AppScaffold(state, viewModel)
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AppScaffold(state: AppUiState, viewModel: MainViewModel) {
    val topBarHeight = 90.dp
    val bottomBarHeight = 72.dp
    var showAddIdentity by remember { mutableStateOf(false) }
    var showAddDevice by remember { mutableStateOf(false) }
    var configDisplay by remember { mutableStateOf<OverviewDisplay?>(null) }
    var pageTitle by remember { mutableStateOf("") }
    val context = LocalContext.current

    LaunchedEffect(state.message) {
        if (state.message.isNotBlank()) {
            Toast.makeText(context, state.message, Toast.LENGTH_SHORT).show()
            viewModel.clearMessage()
        }
    }
    LaunchedEffect(state.selectedSection) {
        pageTitle = ""
    }
    var overviewLogActions by remember { mutableStateOf<LogTopBarActions?>(null) }
    var passwallTopBarActions by remember { mutableStateOf<PasswallTopBarActions?>(null) }
    DisposableEffect(state.selectedSection) {
        onDispose {
            overviewLogActions = null
            passwallTopBarActions = null
        }
    }

    Scaffold(
        containerColor = MaterialTheme.colorScheme.surfaceContainer,
        topBar = {
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(topBarHeight),
                color = MaterialTheme.colorScheme.surfaceContainer,
                contentColor = MaterialTheme.colorScheme.onSurface,
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(start = 16.dp, top = 22.dp, end = 4.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .padding(top = 10.dp),
                    ) {
                        Text(stringResource(R.string.app_name), maxLines = 1, overflow = TextOverflow.Ellipsis)
                        Text(
                            if (pageTitle.isNotBlank()) {
                                "${sectionTitle(state.selectedSection)} $pageTitle"
                            } else {
                                sectionTitle(state.selectedSection)
                            },
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                    }
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.End,
                    ) {
                    val logActions = overviewLogActions
                    if (logActions != null && state.selectedSection == Section.Overview) {
                        logActions(state.loading, viewModel::refreshOverview)
                    } else {
                        if (state.loading) {
                            Box(modifier = Modifier.size(48.dp), contentAlignment = Alignment.Center) {
                                CircularProgressIndicator(modifier = Modifier.size(24.dp), strokeWidth = 2.dp)
                            }
                        }
                        if (state.selectedSection == Section.Overview || state.selectedSection == Section.System) {
                            TextButton(
                                onClick = viewModel::refreshOverview,
                                modifier = Modifier.height(48.dp),
                            ) {
                                Text(stringResource(R.string.action_refresh))
                            }
                        }
                    }
                    if (state.selectedSection == Section.Passwall) {
                        passwallTopBarActions?.invoke()
                        if (state.passwallPendingChanges.isNotEmpty()) {
                            TextButton(
                                onClick = { viewModel.applyPasswallPendingChanges() },
                                enabled = !state.passwallApplying,
                            ) {
                                if (state.passwallApplying) {
                                    CircularProgressIndicator(modifier = Modifier.size(18.dp), strokeWidth = 2.dp)
                                } else {
                                    Text(stringResource(R.string.action_apply))
                                }
                            }
                        }
                        TextButton(
                            onClick = { viewModel.refreshPasswall() },
                            enabled = !state.passwallApplying && state.passwallPendingChanges.isEmpty(),
                        ) {
                            Text(stringResource(R.string.action_refresh))
                        }
                    }
                    }
                }
            }
        },
        bottomBar = {
            NavigationBar(
                modifier = Modifier.height(bottomBarHeight),
                containerColor = MaterialTheme.colorScheme.surfaceContainer,
                tonalElevation = 0.dp,
            ) {
                Section.entries.forEach { section ->
                    NavigationBarItem(
                        selected = state.selectedSection == section,
                        onClick = { viewModel.selectSection(section) },
                        icon = {
                            Icon(
                                imageVector = navIcon(section),
                                contentDescription = sectionTitle(section),
                                modifier = Modifier.size(navIconSize(section)),
                            )
                        },
                    )
                }
            }
        },
    ) { padding ->
        when (state.selectedSection) {
            Section.Overview -> OverviewScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                onConfig = { configDisplay = it },
                onPageTitleChange = { pageTitle = it },
                onLogActionsChange = { overviewLogActions = it },
            )
            Section.System -> SystemScreen(state, viewModel, padding, onPageTitleChange = { pageTitle = it })
            Section.Passwall -> NetworkPasswallScreen(
                state,
                viewModel,
                padding,
                onPageTitleChange = { pageTitle = it },
                onPasswallTopBarActionsChange = { passwallTopBarActions = it },
            )
            Section.Settings -> SettingsScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                onAddIdentity = { showAddIdentity = true },
                onAddDevice = { showAddDevice = true },
            )
        }
    }

    if (showAddIdentity) {
        IdentityDialog(
            identity = Identity(),
            onDismiss = { showAddIdentity = false },
            onSave = { viewModel.saveIdentity(it); showAddIdentity = false },
        )
    }
    if (showAddDevice) {
        DeviceDialog(
            device = Device(),
            identities = state.identities,
            onDismiss = { showAddDevice = false },
            onSave = { viewModel.saveDevice(it); showAddDevice = false },
        )
    }
    if (state.detailTitle.isNotBlank()) {
        DetailDialog(state.detailTitle, state.detailText, viewModel::clearDetail)
    }
    configDisplay?.let { display ->
        OverviewConfigDialog(
            display = display,
            selected = state.overviewConfig[display.card.guid].orEmpty(),
            onDismiss = { configDisplay = null },
            onSave = {
                viewModel.setOverviewConfig(display.card, it)
                configDisplay = null
            },
        )
    }
    state.servicesDevice?.let { device ->
        ServicesDialog(state, device, viewModel)
    }
    state.interfacesDevice?.let { device ->
        InterfacesDialog(state, device, viewModel)
    }
    state.wifiClientsDevice?.let { device ->
        WifiClientsDialog(state, device, viewModel)
    }
    if (state.onboardingVisible) {
        AlertDialog(
            onDismissRequest = viewModel::dismissOnboarding,
            title = { Text(stringResource(R.string.dialog_onboarding_title)) },
            text = {
                Text(stringResource(R.string.dialog_onboarding_body))
            },
            confirmButton = { Button(onClick = viewModel::dismissOnboarding) { Text(stringResource(R.string.action_ok)) } },
        )
    }
}

@Composable
private fun OverviewScreen(
    state: AppUiState,
    viewModel: MainViewModel,
    padding: PaddingValues,
    onConfig: (OverviewDisplay) -> Unit,
    onPageTitleChange: (String) -> Unit,
    onLogActionsChange: (LogTopBarActions?) -> Unit,
) {
    var selectedType by remember { mutableStateOf<OverviewType?>(null) }
    val pageTitle = selectedType?.let { overviewTitle(it) }.orEmpty()
    LaunchedEffect(pageTitle) {
        onPageTitleChange(pageTitle)
    }
    LaunchedEffect(selectedType) {
        if (selectedType?.isLogOverview() != true) onLogActionsChange(null)
    }
    DisposableEffect(Unit) {
        onDispose { onLogActionsChange(null) }
    }
    BackHandler(enabled = selectedType != null) {
        selectedType = null
    }
    val isLogPage = selectedType?.isLogOverview() == true
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(padding)
            .background(MaterialTheme.colorScheme.surfaceContainer)
            .then(if (isLogPage) Modifier else Modifier.padding(12.dp)),
        verticalArrangement = Arrangement.spacedBy(if (isLogPage) 0.dp else 10.dp),
    ) {
        if (state.devices.isEmpty()) {
            EmptyCard(stringResource(R.string.create_device_first))
            return@Column
        }
        if (!isLogPage) {
            TagFilterRow(state = state, viewModel = viewModel)
        }
        AnimatedContent(
            targetState = selectedType,
            transitionSpec = {
                val forward = initialState == null && targetState != null
                val backward = initialState != null && targetState == null
                val enter = slideInHorizontally { width -> if (forward) width else if (backward) -width else width } + fadeIn()
                val exit = slideOutHorizontally { width -> if (forward) -width else if (backward) width else -width } + fadeOut()
                enter togetherWith exit
            },
            label = "StatusPage",
            modifier = Modifier.weight(1f),
        ) { type ->
            if (type == null) {
                StatusHomeContent(
                    onTypeSelected = { selectedType = it },
                    modifier = Modifier.fillMaxSize(),
                )
            } else {
                StatusTypeContent(
                    state = state,
                    viewModel = viewModel,
                    type = type,
                    onConfig = onConfig,
                    onLogActionsChange = onLogActionsChange,
                    modifier = Modifier.fillMaxSize(),
                )
            }
        }
    }
}

@Composable
private fun StatusHomeContent(
    onTypeSelected: (OverviewType) -> Unit,
    modifier: Modifier = Modifier,
) {
    PrimaryOptionGrid(
        modifier = modifier,
    ) {
        gridItems(statusOverviewTypes(), key = { it.name }) { type ->
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(104.dp)
                    .clickable { onTypeSelected(type) },
                color = nextPlayerOptionContainerColor(),
                contentColor = MaterialTheme.colorScheme.onSurface,
                shape = MaterialTheme.shapes.large,
            ) {
                Column(
                    Modifier
                        .fillMaxSize()
                        .padding(14.dp),
                    verticalArrangement = Arrangement.Center,
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        overviewTypeIcon(type)?.let { icon ->
                            Box(
                                modifier = Modifier.size(if (type == OverviewType.SystemLog) 28.dp else 24.dp),
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(
                                    imageVector = icon,
                                    contentDescription = null,
                                    modifier = Modifier.size(24.dp),
                                )
                            }
                            Spacer(Modifier.width(8.dp))
                        }
                        Text(
                            overviewTitle(type),
                            fontWeight = FontWeight.SemiBold,
                            style = MaterialTheme.typography.titleMedium,
                        )
                    }
                    Text(
                        overviewGroupTitle(type),
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.bodySmall,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                    Text(
                        stringResource(R.string.passwall_page_open),
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.labelSmall,
                    )
                }
            }
        }
    }
}

@Composable
private fun StatusTypeContent(
    state: AppUiState,
    viewModel: MainViewModel,
    type: OverviewType,
    onConfig: (OverviewDisplay) -> Unit,
    onLogActionsChange: (LogTopBarActions?) -> Unit,
    modifier: Modifier = Modifier,
) {
    val cards = defaultOverviewCards(state.devices, state.selectedTag).filter { it.type == type }
    val isLogType = type.isLogOverview()
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = if (isLogType) PaddingValues(0.dp) else PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(if (isLogType) 0.dp else 10.dp),
    ) {
        if (cards.isEmpty()) {
            item { EmptyCard(stringResource(R.string.empty_overviews)) }
        }
        items(cards, key = { it.guid }) { card ->
            val display = state.overviews[card.guid]
            val isLogCard = type.isLogOverview()
            if (isLogCard) {
                if (display != null) {
                    LogOverviewView(
                        display = display,
                        type = type,
                        onActionsChange = onLogActionsChange,
                        modifier = Modifier.fillParentMaxHeight(),
                    )
                } else {
                    LaunchedEffect(type, card.guid) { onLogActionsChange(null) }
                    SelectionContainer(
                        modifier = Modifier
                            .fillParentMaxHeight()
                            .fillMaxWidth(),
                    ) {
                        Text(
                            stringResource(R.string.tap_refresh),
                            style = MaterialTheme.typography.bodyMedium,
                        )
                    }
                }
                return@items
            }
            ElevatedCard(
                colors = CardDefaults.elevatedCardColors(containerColor = nextPlayerOptionContainerColor()),
            ) {
                Column(
                    modifier = Modifier
                        .padding(16.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    if (display?.sections?.isNotEmpty() == true) {
                        if (type == OverviewType.Processes) {
                            LaunchedEffect(type, display.card.guid) { onLogActionsChange(null) }
                            ProcessOverviewView(display = display, viewModel = viewModel)
                        } else {
                            LaunchedEffect(type, display.card.guid) { onLogActionsChange(null) }
                            display.sections.forEach { section ->
                                OverviewSectionView(
                                    section = section,
                                    titleIcon = overviewSectionIcon(type, section.title),
                                )
                            }
                        }
                    } else {
                        LaunchedEffect(type, display?.card?.guid) { onLogActionsChange(null) }
                        SelectionContainer {
                            Text(
                                display?.text ?: stringResource(R.string.tap_refresh),
                                style = MaterialTheme.typography.bodyMedium,
                            )
                        }
                    }
                }
            }
        }
    }
}

private data class LogOption(val value: String, val label: String)
private data class KernelLogEntry(val severity: Int?, val time: Double?, val text: String)
private typealias LogTopBarActions = @Composable (loading: Boolean, onRefresh: () -> Unit) -> Unit
private typealias PasswallTopBarActions = @Composable () -> Unit

@Composable
private fun LogOverviewView(
    display: OverviewDisplay,
    type: OverviewType,
    onActionsChange: (LogTopBarActions?) -> Unit,
    modifier: Modifier = Modifier,
) {
    var query by remember(display.card.guid, type) { mutableStateOf("") }
    var invertText by remember(display.card.guid, type) { mutableStateOf(false) }
    var facility by remember(display.card.guid, type) { mutableStateOf("any") }
    var invertFacility by remember(display.card.guid, type) { mutableStateOf(false) }
    var severity by remember(display.card.guid, type) { mutableStateOf(if (type == OverviewType.SystemLog) "any" else "") }
    var invertSeverity by remember(display.card.guid, type) { mutableStateOf(false) }
    var maxRows by remember(display.card.guid, type) { mutableStateOf("1000") }
    var fromTime by remember(display.card.guid, type) { mutableStateOf("0") }
    var toTime by remember(display.card.guid, type) { mutableStateOf("") }
    var invertTimeRange by remember(display.card.guid, type) { mutableStateOf(false) }
    var reverseSort by remember(display.card.guid, type) { mutableStateOf(false) }
    var filtersExpanded by remember(display.card.guid, type) { mutableStateOf(false) }
    val listState = rememberLazyListState()
    val scope = rememberCoroutineScope()
    val allLines = remember(display.text) {
        display.text.lineSequence().toList()
    }
    val visibleLines = remember(
        type,
        display.text,
        query,
        invertText,
        facility,
        invertFacility,
        severity,
        invertSeverity,
        maxRows,
        fromTime,
        toTime,
        invertTimeRange,
        reverseSort,
    ) {
        if (type == OverviewType.KernelLog) {
            filteredKernelLogLines(
                lines = allLines,
                query = query,
                invertText = invertText,
                severity = severity,
                invertSeverity = invertSeverity,
                fromTime = fromTime,
                toTime = toTime,
                invertTimeRange = invertTimeRange,
                reverseSort = reverseSort,
            )
        } else {
            filteredSystemLogLines(
                lines = allLines,
                query = query,
                invertText = invertText,
                facility = facility,
                invertFacility = invertFacility,
                severity = severity,
                invertSeverity = invertSeverity,
                maxRows = maxRows,
            )
        }
    }

    LaunchedEffect(display.text, type) {
        if (visibleLines.isNotEmpty()) {
            listState.scrollToItem(visibleLines.lastIndex)
        }
    }
    val logActions: LogTopBarActions = { loading, onRefresh ->
        Row(verticalAlignment = Alignment.CenterVertically) {
            if (loading) {
                Box(modifier = Modifier.size(48.dp), contentAlignment = Alignment.Center) {
                    CircularProgressIndicator(modifier = Modifier.size(24.dp), strokeWidth = 2.dp)
                }
            }
            IconButton(onClick = { filtersExpanded = !filtersExpanded }) {
                Icon(
                    imageVector = TrafficMaterialSymbols.FilterAlt,
                    contentDescription = "${stringResource(if (filtersExpanded) R.string.action_hide else R.string.action_show)} ${stringResource(R.string.label_filter)}",
                )
            }
            IconButton(
                onClick = {
                    if (visibleLines.isNotEmpty()) {
                        scope.launch { listState.animateScrollToItem(0) }
                    }
                },
                enabled = visibleLines.isNotEmpty(),
            ) {
                Icon(
                    imageVector = TrafficMaterialSymbols.ExpandCircleUp,
                    contentDescription = stringResource(R.string.action_scroll_top),
                )
            }
            IconButton(
                onClick = {
                    if (visibleLines.isNotEmpty()) {
                        scope.launch { listState.animateScrollToItem(visibleLines.lastIndex) }
                    }
                },
                enabled = visibleLines.isNotEmpty(),
            ) {
                Icon(
                    imageVector = TrafficMaterialSymbols.ExpandCircleDown,
                    contentDescription = stringResource(R.string.action_scroll_bottom),
                )
            }
            TextButton(
                onClick = onRefresh,
                modifier = Modifier.height(48.dp),
            ) {
                Text(stringResource(R.string.action_refresh))
            }
        }
    }
    LaunchedEffect(display.card.guid, type, visibleLines.size, allLines.size, filtersExpanded) {
        onActionsChange(logActions)
    }
    DisposableEffect(Unit) {
        onDispose { onActionsChange(null) }
    }

    val systemFacilities = systemLogFacilities()
    val systemSeverities = systemLogSeverities()
    val kernelSeverities = kernelLogSeverities()

    Column(modifier = modifier, verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (filtersExpanded && type == OverviewType.SystemLog) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    LogCheckBox(
                        label = stringResource(R.string.label_not),
                        checked = invertFacility,
                        onCheckedChange = { invertFacility = it },
                    )
                    LogDropdown(
                        label = stringResource(R.string.label_facility),
                        options = systemFacilities,
                        selected = facility,
                        onSelected = { facility = it },
                        modifier = Modifier.weight(1f),
                    )
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    LogCheckBox(
                        label = stringResource(R.string.label_not),
                        checked = invertSeverity,
                        onCheckedChange = { invertSeverity = it },
                    )
                    LogDropdown(
                        label = stringResource(R.string.label_severity),
                        options = systemSeverities,
                        selected = severity,
                        onSelected = { severity = it },
                        modifier = Modifier.weight(1f),
                    )
                }
            }
        }
        if (filtersExpanded && type == OverviewType.KernelLog) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    LogCheckBox(
                        label = stringResource(R.string.label_not),
                        checked = invertTimeRange,
                        onCheckedChange = { invertTimeRange = it },
                    )
                    OutlinedTextField(
                        value = fromTime,
                        onValueChange = { fromTime = it },
                        label = { Text(stringResource(R.string.label_between)) },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.weight(1f),
                    )
                    OutlinedTextField(
                        value = toTime,
                        onValueChange = { toTime = it },
                        label = { Text(stringResource(R.string.label_and)) },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.weight(1f),
                    )
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    LogCheckBox(
                        label = stringResource(R.string.label_not),
                        checked = invertSeverity,
                        onCheckedChange = { invertSeverity = it },
                    )
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        LogDropdown(
                            label = stringResource(R.string.label_severity),
                            options = kernelSeverities,
                            selected = severity,
                            onSelected = { severity = it },
                            modifier = Modifier.fillMaxWidth(),
                        )
                        Text(
                            stringResource(R.string.label_and_above),
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall,
                        )
                    }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    LogCheckBox(
                        label = stringResource(R.string.label_reverse_sort),
                        checked = reverseSort,
                        onCheckedChange = { reverseSort = it },
                    )
                }
            }
        }
        if (filtersExpanded) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    LogCheckBox(
                        label = stringResource(R.string.label_not),
                        checked = invertText,
                        onCheckedChange = { invertText = it },
                    )
                    OutlinedTextField(
                        value = query,
                        onValueChange = { query = it },
                        label = { Text(stringResource(R.string.label_including)) },
                        singleLine = true,
                        modifier = Modifier.weight(1f),
                    )
                }
                if (type == OverviewType.SystemLog) {
                    OutlinedTextField(
                        value = maxRows,
                        onValueChange = { maxRows = it.filter(Char::isDigit).take(5) },
                        label = { Text(stringResource(R.string.label_max_rows)) },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                Row(horizontalArrangement = Arrangement.End, modifier = Modifier.fillMaxWidth()) {
                    TextButton(
                        onClick = {
                            query = ""
                            invertText = false
                            if (type == OverviewType.SystemLog) {
                                facility = "any"
                                invertFacility = false
                                severity = "any"
                                invertSeverity = false
                                maxRows = "1000"
                            } else {
                                severity = ""
                                invertSeverity = false
                                fromTime = "0"
                                toTime = ""
                                invertTimeRange = false
                                reverseSort = false
                            }
                        },
                    ) { Text(stringResource(R.string.action_clear)) }
                }
            }
        }
        if (visibleLines.isEmpty()) {
            Text(stringResource(R.string.msg_no_log_matches), color = MaterialTheme.colorScheme.onSurfaceVariant)
        } else {
            SelectionContainer(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
            ) {
                LazyColumn(
                    state = listState,
                    modifier = Modifier
                        .fillMaxSize(),
                    verticalArrangement = Arrangement.spacedBy(2.dp),
                ) {
                    items(visibleLines) { line ->
                        Text(
                            line,
                            style = MaterialTheme.typography.bodySmall,
                            fontFamily = FontFamily.Monospace,
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun LogDropdown(
    label: String,
    options: List<LogOption>,
    selected: String,
    onSelected: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    var expanded by remember(label) { mutableStateOf(false) }
    val selectedLabel = options.firstOrNull { it.value == selected }?.label ?: selected
    Box(modifier = modifier) {
        OutlinedButton(
            onClick = { expanded = true },
            modifier = Modifier.fillMaxWidth(),
        ) {
            Text("$label: $selectedLabel", maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            options.forEach { option ->
                DropdownMenuItem(
                    text = { Text(option.label) },
                    onClick = {
                        onSelected(option.value)
                        expanded = false
                    },
                )
            }
        }
    }
}

@Composable
private fun LogCheckBox(label: String, checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .height(48.dp)
            .clickable { onCheckedChange(!checked) },
    ) {
        Text(label, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Checkbox(checked = checked, onCheckedChange = onCheckedChange)
    }
}

@Composable
private fun systemLogFacilities(): List<LogOption> = listOf(
    LogOption("any", stringResource(R.string.log_any)),
    LogOption("kern", stringResource(R.string.log_facility_kernel)),
    LogOption("user", stringResource(R.string.log_facility_user)),
    LogOption("mail", stringResource(R.string.log_facility_mail)),
    LogOption("daemon", stringResource(R.string.log_facility_daemon)),
    LogOption("auth", stringResource(R.string.log_facility_auth)),
    LogOption("syslog", stringResource(R.string.log_facility_syslog)),
    LogOption("lpr", stringResource(R.string.log_facility_lpr)),
    LogOption("news", stringResource(R.string.log_facility_news)),
    LogOption("uucp", stringResource(R.string.log_facility_uucp)),
    LogOption("cron", stringResource(R.string.log_facility_cron)),
    LogOption("authpriv", stringResource(R.string.log_facility_auth_priv)),
    LogOption("ftp", stringResource(R.string.log_facility_ftp)),
    LogOption("ntp", stringResource(R.string.log_facility_ntp)),
    LogOption("security", stringResource(R.string.log_facility_audit)),
    LogOption("console", stringResource(R.string.log_facility_alert)),
    LogOption("local0", stringResource(R.string.log_facility_local0)),
    LogOption("local1", stringResource(R.string.log_facility_local1)),
    LogOption("local2", stringResource(R.string.log_facility_local2)),
    LogOption("local3", stringResource(R.string.log_facility_local3)),
    LogOption("local4", stringResource(R.string.log_facility_local4)),
    LogOption("local5", stringResource(R.string.log_facility_local5)),
    LogOption("local6", stringResource(R.string.log_facility_local6)),
    LogOption("local7", stringResource(R.string.log_facility_local7)),
)

@Composable
private fun systemLogSeverities(): List<LogOption> = listOf(
    LogOption("any", stringResource(R.string.log_any)),
    LogOption("emerg", stringResource(R.string.log_severity_emergency)),
    LogOption("alert", stringResource(R.string.log_severity_alert)),
    LogOption("crit", stringResource(R.string.log_severity_critical)),
    LogOption("err", stringResource(R.string.log_severity_error)),
    LogOption("warn", stringResource(R.string.log_severity_warning)),
    LogOption("notice", stringResource(R.string.log_severity_notice)),
    LogOption("info", stringResource(R.string.log_severity_info)),
    LogOption("debug", stringResource(R.string.log_severity_debug)),
)

@Composable
private fun kernelLogSeverities(): List<LogOption> = listOf(
    LogOption("", stringResource(R.string.log_default)),
    LogOption("1", stringResource(R.string.log_severity_alert)),
    LogOption("2", stringResource(R.string.log_severity_critical)),
    LogOption("3", stringResource(R.string.log_severity_error)),
    LogOption("4", stringResource(R.string.log_severity_warning)),
    LogOption("5", stringResource(R.string.log_severity_notice)),
    LogOption("6", stringResource(R.string.log_severity_info)),
    LogOption("7", stringResource(R.string.log_severity_debug)),
)

private fun filteredSystemLogLines(
    lines: List<String>,
    query: String,
    invertText: Boolean,
    facility: String,
    invertFacility: Boolean,
    severity: String,
    invertSeverity: Boolean,
    maxRows: String,
): List<String> {
    val limit = maxRows.toIntOrNull()?.coerceAtLeast(1) ?: 1000
    return lines
        .take(limit)
        .filter { line ->
            val sevMatch = severity == "any" || line.contains(".$severity")
            val facMatch = facility == "any" || line.contains("$facility.")
            invertSeverity != sevMatch && invertFacility != facMatch
        }
        .filter { line ->
            val match = query.isBlank() || line.contains(query)
            if (invertText) !match else match
        }
}

private fun filteredKernelLogLines(
    lines: List<String>,
    query: String,
    invertText: Boolean,
    severity: String,
    invertSeverity: Boolean,
    fromTime: String,
    toTime: String,
    invertTimeRange: Boolean,
    reverseSort: Boolean,
): List<String> {
    var entries = parseKernelLogEntries(lines)
    val start = fromTime.toDoubleOrNull()
    val end = toTime.toDoubleOrNull()
    if (start != null || end != null) {
        entries = entries.filter { entry ->
            val time = entry.time ?: return@filter false
            val inRange = when {
                start != null && end != null -> time >= start && time <= end
                start != null -> time >= start
                end != null -> time <= end
                else -> true
            }
            if (invertTimeRange) !inRange else inRange
        }
    }
    val minSeverity = severity.toIntOrNull()
    if (minSeverity != null) {
        entries = entries.filter { entry ->
            val entrySeverity = entry.severity ?: return@filter false
            if (invertSeverity) entrySeverity < minSeverity else entrySeverity >= minSeverity
        }
    } else if (invertSeverity) {
        entries = emptyList()
    }
    if (query.isNotBlank()) {
        entries = entries.filter { entry ->
            val match = entry.text.contains(query)
            if (invertText) !match else match
        }
    } else if (invertText) {
        entries = emptyList()
    }
    if (reverseSort) entries = entries.asReversed()
    return entries.map { it.text }
}

private fun parseKernelLogEntries(lines: List<String>): List<KernelLogEntry> {
    val entries = mutableListOf<KernelLogEntry>()
    var lastSeverity: Int? = null
    var lastTime: Double? = null
    lines.forEach { line ->
        val priorityMatch = Regex("""^<(\w+)>""").find(line)
        if (priorityMatch == null) return@forEach
        val tag = priorityMatch?.groupValues?.getOrNull(1)
        val isContinuation = tag == "c"
        val cleanLine = line.replace(Regex("""^<\w+>"""), "")
        val time = Regex("""^\[\s*(\d+(?:\.\d+)?)\]""").find(cleanLine)?.groupValues?.getOrNull(1)?.toDoubleOrNull()
        if (time != null) lastTime = time
        val parsedSeverity = tag?.toIntOrNull()
        if (!isContinuation && parsedSeverity != null) lastSeverity = parsedSeverity
        entries += KernelLogEntry(
            severity = if (isContinuation) lastSeverity else parsedSeverity ?: lastSeverity,
            time = time ?: lastTime,
            text = cleanLine,
        )
    }
    return entries
}

@Composable
private fun ProcessOverviewView(display: OverviewDisplay, viewModel: MainViewModel) {
    var query by remember(display.card.guid) { mutableStateOf("") }
    val sections = display.sections
    val visible = remember(sections, query) {
        val q = query.trim()
        if (q.isBlank()) {
            sections
        } else {
            sections.filter { section ->
                section.title.contains(q, ignoreCase = true) ||
                    section.rows.any { row -> row.label.contains(q, ignoreCase = true) || row.value.contains(q, ignoreCase = true) }
            }
        }
    }

    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            OutlinedTextField(
                value = query,
                onValueChange = { query = it },
                label = { Text(stringResource(R.string.label_filter)) },
                singleLine = true,
                modifier = Modifier.weight(1f),
            )
            TextButton(onClick = { query = "" }, enabled = query.isNotBlank()) {
                Text(stringResource(R.string.action_clear))
            }
        }
        Text(
            stringResource(R.string.label_process_visible_count, visible.size, sections.size),
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        if (visible.isEmpty()) {
            Text(stringResource(R.string.msg_no_process_matches), color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        visible.forEach { section ->
            ProcessSectionCard(
                section = section,
                onSignal = { pid, signal -> viewModel.signalProcess(display.card.deviceGuid, pid, signal) },
            )
        }
    }
}

@Composable
private fun ProcessSectionCard(section: OverviewSection, onSignal: (String, Int) -> Unit) {
    val pid = section.rows.firstOrNull { it.label == "PID" }?.value.orEmpty()
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 10.dp, vertical = 8.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.Top,
        ) {
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(3.dp),
            ) {
                Text(
                    section.title,
                    fontWeight = FontWeight.SemiBold,
                    style = MaterialTheme.typography.bodyMedium,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
                section.rows.forEach { row ->
                    Row(verticalAlignment = Alignment.Top) {
                        Text(
                            row.label,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall,
                            modifier = Modifier.width(76.dp),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                        SelectionContainer {
                            Text(
                                row.value,
                                modifier = Modifier.weight(1f),
                                style = MaterialTheme.typography.bodySmall,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                            )
                        }
                    }
                }
            }
            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                AssistChip(
                    onClick = { onSignal(pid, 1) },
                    enabled = pid.isNotBlank(),
                    label = { Text(stringResource(R.string.action_hangup_process), style = MaterialTheme.typography.labelSmall) },
                    modifier = Modifier.width(76.dp),
                )
                AssistChip(
                    onClick = { onSignal(pid, 15) },
                    enabled = pid.isNotBlank(),
                    label = { Text(stringResource(R.string.action_terminate_process), style = MaterialTheme.typography.labelSmall) },
                    modifier = Modifier.width(76.dp),
                )
                AssistChip(
                    onClick = { onSignal(pid, 9) },
                    enabled = pid.isNotBlank(),
                    label = { Text(stringResource(R.string.action_kill_process), style = MaterialTheme.typography.labelSmall) },
                    modifier = Modifier.width(76.dp),
                )
            }
        }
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

private enum class NetworkTopPage {
    Interfaces,
    Wireless,
    DhcpDns,
    Hostnames,
    StaticRoutes,
    Firewall,
    Diagnostics,
    Passwall,
}

@Composable
private fun NetworkPasswallScreen(
    state: AppUiState,
    viewModel: MainViewModel,
    padding: PaddingValues,
    onPageTitleChange: (String) -> Unit,
    onPasswallTopBarActionsChange: (PasswallTopBarActions?) -> Unit,
) {
    var selectedPage by remember { mutableStateOf<NetworkTopPage?>(null) }
    val selectedPageTitle = selectedPage?.let { networkTopPageTitle(it) }.orEmpty()
    BackHandler(enabled = selectedPage != null) {
        selectedPage = null
    }
    LaunchedEffect(selectedPageTitle) {
        onPageTitleChange(selectedPageTitle)
    }
    AnimatedContent(
        targetState = selectedPage,
        transitionSpec = {
            val forward = initialState == null && targetState != null
            val backward = initialState != null && targetState == null
            val enter = slideInHorizontally { width -> if (forward) width else if (backward) -width else width } + fadeIn()
            val exit = slideOutHorizontally { width -> if (forward) -width else if (backward) width else -width } + fadeOut()
            enter togetherWith exit
        },
        label = "NetworkTopPage",
        modifier = Modifier.fillMaxSize(),
    ) { page ->
        when (page) {
            null -> NetworkHomeContent(
                selectedDevice = state.devices.firstOrNull(),
                onPageSelected = { selectedPage = it },
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .background(MaterialTheme.colorScheme.surfaceContainer)
                    .padding(12.dp),
            )
            NetworkTopPage.Interfaces -> NetworkSectionScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                description = null,
            ) { device ->
                NetworkInterfacesContent(
                    device = device,
                    state = state,
                    viewModel = viewModel,
                    onTopBarActionsChange = onPasswallTopBarActionsChange,
                )
            }
            NetworkTopPage.Wireless -> NetworkSectionScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                description = stringResource(R.string.network_wireless_desc),
            ) { device ->
                AssistChip(onClick = { viewModel.updateWifiDevices(device) }, label = { Text(stringResource(R.string.action_update_wifi)) })
                AssistChip(onClick = { viewModel.openWifiClients(device) }, label = { Text(stringResource(R.string.action_wifi_clients)) })
            }
            NetworkTopPage.DhcpDns -> NetworkSectionScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                description = stringResource(R.string.network_dhcp_dns_desc),
            ) { device ->
                NetworkDhcpDnsContent(device = device, state = state, viewModel = viewModel)
            }
            NetworkTopPage.Hostnames -> NetworkSectionScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                description = stringResource(R.string.network_hostnames_desc),
            ) { device ->
                AssistChip(onClick = { viewModel.loadHostnamesConfig(device) }, label = { Text(stringResource(R.string.action_show)) })
            }
            NetworkTopPage.StaticRoutes -> NetworkSectionScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                description = stringResource(R.string.network_static_routes_desc),
            ) { device ->
                AssistChip(onClick = { viewModel.loadStaticRoutesConfig(device) }, label = { Text(stringResource(R.string.action_show)) })
            }
            NetworkTopPage.Firewall -> NetworkSectionScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                description = stringResource(R.string.network_firewall_desc),
            ) { device ->
                AssistChip(onClick = { viewModel.loadFirewallConfig(device) }, label = { Text(stringResource(R.string.action_show)) })
            }
            NetworkTopPage.Diagnostics -> NetworkSectionScreen(
                state = state,
                viewModel = viewModel,
                padding = padding,
                description = stringResource(R.string.network_diagnostics_desc),
            ) { device ->
                AssistChip(onClick = { viewModel.runNetworkDiagnostics(device) }, label = { Text(stringResource(R.string.action_test)) })
            }
            NetworkTopPage.Passwall -> PasswallScreen(
                state,
                viewModel,
                padding,
                onTopBarActionsChange = onPasswallTopBarActionsChange,
                onPageTitleChange = { title ->
                    onPageTitleChange(
                        if (title.isBlank()) {
                            selectedPageTitle
                        } else {
                            "$selectedPageTitle $title"
                        },
                    )
                },
            )
        }
    }
}

@Composable
private fun NetworkHomeContent(
    selectedDevice: Device?,
    onPageSelected: (NetworkTopPage) -> Unit,
    modifier: Modifier = Modifier,
) {
    PrimaryOptionGrid(
        modifier = modifier,
    ) {
        gridItems(NetworkTopPage.entries, key = { it.name }) { page ->
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(92.dp)
                    .clickable(enabled = selectedDevice != null) { onPageSelected(page) },
                color = nextPlayerOptionContainerColor(),
                contentColor = MaterialTheme.colorScheme.onSurface,
                shape = MaterialTheme.shapes.large,
            ) {
                Column(
                    Modifier
                        .fillMaxSize()
                        .padding(14.dp),
                    verticalArrangement = Arrangement.Center,
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        networkTopPageIcon(page)?.let { icon ->
                            Icon(
                                imageVector = icon,
                                contentDescription = null,
                                modifier = Modifier.size(24.dp),
                            )
                            Spacer(Modifier.width(8.dp))
                        }
                        Text(
                            networkTopPageTitle(page),
                            fontWeight = FontWeight.SemiBold,
                            style = MaterialTheme.typography.titleMedium,
                        )
                    }
                    Text(
                        stringResource(R.string.passwall_page_open),
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.bodySmall,
                    )
                }
            }
        }
    }
}

@Composable
private fun NetworkSectionScreen(
    state: AppUiState,
    viewModel: MainViewModel,
    padding: PaddingValues,
    description: String?,
    actions: @Composable ColumnScope.(Device) -> Unit,
) {
    val devices = state.devices.filter { state.selectedTag == null || it.tag == state.selectedTag }
    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .padding(padding),
        contentPadding = PaddingValues(12.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            TagFilterRow(state = state, viewModel = viewModel)
        }
        if (!description.isNullOrBlank()) {
            item {
                Text(
                    description,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    style = MaterialTheme.typography.bodySmall,
                )
            }
        }
        if (state.devices.isEmpty()) {
            item { EmptyCard(stringResource(R.string.create_device_first)) }
        }
        items(devices, key = { it.guid }) { device ->
            ElevatedCard(colors = CardDefaults.elevatedCardColors(containerColor = nextPlayerOptionContainerColor())) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    actions(device)
                }
            }
        }
    }
}

private enum class NetworkInterfacesPage {
    Interfaces,
    Devices,
    GlobalOptions,
}

@Composable
private fun NetworkInterfacesContent(
    device: Device,
    state: AppUiState,
    viewModel: MainViewModel,
    onTopBarActionsChange: (PasswallTopBarActions?) -> Unit,
) {
    var selectedPage by remember { mutableStateOf(NetworkInterfacesPage.Interfaces) }
    val topBarActions: PasswallTopBarActions = {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(2.dp)) {
            NetworkInterfacesPage.entries.forEach { page ->
                PasswallTopBarTextTab(
                    text = networkInterfacesPageShortTitle(page),
                    selected = selectedPage == page,
                    onClick = { selectedPage = page },
                )
            }
        }
    }
    SideEffect {
        onTopBarActionsChange(topBarActions)
    }
    DisposableEffect(Unit) {
        onDispose { onTopBarActionsChange(null) }
    }
    Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
        when (selectedPage) {
            NetworkInterfacesPage.Interfaces -> NetworkInterfacesListContent(device = device, state = state, viewModel = viewModel)
            NetworkInterfacesPage.Devices -> NetworkDevicesContent(device = device, state = state, viewModel = viewModel)
            NetworkInterfacesPage.GlobalOptions -> NetworkGlobalOptionsContent(device = device, state = state, viewModel = viewModel)
        }
    }
}

@Composable
private fun networkInterfacesPageShortTitle(page: NetworkInterfacesPage): String = when (page) {
    NetworkInterfacesPage.Interfaces -> stringResource(R.string.nav_interfaces)
    NetworkInterfacesPage.Devices -> stringResource(R.string.nav_devices)
    NetworkInterfacesPage.GlobalOptions -> stringResource(R.string.network_global_short)
}

@Composable
private fun NetworkInterfacesListContent(device: Device, state: AppUiState, viewModel: MainViewModel) {
    var editTarget by remember { mutableStateOf<InterfaceItem?>(null) }
    var addOpen by remember { mutableStateOf(false) }
    var deleteTarget by remember { mutableStateOf<InterfaceItem?>(null) }
    LaunchedEffect(device.guid) {
        viewModel.refreshInterfaces(device)
    }
    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Button(onClick = { addOpen = true }) {
            Text(stringResource(R.string.network_add_interface))
        }
        TextButton(onClick = { viewModel.refreshInterfaces(device) }) {
            Text(stringResource(R.string.action_refresh))
        }
    }
    if (state.interfaces.isEmpty()) {
        EmptyCard(stringResource(R.string.no_interface_data))
    } else {
        state.interfaces.forEach { item ->
            NetworkInterfaceCard(
                device = device,
                item = item,
                viewModel = viewModel,
                onEdit = { editTarget = item },
                onDelete = { deleteTarget = item },
            )
        }
    }
    if (addOpen) {
        NetworkInterfaceDialog(
            title = stringResource(R.string.network_add_interface),
            initial = NetworkInterfaceDraft(name = "", protocol = "dhcp"),
            editingName = null,
            onDismiss = { addOpen = false },
            onSave = { draft ->
                viewModel.saveNetworkInterface(device, null, draft)
                addOpen = false
            },
        )
    }
    editTarget?.let { item ->
        NetworkInterfaceDialog(
            title = stringResource(R.string.network_edit_interface, item.name),
            initial = item.toNetworkInterfaceDraftUi(),
            editingName = item.name,
            onDismiss = { editTarget = null },
            onSave = { draft ->
                viewModel.saveNetworkInterface(device, item.name, draft)
                editTarget = null
            },
        )
    }
    deleteTarget?.let { item ->
        AlertDialog(
            onDismissRequest = { deleteTarget = null },
            title = { Text(stringResource(R.string.network_delete_interface)) },
            text = { Text(stringResource(R.string.network_delete_interface_body, item.name)) },
            confirmButton = {
                Button(
                    onClick = {
                        viewModel.deleteNetworkInterface(device, item.name)
                        deleteTarget = null
                    },
                ) {
                    Text(stringResource(R.string.action_delete))
                }
            },
            dismissButton = { TextButton(onClick = { deleteTarget = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun NetworkDevicesContent(device: Device, state: AppUiState, viewModel: MainViewModel) {
    var addOpen by remember { mutableStateOf(false) }
    var editTarget by remember { mutableStateOf<NetworkDeviceItem?>(null) }
    var unconfigureTarget by remember { mutableStateOf<NetworkDeviceItem?>(null) }
    LaunchedEffect(device.guid) {
        viewModel.refreshNetworkDevices(device)
    }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(device.displayName, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
        TextButton(onClick = { addOpen = true }) {
            Text(stringResource(R.string.network_add_device_config))
        }
        TextButton(onClick = { viewModel.refreshNetworkDevices(device) }) {
            Text(stringResource(R.string.action_refresh))
        }
    }
    if (state.networkDevices.isEmpty()) {
        EmptyCard(stringResource(R.string.msg_no_network_device_data))
    } else {
        state.networkDevices.forEach { item ->
            NetworkDeviceCard(
                item = item,
                onEdit = { editTarget = item },
                onUnconfigure = { unconfigureTarget = item },
            )
        }
    }
    if (addOpen) {
        NetworkDeviceDialog(
            title = stringResource(R.string.network_add_device_config),
            initial = NetworkDeviceDraft(),
            onDismiss = { addOpen = false },
            onSave = { draft ->
                viewModel.saveNetworkDevice(device, draft)
                addOpen = false
            },
        )
    }
    editTarget?.let { item ->
        NetworkDeviceDialog(
            title = if (item.runtimeOnly) {
                stringResource(R.string.network_configure_device, item.name)
            } else {
                stringResource(R.string.network_edit_device_config, item.name)
            },
            initial = item.toNetworkDeviceDraft(),
            onDismiss = { editTarget = null },
            onSave = { draft ->
                viewModel.saveNetworkDevice(device, draft)
                editTarget = null
            },
        )
    }
    unconfigureTarget?.let { item ->
        AlertDialog(
            onDismissRequest = { unconfigureTarget = null },
            title = { Text(stringResource(R.string.network_action_unconfigure)) },
            text = { Text(stringResource(R.string.network_unconfigure_device_body, item.name)) },
            confirmButton = {
                Button(
                    onClick = {
                        viewModel.deleteNetworkDeviceConfig(device, item)
                        unconfigureTarget = null
                    },
                ) {
                    Text(stringResource(R.string.network_action_unconfigure))
                }
            },
            dismissButton = { TextButton(onClick = { unconfigureTarget = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun NetworkDeviceCard(item: NetworkDeviceItem, onEdit: () -> Unit, onUnconfigure: () -> Unit) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                networkDeviceIcon(item)?.let { icon ->
                    Icon(imageVector = icon, contentDescription = null, modifier = Modifier.size(24.dp))
                    Spacer(Modifier.width(8.dp))
                }
                Column(Modifier.weight(1f)) {
                    Text(item.name, fontWeight = FontWeight.SemiBold)
                    Text(
                        listOf(
                            if (item.up) stringResource(R.string.status_up) else stringResource(R.string.status_down),
                            networkDeviceTypeLabel(item.type),
                            if (item.runtimeOnly) stringResource(R.string.network_runtime_device) else "UCI",
                        ).filterNotNull().joinToString("  "),
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.bodySmall,
                    )
                }
            }
            Row(verticalAlignment = Alignment.Top) {
                NetworkInfoRows(item.rows, modifier = Modifier.weight(1f))
                Column(
                    horizontalAlignment = Alignment.End,
                    verticalArrangement = Arrangement.spacedBy(2.dp),
                ) {
                    NetworkActionButton(
                        label = if (item.runtimeOnly) stringResource(R.string.action_config) else stringResource(R.string.action_edit),
                        onClick = onEdit,
                    )
                    NetworkActionButton(
                        label = stringResource(R.string.network_action_unconfigure),
                        enabled = !item.runtimeOnly,
                        onClick = onUnconfigure,
                    )
                }
            }
        }
    }
}

@Composable
private fun NetworkDeviceDialog(
    title: String,
    initial: NetworkDeviceDraft,
    onDismiss: () -> Unit,
    onSave: (NetworkDeviceDraft) -> Unit,
) {
    var name by remember(initial) { mutableStateOf(initial.name) }
    var type by remember(initial) { mutableStateOf(initial.type.ifBlank { "ethernet" }) }
    var macaddr by remember(initial) { mutableStateOf(initial.macaddr) }
    var mtu by remember(initial) { mutableStateOf(initial.mtu) }
    var txQueueLen by remember(initial) { mutableStateOf(initial.txQueueLen) }
    var ports by remember(initial) { mutableStateOf(initial.ports) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.verticalScroll(rememberScrollState())) {
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it.trim() },
                    label = { Text(stringResource(R.string.label_device)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                NetworkDeviceTypeDropdown(type = type, onSelected = { type = it })
                OutlinedTextField(
                    value = macaddr,
                    onValueChange = { macaddr = it },
                    label = { Text(stringResource(R.string.label_mac_address)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = mtu,
                    onValueChange = { mtu = it.filter { ch -> ch.isDigit() } },
                    label = { Text(stringResource(R.string.network_label_mtu)) },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = txQueueLen,
                    onValueChange = { txQueueLen = it.filter { ch -> ch.isDigit() } },
                    label = { Text(stringResource(R.string.network_label_tx_queue_len)) },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                if (type == "bridge") {
                    OutlinedTextField(
                        value = ports,
                        onValueChange = { ports = it },
                        label = { Text(stringResource(R.string.network_label_ports)) },
                        singleLine = false,
                        minLines = 2,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    onSave(
                        NetworkDeviceDraft(
                            sectionName = initial.sectionName,
                            name = name.trim(),
                            type = type,
                            macaddr = macaddr.trim(),
                            mtu = mtu.trim(),
                            txQueueLen = txQueueLen.trim(),
                            ports = ports.trim(),
                        ),
                    )
                },
                enabled = name.trim().isNotBlank(),
            ) {
                Text(stringResource(R.string.action_save))
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun NetworkDeviceTypeDropdown(type: String, onSelected: (String) -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    val options = listOf(
        "ethernet" to stringResource(R.string.network_device_ethernet),
        "bridge" to stringResource(R.string.network_device_bridge),
        "8021q" to stringResource(R.string.network_device_vlan_8021q),
        "8021ad" to stringResource(R.string.network_device_vlan_8021ad),
        "bonding" to stringResource(R.string.network_device_bonding),
        "macvlan" to stringResource(R.string.network_device_macvlan),
        "veth" to stringResource(R.string.network_device_veth),
        "vrf" to stringResource(R.string.network_device_vrf),
        "tunnel" to stringResource(R.string.network_device_tunnel),
    )
    Box {
        OutlinedTextField(
            value = options.firstOrNull { it.first == type }?.second ?: type,
            onValueChange = {},
            readOnly = true,
            label = { Text(stringResource(R.string.label_type)) },
            modifier = Modifier
                .fillMaxWidth()
                .clickable { expanded = true },
        )
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            options.forEach { option ->
                DropdownMenuItem(
                    text = { Text(option.second) },
                    onClick = {
                        onSelected(option.first)
                        expanded = false
                    },
                )
            }
        }
    }
}

private fun NetworkDeviceItem.toNetworkDeviceDraft(): NetworkDeviceDraft =
    NetworkDeviceDraft(
        sectionName = if (runtimeOnly) "" else sectionName,
        name = name,
        type = type.ifBlank { "ethernet" },
        macaddr = macaddr,
        mtu = mtu,
        txQueueLen = txQueueLen,
        ports = ports,
    )

@Composable
private fun networkDeviceTypeLabel(type: String): String = when (type) {
    "8021q" -> stringResource(R.string.network_device_vlan_8021q)
    "8021ad" -> stringResource(R.string.network_device_vlan_8021ad)
    "bonding" -> stringResource(R.string.network_device_bonding)
    "bridge" -> stringResource(R.string.network_device_bridge)
    "tunnel" -> stringResource(R.string.network_device_tunnel)
    "macvlan" -> stringResource(R.string.network_device_macvlan)
    "veth" -> stringResource(R.string.network_device_veth)
    "vrf" -> stringResource(R.string.network_device_vrf)
    else -> stringResource(R.string.network_device_ethernet)
}

private fun networkDeviceIcon(item: NetworkDeviceItem): ImageVector? = when (item.type) {
    "bridge" -> PasswallMaterialSymbols.Graph2
    "8021q", "8021ad" -> PasswallMaterialSymbols.Route
    "tunnel", "vrf" -> PasswallMaterialSymbols.Security
    else -> networkStatusSectionIcon(item.name)
}

@Composable
private fun NetworkInfoRows(rows: List<InfoRow>, modifier: Modifier = Modifier) {
    Column(modifier = modifier, verticalArrangement = Arrangement.spacedBy(2.dp)) {
        rows.forEach { row ->
            Row(verticalAlignment = Alignment.Top) {
                Text(
                    text = row.label,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    style = MaterialTheme.typography.bodySmall,
                    modifier = Modifier.width(110.dp),
                )
                SelectionContainer {
                    Text(
                        text = row.value,
                        style = MaterialTheme.typography.bodySmall,
                        modifier = Modifier.weight(1f),
                    )
                }
            }
        }
    }
}

@Composable
private fun NetworkGlobalOptionsContent(device: Device, state: AppUiState, viewModel: MainViewModel) {
    LaunchedEffect(device.guid) {
        viewModel.refreshNetworkGlobalOptions(device)
    }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(stringResource(R.string.network_global_options), fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
        TextButton(onClick = { viewModel.refreshNetworkGlobalOptions(device) }) {
            Text(stringResource(R.string.action_refresh))
        }
    }
    val options = state.networkGlobalOptions
    if (options == null) {
        EmptyCard(stringResource(R.string.tap_refresh))
        return
    }
    NetworkGlobalOptionsEditor(device = device, options = options, viewModel = viewModel)
    if (options.rows.isNotEmpty()) {
        InfoSectionCard(title = stringResource(R.string.label_information), rows = options.rows)
    }
}

@Composable
private fun NetworkGlobalOptionsEditor(device: Device, options: NetworkGlobalOptions, viewModel: MainViewModel) {
    var ulaPrefix by remember(options.sectionName, options.ulaPrefix) { mutableStateOf(options.ulaPrefix) }
    var dhcpDefaultDuid by remember(options.sectionName, options.dhcpDefaultDuid) { mutableStateOf(options.dhcpDefaultDuid) }
    var multipath by remember(options.sectionName, options.multipath) { mutableStateOf(options.multipath) }
    var tcpL3mdev by remember(options.sectionName, options.tcpL3mdev) { mutableStateOf(options.tcpL3mdev) }
    var udpL3mdev by remember(options.sectionName, options.udpL3mdev) { mutableStateOf(options.udpL3mdev) }
    var packetSteering by remember(options.sectionName, options.packetSteering) { mutableStateOf(options.packetSteering) }
    var steeringFlows by remember(options.sectionName, options.steeringFlows) { mutableStateOf(options.steeringFlows) }
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            OutlinedTextField(
                value = ulaPrefix,
                onValueChange = { ulaPrefix = it },
                label = { Text(stringResource(R.string.network_label_ula_prefix)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            OutlinedTextField(
                value = dhcpDefaultDuid,
                onValueChange = { dhcpDefaultDuid = it.filter { ch -> ch.isLetterOrDigit() } },
                label = { Text(stringResource(R.string.network_label_dhcp_default_duid)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            NetworkSwitchRow(
                title = stringResource(R.string.network_label_multipath),
                description = stringResource(R.string.network_multipath_desc),
                checked = multipath,
                onCheckedChange = { multipath = it },
            )
            NetworkSwitchRow(
                title = stringResource(R.string.network_label_tcp_l3mdev),
                description = stringResource(R.string.network_l3mdev_desc, "TCP"),
                checked = tcpL3mdev,
                onCheckedChange = { tcpL3mdev = it },
            )
            NetworkSwitchRow(
                title = stringResource(R.string.network_label_udp_l3mdev),
                description = stringResource(R.string.network_l3mdev_desc, "UDP"),
                checked = udpL3mdev,
                onCheckedChange = { udpL3mdev = it },
            )
            NetworkPacketSteeringDropdown(value = packetSteering, onSelected = { packetSteering = it })
            OutlinedTextField(
                value = steeringFlows,
                onValueChange = { steeringFlows = it.filter { ch -> ch.isDigit() } },
                label = { Text(stringResource(R.string.network_label_steering_flows)) },
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                enabled = packetSteering != "0",
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            Button(
                onClick = {
                    viewModel.saveNetworkGlobalOptions(
                        device,
                        options.copy(
                            ulaPrefix = ulaPrefix.trim(),
                            dhcpDefaultDuid = dhcpDefaultDuid.trim(),
                            multipath = multipath,
                            tcpL3mdev = tcpL3mdev,
                            udpL3mdev = udpL3mdev,
                            packetSteering = packetSteering,
                            steeringFlows = steeringFlows.trim(),
                        ),
                    )
                },
            ) {
                Text(stringResource(R.string.action_save))
            }
        }
    }
}

@Composable
private fun NetworkSwitchRow(
    title: String,
    description: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) {
            Text(title, fontWeight = FontWeight.SemiBold)
            Text(
                description,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
        }
        Switch(checked = checked, onCheckedChange = onCheckedChange)
    }
}

@Composable
private fun NetworkPacketSteeringDropdown(value: String, onSelected: (String) -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    val options = listOf(
        "0" to stringResource(R.string.status_disabled),
        "1" to stringResource(R.string.status_enabled),
        "2" to stringResource(R.string.network_packet_steering_all_cpus),
    )
    Box {
        OutlinedTextField(
            value = options.firstOrNull { it.first == value }?.second ?: value,
            onValueChange = {},
            readOnly = true,
            label = { Text(stringResource(R.string.network_label_packet_steering)) },
            supportingText = { Text(stringResource(R.string.network_packet_steering_desc)) },
            modifier = Modifier
                .fillMaxWidth()
                .clickable { expanded = true },
        )
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            options.forEach { option ->
                DropdownMenuItem(
                    text = { Text(option.second) },
                    onClick = {
                        onSelected(option.first)
                        expanded = false
                    },
                )
            }
        }
    }
}

@Composable
private fun NetworkInterfaceCard(
    device: Device,
    item: InterfaceItem,
    viewModel: MainViewModel,
    onEdit: () -> Unit,
    onDelete: () -> Unit,
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                networkStatusSectionIcon(item.name)?.let { icon ->
                    Icon(imageVector = icon, contentDescription = null, modifier = Modifier.size(24.dp))
                    Spacer(Modifier.width(8.dp))
                }
                Column(Modifier.weight(1f)) {
                    Text(item.name, fontWeight = FontWeight.SemiBold)
                    Text(
                        listOf(
                            if (item.up) stringResource(R.string.status_up) else stringResource(R.string.status_down),
                            item.protocol.ifBlank { null },
                            item.device.ifBlank { null },
                        ).filterNotNull().joinToString("  "),
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.bodySmall,
                    )
                }
            }
            Row(verticalAlignment = Alignment.Top) {
                NetworkInfoRows(item.rows, modifier = Modifier.weight(1f))
                Column(
                    horizontalAlignment = Alignment.End,
                    verticalArrangement = Arrangement.spacedBy(2.dp),
                ) {
                    NetworkActionButton(label = stringResource(R.string.action_start), enabled = !item.up) {
                        viewModel.startInterface(device, item.name)
                    }
                    NetworkActionButton(label = stringResource(R.string.action_restart)) {
                        viewModel.restartInterface(device, item.name)
                    }
                    NetworkActionButton(label = stringResource(R.string.action_stop), enabled = item.up) {
                        viewModel.stopInterface(device, item.name)
                    }
                    NetworkActionButton(
                        label = if (item.disabled) stringResource(R.string.action_enable) else stringResource(R.string.action_disable),
                        enabled = item.configured && !item.dynamic,
                    ) {
                        viewModel.setNetworkInterfaceDisabled(device, item.name, !item.disabled)
                    }
                    NetworkActionButton(label = stringResource(R.string.action_edit), enabled = item.configured && !item.dynamic, onClick = onEdit)
                    NetworkActionButton(
                        label = stringResource(R.string.action_delete),
                        enabled = item.configured && !item.dynamic && item.name != "loopback" && item.name != "lo",
                        onClick = onDelete,
                    )
                }
            }
        }
    }
}

@Composable
private fun NetworkActionButton(label: String, enabled: Boolean = true, onClick: () -> Unit) {
    Surface(
        modifier = Modifier
            .width(58.dp)
            .height(24.dp)
            .then(if (enabled) Modifier.clickable(onClick = onClick) else Modifier),
        color = if (enabled) MaterialTheme.colorScheme.secondaryContainer else MaterialTheme.colorScheme.surfaceVariant,
        contentColor = if (enabled) MaterialTheme.colorScheme.onSecondaryContainer else MaterialTheme.colorScheme.onSurfaceVariant,
        shape = MaterialTheme.shapes.small,
    ) {
        Box(contentAlignment = Alignment.Center) {
            Text(
                label,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                style = MaterialTheme.typography.labelSmall,
            )
        }
    }
}

@Composable
private fun NetworkInterfaceDialog(
    title: String,
    initial: NetworkInterfaceDraft,
    editingName: String?,
    onDismiss: () -> Unit,
    onSave: (NetworkInterfaceDraft) -> Unit,
) {
    var name by remember(initial, editingName) { mutableStateOf(initial.name) }
    var protocol by remember(initial, editingName) { mutableStateOf(initial.protocol.ifBlank { "dhcp" }) }
    var device by remember(initial, editingName) { mutableStateOf(initial.device) }
    var ipaddr by remember(initial, editingName) { mutableStateOf(initial.ipaddr) }
    var netmask by remember(initial, editingName) { mutableStateOf(initial.netmask) }
    var gateway by remember(initial, editingName) { mutableStateOf(initial.gateway) }
    var dns by remember(initial, editingName) { mutableStateOf(initial.dns) }
    var disabled by remember(initial, editingName) { mutableStateOf(initial.disabled) }
    var autoStart by remember(initial, editingName) { mutableStateOf(initial.autoStart) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.verticalScroll(rememberScrollState())) {
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it.filter { ch -> ch.isLetterOrDigit() || ch == '_' || ch == '-' }.take(32) },
                    label = { Text(stringResource(R.string.network_interface_name)) },
                    enabled = editingName == null,
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                NetworkProtocolDropdown(protocol = protocol, onSelected = { protocol = it })
                OutlinedTextField(
                    value = device,
                    onValueChange = { device = it },
                    label = { Text(stringResource(R.string.label_device)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                if (protocol == "static") {
                    OutlinedTextField(
                        value = ipaddr,
                        onValueChange = { ipaddr = it },
                        label = { Text(stringResource(R.string.field_address)) },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                    )
                    OutlinedTextField(
                        value = netmask,
                        onValueChange = { netmask = it },
                        label = { Text(stringResource(R.string.network_label_netmask)) },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                    )
                    OutlinedTextField(
                        value = gateway,
                        onValueChange = { gateway = it },
                        label = { Text(stringResource(R.string.label_gateway)) },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                    )
                    OutlinedTextField(
                        value = dns,
                        onValueChange = { dns = it },
                        label = { Text(stringResource(R.string.label_dns)) },
                        singleLine = false,
                        minLines = 2,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Checkbox(checked = disabled, onCheckedChange = { disabled = it })
                    Text(stringResource(R.string.network_disable_interface))
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Checkbox(checked = autoStart, onCheckedChange = { autoStart = it })
                    Text(stringResource(R.string.network_auto_start))
                }
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    onSave(
                        NetworkInterfaceDraft(
                            name = name.trim(),
                            protocol = protocol,
                            device = device.trim(),
                            ipaddr = ipaddr.trim(),
                            netmask = netmask.trim(),
                            gateway = gateway.trim(),
                            dns = dns.trim(),
                            disabled = disabled,
                            autoStart = autoStart,
                        ),
                    )
                },
                enabled = name.trim().isNotBlank(),
            ) {
                Text(stringResource(R.string.action_save))
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun NetworkProtocolDropdown(protocol: String, onSelected: (String) -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    val options = listOf(
        "dhcp" to "DHCP",
        "static" to stringResource(R.string.network_protocol_static),
        "dhcpv6" to "DHCPv6",
        "none" to stringResource(R.string.network_protocol_unmanaged),
    )
    Box {
        OutlinedTextField(
            value = options.firstOrNull { it.first == protocol }?.second ?: protocol,
            onValueChange = {},
            readOnly = true,
            label = { Text(stringResource(R.string.label_protocol)) },
            modifier = Modifier
                .fillMaxWidth()
                .clickable { expanded = true },
        )
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            options.forEach { option ->
                DropdownMenuItem(
                    text = { Text(option.second) },
                    onClick = {
                        onSelected(option.first)
                        expanded = false
                    },
                )
            }
        }
    }
}

@Composable
private fun InterfaceItem.toNetworkInterfaceDraftUi(): NetworkInterfaceDraft {
    val gatewayLabel = stringResource(R.string.label_gateway)
    val dnsLabel = stringResource(R.string.label_dns)
    val netmaskLabel = stringResource(R.string.network_label_netmask)
    fun rowValue(label: String): String = rows.firstOrNull { it.label == label }?.value.orEmpty()
    return NetworkInterfaceDraft(
        name = name,
        protocol = protocol.ifBlank { "dhcp" },
        device = device,
        ipaddr = address.substringBefore("/"),
        netmask = rowValue(netmaskLabel),
        gateway = rowValue(gatewayLabel),
        dns = rowValue(dnsLabel),
        disabled = disabled,
        autoStart = autoStart,
    )
}

@Composable
private fun NetworkDhcpDnsContent(device: Device, state: AppUiState, viewModel: MainViewModel) {
    LaunchedEffect(device.guid) {
        viewModel.refreshDhcpDns(device)
    }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(device.displayName, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
        TextButton(onClick = { viewModel.refreshDhcpDns(device) }) {
            Text(stringResource(R.string.action_refresh))
        }
    }
    if (state.dhcpDnsSections.isEmpty()) {
        EmptyCard(stringResource(R.string.msg_no_data))
    } else {
        state.dhcpDnsSections.forEach { section ->
            InfoSectionCard(title = section.title, rows = section.rows)
        }
    }
}

private enum class SystemPage {
    System,
    Administration,
    Software,
    Startup,
    ScheduledTasks,
    MountPoints,
    LedConfiguration,
    BackupFlash,
    Reboot,
}

@Composable
private fun SystemScreen(
    state: AppUiState,
    viewModel: MainViewModel,
    padding: PaddingValues,
    onPageTitleChange: (String) -> Unit,
) {
    var selectedPage by remember { mutableStateOf<SystemPage?>(null) }
    val pageTitle = selectedPage?.let { systemPageTitle(it) }.orEmpty()
    LaunchedEffect(pageTitle) {
        onPageTitleChange(pageTitle)
    }
    BackHandler(enabled = selectedPage != null) {
        selectedPage = null
    }
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(padding)
            .background(MaterialTheme.colorScheme.surfaceContainer)
            .padding(start = 12.dp, top = if (selectedPage == null) 12.dp else 0.dp, end = 12.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        if (state.devices.isEmpty()) {
            EmptyCard(stringResource(R.string.create_device_first))
            return@Column
        }
        TagFilterRow(state = state, viewModel = viewModel)
        AnimatedContent(
            targetState = selectedPage,
            transitionSpec = {
                val forward = initialState == null && targetState != null
                val backward = initialState != null && targetState == null
                val enter = slideInHorizontally { width -> if (forward) width else if (backward) -width else width } + fadeIn()
                val exit = slideOutHorizontally { width -> if (forward) -width else if (backward) width else -width } + fadeOut()
                enter togetherWith exit
            },
            label = "SystemPage",
            modifier = Modifier.weight(1f),
        ) { page ->
            if (page == null) {
                SystemHomeContent(
                    onPageSelected = { selectedPage = it },
                    modifier = Modifier.fillMaxSize(),
                )
            } else {
                SystemPageContent(
                    page = page,
                    state = state,
                    viewModel = viewModel,
                    modifier = Modifier.fillMaxSize(),
                )
            }
        }
    }
}

@Composable
private fun SystemHomeContent(onPageSelected: (SystemPage) -> Unit, modifier: Modifier = Modifier) {
    PrimaryOptionGrid(
        modifier = modifier,
    ) {
        gridItems(SystemPage.entries, key = { it.name }) { page ->
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(92.dp)
                    .clickable { onPageSelected(page) },
                color = nextPlayerOptionContainerColor(),
                contentColor = MaterialTheme.colorScheme.onSurface,
                shape = MaterialTheme.shapes.large,
            ) {
                Column(
                    Modifier
                        .fillMaxSize()
                        .padding(14.dp),
                    verticalArrangement = Arrangement.Center,
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        systemPageIcon(page)?.let { icon ->
                            Icon(
                                imageVector = icon,
                                contentDescription = null,
                                modifier = Modifier.size(24.dp),
                            )
                            Spacer(Modifier.width(8.dp))
                        }
                        Text(
                            systemPageTitle(page),
                            fontWeight = FontWeight.SemiBold,
                            style = MaterialTheme.typography.titleMedium,
                        )
                    }
                    Text(
                        stringResource(R.string.passwall_page_open),
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.bodySmall,
                    )
                }
            }
        }
    }
}

@Composable
private fun SystemPageContent(
    page: SystemPage,
    state: AppUiState,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    when (page) {
        SystemPage.System -> SystemLuCIContent(state, viewModel, modifier)
        SystemPage.Administration -> SystemDeviceActionContent(
            state = state,
            modifier = modifier,
            description = stringResource(R.string.system_admin_desc),
        ) { device ->
            AssistChip(onClick = { viewModel.loadRouterPasswordStatus(device) }, label = { Text(stringResource(R.string.system_page_router_password)) })
            AssistChip(onClick = { viewModel.loadSshAccess(device) }, label = { Text(stringResource(R.string.system_page_ssh_access)) })
            AssistChip(onClick = { viewModel.loadSshKeys(device) }, label = { Text(stringResource(R.string.system_page_ssh_keys)) })
            AssistChip(onClick = { viewModel.loadHttpAccess(device) }, label = { Text(stringResource(R.string.system_page_http_access)) })
            AssistChip(onClick = { viewModel.loadRepoKeys(device) }, label = { Text(stringResource(R.string.system_page_repo_keys)) })
        }
        SystemPage.Software -> SoftwarePageContent(state, viewModel, modifier)
        SystemPage.Startup -> SystemDeviceActionContent(
            state = state,
            modifier = modifier,
            description = stringResource(R.string.system_startup_desc),
        ) { device ->
            AssistChip(onClick = { viewModel.openServices(device) }, label = { Text(stringResource(R.string.action_services)) })
            AssistChip(onClick = { viewModel.loadLocalStartup(device) }, label = { Text(stringResource(R.string.system_page_local_startup)) })
        }
        SystemPage.ScheduledTasks -> SystemDeviceActionContent(
            state = state,
            modifier = modifier,
            description = stringResource(R.string.system_scheduled_desc),
        ) { device ->
            AssistChip(onClick = { viewModel.loadScheduledTasks(device) }, label = { Text(stringResource(R.string.action_show)) })
            AssistChip(onClick = { viewModel.reloadCron(device) }, label = { Text(stringResource(R.string.action_reload)) })
        }
        SystemPage.MountPoints -> SystemDeviceActionContent(
            state = state,
            modifier = modifier,
            description = stringResource(R.string.system_mount_desc),
        ) { device ->
            AssistChip(onClick = { viewModel.loadMountPoints(device) }, label = { Text(stringResource(R.string.action_show)) })
            AssistChip(onClick = { viewModel.detectMountConfiguration(device) }, label = { Text(stringResource(R.string.action_generate_config)) })
            AssistChip(onClick = { viewModel.mountConfiguredFilesystems(device) }, label = { Text(stringResource(R.string.action_mount)) })
        }
        SystemPage.LedConfiguration -> SystemDeviceActionContent(
            state = state,
            modifier = modifier,
            description = stringResource(R.string.system_led_desc),
        ) { device ->
            AssistChip(onClick = { viewModel.loadLedConfiguration(device) }, label = { Text(stringResource(R.string.action_show)) })
        }
        SystemPage.BackupFlash -> SystemDeviceActionContent(
            state = state,
            modifier = modifier,
            description = stringResource(R.string.system_backup_desc),
        ) { device ->
            AssistChip(onClick = { viewModel.loadBackupFileList(device) }, label = { Text(stringResource(R.string.action_show)) })
        }
        SystemPage.Reboot -> SystemRebootContent(state, viewModel, modifier)
    }
}

@Composable
private fun SystemLuCIContent(state: AppUiState, viewModel: MainViewModel, modifier: Modifier = Modifier) {
    val devices = state.devices.filter { state.selectedTag == null || it.tag == state.selectedTag }
    LaunchedEffect(devices.joinToString { it.guid }) {
        devices.forEach { device ->
            if (state.systemSettings[device.guid] == null) viewModel.refreshSystemSettings(device)
        }
    }
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            Text(
                stringResource(R.string.system_system_desc),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
        }
        if (devices.isEmpty()) {
            item { EmptyCard(stringResource(R.string.create_device_first)) }
        }
        items(devices, key = { it.guid }) { device ->
            val form = state.systemSettings[device.guid]
            ElevatedCard(colors = CardDefaults.elevatedCardColors(containerColor = nextPlayerOptionContainerColor())) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(stringResource(R.string.system_page_system), fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                        TextButton(onClick = { viewModel.refreshSystemSettings(device) }) {
                            Text(stringResource(R.string.action_refresh))
                        }
                    }
                    if (form == null) {
                        Text(stringResource(R.string.tap_refresh), color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else {
                        SystemGeneralSettingsCard(device, form, viewModel)
                        SystemLoggingSettingsCard(device, form, viewModel)
                        SystemTimeSettingsCard(device, form, viewModel)
                        SystemLanguageSettingsCard(device, form, viewModel)
                    }
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        AssistChip(onClick = { viewModel.loadSystemSettings(device) }, label = { Text(stringResource(R.string.action_all)) })
                        AssistChip(onClick = { viewModel.loadSystemSystemRaw(device) }, label = { Text("UCI") })
                    }
                }
            }
        }
    }
}

@Composable
private fun SystemGeneralSettingsCard(device: Device, form: SystemSettingsForm, viewModel: MainViewModel) {
    SystemSectionCard(stringResource(R.string.system_general_settings)) {
        SystemReadonlyRow(stringResource(R.string.system_label_local_time), form.value("localtime"))
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            AssistChip(onClick = { viewModel.syncSystemLocalTime(device) }, label = { Text(stringResource(R.string.system_action_sync_browser_time)) })
            AssistChip(onClick = { viewModel.restartSystemNtp(device) }, label = { Text(stringResource(R.string.system_action_sync_ntp)) })
        }
        SystemTextOptionRow(
            title = stringResource(R.string.system_label_hostname),
            value = form.value("hostname"),
            onSave = { viewModel.setSystemOption(device, "system", form.systemSection, "hostname", it) },
        )
        SystemTextOptionRow(
            title = stringResource(R.string.system_label_description),
            value = form.value("description"),
            allowBlank = true,
            onSave = { viewModel.setSystemOption(device, "system", form.systemSection, "description", it) },
        )
        SystemTextOptionRow(
            title = stringResource(R.string.system_label_notes),
            value = form.value("notes"),
            allowBlank = true,
            singleLine = false,
            onSave = { viewModel.setSystemOption(device, "system", form.systemSection, "notes", it) },
        )
        PasswallListOptionRow(
            title = stringResource(R.string.system_label_timezone),
            value = form.value("zonename", "UTC"),
            options = form.timezoneOptions,
            selectedDevice = device,
            onSelected = { viewModel.setSystemTimezone(device, it) },
        )
        PasswallSwitchOptionRow(
            title = stringResource(R.string.system_label_full_timezone),
            checked = form.value("clock_timestyle").passwallEnabled(),
            selectedDevice = device,
            onCheckedChange = { viewModel.setSystemOption(device, "system", form.systemSection, "clock_timestyle", if (it) "1" else "0") },
        )
        PasswallListOptionRow(
            title = stringResource(R.string.system_label_time_format),
            value = form.value("clock_hourcycle"),
            options = listOf(
                "" to stringResource(R.string.passwall_auto),
                "h12" to "12-Hour Clock",
                "h23" to "24-Hour Clock",
            ),
            selectedDevice = device,
            onSelected = { viewModel.setSystemOption(device, "system", form.systemSection, "clock_hourcycle", it) },
        )
    }
}

@Composable
private fun SystemLoggingSettingsCard(device: Device, form: SystemSettingsForm, viewModel: MainViewModel) {
    SystemSectionCard(stringResource(R.string.system_logging_settings)) {
        SystemTextOptionRow(stringResource(R.string.system_label_log_size), form.value("log_size", "128"), keyboardNumeric = true) {
            viewModel.setSystemOption(device, "system", form.systemSection, "log_size", it)
        }
        SystemTextOptionRow(stringResource(R.string.system_label_log_ip), form.value("log_ip"), allowBlank = true) {
            viewModel.setSystemOption(device, "system", form.systemSection, "log_ip", it)
        }
        SystemTextOptionRow(stringResource(R.string.system_label_log_port), form.value("log_port", "514"), keyboardNumeric = true) {
            viewModel.setSystemOption(device, "system", form.systemSection, "log_port", it)
        }
        PasswallListOptionRow(
            title = stringResource(R.string.system_label_log_proto),
            value = form.value("log_proto", "udp"),
            options = listOf("udp" to "UDP", "tcp" to "TCP"),
            selectedDevice = device,
            onSelected = { viewModel.setSystemOption(device, "system", form.systemSection, "log_proto", it) },
        )
        SystemTextOptionRow(stringResource(R.string.system_label_log_file), form.value("log_file"), allowBlank = true) {
            viewModel.setSystemOption(device, "system", form.systemSection, "log_file", it)
        }
        PasswallListOptionRow(
            title = stringResource(R.string.system_label_conloglevel),
            value = form.value("conloglevel", "8"),
            options = systemLogLevelOptions(),
            selectedDevice = device,
            onSelected = { viewModel.setSystemOption(device, "system", form.systemSection, "conloglevel", it) },
        )
        PasswallListOptionRow(
            title = stringResource(R.string.system_label_cronloglevel),
            value = form.value("cronloglevel", "7"),
            options = listOf("7" to "Normal", "9" to stringResource(R.string.status_disabled), "5" to "Debug"),
            selectedDevice = device,
            onSelected = { viewModel.setSystemOption(device, "system", form.systemSection, "cronloglevel", it) },
        )
    }
}

@Composable
private fun SystemTimeSettingsCard(device: Device, form: SystemSettingsForm, viewModel: MainViewModel) {
    SystemSectionCard(stringResource(R.string.system_time_sync_settings)) {
        PasswallSwitchOptionRow(
            title = stringResource(R.string.system_label_ntp_client),
            checked = form.value("ntp_enabled").passwallEnabled(),
            selectedDevice = device,
            onCheckedChange = { viewModel.setSystemNtpEnabled(device, it) },
        )
        PasswallSwitchOptionRow(
            title = stringResource(R.string.system_label_ntp_server),
            checked = form.value("enable_server").passwallEnabled(),
            selectedDevice = device,
            onCheckedChange = { viewModel.setSystemOption(device, "system", form.ntpSection, "enable_server", if (it) "1" else "0") },
        )
        SystemTextOptionRow(stringResource(R.string.system_label_ntp_interface), form.value("interface"), allowBlank = true) {
            viewModel.setSystemOption(device, "system", form.ntpSection, "interface", it)
        }
        PasswallSwitchOptionRow(
            title = stringResource(R.string.system_label_use_dhcp_ntp),
            checked = form.value("use_dhcp", "1").passwallEnabled(),
            selectedDevice = device,
            onCheckedChange = { viewModel.setSystemOption(device, "system", form.ntpSection, "use_dhcp", if (it) "1" else "0") },
        )
        SystemTextOptionRow(
            title = stringResource(R.string.system_label_ntp_servers),
            value = form.value("server"),
            allowBlank = true,
            singleLine = false,
            onSave = { viewModel.setSystemOption(device, "system", form.ntpSection, "server", it, asList = true) },
        )
    }
}

@Composable
private fun SystemLanguageSettingsCard(device: Device, form: SystemSettingsForm, viewModel: MainViewModel) {
    SystemSectionCard(stringResource(R.string.system_language_style_settings)) {
        PasswallListOptionRow(
            title = stringResource(R.string.system_label_language),
            value = form.value("lang", "auto"),
            options = form.languageOptions.ifEmpty { listOf("auto" to "auto", "en" to "English") },
            selectedDevice = device,
            onSelected = { viewModel.setSystemOption(device, "luci", form.luciSection, "lang", it) },
        )
        PasswallListOptionRow(
            title = stringResource(R.string.system_label_design),
            value = form.value("mediaurlbase"),
            options = form.themeOptions.ifEmpty { listOf(form.value("mediaurlbase") to form.value("mediaurlbase", "-")) },
            selectedDevice = device,
            onSelected = { viewModel.setSystemOption(device, "luci", form.luciSection, "mediaurlbase", it) },
        )
        PasswallSwitchOptionRow(
            title = stringResource(R.string.system_label_table_filters),
            checked = form.value("tablefilters").passwallEnabled(),
            selectedDevice = device,
            onCheckedChange = { viewModel.setSystemOption(device, "luci", form.luciSection, "tablefilters", if (it) "1" else "0") },
        )
        if (form.value("zram_size_mb").isNotBlank()) {
            HorizontalDivider()
            Text(stringResource(R.string.system_label_zram), fontWeight = FontWeight.SemiBold)
            SystemTextOptionRow(stringResource(R.string.system_label_zram_size), form.value("zram_size_mb"), keyboardNumeric = true, allowBlank = true) {
                viewModel.setSystemOption(device, "system", form.systemSection, "zram_size_mb", it)
            }
            PasswallListOptionRow(
                title = stringResource(R.string.system_label_zram_algorithm),
                value = form.value("zram_comp_algo", "lzo"),
                options = listOf("lzo" to "lzo", "lz4" to "lz4", "zstd" to "zstd"),
                selectedDevice = device,
                onSelected = { viewModel.setSystemOption(device, "system", form.systemSection, "zram_comp_algo", it) },
            )
        }
    }
}

@Composable
private fun SystemSectionCard(title: String, content: @Composable ColumnScope.() -> Unit) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(title, fontWeight = FontWeight.SemiBold)
            content()
        }
    }
}

@Composable
private fun SystemReadonlyRow(title: String, value: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(title, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
        Text(value.ifBlank { "-" }, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
private fun SystemTextOptionRow(
    title: String,
    value: String,
    keyboardNumeric: Boolean = false,
    allowBlank: Boolean = false,
    singleLine: Boolean = true,
    onSave: (String) -> Unit,
) {
    var text by remember(value) { mutableStateOf(value) }
    Row(verticalAlignment = Alignment.CenterVertically) {
        OutlinedTextField(
            value = text,
            onValueChange = { next -> text = if (keyboardNumeric) next.filter { it.isDigit() }.take(5) else next },
            label = { Text(title) },
            singleLine = singleLine,
            minLines = if (singleLine) 1 else 3,
            keyboardOptions = KeyboardOptions(keyboardType = if (keyboardNumeric) KeyboardType.Number else KeyboardType.Text),
            modifier = Modifier.weight(1f),
        )
        Spacer(Modifier.width(8.dp))
        Button(
            onClick = { onSave(text.trim()) },
            enabled = allowBlank || text.trim().isNotBlank(),
        ) {
            Text(stringResource(R.string.action_save))
        }
    }
}

private fun SystemSettingsForm.value(key: String, defaultValue: String = ""): String =
    values[key].orEmpty().ifBlank { defaultValue }

@Composable
private fun systemLogLevelOptions(): List<Pair<String, String>> = listOf(
    "8" to "Debug",
    "7" to "Info",
    "6" to "Notice",
    "5" to "Warning",
    "4" to "Error",
    "3" to "Critical",
    "2" to "Alert",
    "1" to "Emergency",
)

@Composable
private fun SystemInfoContent(state: AppUiState, viewModel: MainViewModel, modifier: Modifier = Modifier) {
    val cards = defaultOverviewCards(state.devices, state.selectedTag).filter { it.type == OverviewType.SystemInfo }
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        items(cards, key = { it.guid }) { card ->
            val device = state.devices.firstOrNull { it.guid == card.deviceGuid }
            val display = state.overviews[card.guid]
            ElevatedCard(colors = CardDefaults.elevatedCardColors(containerColor = nextPlayerOptionContainerColor())) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        StatusDot(display?.status)
                        Spacer(Modifier.width(10.dp))
                        Column(Modifier.weight(1f)) {
                            Text(overviewTitle(OverviewType.SystemInfo), fontWeight = FontWeight.SemiBold)
                            Text(display?.status?.let { statusText(it) }.orEmpty(), color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                    if (display?.sections?.isNotEmpty() == true) {
                        display.sections.forEach { section ->
                            OverviewSectionView(section)
                        }
                    } else {
                        SelectionContainer {
                            Text(
                                display?.text ?: stringResource(R.string.tap_refresh),
                                style = MaterialTheme.typography.bodyMedium,
                            )
                        }
                    }
                    if (device != null) {
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            AssistChip(onClick = { viewModel.loadSystemSettings(device) }, label = { Text(stringResource(R.string.action_config)) })
                            AssistChip(onClick = { viewModel.loadSystemLog(device) }, label = { Text(stringResource(R.string.action_system_log)) })
                            AssistChip(onClick = { viewModel.loadKernelLog(device) }, label = { Text(stringResource(R.string.action_kernel_log)) })
                            AssistChip(onClick = { viewModel.openServices(device) }, label = { Text(stringResource(R.string.action_services)) })
                            AssistChip(onClick = { viewModel.openInterfaces(device) }, label = { Text(stringResource(R.string.action_interfaces)) })
                        }
                    }
                }
            }
        }
    }
}

private enum class SoftwarePackageAction {
    Install,
    Upgrade,
    ForceReinstall,
    Remove,
}

@Composable
private fun SoftwarePageContent(state: AppUiState, viewModel: MainViewModel, modifier: Modifier = Modifier) {
    val devices = state.devices.filter { state.selectedTag == null || it.tag == state.selectedTag }
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            Text(
                stringResource(R.string.system_software_desc),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
        }
        items(devices, key = { it.guid }) { device ->
            var query by remember(device.guid) { mutableStateOf("") }
            var installTarget by remember(device.guid) { mutableStateOf("") }
            var pendingAction by remember(device.guid) { mutableStateOf<SoftwarePackageAction?>(null) }
            var pendingTarget by remember(device.guid) { mutableStateOf("") }
            val runPackageAction: (SoftwarePackageAction, String) -> Unit = { action, target ->
                when (action) {
                    SoftwarePackageAction.Install -> viewModel.installSoftwarePackage(device, target)
                    SoftwarePackageAction.Upgrade -> viewModel.upgradeSoftwarePackage(device, target)
                    SoftwarePackageAction.ForceReinstall -> viewModel.forceReinstallSoftwarePackage(device, target)
                    SoftwarePackageAction.Remove -> viewModel.removeSoftwarePackage(device, target)
                }
            }
            ElevatedCard(colors = CardDefaults.elevatedCardColors(containerColor = nextPlayerOptionContainerColor())) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedTextField(
                        value = query,
                        onValueChange = { query = it },
                        label = { Text(stringResource(R.string.software_filter)) },
                        modifier = Modifier.fillMaxWidth(),
                        singleLine = true,
                    )
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        AssistChip(onClick = { viewModel.loadAvailableSoftware(device, query) }, label = { Text(stringResource(R.string.software_available)) })
                        AssistChip(onClick = { viewModel.loadInstalledSoftware(device, query) }, label = { Text(stringResource(R.string.software_installed)) })
                        AssistChip(onClick = { viewModel.loadSoftwareUpdates(device, query) }, label = { Text(stringResource(R.string.software_updates)) })
                        AssistChip(onClick = { viewModel.checkSoftwareUpdates(device, query) }, label = { Text(stringResource(R.string.software_check_updates)) })
                        AssistChip(onClick = { viewModel.updateSoftwareLists(device) }, label = { Text(stringResource(R.string.software_update_lists)) })
                        AssistChip(onClick = { viewModel.loadPackageManagerConfig(device) }, label = { Text(stringResource(R.string.software_configure_package_manager)) })
                    }
                    OutlinedTextField(
                        value = installTarget,
                        onValueChange = { installTarget = it },
                        label = { Text(stringResource(R.string.software_package_name_or_url)) },
                        modifier = Modifier.fillMaxWidth(),
                        singleLine = true,
                    )
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        listOf(
                            SoftwarePackageAction.Install,
                            SoftwarePackageAction.Upgrade,
                            SoftwarePackageAction.ForceReinstall,
                            SoftwarePackageAction.Remove,
                        ).forEach { action ->
                            AssistChip(
                                onClick = {
                                    val target = installTarget.trim()
                                    if (target.isBlank()) {
                                        runPackageAction(action, target)
                                    } else {
                                        pendingAction = action
                                        pendingTarget = target
                                    }
                                },
                                label = { Text(softwarePackageActionLabel(action)) },
                            )
                        }
                    }
                }
            }
            pendingAction?.let { action ->
                val actionLabel = softwarePackageActionLabel(action)
                AlertDialog(
                    onDismissRequest = { pendingAction = null },
                    title = { Text(actionLabel) },
                    text = { Text(stringResource(R.string.software_confirm_package_action, actionLabel, pendingTarget)) },
                    confirmButton = {
                        Button(
                            onClick = {
                                runPackageAction(action, pendingTarget)
                                pendingAction = null
                            },
                        ) {
                            Text(actionLabel)
                        }
                    },
                    dismissButton = { TextButton(onClick = { pendingAction = null }) { Text(stringResource(R.string.action_cancel)) } },
                )
            }
        }
    }
}

@Composable
private fun softwarePackageActionLabel(action: SoftwarePackageAction): String = when (action) {
    SoftwarePackageAction.Install -> stringResource(R.string.action_install)
    SoftwarePackageAction.Upgrade -> stringResource(R.string.action_update)
    SoftwarePackageAction.ForceReinstall -> stringResource(R.string.software_force_reinstall)
    SoftwarePackageAction.Remove -> stringResource(R.string.action_remove)
}

@Composable
private fun SystemDeviceActionContent(
    state: AppUiState,
    modifier: Modifier = Modifier,
    description: String,
    actions: @Composable (Device) -> Unit,
) {
    val devices = state.devices.filter { state.selectedTag == null || it.tag == state.selectedTag }
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            Text(
                description,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
        }
        items(devices, key = { it.guid }) { device ->
            ElevatedCard(colors = CardDefaults.elevatedCardColors(containerColor = nextPlayerOptionContainerColor())) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        actions(device)
                    }
                }
            }
        }
    }
}

@Composable
private fun SystemRebootContent(state: AppUiState, viewModel: MainViewModel, modifier: Modifier = Modifier) {
    var rebootTarget by remember { mutableStateOf<Device?>(null) }
    SystemDeviceActionContent(
        state = state,
        modifier = modifier,
        description = stringResource(R.string.system_reboot_desc),
    ) { device ->
        AssistChip(onClick = { rebootTarget = device }, label = { Text(stringResource(R.string.action_reboot)) })
    }
    rebootTarget?.let { device ->
        AlertDialog(
            onDismissRequest = { rebootTarget = null },
            title = { Text(stringResource(R.string.system_page_reboot)) },
            text = { Text(stringResource(R.string.dialog_reboot_body)) },
            confirmButton = {
                Button(onClick = { viewModel.reboot(device); rebootTarget = null }) { Text(stringResource(R.string.action_reboot)) }
            },
            dismissButton = { TextButton(onClick = { rebootTarget = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun DevicesScreen(state: AppUiState, viewModel: MainViewModel, padding: PaddingValues) {
    var rebootTarget by remember { mutableStateOf<Device?>(null) }
    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .padding(padding),
        contentPadding = PaddingValues(12.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        if (state.devices.isEmpty()) item { EmptyCard(stringResource(R.string.empty_devices)) }
        items(state.devices, key = { it.guid }) { device ->
            var edit by remember(device.guid) { mutableStateOf(false) }
            OutlinedCard {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text(device.displayName.ifBlank { stringResource(R.string.nav_devices) }, fontWeight = FontWeight.SemiBold)
                            Text(device.baseUrl(), color = MaterialTheme.colorScheme.onSurfaceVariant)
                            if (device.wifiDevices.isNotEmpty()) {
                                Text(stringResource(R.string.label_wifi_interfaces, device.wifiDevices.joinToString()))
                            }
                        }
                        TextButton(onClick = { edit = true }) { Text(stringResource(R.string.action_edit)) }
                    }
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        AssistChip(onClick = { viewModel.testDevice(device) }, label = { Text(stringResource(R.string.action_test)) })
                        AssistChip(onClick = { viewModel.updateWifiDevices(device) }, label = { Text(stringResource(R.string.action_update_wifi)) })
                        AssistChip(onClick = { viewModel.loadBoardInfo(device) }, label = { Text(stringResource(R.string.action_info)) })
                        AssistChip(onClick = { viewModel.loadSystemLog(device) }, label = { Text(stringResource(R.string.action_system_log)) })
                        AssistChip(onClick = { viewModel.loadKernelLog(device) }, label = { Text(stringResource(R.string.action_kernel_log)) })
                        AssistChip(onClick = { viewModel.openServices(device) }, label = { Text(stringResource(R.string.action_services)) })
                        AssistChip(onClick = { viewModel.openInterfaces(device) }, label = { Text(stringResource(R.string.action_interfaces)) })
                        AssistChip(onClick = { viewModel.openWifiClients(device) }, label = { Text(stringResource(R.string.action_wifi_clients)) })
                        AssistChip(onClick = { rebootTarget = device }, label = { Text(stringResource(R.string.action_reboot)) })
                    }
                    TextButton(onClick = { viewModel.deleteDevice(device) }) { Text(stringResource(R.string.action_delete)) }
                }
            }
            if (edit) {
                DeviceDialog(
                    device = device,
                    identities = state.identities,
                    onDismiss = { edit = false },
                    onSave = { viewModel.saveDevice(it); edit = false },
                )
            }
        }
    }
    rebootTarget?.let { device ->
        AlertDialog(
            onDismissRequest = { rebootTarget = null },
            title = { Text(stringResource(R.string.system_page_reboot)) },
            text = { Text(stringResource(R.string.dialog_reboot_body)) },
            confirmButton = {
                Button(onClick = { viewModel.reboot(device); rebootTarget = null }) { Text(stringResource(R.string.action_reboot)) }
            },
            dismissButton = { TextButton(onClick = { rebootTarget = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

private enum class PasswallTab {
    Basic,
    Nodes,
    Subscribe,
    Advanced,
    AppUpdate,
    RuleManage,
    RuleList,
    AccessControl,
    Server,
    Log,
}

private enum class PasswallPage {
    Basic,
    Advanced,
    Subscribe,
    Nodes,
    AppUpdate,
    RuleManage,
    AccessControl,
    Server,
    Log,
}

private enum class PasswallBasicTab {
    Status,
    Main,
    DNS,
    Proxy,
    Log,
    FAQ,
    Maintain,
}

private enum class PasswallSubscribeTab(val title: String) {
    Settings("订阅设置"),
    List("订阅列表"),
}

private enum class PasswallAdvancedTab(val title: String, val type: String) {
    Delay("延迟设置", "global_delay"),
    Forwarding("转发设置", "global_forwarding"),
    Xray("Xray 设置", "global_xray"),
    XrayNoise("Xray 噪声包", "xray_noise_packets"),
    SingBox("Sing-Box 设置", "global_singbox"),
}

private enum class PasswallAppUpdateTab(val title: String) {
    Version("版本"),
    Path("路径"),
}

private enum class PasswallRuleManageTab(val title: String, val type: String) {
    Status("规则状态", "global_rules"),
    Shunt("分流规则", "shunt_rules"),
}

private enum class PasswallRuleListTab(val title: String, val group: String) {
    Direct("直连列表", "direct_list"),
    Proxy("代理列表", "proxy_list"),
    Block("屏蔽列表", "block_list"),
    LanIp("LAN IP 列表", "lan_ip_list"),
    RouteHosts("Route Hosts", "route_hosts"),
    Gfw("GFW List", "gfw_list"),
    ChinaDomain("中国列表(域名)", "chn_list"),
    ChinaRoute("中国列表(IP)", "chnroute_list"),
}

private enum class PasswallAccessTab(val title: String) {
    Global("ACLs"),
    Rules("ACLs 设置"),
}

private enum class PasswallServerTab(val title: String) {
    Global("Server-Side"),
    Users("Users Manager"),
    Logs("Logs"),
}

private enum class PasswallRulesPageTab(val title: String) {
    Manage("管理"),
    List("列表"),
}

@Composable
private fun PasswallScreen(
    state: AppUiState,
    viewModel: MainViewModel,
    padding: PaddingValues,
    onTopBarActionsChange: (PasswallTopBarActions?) -> Unit,
    onPageTitleChange: (String) -> Unit,
) {
    val selectedDevice = state.devices.firstOrNull { it.guid == state.passwallDeviceGuid } ?: state.devices.firstOrNull()
    val activeDevice = selectedDevice.takeUnless { state.passwallApplying }
    var selectedPage by remember { mutableStateOf<PasswallPage?>(null) }
    var nodeColumns by remember { mutableStateOf(1) }
    val pageTitle = selectedPage?.let { stringResource(passwallPageTitleRes(it)) }.orEmpty()
    LaunchedEffect(selectedDevice?.guid) {
        if (selectedDevice != null && state.passwallServices.isEmpty() && state.passwallStatus.isBlank()) {
            viewModel.refreshPasswall(selectedDevice.guid)
        }
    }
    LaunchedEffect(pageTitle) {
        onPageTitleChange(pageTitle)
    }
    BackHandler(enabled = selectedPage != null) {
        selectedPage = null
    }
    DisposableEffect(selectedPage) {
        if (selectedPage != PasswallPage.Subscribe) {
            onTopBarActionsChange(null)
        }
        onDispose {
            onTopBarActionsChange(null)
        }
    }
    LaunchedEffect(selectedPage, selectedDevice?.guid) {
        selectedDevice?.let { device ->
            when (selectedPage) {
                PasswallPage.Server -> {
                    while (true) {
                        viewModel.refreshPasswallServerLog(device.guid)
                        delay(5000)
                    }
                }
                PasswallPage.Log -> {
                    while (true) {
                        viewModel.refreshPasswallLog(device.guid)
                        delay(5000)
                    }
                }
                else -> Unit
            }
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(padding)
            .background(MaterialTheme.colorScheme.surfaceContainer)
            .padding(start = 12.dp, top = if (selectedPage == null) 12.dp else 0.dp, end = 12.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        if (state.devices.isEmpty()) {
            EmptyCard(stringResource(R.string.create_device_first))
            return@Column
        }
        if (state.passwallStatus.isNotBlank()) {
            EmptyCard(state.passwallStatus)
        }
        AnimatedContent(
            targetState = selectedPage,
            transitionSpec = {
                val forward = initialState == null && targetState != null
                val backward = initialState != null && targetState == null
                val enter = slideInHorizontally { width -> if (forward) width else if (backward) -width else width } + fadeIn()
                val exit = slideOutHorizontally { width -> if (forward) -width else if (backward) width else -width } + fadeOut()
                enter togetherWith exit
            },
            label = "PasswallPage",
            modifier = Modifier.weight(1f),
        ) { page ->
            if (page == null) {
                PasswallHomeContent(
                    state = state,
                    selectedDevice = activeDevice,
                    onPageSelected = { selectedPage = it },
                    modifier = Modifier.fillMaxSize(),
                )
            } else {
                PasswallPageContent(
                    page = page,
                    state = state,
                    selectedDevice = activeDevice,
                    viewModel = viewModel,
                    nodeColumns = nodeColumns,
                    onColumnsChange = { nodeColumns = it },
                    onTopBarActionsChange = onTopBarActionsChange,
                    modifier = Modifier.fillMaxSize(),
                )
            }
        }
    }
}

@Composable
private fun PasswallHomeContent(
    state: AppUiState,
    selectedDevice: Device?,
    onPageSelected: (PasswallPage) -> Unit,
    modifier: Modifier = Modifier,
) {
    PrimaryOptionGrid(
        modifier = modifier,
    ) {
        gridItems(PasswallPage.entries, key = { it.name }) { page ->
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(92.dp)
                    .clickable(enabled = selectedDevice != null) { onPageSelected(page) },
                color = nextPlayerOptionContainerColor(),
                contentColor = MaterialTheme.colorScheme.onSurface,
                shape = MaterialTheme.shapes.large,
            ) {
                Column(
                    Modifier
                        .fillMaxSize()
                        .padding(14.dp),
                    verticalArrangement = Arrangement.Center,
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        passwallPageIcon(page)?.let { icon ->
                            Icon(
                                imageVector = icon,
                                contentDescription = null,
                                modifier = Modifier.size(24.dp),
                            )
                            Spacer(Modifier.width(8.dp))
                        }
                        Text(
                            stringResource(passwallPageTitleRes(page)),
                            fontWeight = FontWeight.SemiBold,
                            style = MaterialTheme.typography.titleMedium,
                        )
                    }
                    Text(
                        passwallHomePageSummary(page, state),
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.bodySmall,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
            }
        }
    }
}

@Composable
private fun PasswallPageContent(
    page: PasswallPage,
    state: AppUiState,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    nodeColumns: Int,
    onColumnsChange: (Int) -> Unit,
    onTopBarActionsChange: (PasswallTopBarActions?) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(modifier = modifier, verticalArrangement = Arrangement.spacedBy(10.dp)) {
        when (page) {
            PasswallPage.Basic -> PasswallBasicContent(state, selectedDevice, viewModel, Modifier.weight(1f))
            PasswallPage.Nodes -> PasswallNodesContent(
                nodes = state.passwallNodes,
                optionSections = passwallSectionsForTab(state.passwallConfigSections, PasswallTab.Nodes),
                columns = nodeColumns,
                onColumnsChange = onColumnsChange,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                modifier = Modifier.weight(1f),
            )
            PasswallPage.Subscribe -> PasswallSubscribeContent(
                sections = passwallSectionsForTab(state.passwallConfigSections, PasswallTab.Subscribe),
                nodes = state.passwallNodes,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                onTopBarActionsChange = onTopBarActionsChange,
                modifier = Modifier.weight(1f),
            )
            PasswallPage.Advanced -> PasswallAdvancedContent(
                sections = passwallSectionsForTab(state.passwallConfigSections, PasswallTab.Advanced),
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                modifier = Modifier.weight(1f),
            )
            PasswallPage.AppUpdate -> PasswallAppUpdateContent(
                sections = passwallSectionsForTab(state.passwallConfigSections, PasswallTab.AppUpdate),
                components = state.passwallComponents,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                onTopBarActionsChange = onTopBarActionsChange,
                modifier = Modifier.weight(1f),
            )
            PasswallPage.RuleManage -> PasswallRulesContent(
                configSections = state.passwallConfigSections,
                ruleLists = state.passwallRuleLists,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                onTopBarActionsChange = onTopBarActionsChange,
                modifier = Modifier.weight(1f),
            )
            PasswallPage.AccessControl -> PasswallAccessContent(
                sections = state.passwallConfigSections,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                modifier = Modifier.weight(1f),
            )
            PasswallPage.Server -> PasswallServerContent(
                sections = state.passwallServerConfigSections,
                log = state.passwallServerLog,
                userStatuses = state.passwallServerUserStatuses,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                modifier = Modifier.weight(1f),
            )
            PasswallPage.Log -> PasswallLogContent(
                log = state.passwallLog,
                modifier = Modifier.weight(1f),
                onClear = selectedDevice?.let { device -> { viewModel.clearPasswallLog(device.guid) } },
                onTopBarActionsChange = onTopBarActionsChange,
            )
        }
    }
}

private fun passwallPageTitleRes(page: PasswallPage): Int = when (page) {
    PasswallPage.Basic -> R.string.passwall_tab_basic
    PasswallPage.Nodes -> R.string.passwall_tab_nodes
    PasswallPage.Subscribe -> R.string.passwall_tab_subscribe
    PasswallPage.Advanced -> R.string.passwall_tab_advanced
    PasswallPage.AppUpdate -> R.string.passwall_tab_app_update
    PasswallPage.RuleManage -> R.string.passwall_tab_rule_manage
    PasswallPage.AccessControl -> R.string.passwall_tab_access_control
    PasswallPage.Server -> R.string.passwall_tab_server
    PasswallPage.Log -> R.string.passwall_tab_log
}

private fun passwallPageIcon(page: PasswallPage): ImageVector? = when (page) {
    PasswallPage.Basic -> PasswallMaterialSymbols.SwapDrivingAppsWheel
    PasswallPage.Nodes -> MaterialSymbols.Graph3
    PasswallPage.Subscribe -> PasswallMaterialSymbols.Subscriptions
    PasswallPage.Advanced -> PasswallMaterialSymbols.PrecisionManufacturing
    PasswallPage.AppUpdate -> PasswallMaterialSymbols.Box
    PasswallPage.RuleManage -> PasswallMaterialSymbols.RuleFolder
    PasswallPage.AccessControl -> MaterialSymbols.IdCard
    PasswallPage.Server -> PasswallMaterialSymbols.HandMeal
    PasswallPage.Log -> PasswallMaterialSymbols.Overview
}

private fun passwallHomePageSummary(page: PasswallPage, state: AppUiState): String = when (page) {
    PasswallPage.Basic -> passwallBasicHomeSummary(state)
    PasswallPage.Nodes -> "节点总数：${state.passwallNodes.size}"
    PasswallPage.Subscribe -> passwallSubscribeHomeSummary(state.passwallConfigSections)
    PasswallPage.Advanced -> "定时、转发、内核配置"
    PasswallPage.AppUpdate -> passwallVersionHomeSummary(state.passwallComponents)
    PasswallPage.RuleManage -> "规则版本、分流设置"
    PasswallPage.AccessControl -> passwallAccessHomeSummary(state.passwallConfigSections)
    PasswallPage.Server -> passwallServerHomeSummary(state.passwallServerConfigSections)
    PasswallPage.Log -> "查看运行日志"
}

private fun passwallBasicHomeSummary(state: AppUiState): String {
    val global = state.passwallConfigSections.firstOrNull { it.type.equals("global", ignoreCase = true) }
    val enabledText = if (global.passwallSectionEnabled("enabled")) "已开启" else "已关闭"
    val tcpNode = state.passwallNodes.firstOrNull { it.activeTcp }
        ?: passwallNodeById(global?.passwallOptionValue("tcp_node"), state.passwallNodes)
    val udpNode = state.passwallNodes.firstOrNull { it.activeUdp }
        ?: passwallNodeById(global?.passwallOptionValue("udp_node"), state.passwallNodes)
    val tcpText = tcpNode?.passwallDisplayName().orEmpty().ifBlank { "未设置" }
    val udpText = when {
        udpNode != null -> udpNode.passwallDisplayName()
        global?.passwallOptionValue("udp_node").equals("tcp", ignoreCase = true) -> "同 TCP"
        else -> "未设置"
    }
    return "$enabledText · TCP: $tcpText · UDP: $udpText"
}

private fun passwallSubscribeHomeSummary(sections: List<PasswallConfigSection>): String {
    val subscribes = sections.filter { it.type.equals("subscribe_list", ignoreCase = true) }
    if (subscribes.isEmpty()) return "无订阅"
    val names = subscribes
        .map { it.passwallOptionValue("remark", it.name) }
        .filter { it.isNotBlank() }
        .take(2)
        .joinToString("、")
    val moreText = if (subscribes.size > 2) "等 ${subscribes.size} 个" else ""
    val updateSection = subscribes.firstOrNull { it.passwallOptionValue("auto_update").passwallEnabled() }
        ?: sections.firstOrNull { it.type.equals("global_subscribe", ignoreCase = true) }
    val interval = passwallSubscribeUpdateText(updateSection)
    return listOf("$names$moreText", interval).filter { it.isNotBlank() }.joinToString(" · ")
}

private fun passwallSubscribeUpdateText(section: PasswallConfigSection?): String {
    if (section == null) return "未开启自动更新"
    if (!section.passwallOptionValue("auto_update").passwallEnabled()) return "未开启自动更新"
    val mode = section.passwallOptionValue("week_update", "7")
    return when (mode) {
        "8" -> "每 ${section.passwallOptionValue("interval_update", "2")} 小时更新"
        "7" -> "每天 ${section.passwallOptionValue("time_update", "0")} 点更新"
        else -> "每周${passwallWeekdayText(mode)} ${section.passwallOptionValue("time_update", "0")} 点更新"
    }
}

private fun passwallVersionHomeSummary(components: List<PasswallComponent>): String {
    val version = components.firstOrNull { it.key.equals("passwall", ignoreCase = true) }?.version.orEmpty()
        .let(::passwallPlainVersionText)
    return "Passwall 版本：${version.ifBlank { "未检测" }}"
}

private fun passwallPlainVersionText(value: String): String =
    Regex("""\d+(?:\.\d+)+(?:[-+._~A-Za-z0-9]*)?""").find(value)?.value ?: value.trim().trim('(', ')', '[', ']')

private fun passwallAccessHomeSummary(sections: List<PasswallConfigSection>): String {
    val global = sections.firstOrNull { it.type.equals("global", ignoreCase = true) }
    return "主开关：${if (global.passwallSectionEnabled("acl_enable")) "已开启" else "已关闭"}"
}

private fun passwallServerHomeSummary(sections: List<PasswallConfigSection>): String {
    val global = sections.firstOrNull { it.type.equals("global", ignoreCase = true) }
    val enabled = global.passwallSectionEnabled("enable")
    return "主开关：${if (enabled) "已开启" else "已关闭"}"
}

private fun PasswallConfigSection?.passwallSectionEnabled(key: String): Boolean =
    this?.passwallOptionValue(key).orEmpty().passwallEnabled()

private fun passwallNodeById(id: String?, nodes: List<PasswallNode>): PasswallNode? =
    id?.takeIf { it.isNotBlank() && !it.equals("tcp", ignoreCase = true) }
        ?.let { nodeId -> nodes.firstOrNull { it.id == nodeId } }

private fun PasswallNode.passwallDisplayName(): String = remark.ifBlank { address.ifBlank { id } }

private fun passwallWeekdayText(value: String): String = when (value) {
    "1" -> "一"
    "2" -> "二"
    "3" -> "三"
    "4" -> "四"
    "5" -> "五"
    "6" -> "六"
    "0" -> "日"
    else -> value
}

@Composable
private fun PasswallTabRow(selectedTab: PasswallTab, onSelected: (PasswallTab) -> Unit) {
    AppTabStrip {
        PasswallTab.entries.forEach { tab ->
            AppTabChip(
                selected = selectedTab == tab,
                onClick = { onSelected(tab) },
                label = { Text(stringResource(passwallTabTitleRes(tab))) },
            )
        }
    }
}

private fun passwallTabTitleRes(tab: PasswallTab): Int = when (tab) {
    PasswallTab.Basic -> R.string.passwall_tab_basic
    PasswallTab.Nodes -> R.string.passwall_tab_nodes
    PasswallTab.Subscribe -> R.string.passwall_tab_subscribe
    PasswallTab.Advanced -> R.string.passwall_tab_advanced
    PasswallTab.AppUpdate -> R.string.passwall_tab_app_update
    PasswallTab.RuleManage -> R.string.passwall_tab_rule_manage
    PasswallTab.RuleList -> R.string.passwall_tab_rule_list
    PasswallTab.AccessControl -> R.string.passwall_tab_access_control
    PasswallTab.Server -> R.string.passwall_tab_server
    PasswallTab.Log -> R.string.passwall_tab_log
}

private fun passwallSectionsForTab(
    sections: List<PasswallConfigSection>,
    tab: PasswallTab,
): List<PasswallConfigSection> {
    val types = when (tab) {
        PasswallTab.Basic -> setOf("global", "socks")
        PasswallTab.Nodes -> setOf("global_other")
        PasswallTab.Subscribe -> setOf("global_subscribe", "subscribe_list")
        PasswallTab.Advanced -> setOf("global_delay", "global_forwarding", "global_xray", "xray_noise_packets", "global_singbox")
        PasswallTab.AppUpdate -> setOf("global_app")
        PasswallTab.RuleManage -> setOf("global_rules", "shunt_rules")
        PasswallTab.RuleList -> setOf("global_rules")
        PasswallTab.AccessControl -> setOf("acl_rule")
        PasswallTab.Server,
        PasswallTab.Log -> emptySet()
    }
    if (types.isEmpty()) return emptyList()
    return sections.filter { it.type.lowercase() in types }
}

@Composable
private fun PasswallBasicContent(
    state: AppUiState,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    var basicTab by remember { mutableStateOf(PasswallBasicTab.Status) }
    LaunchedEffect(basicTab, selectedDevice?.guid) {
        if (basicTab == PasswallBasicTab.Status && selectedDevice != null) {
            while (true) {
                viewModel.refreshPasswallStatusChecks(selectedDevice.guid)
                delay(5000)
            }
        }
    }
    val globalSection = state.passwallConfigSections.firstOrNull { it.type.equals("global", ignoreCase = true) }
    val socksSections = state.passwallConfigSections.filter { it.type.equals("socks", ignoreCase = true) }
    val rows = passwallBasicRows(globalSection?.rows.orEmpty(), basicTab)
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            PasswallBasicTabRow(selectedTab = basicTab, onSelected = { basicTab = it })
        }
        when (basicTab) {
            PasswallBasicTab.Status -> {
                if (state.passwallSummaryRows.isNotEmpty()) {
                    item {
                        InfoSectionCard(
                            title = stringResource(R.string.label_summary),
                            rows = state.passwallSummaryRows,
                        )
                    }
                }
                if (state.passwallStatusChecks.isNotEmpty()) {
                    item {
                        PasswallStatusChecksPanel(
                            items = state.passwallStatusChecks,
                            selectedDevice = selectedDevice,
                            onCheck = { key -> viewModel.refreshPasswallConnectCheck(selectedDevice?.guid, key) },
                        )
                    }
                }
                if (state.passwallCurrentNodeRows.isNotEmpty()) {
                    item {
                        InfoSectionCard(
                            title = stringResource(R.string.label_current_nodes),
                            rows = state.passwallCurrentNodeRows,
                        )
                    }
                }
                if (state.passwallServices.isNotEmpty()) {
                    item {
                        PasswallServicesPanel(
                            services = state.passwallServices,
                            selectedDevice = selectedDevice,
                            viewModel = viewModel,
                        )
                    }
                }
            }
            PasswallBasicTab.Main -> {
                item {
                    PasswallMainSettingsCard(
                        rows = rows,
                        nodes = state.passwallNodes,
                        selectedDevice = selectedDevice,
                        viewModel = viewModel,
                    )
                }
                items(socksSections, key = { "${it.type}:${it.name}" }) { section ->
                    PasswallEditableSectionCard(
                        section = section,
                        selectedDevice = selectedDevice,
                        viewModel = viewModel,
                    )
                }
            }
            PasswallBasicTab.DNS -> {
                item {
                    if (rows.isEmpty()) {
                        EmptyCard(stringResource(R.string.msg_no_data))
                    } else {
                        PasswallDnsSettingsCard(rows, selectedDevice, viewModel)
                    }
                }
            }
            PasswallBasicTab.Proxy -> {
                item {
                    if (rows.isEmpty()) {
                        EmptyCard(stringResource(R.string.msg_no_data))
                    } else {
                        PasswallProxyModeSettingsCard(rows, selectedDevice, viewModel)
                    }
                }
            }
            PasswallBasicTab.Log -> {
                item {
                    if (rows.isEmpty()) {
                        EmptyCard(stringResource(R.string.msg_no_data))
                    } else {
                        PasswallLogSettingsCard(rows, selectedDevice, viewModel)
                    }
                }
            }
            PasswallBasicTab.FAQ -> {
                item {
                    PasswallFaqCard(selectedDevice, viewModel)
                }
            }
            PasswallBasicTab.Maintain -> {
                item {
                    PasswallMaintainCard(selectedDevice, viewModel)
                }
            }
        }
        if (basicTab != PasswallBasicTab.Status &&
            basicTab != PasswallBasicTab.Main &&
            basicTab != PasswallBasicTab.FAQ &&
            basicTab != PasswallBasicTab.Maintain &&
            rows.isEmpty()
        ) {
            item {
                EmptyCard(stringResource(R.string.msg_no_data))
            }
        }
    }
}

@Composable
private fun PasswallMainSettingsCard(
    rows: List<InfoRow>,
    nodes: List<PasswallNode>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    val enabledValue = rows.firstOrNull { it.key == "enabled" }?.value.orEmpty()
    val tcpNode = rows.firstOrNull { it.key == "tcp_node" }?.value.orEmpty()
    val udpNode = rows.firstOrNull { it.key == "udp_node" }?.value.orEmpty()
    val socksPort = rows.firstOrNull { it.key == "tcp_node_socks_port" }?.value.orEmpty().ifBlank { "1070" }
    val bindLocalValue = rows.firstOrNull { it.key == "tcp_node_socks_bind_local" }?.value.orEmpty().ifBlank { "1" }
    val socksEnabledValue = rows.firstOrNull { it.key == "socks_enabled" }?.value.orEmpty()
    val enabled = enabledValue.passwallEnabled()
    val bindLocal = bindLocalValue.passwallEnabled()
    val socksEnabled = socksEnabledValue.passwallEnabled()
    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(stringResource(R.string.passwall_basic_tab_main), fontWeight = FontWeight.SemiBold)
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_main_switch),
                checked = enabled,
                selectedDevice = selectedDevice,
                onCheckedChange = { checked -> selectedDevice?.let { viewModel.setPasswallMainSwitch(it.guid, checked) } },
            )
            PasswallNodeSelectorRow(
                title = stringResource(R.string.label_tcp_node),
                value = tcpNode,
                nodes = nodes,
                includeSameAsTcp = false,
                selectedDevice = selectedDevice,
                onSelected = { nodeId -> selectedDevice?.let { viewModel.setPasswallNode(it.guid, nodeId, "tcp") } },
            )
            PasswallNodeSelectorRow(
                title = stringResource(R.string.label_udp_node),
                value = udpNode,
                nodes = nodes,
                includeSameAsTcp = true,
                selectedDevice = selectedDevice,
                onSelected = { nodeId -> selectedDevice?.let { viewModel.setPasswallNode(it.guid, nodeId, "udp") } },
            )
            PasswallTextOptionRow(
                title = stringResource(R.string.passwall_tcp_socks_port),
                value = socksPort,
                selectedDevice = selectedDevice,
                keyboardNumeric = true,
                onSave = { value -> selectedDevice?.let { viewModel.setPasswallGlobalOption(it.guid, "tcp_node_socks_port", value) } },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_tcp_socks_bind_local),
                description = stringResource(R.string.passwall_tcp_socks_bind_local_desc),
                checked = bindLocal,
                selectedDevice = selectedDevice,
                onCheckedChange = { checked ->
                    selectedDevice?.let { viewModel.setPasswallGlobalOption(it.guid, "tcp_node_socks_bind_local", if (checked) "1" else "0") }
                },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_socks_main_switch),
                checked = socksEnabled,
                selectedDevice = selectedDevice,
                onCheckedChange = { checked ->
                    selectedDevice?.let { viewModel.setPasswallGlobalOption(it.guid, "socks_enabled", if (checked) "1" else "0") }
                },
            )
            rows.filterNot { it.key in setOf("enabled", "tcp_node", "udp_node", "shunt_udp_node", "tcp_node_socks_port", "tcp_node_http_port", "tcp_node_socks_bind_local", "socks_enabled") }.forEach { row ->
                PasswallEditableOptionRow(
                    row = row,
                    selectedDevice = selectedDevice,
                    onSave = { changedRow, value ->
                        selectedDevice?.let {
                            viewModel.setPasswallSectionOption(
                                deviceGuid = it.guid,
                                sectionName = "@global[0]",
                                option = changedRow.key,
                                value = value,
                                asList = changedRow.isList,
                            )
                        }
                    }
                )
            }
        }
    }
}

@Composable
private fun PasswallDnsSettingsCard(
    rows: List<InfoRow>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    fun value(key: String, default: String = "") = rows.firstOrNull { it.key == key }?.value.orEmpty().ifBlank { default }
    val dnsShunt = value("dns_shunt", "dnsmasq")
    val dnsMode = value("dns_mode", "tcp")
    val smartDnsMode = value("smartdns_dns_mode", "socks")
    val v2rayDnsMode = value("v2ray_dns_mode", "tcp")
    fun set(key: String, next: String, asList: Boolean = false) {
        selectedDevice?.let {
            viewModel.setPasswallSectionOption(
                deviceGuid = it.guid,
                sectionName = "@global[0]",
                option = key,
                value = next,
                asList = asList,
            )
        }
    }

    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(stringResource(R.string.passwall_basic_tab_dns), fontWeight = FontWeight.SemiBold)
            PasswallListOptionRow(
                title = stringResource(R.string.passwall_dns_shunt),
                value = dnsShunt,
                options = listOf(
                    "dnsmasq" to "Dnsmasq",
                    "chinadns-ng" to "ChinaDNS-NG",
                    "smartdns" to "SmartDNS",
                ),
                selectedDevice = selectedDevice,
                onSelected = { set("dns_shunt", it) },
            )
            if (dnsShunt == "smartdns") {
                PasswallTextOptionRow(
                    title = stringResource(R.string.passwall_smartdns_group),
                    value = value("group_domestic", "local"),
                    selectedDevice = selectedDevice,
                    onSave = { set("group_domestic", it) },
                )
            }
            PasswallListOptionRow(
                title = stringResource(R.string.passwall_direct_dns_mode),
                value = value("direct_dns_mode"),
                options = listOf(
                    "" to stringResource(R.string.passwall_auto),
                    "udp" to "UDP",
                    "tcp" to "TCP",
                ),
                selectedDevice = selectedDevice,
                onSelected = { set("direct_dns_mode", it) },
            )
            PasswallTextOptionRow(
                title = stringResource(R.string.passwall_direct_dns),
                value = value("direct_dns", "223.5.5.5"),
                selectedDevice = selectedDevice,
                onSave = { set("direct_dns", it) },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_filter_proxy_ipv6),
                checked = value("filter_proxy_ipv6").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("filter_proxy_ipv6", if (it) "1" else "0") },
            )
            if (dnsShunt == "smartdns") {
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_filter_mode),
                    value = smartDnsMode,
                    options = listOf("socks" to "Socks", "sing-box" to "Sing-Box", "xray" to "Xray"),
                    selectedDevice = selectedDevice,
                    onSelected = { set("smartdns_dns_mode", it) },
                )
                if (smartDnsMode == "socks") {
                    PasswallPresetTextOptionRow(
                        title = stringResource(R.string.passwall_remote_dns),
                        value = value("smartdns_remote_dns", "tcp://1.1.1.1"),
                        presets = passwallSmartDnsRemoteDnsOptions(),
                        selectedDevice = selectedDevice,
                        onSave = { set("smartdns_remote_dns", it, asList = true) },
                    )
                }
            } else {
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_filter_mode),
                    value = dnsMode,
                    options = listOf(
                        "udp" to "UDP",
                        "tcp" to "TCP",
                        "dns2socks" to "dns2socks",
                        "sing-box" to "Sing-Box",
                        "xray" to "Xray",
                    ),
                    selectedDevice = selectedDevice,
                    onSelected = { set("dns_mode", it) },
                )
            }
            if (dnsMode == "xray" || dnsMode == "sing-box" || smartDnsMode == "xray" || smartDnsMode == "sing-box") {
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_remote_dns_protocol),
                    value = v2rayDnsMode,
                    options = listOf("tcp" to "TCP", "udp" to "UDP", "doh" to "DoH", "http3" to "HTTP3(DoH3)"),
                    selectedDevice = selectedDevice,
                    onSelected = { set("v2ray_dns_mode", it) },
                )
                PasswallSwitchOptionRow(
                    title = "FakeDNS",
                    checked = value("remote_fakedns").passwallEnabled(),
                    selectedDevice = selectedDevice,
                    onCheckedChange = { set("remote_fakedns", if (it) "1" else "0") },
                )
                PasswallTextOptionRow(
                    title = stringResource(R.string.passwall_edns_client_subnet),
                    value = value("remote_dns_client_ip"),
                    selectedDevice = selectedDevice,
                    onSave = { set("remote_dns_client_ip", it) },
                )
            }
            if (dnsMode in setOf("tcp", "udp", "dns2socks") || v2rayDnsMode in setOf("tcp", "udp")) {
                PasswallPresetTextOptionRow(
                    title = stringResource(R.string.passwall_remote_dns),
                    value = value("remote_dns", "1.1.1.1"),
                    presets = passwallRemoteDnsOptions(),
                    selectedDevice = selectedDevice,
                    onSave = { set("remote_dns", it) },
                )
            }
            if (v2rayDnsMode == "doh" || v2rayDnsMode == "http3") {
                PasswallPresetTextOptionRow(
                    title = stringResource(R.string.passwall_remote_dns_doh),
                    value = value("remote_dns_doh", "https://1.1.1.1/dns-query"),
                    presets = passwallRemoteDnsDohOptions(),
                    selectedDevice = selectedDevice,
                    onSave = { set("remote_dns_doh", it) },
                )
            }
            if (dnsMode == "dns2socks") {
                PasswallTextOptionRow(
                    title = stringResource(R.string.passwall_socks_server),
                    value = value("socks_server", "127.0.0.1:1070"),
                    selectedDevice = selectedDevice,
                    onSave = { set("socks_server", it) },
                )
            }
            if (dnsShunt == "chinadns-ng") {
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_default_dns),
                    value = value("chinadns_ng_default_tag", "none"),
                    options = listOf(
                        "gfw" to stringResource(R.string.passwall_remote_dns),
                        "chn" to stringResource(R.string.passwall_direct_dns),
                        "none" to stringResource(R.string.passwall_smart_dns_noip_wait),
                        "none_noip" to stringResource(R.string.passwall_smart_dns_noip_accept),
                    ),
                    selectedDevice = selectedDevice,
                    onSelected = { set("chinadns_ng_default_tag", it) },
                )
            } else {
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_default_dns),
                    value = value("use_default_dns", "direct"),
                    options = listOf(
                        "remote" to stringResource(R.string.passwall_remote_dns),
                        "direct" to stringResource(R.string.passwall_direct_dns),
                    ),
                    selectedDevice = selectedDevice,
                    onSelected = { set("use_default_dns", it) },
                )
            }
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_force_https_soa),
                checked = value("force_https_soa").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("force_https_soa", if (it) "1" else "0") },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_dns_redirect),
                checked = value("dns_redirect", "1").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("dns_redirect", if (it) "1" else "0") },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_flush_set_on_reboot),
                checked = value("flush_set_on_reboot").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("flush_set_on_reboot", if (it) "1" else "0") },
            )
            Button(
                onClick = { selectedDevice?.let { viewModel.flushPasswallSet(it.guid) } },
                enabled = selectedDevice != null,
            ) {
                Text(stringResource(R.string.passwall_clear_ipset))
            }
        }
    }
}

@Composable
private fun PasswallProxyModeSettingsCard(
    rows: List<InfoRow>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    fun value(key: String, default: String = "") = rows.firstOrNull { it.key == key }?.value.orEmpty().ifBlank { default }
    fun set(key: String, next: String) {
        selectedDevice?.let { viewModel.setPasswallGlobalOption(it.guid, key, next) }
    }
    fun setMode(values: Map<String, String>) {
        selectedDevice?.let { viewModel.setPasswallGlobalOptions(it.guid, values) }
    }

    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(stringResource(R.string.passwall_basic_tab_proxy), fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.passwall_switch_mode),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                AssistChip(
                    onClick = {
                        setMode(
                            mapOf(
                                "use_gfw_list" to "1",
                                "chn_list" to "0",
                                "tcp_proxy_mode" to "disable",
                                "udp_proxy_mode" to "disable",
                            ),
                        )
                    },
                    enabled = selectedDevice != null,
                    label = { Text("GFW List") },
                )
                AssistChip(
                    onClick = {
                        setMode(
                            mapOf(
                                "use_gfw_list" to "1",
                                "chn_list" to "direct",
                                "tcp_proxy_mode" to "proxy",
                                "udp_proxy_mode" to "proxy",
                            ),
                        )
                    },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.passwall_not_china_list)) },
                )
                AssistChip(
                    onClick = {
                        setMode(
                            mapOf(
                                "use_gfw_list" to "0",
                                "chn_list" to "proxy",
                                "tcp_proxy_mode" to "disable",
                                "udp_proxy_mode" to "disable",
                            ),
                        )
                    },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.passwall_china_list)) },
                )
                AssistChip(
                    onClick = {
                        setMode(
                            mapOf(
                                "use_gfw_list" to "0",
                                "chn_list" to "0",
                                "tcp_proxy_mode" to "proxy",
                                "udp_proxy_mode" to "proxy",
                            ),
                        )
                    },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.passwall_global_proxy)) },
                )
            }
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_use_direct_list),
                checked = value("use_direct_list", "1").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("use_direct_list", if (it) "1" else "0") },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_use_proxy_list),
                checked = value("use_proxy_list", "1").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("use_proxy_list", if (it) "1" else "0") },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_use_block_list),
                checked = value("use_block_list", "1").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("use_block_list", if (it) "1" else "0") },
            )
            if (rows.any { it.key == "use_gfw_list" }) {
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_use_gfw_list),
                    checked = value("use_gfw_list", "1").passwallEnabled(),
                    selectedDevice = selectedDevice,
                    onCheckedChange = { set("use_gfw_list", if (it) "1" else "0") },
                )
            }
            if (rows.any { it.key == "chn_list" }) {
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_china_list),
                    value = value("chn_list", "direct"),
                    options = listOf(
                        "0" to stringResource(R.string.status_disabled),
                        "direct" to stringResource(R.string.passwall_direct_connection),
                        "proxy" to "Proxy",
                    ),
                    selectedDevice = selectedDevice,
                    onSelected = { set("chn_list", it) },
                )
            }
            PasswallListOptionRow(
                title = "TCP ${stringResource(R.string.passwall_default_proxy_mode)}",
                value = value("tcp_proxy_mode", "proxy"),
                options = passwallProxyModeOptions(),
                selectedDevice = selectedDevice,
                onSelected = { set("tcp_proxy_mode", it) },
            )
            PasswallListOptionRow(
                title = "UDP ${stringResource(R.string.passwall_default_proxy_mode)}",
                value = value("udp_proxy_mode", "proxy"),
                options = passwallProxyModeOptions(),
                selectedDevice = selectedDevice,
                onSelected = { set("udp_proxy_mode", it) },
            )
            if (rows.any { it.key == "localhost_proxy" }) {
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_localhost_proxy),
                    description = stringResource(R.string.passwall_localhost_proxy_desc),
                    checked = value("localhost_proxy", "1").passwallEnabled(),
                    selectedDevice = selectedDevice,
                    onCheckedChange = { set("localhost_proxy", if (it) "1" else "0") },
                )
            }
            if (rows.any { it.key == "client_proxy" }) {
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_client_proxy),
                    description = stringResource(R.string.passwall_client_proxy_desc),
                    checked = value("client_proxy", "1").passwallEnabled(),
                    selectedDevice = selectedDevice,
                    onCheckedChange = { set("client_proxy", if (it) "1" else "0") },
                )
            }
            Text(
                stringResource(R.string.passwall_mode_acl_tip),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
        }
    }
}

@Composable
private fun PasswallLogSettingsCard(
    rows: List<InfoRow>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    fun value(key: String, default: String = "") = rows.firstOrNull { it.key == key }?.value.orEmpty().ifBlank { default }
    fun set(key: String, next: String) {
        selectedDevice?.let { viewModel.setPasswallGlobalOption(it.guid, key, next) }
    }
    val advanced = value("advanced_log_feature").passwallEnabled()
    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(stringResource(R.string.passwall_basic_tab_log), fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                TextButton(
                    onClick = { selectedDevice?.let { viewModel.clearPasswallLog(it.guid) } },
                    enabled = selectedDevice != null,
                ) {
                    Text(stringResource(R.string.action_clear_log))
                }
            }
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_log_tcp),
                checked = value("log_tcp").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("log_tcp", if (it) "1" else "0") },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_log_udp),
                checked = value("log_udp").passwallEnabled(),
                selectedDevice = selectedDevice,
                onCheckedChange = { set("log_udp", if (it) "1" else "0") },
            )
            PasswallListOptionRow(
                title = "Sing-Box/Xray ${stringResource(R.string.passwall_log_level)}",
                value = value("loglevel", "warning"),
                options = passwallLogLevelOptions(),
                selectedDevice = selectedDevice,
                onSelected = { set("loglevel", it) },
            )
            PasswallSwitchOptionRow(
                title = stringResource(R.string.passwall_advanced_log_feature),
                description = stringResource(R.string.passwall_for_professionals),
                checked = advanced,
                selectedDevice = selectedDevice,
                onCheckedChange = { set("advanced_log_feature", if (it) "1" else "0") },
            )
            if (advanced) {
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_sys_log),
                    checked = value("sys_log").passwallEnabled(),
                    selectedDevice = selectedDevice,
                    onCheckedChange = { set("sys_log", if (it) "1" else "0") },
                )
                if (!value("sys_log").passwallEnabled()) {
                    PasswallTextOptionRow(
                        title = stringResource(R.string.passwall_persist_log_path),
                        value = value("persist_log_path"),
                        selectedDevice = selectedDevice,
                        allowBlank = true,
                        onSave = { set("persist_log_path", it) },
                    )
                }
                PasswallTextOptionRow(
                    title = stringResource(R.string.passwall_log_event_filter),
                    value = value("log_event_filter"),
                    selectedDevice = selectedDevice,
                    allowBlank = true,
                    onSave = { set("log_event_filter", it) },
                )
                PasswallTextOptionRow(
                    title = stringResource(R.string.passwall_log_event_cmd),
                    value = value("log_event_cmd"),
                    selectedDevice = selectedDevice,
                    allowBlank = true,
                    onSave = { set("log_event_cmd", it) },
                )
            }
            if (rows.any { it.key == "log_chinadns_ng" }) {
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_log_chinadns_ng),
                    checked = value("log_chinadns_ng").passwallEnabled(),
                    selectedDevice = selectedDevice,
                    onCheckedChange = { set("log_chinadns_ng", if (it) "1" else "0") },
                )
            }
            Text(
                stringResource(R.string.passwall_log_tip),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
        }
    }
}

@Composable
private fun PasswallSwitchOptionRow(
    title: String,
    checked: Boolean,
    selectedDevice: Device?,
    onCheckedChange: (Boolean) -> Unit,
    description: String = "",
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) {
            Text(title, fontWeight = FontWeight.SemiBold)
            Text(
                description.ifBlank { if (checked) stringResource(R.string.status_enabled) else stringResource(R.string.status_disabled) },
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
        }
        Switch(
            checked = checked,
            onCheckedChange = onCheckedChange,
            enabled = selectedDevice != null,
        )
    }
}

@Composable
private fun PasswallTextOptionRow(
    title: String,
    value: String,
    selectedDevice: Device?,
    keyboardNumeric: Boolean = false,
    allowBlank: Boolean = false,
    onSave: (String) -> Unit,
) {
    var text by remember(value) { mutableStateOf(value) }
    Row(verticalAlignment = Alignment.CenterVertically) {
        OutlinedTextField(
            value = text,
            onValueChange = { next ->
                text = if (keyboardNumeric) next.filter { it.isDigit() }.take(5) else next
            },
            label = { Text(title) },
            singleLine = true,
            keyboardOptions = KeyboardOptions(keyboardType = if (keyboardNumeric) KeyboardType.Number else KeyboardType.Text),
            modifier = Modifier.weight(1f),
        )
        Spacer(Modifier.width(8.dp))
        Button(
            onClick = { onSave(text.trim()) },
            enabled = selectedDevice != null &&
                (allowBlank || text.trim().isNotBlank()) &&
                (!keyboardNumeric || (allowBlank && text.trim().isBlank()) || text.toIntOrNull()?.let { it in 1..65535 } == true),
        ) {
            Text(stringResource(R.string.action_save))
        }
    }
}

@Composable
private fun PasswallPresetTextOptionRow(
    title: String,
    value: String,
    presets: List<Pair<String, String>>,
    selectedDevice: Device?,
    onSave: (String) -> Unit,
) {
    var text by remember(value) { mutableStateOf(value) }
    var expanded by remember { mutableStateOf(false) }
    val currentLabel = presets.firstOrNull { it.first == value }?.second ?: stringResource(R.string.action_custom)
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(title, fontWeight = FontWeight.SemiBold)
                Text(
                    currentLabel,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    style = MaterialTheme.typography.bodySmall,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
            OutlinedButton(onClick = { expanded = true }, enabled = selectedDevice != null) {
                Text(stringResource(R.string.action_select))
            }
            DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                presets.forEach { option ->
                    DropdownMenuItem(
                        text = { Text(option.second) },
                        onClick = {
                            expanded = false
                            text = option.first
                            onSave(option.first)
                        },
                    )
                }
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            OutlinedTextField(
                value = text,
                onValueChange = { text = it },
                label = { Text(stringResource(R.string.action_custom)) },
                singleLine = true,
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Text),
                modifier = Modifier.weight(1f),
            )
            Spacer(Modifier.width(8.dp))
            Button(
                onClick = { onSave(text.trim()) },
                enabled = selectedDevice != null && text.trim().isNotBlank(),
            ) {
                Text(stringResource(R.string.action_save))
            }
        }
    }
}

@Composable
private fun PasswallListOptionRow(
    title: String,
    value: String,
    options: List<Pair<String, String>>,
    selectedDevice: Device?,
    onSelected: (String) -> Unit,
) {
    var expanded by remember { mutableStateOf(false) }
    val currentLabel = options.firstOrNull { it.first == value }?.second ?: value.ifBlank { "-" }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) {
            Text(title, fontWeight = FontWeight.SemiBold)
            Text(
                currentLabel,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
        OutlinedButton(onClick = { expanded = true }, enabled = selectedDevice != null) {
            Text(stringResource(R.string.action_select))
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            options.forEach { option ->
                DropdownMenuItem(
                    text = { Text(option.second) },
                    onClick = {
                        expanded = false
                        onSelected(option.first)
                    },
                )
            }
        }
    }
}

@Composable
private fun PasswallEditableSectionCard(
    section: PasswallConfigSection,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
    configName: String = "passwall",
    title: String? = null,
    restart: Boolean = true,
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(title ?: passwallConfigSectionTitle(section), fontWeight = FontWeight.SemiBold)
            if (section.rows.isEmpty()) {
                Text(stringResource(R.string.msg_no_data), color = MaterialTheme.colorScheme.onSurfaceVariant)
            } else {
                section.rows.forEach { row ->
                    PasswallEditableOptionRow(
                        row = row,
                        selectedDevice = selectedDevice,
                        onSave = { changedRow, value ->
                            selectedDevice?.let {
                                viewModel.setPasswallSectionOption(
                                    deviceGuid = it.guid,
                                    configName = configName,
                                    sectionName = section.name.ifBlank { "@${section.type}[0]" },
                                    option = changedRow.key,
                                    value = value,
                                    asList = changedRow.isList,
                                    restart = restart,
                                )
                            }
                        },
                    )
                }
            }
        }
    }
}

@Composable
private fun PasswallEditableOptionRow(
    row: InfoRow,
    selectedDevice: Device?,
    onSave: (InfoRow, String) -> Unit,
) {
    val options = passwallOptionsForKey(row.key, row.value)
    when {
        row.isPasswallBooleanOption() -> PasswallSwitchOptionRow(
            title = row.label,
            checked = row.value.passwallEnabled(),
            selectedDevice = selectedDevice,
            onCheckedChange = { onSave(row, if (it) "1" else "0") },
        )
        options != null -> PasswallListOptionRow(
            title = row.label,
            value = row.value,
            options = options,
            selectedDevice = selectedDevice,
            onSelected = { onSave(row, it) },
        )
        else -> PasswallTextOptionRow(
            title = row.label,
            value = row.value,
            selectedDevice = selectedDevice,
            keyboardNumeric = row.isPasswallNumericOption(),
            allowBlank = true,
            onSave = { onSave(row, it) },
        )
    }
}

@Composable
private fun passwallOptionsForKey(key: String, value: String): List<Pair<String, String>>? {
    val disabled = stringResource(R.string.status_disabled)
    val enabled = stringResource(R.string.status_enabled)
    val options = when (key) {
        "dns_shunt" -> listOf("dnsmasq" to "Dnsmasq", "chinadns-ng" to "ChinaDNS-NG", "smartdns" to "SmartDNS")
        "direct_dns_mode" -> listOf("" to stringResource(R.string.passwall_auto), "udp" to "UDP", "tcp" to "TCP")
        "dns_mode" -> listOf("udp" to "UDP", "tcp" to "TCP", "dns2socks" to "dns2socks", "sing-box" to "Sing-Box", "xray" to "Xray")
        "smartdns_dns_mode" -> listOf("socks" to "Socks", "sing-box" to "Sing-Box", "xray" to "Xray")
        "v2ray_dns_mode", "xray_dns_mode", "singbox_dns_mode" -> listOf("tcp" to "TCP", "udp" to "UDP", "doh" to "DoH", "http3" to "HTTP3(DoH3)")
        "use_default_dns" -> listOf("remote" to stringResource(R.string.passwall_remote_dns), "direct" to stringResource(R.string.passwall_direct_dns))
        "chinadns_ng_default_tag" -> listOf(
            "gfw" to stringResource(R.string.passwall_remote_dns),
            "chn" to stringResource(R.string.passwall_direct_dns),
            "none" to stringResource(R.string.passwall_smart_dns_noip_wait),
            "none_noip" to stringResource(R.string.passwall_smart_dns_noip_accept),
        )
        "chn_list" -> listOf("0" to disabled, "direct" to "Direct", "proxy" to "Proxy")
        "tcp_proxy_mode", "udp_proxy_mode", "proxy_mode" -> listOf(
            "disable" to disabled,
            "proxy" to "Proxy",
        )
        "prefer_nft" -> listOf("0" to "Iptables", "1" to "Nftables")
        "tcp_proxy_way", "_tcp_proxy_way" -> listOf("redirect" to "REDIRECT", "tproxy" to "TPROXY")
        "filter_keyword_mode" -> listOf(
            "0" to stringResource(R.string.passwall_option_close),
            "1" to stringResource(R.string.passwall_option_discard_list),
            "2" to stringResource(R.string.passwall_option_keep_list),
            "3" to stringResource(R.string.passwall_option_discard_keep_first),
            "4" to stringResource(R.string.passwall_option_keep_discard_first),
        )
        "domain_resolver" -> listOf("" to stringResource(R.string.passwall_option_auto), "tcp" to "TCP", "udp" to "UDP", "https" to "DoH")
        "domain_strategy" -> listOf(
            "" to stringResource(R.string.passwall_option_auto),
            "UseIPv4v6" to stringResource(R.string.passwall_prefer_ipv4),
            "UseIPv6v4" to stringResource(R.string.passwall_prefer_ipv6),
            "UseIPv4" to stringResource(R.string.passwall_ipv4_only),
            "UseIPv6" to stringResource(R.string.passwall_ipv6_only),
        )
        "ss_type" -> listOf(
            "global" to stringResource(R.string.passwall_option_use_global),
            "shadowsocks-rust" to "shadowsocks-rust",
            "sing-box" to "sing-box",
            "xray" to "xray",
        )
        "trojan_type", "vmess_type", "vless_type" -> listOf(
            "global" to stringResource(R.string.passwall_option_use_global),
            "sing-box" to "sing-box",
            "xray" to "xray",
        )
        "hysteria2_type" -> listOf(
            "global" to stringResource(R.string.passwall_option_use_global),
            "sing-box" to "sing-box",
            "xray" to "xray",
            "hysteria2" to "hysteria2",
        )
        "chain_proxy" -> listOf(
            "" to stringResource(R.string.passwall_close_not_use),
            "1" to stringResource(R.string.passwall_preproxy_node),
            "2" to stringResource(R.string.passwall_landing_node),
            "3" to stringResource(R.string.passwall_outbound_interface),
        )
        "week_update" -> listOf(
            "8" to "循环模式",
            "7" to "每天",
            "1" to "每周一",
            "2" to "每周二",
            "3" to "每周三",
            "4" to "每周四",
            "5" to "每周五",
            "6" to "每周六",
            "0" to "每周日",
        )
        "time_update", "start_time_mode", "stop_time_mode", "restart_time_mode" -> (0..23).map { it.toString() to "$it:00" }
        "interval_update", "start_interval_mode", "stop_interval_mode", "restart_interval_mode" -> (1..24).map { it.toString() to "${it} 小时" }
        "start_week_mode", "stop_week_mode", "restart_week_mode" -> listOf("" to disabled) + listOf(
            "8" to "循环模式",
            "7" to "每天",
            "1" to "每周一",
            "2" to "每周二",
            "3" to "每周三",
            "4" to "每周四",
            "5" to "每周五",
            "6" to "每周六",
            "0" to "每周日",
        )
        "access_mode" -> listOf(
            "" to stringResource(R.string.passwall_option_auto),
            "direct" to stringResource(R.string.passwall_direct_connection),
            "proxy" to stringResource(R.string.passwall_proxy),
        )
        "fragment_packets" -> listOf("tlshello" to "tlshello", "1-1" to "1-1", "1-2" to "1-2", "1-3" to "1-3", "1-5" to "1-5")
        "type" -> listOf(
            "Socks" to "Socks",
            "Sing-Box" to "Sing-Box",
            "Xray" to "Xray",
            "Hysteria2" to "Hysteria2",
            "rand" to "rand",
            "array" to "array",
            "str" to "str",
            "hex" to "hex",
            "base64" to "base64",
        )
        "protocol" -> listOf(
            "mixed" to "Mixed",
            "socks" to "Socks",
            "http" to "HTTP",
            "shadowsocks" to "Shadowsocks",
            "vmess" to "Vmess",
            "vless" to "VLESS",
            "trojan" to "Trojan",
            "naive" to "Naive",
            "hysteria" to "Hysteria",
            "tuic" to "TUIC",
            "hysteria2" to "Hysteria2",
            "anytls" to "AnyTLS",
            "direct" to "Direct",
        )
        "obfs_type" -> listOf("" to disabled, "salamander" to "salamander", "gecko" to "gecko")
        "loglevel" -> listOf("debug" to "Debug", "info" to "Info", "warning" to "Warning", "error" to "Error", "none" to disabled)
        "enabled", "enable", "acl_enable" -> listOf("0" to disabled, "1" to enabled)
        else -> null
    } ?: return null
    return if (value.isBlank() || options.any { it.first == value }) options else listOf(value to value) + options
}

private fun InfoRow.isPasswallBooleanOption(): Boolean {
    if (value != "0" && value != "1") return false
    val normalized = key.lowercase()
    return normalized in setOf(
        "enabled",
        "enable",
        "acl_enable",
        "socks_enabled",
        "tcp_node_socks_bind_local",
        "filter_proxy_ipv6",
        "remote_fakedns",
        "force_https_soa",
        "dns_redirect",
        "flush_set_on_reboot",
        "localhost_proxy",
        "client_proxy",
        "sys_log",
        "auto_update",
        "boot_update",
        "start_daemon",
        "ipv6_tproxy",
        "accept_icmpv6",
        "fragment",
        "noise",
        "record_fragment",
        "custom",
        "auth",
        "udp",
        "realms",
        "ignoreclientbandwidth",
    ) ||
        normalized.contains("enable") ||
        normalized.contains("allow") ||
        normalized.startsWith("use_") ||
        normalized.startsWith("accept_") ||
        normalized.startsWith("filter_") ||
        normalized.startsWith("auto_") ||
        normalized.startsWith("boot_") ||
        normalized.startsWith("log_")
}

private fun InfoRow.isPasswallNumericOption(): Boolean {
    val normalized = key.lowercase()
    return value.all { it.isDigit() } && (
        normalized == "port" ||
            normalized.endsWith("_port") ||
            normalized.contains("timeout") ||
            normalized.contains("interval") ||
            normalized.contains("delay") ||
            normalized.contains("mbps") ||
            normalized.contains("retry") ||
            normalized.contains("threads")
        )
}

@Composable
private fun PasswallNodeSelectorRow(
    title: String,
    value: String,
    nodes: List<PasswallNode>,
    includeSameAsTcp: Boolean,
    selectedDevice: Device?,
    onSelected: (String) -> Unit,
) {
    var expanded by remember { mutableStateOf(false) }
    val currentLabel = when {
        value.isBlank() -> stringResource(R.string.status_disabled)
        value == "tcp" -> stringResource(R.string.passwall_same_as_tcp)
        else -> nodes.firstOrNull { it.id == value }?.remark ?: value
    }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) {
            Text(title, fontWeight = FontWeight.SemiBold)
            Text(
                currentLabel,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
        OutlinedButton(onClick = { expanded = true }, enabled = selectedDevice != null) {
            Text(stringResource(R.string.action_select))
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            DropdownMenuItem(
                text = { Text(stringResource(R.string.status_disabled)) },
                onClick = {
                    expanded = false
                    onSelected("")
                },
            )
            if (includeSameAsTcp) {
                DropdownMenuItem(
                    text = { Text(stringResource(R.string.passwall_same_as_tcp)) },
                    onClick = {
                        expanded = false
                        onSelected("tcp")
                    },
                )
            }
            nodes.forEach { node ->
                DropdownMenuItem(
                    text = {
                        Text(
                            node.remark,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                    },
                    onClick = {
                        expanded = false
                        onSelected(node.id)
                    },
                )
            }
        }
    }
}

private fun String.passwallEnabled(): Boolean =
    this == "1" || equals("true", ignoreCase = true) || equals("yes", ignoreCase = true) || equals("on", ignoreCase = true)

private fun passwallRemoteDnsOptions(): List<Pair<String, String>> = listOf(
    "1.1.1.1" to "1.1.1.1 (CloudFlare)",
    "1.1.1.2" to "1.1.1.2 (CloudFlare-Security)",
    "8.8.4.4" to "8.8.4.4 (Google)",
    "8.8.8.8" to "8.8.8.8 (Google)",
    "9.9.9.9" to "9.9.9.9 (Quad9)",
    "149.112.112.112" to "149.112.112.112 (Quad9)",
    "208.67.220.220" to "208.67.220.220 (OpenDNS)",
    "208.67.222.222" to "208.67.222.222 (OpenDNS)",
)

private fun passwallRemoteDnsDohOptions(): List<Pair<String, String>> = listOf(
    "https://1.1.1.1/dns-query" to "1.1.1.1 (CloudFlare)",
    "https://1.1.1.2/dns-query" to "1.1.1.2 (CloudFlare-Security)",
    "https://8.8.4.4/dns-query" to "8.8.4.4 (Google)",
    "https://8.8.8.8/dns-query" to "8.8.8.8 (Google)",
    "https://9.9.9.9/dns-query" to "9.9.9.9 (Quad9)",
    "https://149.112.112.112/dns-query" to "149.112.112.112 (Quad9)",
    "https://208.67.222.222/dns-query" to "208.67.222.222 (OpenDNS)",
    "https://dns.adguard.com/dns-query,94.140.14.14" to "94.140.14.14 (AdGuard)",
    "https://doh.libredns.gr/dns-query,116.202.176.26" to "116.202.176.26 (LibreDNS)",
    "https://doh.libredns.gr/ads,116.202.176.26" to "116.202.176.26 (LibreDNS-NoAds)",
)

private fun passwallSmartDnsRemoteDnsOptions(): List<Pair<String, String>> =
    listOf(
        "tcp://1.1.1.1",
        "tcp://8.8.4.4",
        "tcp://8.8.8.8",
        "tcp://9.9.9.9",
        "tcp://208.67.222.222",
        "tls://1.1.1.1",
        "tls://8.8.4.4",
        "tls://8.8.8.8",
        "tls://9.9.9.9",
        "tls://208.67.222.222",
        "https://1.1.1.1/dns-query",
        "https://8.8.4.4/dns-query",
        "https://8.8.8.8/dns-query",
        "https://9.9.9.9/dns-query",
        "https://208.67.222.222/dns-query",
        "https://dns.adguard.com/dns-query,94.140.14.14",
        "https://doh.libredns.gr/dns-query,116.202.176.26",
        "https://doh.libredns.gr/ads,116.202.176.26",
    ).map { it to it }

@Composable
private fun passwallProxyModeOptions(): List<Pair<String, String>> = listOf(
    "disable" to stringResource(R.string.status_disabled),
    "proxy" to "Proxy",
)

private fun passwallLogLevelOptions(): List<Pair<String, String>> = listOf(
    "debug" to "Debug",
    "info" to "Info",
    "warning" to "Warning",
    "error" to "Error",
)

@Composable
private fun PasswallFaqCard(selectedDevice: Device?, viewModel: MainViewModel) {
    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(stringResource(R.string.passwall_basic_tab_faq), fontWeight = FontWeight.SemiBold)
            Text(stringResource(R.string.passwall_faq_dns_title), fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.passwall_faq_dns_body),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
            HorizontalDivider()
            Text(stringResource(R.string.passwall_faq_menu_title), fontWeight = FontWeight.SemiBold)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                AssistChip(
                    onClick = { selectedDevice?.let { viewModel.setPasswallMenuVisible(it.guid, visible = false) } },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.action_hide)) },
                )
                AssistChip(
                    onClick = { selectedDevice?.let { viewModel.setPasswallMenuVisible(it.guid, visible = true) } },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.action_show)) },
                )
            }
        }
    }
}

@Composable
private fun PasswallMaintainCard(selectedDevice: Device?, viewModel: MainViewModel) {
    var confirmReset by remember { mutableStateOf(false) }
    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(stringResource(R.string.passwall_basic_tab_maintain), fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.passwall_basic_maintain_content),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                AssistChip(
                    onClick = { selectedDevice?.let { viewModel.createPasswallBackup(it.guid) } },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.action_create_backup)) },
                )
                AssistChip(
                    onClick = { selectedDevice?.let { viewModel.clearPasswallLog(it.guid) } },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.action_clear_log)) },
                )
                AssistChip(
                    onClick = { confirmReset = true },
                    enabled = selectedDevice != null,
                    label = { Text(stringResource(R.string.action_reset_config)) },
                )
            }
        }
    }
    if (confirmReset) {
        AlertDialog(
            onDismissRequest = { confirmReset = false },
            title = { Text(stringResource(R.string.dialog_passwall_reset_title)) },
            text = { Text(stringResource(R.string.dialog_passwall_reset_body)) },
            confirmButton = {
                Button(
                    onClick = {
                        selectedDevice?.let { viewModel.resetPasswallConfig(it.guid) }
                        confirmReset = false
                    },
                ) {
                    Text(stringResource(R.string.action_reset_config))
                }
            },
            dismissButton = { TextButton(onClick = { confirmReset = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun PasswallStatusChecksPanel(
    items: List<PasswallStatusCheck>,
    selectedDevice: Device?,
    onCheck: (String) -> Unit,
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(stringResource(R.string.label_running_status), fontWeight = FontWeight.SemiBold)
            items.take(8).chunked(4).forEach { row ->
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                    row.forEach { item ->
                        val clickable = item.key in setOf("aliyun", "google", "github", "youtube") && selectedDevice != null
                        PasswallStatusCheckText(
                            item = item,
                            clickable = clickable,
                            onClick = { onCheck(item.key) },
                            modifier = Modifier
                                .weight(1f),
                        )
                    }
                    repeat(4 - row.size) {
                        Spacer(Modifier.weight(1f))
                    }
                }
            }
        }
    }
}

@Composable
private fun PasswallStatusCheckText(
    item: PasswallStatusCheck,
    clickable: Boolean = false,
    onClick: () -> Unit = {},
    modifier: Modifier = Modifier,
) {
    val valueColor = when (item.level) {
        "ok" -> MaterialTheme.colorScheme.primary
        "warn" -> MaterialTheme.colorScheme.tertiary
        else -> MaterialTheme.colorScheme.error
    }
    val interactionSource = remember { MutableInteractionSource() }
    val pressed by interactionSource.collectIsPressedAsState()
    val contentModifier = if (clickable) {
        Modifier
            .background(
                color = if (pressed) MaterialTheme.colorScheme.secondaryContainer else Color.Transparent,
                shape = CircleShape,
            )
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick,
            )
            .padding(horizontal = 10.dp, vertical = 6.dp)
    } else {
        Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
    }
    Column(modifier = modifier.then(contentModifier), verticalArrangement = Arrangement.spacedBy(2.dp)) {
        Text(
            item.label,
            fontWeight = FontWeight.SemiBold,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            style = MaterialTheme.typography.bodyMedium,
        )
        Text(
            item.value,
            color = valueColor,
            style = MaterialTheme.typography.bodySmall,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
    }
}

@Composable
private fun PasswallBasicTabRow(selectedTab: PasswallBasicTab, onSelected: (PasswallBasicTab) -> Unit) {
    AppTabStrip {
        PasswallBasicTab.entries.forEach { tab ->
            AppTabChip(
                selected = selectedTab == tab,
                onClick = { onSelected(tab) },
                label = { Text(stringResource(passwallBasicTabTitleRes(tab))) },
            )
        }
    }
}

private fun passwallBasicTabTitleRes(tab: PasswallBasicTab): Int = when (tab) {
    PasswallBasicTab.Status -> R.string.passwall_basic_tab_status
    PasswallBasicTab.Main -> R.string.passwall_basic_tab_main
    PasswallBasicTab.DNS -> R.string.passwall_basic_tab_dns
    PasswallBasicTab.Proxy -> R.string.passwall_basic_tab_proxy
    PasswallBasicTab.Log -> R.string.passwall_basic_tab_log
    PasswallBasicTab.FAQ -> R.string.passwall_basic_tab_faq
    PasswallBasicTab.Maintain -> R.string.passwall_basic_tab_maintain
}

private fun passwallBasicRows(rows: List<InfoRow>, tab: PasswallBasicTab): List<InfoRow> {
    val keys = when (tab) {
        PasswallBasicTab.Main -> setOf(
            "enabled",
            "tcp_node",
            "udp_node",
            "shunt_udp_node",
            "tcp_node_socks_port",
            "tcp_node_http_port",
            "tcp_node_socks_bind_local",
            "socks_enabled",
        )
        PasswallBasicTab.DNS -> setOf(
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
            "clear_ipset",
        )
        PasswallBasicTab.Proxy -> setOf(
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
        )
        PasswallBasicTab.Log -> setOf(
            "log_tcp",
            "log_udp",
            "loglevel",
            "advanced_log_feature",
            "sys_log",
            "persist_log_path",
            "log_event_filter",
            "log_event_cmd",
            "log_chinadns_ng",
        )
        PasswallBasicTab.Status,
        PasswallBasicTab.FAQ,
        PasswallBasicTab.Maintain -> emptySet()
    }
    if (keys.isEmpty()) return emptyList()
    return rows.filter { it.key in keys }
}

@Composable
private fun PasswallServicesPanel(
    services: List<ServiceItem>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(stringResource(R.string.label_services), fontWeight = FontWeight.SemiBold)
            services.forEach { service ->
                Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                Text(
                                    "${service.index}  ${service.name}",
                                    fontWeight = FontWeight.SemiBold,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                    style = MaterialTheme.typography.bodyMedium,
                                )
                                Text(
                                    if (service.enabled) stringResource(R.string.status_enabled) else stringResource(R.string.status_disabled),
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                    style = MaterialTheme.typography.bodySmall,
                                )
                            }
                        }
                    }
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(2.dp), verticalArrangement = Arrangement.spacedBy(0.dp)) {
                        selectedDevice?.let { device ->
                            TextButton(
                                onClick = { viewModel.setPasswallServiceAction(device, service.name, "start") },
                                modifier = Modifier.height(34.dp),
                                contentPadding = PaddingValues(horizontal = 6.dp),
                            ) { Text(stringResource(R.string.action_start)) }
                            TextButton(
                                onClick = { viewModel.setPasswallServiceAction(device, service.name, "restart") },
                                modifier = Modifier.height(34.dp),
                                contentPadding = PaddingValues(horizontal = 6.dp),
                            ) { Text(stringResource(R.string.action_restart)) }
                            TextButton(
                                onClick = { viewModel.setPasswallServiceAction(device, service.name, "reload") },
                                modifier = Modifier.height(34.dp),
                                contentPadding = PaddingValues(horizontal = 6.dp),
                            ) { Text(stringResource(R.string.action_reload)) }
                            TextButton(
                                onClick = { viewModel.setPasswallServiceAction(device, service.name, "stop") },
                                modifier = Modifier.height(34.dp),
                                contentPadding = PaddingValues(horizontal = 6.dp),
                            ) { Text(stringResource(R.string.action_stop)) }
                            TextButton(
                                onClick = {
                                    viewModel.setPasswallServiceAction(device, service.name, if (service.enabled) "disable" else "enable")
                                },
                                modifier = Modifier.height(34.dp),
                                contentPadding = PaddingValues(horizontal = 6.dp),
                            ) {
                                Text(if (service.enabled) stringResource(R.string.action_disable) else stringResource(R.string.action_enable))
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun PasswallNodesContent(
    nodes: List<PasswallNode>,
    optionSections: List<PasswallConfigSection>,
    columns: Int,
    onColumnsChange: (Int) -> Unit,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    var deleteTarget by remember { mutableStateOf<PasswallNode?>(null) }
    var confirmClearAll by remember { mutableStateOf(false) }
    var optionsOpen by remember { mutableStateOf(false) }
    var addNodeOpen by remember { mutableStateOf(false) }
    var columnsMenuOpen by remember { mutableStateOf(false) }
    var selectedNode by remember { mutableStateOf<PasswallNode?>(null) }
    val nodeOptionsSection = optionSections.firstOrNull { it.type.equals("global_other", ignoreCase = true) }
        ?: PasswallConfigSection("@global_other[0]", "global_other", emptyList())
    val autoDetection = nodeOptionsSection.passwallOptionValue("auto_detection_time", "0")
    val autoDetectNodeKey = nodes.joinToString("|") { "${it.id}:${it.address}:${it.port}" }
    val activeSelectedNode = selectedNode?.let { selected -> nodes.firstOrNull { it.id == selected.id } ?: selected }
    BackHandler(enabled = activeSelectedNode != null) {
        selectedNode = null
    }
    LaunchedEffect(selectedDevice?.guid, autoDetection, autoDetectNodeKey) {
        val device = selectedDevice ?: return@LaunchedEffect
        if (autoDetection != "icmp" && autoDetection != "tcping") return@LaunchedEffect
        nodes.forEach { node ->
            if (node.address.isBlank()) return@forEach
            if (autoDetection == "tcping" && node.port.isBlank()) return@forEach
            viewModel.testPasswallNodePing(
                deviceGuid = device.guid,
                nodeId = node.id,
                address = node.address,
                port = if (autoDetection == "tcping") node.port else "",
            )
        }
    }
    val headerButtonModifier = Modifier.height(32.dp)
    val headerButtonPadding = PaddingValues(horizontal = 6.dp, vertical = 0.dp)
    Column(modifier = modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                stringResource(R.string.label_node_list),
                fontWeight = FontWeight.SemiBold,
                style = MaterialTheme.typography.titleMedium,
                modifier = Modifier.weight(1f),
            )
            if (activeSelectedNode == null) {
                Box {
                    TextButton(
                        onClick = { columnsMenuOpen = true },
                        modifier = headerButtonModifier,
                        contentPadding = headerButtonPadding,
                    ) {
                        Text(
                            "${stringResource(R.string.label_display_columns)}: ${
                                stringResource(R.string.label_column_count, columns)
                            }",
                        )
                    }
                    DropdownMenu(
                        expanded = columnsMenuOpen,
                        onDismissRequest = { columnsMenuOpen = false },
                    ) {
                        (1..4).forEach { value ->
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.label_column_count, value)) },
                                onClick = {
                                    onColumnsChange(value)
                                    columnsMenuOpen = false
                                },
                            )
                        }
                    }
                }
            }
            TextButton(
                onClick = { optionsOpen = true },
                enabled = selectedDevice != null,
                modifier = headerButtonModifier,
                contentPadding = headerButtonPadding,
            ) {
                Text(stringResource(R.string.passwall_section_node_options))
            }
            TextButton(
                onClick = { addNodeOpen = true },
                enabled = selectedDevice != null,
                modifier = headerButtonModifier,
                contentPadding = headerButtonPadding,
            ) {
                Text(stringResource(R.string.action_add))
            }
            TextButton(
                onClick = { confirmClearAll = true },
                enabled = selectedDevice != null && nodes.isNotEmpty(),
                modifier = headerButtonModifier,
                contentPadding = headerButtonPadding,
            ) {
                Text(stringResource(R.string.action_clear_all))
            }
        }
        if (activeSelectedNode != null) {
            PasswallNodeDetailContent(
                node = activeSelectedNode,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                onBack = { selectedNode = null },
                onDelete = { deleteTarget = activeSelectedNode },
                modifier = Modifier.weight(1f),
            )
        } else {
            optionSections
                .filterNot { it.type.equals("global_other", ignoreCase = true) }
                .forEach { section ->
                    PasswallEditableSectionCard(
                        section = section,
                        selectedDevice = selectedDevice,
                        viewModel = viewModel,
                    )
                }
            if (nodes.isEmpty()) {
                EmptyCard(stringResource(R.string.tap_refresh))
            } else {
                LazyVerticalGrid(
                    columns = GridCells.Fixed(columns),
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxWidth(),
                    contentPadding = PaddingValues(vertical = 2.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    gridItems(nodes, key = { it.id }) { node ->
                        PasswallNodeCard(
                            node = node,
                            columns = columns,
                            onClick = { selectedNode = node },
                        )
                    }
                }
            }
        }
    }
    if (optionsOpen) {
        AlertDialog(
            onDismissRequest = { optionsOpen = false },
            title = { Text(stringResource(R.string.passwall_section_node_options)) },
            text = {
                Column(
                    Modifier.verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    PasswallNodeOptionsCard(
                        section = nodeOptionsSection,
                        selectedDevice = selectedDevice,
                        viewModel = viewModel,
                    )
                }
            },
            confirmButton = {
                Button(onClick = { optionsOpen = false }) {
                    Text(stringResource(R.string.action_close))
                }
            },
        )
    }
    if (addNodeOpen) {
        PasswallAddNodeDialog(
            onDismiss = { addNodeOpen = false },
            onSave = { draft ->
                selectedDevice?.let { viewModel.addPasswallNode(it.guid, draft) }
                addNodeOpen = false
            },
        )
    }
    deleteTarget?.let { node ->
        AlertDialog(
            onDismissRequest = { deleteTarget = null },
            title = { Text(stringResource(R.string.dialog_passwall_delete_node_title)) },
            text = { Text(stringResource(R.string.dialog_passwall_delete_node_body, node.remark)) },
            confirmButton = {
                Button(
                    onClick = {
                        selectedDevice?.let { viewModel.deletePasswallNode(it.guid, node.id) }
                        if (selectedNode?.id == node.id) selectedNode = null
                        deleteTarget = null
                    },
                ) {
                    Text(stringResource(R.string.action_delete))
                }
            },
            dismissButton = { TextButton(onClick = { deleteTarget = null }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
    if (confirmClearAll) {
        AlertDialog(
            onDismissRequest = { confirmClearAll = false },
            title = { Text(stringResource(R.string.dialog_passwall_clear_nodes_title)) },
            text = { Text(stringResource(R.string.dialog_passwall_clear_nodes_body)) },
            confirmButton = {
                Button(
                    onClick = {
                        selectedDevice?.let { viewModel.clearAllPasswallNodes(it.guid) }
                        selectedNode = null
                        confirmClearAll = false
                    },
                ) {
                    Text(stringResource(R.string.action_clear_all))
                }
            },
            dismissButton = { TextButton(onClick = { confirmClearAll = false }) { Text(stringResource(R.string.action_cancel)) } },
        )
    }
}

@Composable
private fun PasswallAddNodeDialog(
    onDismiss: () -> Unit,
    onSave: (PasswallNodeDraft) -> Unit,
) {
    var remarks by remember { mutableStateOf("") }
    var address by remember { mutableStateOf("") }
    var port by remember { mutableStateOf("") }
    var username by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var group by remember { mutableStateOf("") }
    val normalizedPort = port.trim()
    val portNumber = normalizedPort.toIntOrNull()
    val canSave = address.trim().isNotBlank() &&
        normalizedPort.isNotBlank() &&
        normalizedPort.all { it.isDigit() } &&
        portNumber != null &&
        portNumber in 1..65535

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.dialog_passwall_add_node_title)) },
        text = {
            Column(
                modifier = Modifier.verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                OutlinedTextField(
                    value = remarks,
                    onValueChange = { remarks = it },
                    label = { Text(stringResource(R.string.label_remark)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = address,
                    onValueChange = { address = it },
                    label = { Text(stringResource(R.string.field_address)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = port,
                    onValueChange = { value -> port = value.filter { it.isDigit() }.take(5) },
                    label = { Text(stringResource(R.string.field_port)) },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = username,
                    onValueChange = { username = it },
                    label = { Text(stringResource(R.string.field_username)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = password,
                    onValueChange = { password = it },
                    label = { Text(stringResource(R.string.field_password)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = group,
                    onValueChange = { group = it },
                    label = { Text(stringResource(R.string.label_group)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
            }
        },
        confirmButton = {
            Button(
                enabled = canSave,
                onClick = {
                    onSave(
                        PasswallNodeDraft(
                            remarks = remarks,
                            address = address,
                            port = normalizedPort,
                            username = username,
                            password = password,
                            group = group,
                        ),
                    )
                },
            ) {
                Text(stringResource(R.string.passwall_action_save))
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) {
                Text(stringResource(R.string.passwall_action_cancel))
            }
        },
    )
}

@Composable
private fun PasswallNodeDetailContent(
    node: PasswallNode,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    onBack: () -> Unit,
    onDelete: () -> Unit,
    modifier: Modifier = Modifier,
) {
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            Row(verticalAlignment = Alignment.CenterVertically) {
                TextButton(onClick = onBack) {
                    Text(stringResource(R.string.action_back))
                }
                Text(
                    remarkWithLeadingFlag(node.remark),
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f),
                )
            }
        }
        item {
            OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    PasswallNodeDetailRow(stringResource(R.string.label_remark), remarkWithLeadingFlag(node.remark))
                    PasswallNodeDetailRow(stringResource(R.string.label_node_type), passwallNodeTypeText(node))
                    PasswallNodeDetailRow(stringResource(R.string.label_protocol), node.protocol.ifBlank { "-" })
                    PasswallNodeDetailRow(stringResource(R.string.label_subscription_group), passwallNodeGroupText(node))
                    PasswallNodeDetailRow(stringResource(R.string.label_delay), node.testResult.ifBlank { "-" })
                    if (node.address.isNotBlank() || node.port.isNotBlank()) {
                        PasswallNodeDetailRow(
                            stringResource(R.string.label_address),
                            listOf(node.address, node.port).filter { it.isNotBlank() }.joinToString(":").ifBlank { "-" },
                        )
                    }
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        if (node.activeTcp) PasswallActiveBadge("TCP")
                        if (node.activeUdp) PasswallActiveBadge("UDP")
                    }
                }
            }
        }
        item {
            OutlinedCard(modifier = Modifier.fillMaxWidth()) {
                FlowRow(
                    modifier = Modifier.padding(12.dp),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    AssistChip(
                        onClick = { selectedDevice?.let { viewModel.setPasswallNode(it.guid, node.id, "tcp") } },
                        enabled = selectedDevice != null && !node.activeTcp,
                        label = { Text("TCP") },
                    )
                    AssistChip(
                        onClick = { selectedDevice?.let { viewModel.setPasswallNode(it.guid, node.id, "udp") } },
                        enabled = selectedDevice != null && !node.activeUdp,
                        label = { Text("UDP") },
                    )
                    AssistChip(
                        onClick = { selectedDevice?.let { viewModel.testPasswallNodePing(it.guid, node.id, node.address, node.port) } },
                        enabled = selectedDevice != null && node.address.isNotBlank(),
                        label = { Text("Ping") },
                    )
                    AssistChip(
                        onClick = { selectedDevice?.let { viewModel.testPasswallNodeUrl(it.guid, node.id) } },
                        enabled = selectedDevice != null,
                        label = { Text("URL") },
                    )
                    AssistChip(
                        onClick = { selectedDevice?.let { viewModel.copyPasswallNode(it.guid, node.id) } },
                        enabled = selectedDevice != null,
                        label = { Text(stringResource(R.string.action_copy)) },
                    )
                    AssistChip(onClick = onDelete, label = { Text(stringResource(R.string.action_delete)) })
                }
            }
        }
    }
}

@Composable
private fun PasswallNodeDetailRow(label: String, value: String) {
    Row(verticalAlignment = Alignment.Top) {
        Text(
            label,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.width(116.dp),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        SelectionContainer {
            Text(value, modifier = Modifier.weight(1f))
        }
    }
}

private fun passwallNodeTypeText(node: PasswallNode): String =
    node.nodeType.ifBlank { node.protocol }.ifBlank { "-" }

private fun passwallNodeGroupText(node: PasswallNode): String =
    node.group.takeUnless { it.equals("default", ignoreCase = true) }.orEmpty().ifBlank { "-" }

@Composable
private fun PasswallNodeOptionsCard(
    section: PasswallConfigSection,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    val autoDetection = section.passwallOptionValue("auto_detection_time", "0")
    val showNodeInfo = section.passwallOptionValue("show_node_info", "0").passwallEnabled()
    val urlTestUrl = section.passwallOptionValue("url_test_url", "https://www.google.com/generate_204")
    val sectionName = section.name.ifBlank { "@global_other[0]" }
    fun set(option: String, value: String) {
        selectedDevice?.let {
            viewModel.setPasswallSectionOption(
                deviceGuid = it.guid,
                sectionName = sectionName,
                option = option,
                value = value,
                restart = false,
            )
        }
    }
    Column(verticalArrangement = Arrangement.spacedBy(12.dp), modifier = Modifier.fillMaxWidth()) {
        PasswallSwitchOptionRow(
            title = stringResource(R.string.passwall_show_node_info),
            checked = showNodeInfo,
            selectedDevice = selectedDevice,
            onCheckedChange = { set("show_node_info", if (it) "1" else "0") },
        )
        PasswallListOptionRow(
            title = stringResource(R.string.passwall_auto_detection_delay),
            value = autoDetection,
            options = listOf(
                "0" to stringResource(R.string.status_disabled),
                "icmp" to "Ping",
                "tcping" to "TCP Ping",
            ),
            selectedDevice = selectedDevice,
            onSelected = { set("auto_detection_time", it) },
        )
        PasswallPresetTextOptionRow(
            title = stringResource(R.string.passwall_url_test_address),
            value = urlTestUrl,
            presets = passwallUrlTestPresets(),
            selectedDevice = selectedDevice,
            onSave = { set("url_test_url", it) },
        )
    }
}

@Composable
private fun passwallUrlTestPresets(): List<Pair<String, String>> = listOf(
    "https://cp.cloudflare.com/" to "Cloudflare",
    "https://www.gstatic.com/generate_204" to "Gstatic",
    "https://www.google.com/generate_204" to "Google",
    "https://www.youtube.com/generate_204" to "YouTube",
    "https://connect.rom.miui.com/generate_204" to "MIUI (CN)",
    "https://connectivitycheck.platform.hicloud.com/generate_204" to "HiCloud (CN)",
)

@Composable
private fun PasswallLogContent(
    log: String,
    modifier: Modifier = Modifier,
    onClear: (() -> Unit)? = null,
    onTopBarActionsChange: ((PasswallTopBarActions?) -> Unit)? = null,
) {
    var query by remember { mutableStateOf("") }
    var invertText by remember { mutableStateOf(false) }
    var reverseSort by remember { mutableStateOf(false) }
    val filtersExpanded = false
    val listState = rememberLazyListState()
    val scope = rememberCoroutineScope()
    val allLines = remember(log) {
        log.lineSequence().filter { it.isNotBlank() }.toList()
    }
    val visibleLines = remember(allLines, query, invertText, reverseSort) {
        val filtered = allLines.filter { line ->
            val match = query.isBlank() || line.contains(query, ignoreCase = true)
            if (invertText) !match else match
        }
        if (reverseSort) filtered.asReversed() else filtered
    }

    LaunchedEffect(log, visibleLines.size) {
        if (visibleLines.isNotEmpty()) {
            listState.scrollToItem(visibleLines.lastIndex)
        }
    }
    val topBarActions: PasswallTopBarActions = {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconButton(
                onClick = {
                    if (visibleLines.isNotEmpty()) {
                        scope.launch { listState.animateScrollToItem(0) }
                    }
                },
                enabled = visibleLines.isNotEmpty(),
            ) {
                Icon(
                    imageVector = TrafficMaterialSymbols.ExpandCircleUp,
                    contentDescription = stringResource(R.string.action_scroll_top),
                )
            }
            IconButton(
                onClick = {
                    if (visibleLines.isNotEmpty()) {
                        scope.launch { listState.animateScrollToItem(visibleLines.lastIndex) }
                    }
                },
                enabled = visibleLines.isNotEmpty(),
            ) {
                Icon(
                    imageVector = TrafficMaterialSymbols.ExpandCircleDown,
                    contentDescription = stringResource(R.string.action_scroll_bottom),
                )
            }
            if (onClear != null) {
                TextButton(
                    onClick = onClear,
                    modifier = Modifier.height(48.dp),
                ) {
                    Text(stringResource(R.string.action_clear))
                }
            }
        }
    }
    LaunchedEffect(visibleLines.size, allLines.size) {
        onTopBarActionsChange?.invoke(topBarActions)
    }
    DisposableEffect(Unit) {
        onDispose { onTopBarActionsChange?.invoke(null) }
    }

    Column(modifier = modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (filtersExpanded) {
            Surface(
                modifier = Modifier.fillMaxWidth(),
                color = nextPlayerOptionContainerColor(),
                contentColor = MaterialTheme.colorScheme.onSurface,
                shape = MaterialTheme.shapes.large,
            ) {
                Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                        LogCheckBox(
                            label = stringResource(R.string.label_not),
                            checked = invertText,
                            onCheckedChange = { invertText = it },
                        )
                        OutlinedTextField(
                            value = query,
                            onValueChange = { query = it },
                            label = { Text(stringResource(R.string.label_including)) },
                            singleLine = true,
                            modifier = Modifier.weight(1f),
                        )
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                        LogCheckBox(
                            label = stringResource(R.string.label_reverse_sort),
                            checked = reverseSort,
                            onCheckedChange = { reverseSort = it },
                        )
                        Spacer(Modifier.weight(1f))
                        TextButton(
                            onClick = {
                                query = ""
                                invertText = false
                                reverseSort = false
                            },
                        ) {
                            Text(stringResource(R.string.action_clear))
                        }
                    }
                }
            }
        }
        if (visibleLines.isEmpty()) {
            Text(stringResource(if (allLines.isEmpty()) R.string.msg_no_data else R.string.msg_no_log_matches), color = MaterialTheme.colorScheme.onSurfaceVariant)
        } else {
            SelectionContainer(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
            ) {
                LazyColumn(
                    state = listState,
                    modifier = Modifier.fillMaxSize(),
                    verticalArrangement = Arrangement.spacedBy(2.dp),
                ) {
                    items(visibleLines) { line ->
                        Text(
                            line,
                            style = MaterialTheme.typography.bodySmall,
                            fontFamily = FontFamily.Monospace,
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun PasswallSubscribeContent(
    sections: List<PasswallConfigSection>,
    nodes: List<PasswallNode>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    onTopBarActionsChange: (PasswallTopBarActions?) -> Unit,
    modifier: Modifier = Modifier,
) {
    var selected by remember { mutableStateOf(PasswallSubscribeTab.Settings) }
    var addOpen by remember { mutableStateOf(false) }
    var deleteConfigTarget by remember { mutableStateOf<PasswallConfigSection?>(null) }
    var deleteNodesTarget by remember { mutableStateOf<PasswallConfigSection?>(null) }
    var deleteAllSubscribeNodes by remember { mutableStateOf(false) }
    val topBarActions: PasswallTopBarActions = {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(2.dp)) {
            PasswallTopBarTextTab(
                text = stringResource(R.string.passwall_subscribe_settings),
                selected = selected == PasswallSubscribeTab.Settings,
                onClick = { selected = PasswallSubscribeTab.Settings },
            )
            PasswallTopBarTextTab(
                text = stringResource(R.string.passwall_subscribe_list),
                selected = selected == PasswallSubscribeTab.List,
                onClick = { selected = PasswallSubscribeTab.List },
            )
        }
    }
    SideEffect {
        onTopBarActionsChange(topBarActions)
    }
    DisposableEffect(Unit) {
        onDispose { onTopBarActionsChange(null) }
    }
    val filtered = when (selected) {
        PasswallSubscribeTab.Settings -> sections.filter { it.type.equals("global_subscribe", ignoreCase = true) }
        PasswallSubscribeTab.List -> sections.filter { it.type.equals("subscribe_list", ignoreCase = true) }
    }
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
                when (selected) {
                    PasswallSubscribeTab.Settings -> {
                        PasswallSubscribeSettingsCard(
                            section = filtered.firstOrNull()
                                ?: PasswallConfigSection("@global_subscribe[0]", "global_subscribe", emptyList()),
                            selectedDevice = selectedDevice,
                            viewModel = viewModel,
                            onManualAll = { selectedDevice?.let { viewModel.updatePasswallSubscribeAll(it.guid, sections) } },
                            onDeleteAllNodes = { deleteAllSubscribeNodes = true },
                        )
                    }
                    PasswallSubscribeTab.List -> {
                        Surface(
                            modifier = Modifier.fillMaxWidth(),
                            color = nextPlayerOptionContainerColor(),
                            contentColor = MaterialTheme.colorScheme.onSurface,
                            shape = MaterialTheme.shapes.large,
                        ) {
                            Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Text(stringResource(R.string.passwall_subscribe_list), fontWeight = FontWeight.SemiBold)
                                Text(
                                    stringResource(R.string.passwall_subscribe_save_apply_tip),
                                    color = MaterialTheme.colorScheme.error,
                                    style = MaterialTheme.typography.bodySmall,
                                )
                                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                    Button(onClick = { addOpen = true }, enabled = selectedDevice != null) {
                                        Text(stringResource(R.string.passwall_action_add))
                                    }
                                    OutlinedButton(
                                        onClick = { selectedDevice?.let { viewModel.updatePasswallSubscribeAll(it.guid, filtered) } },
                                        enabled = selectedDevice != null && filtered.isNotEmpty(),
                                    ) {
                                        Text(stringResource(R.string.passwall_manual_subscribe_all_links))
                                    }
                                }
                            }
                        }
                        if (filtered.isEmpty()) {
                            EmptyCard(stringResource(R.string.no_passwall_config_data))
                        } else {
                            filtered.forEach { section ->
                                PasswallSubscribeCard(
                                    section = section,
                                    nodeCount = nodes.count { node ->
                                        node.group.equals(section.passwallOptionValue("remark"), ignoreCase = true)
                                    },
                                    selectedDevice = selectedDevice,
                                    viewModel = viewModel,
                                    onDeleteConfig = { deleteConfigTarget = section },
                                    onDeleteNodes = { deleteNodesTarget = section },
                                    onUpdate = selectedDevice?.let { device ->
                                        { viewModel.updatePasswallSubscribe(device.guid, section.name, section.passwallOptionValue("url")) }
                                    },
                                )
                            }
                        }
                    }
                }
            }
        }
    }
    if (addOpen) {
        PasswallSubscribeDialog(
            title = stringResource(R.string.dialog_passwall_add_subscribe_title),
            nodes = nodes,
            onDismiss = { addOpen = false },
            onSave = { draft ->
                selectedDevice?.let { viewModel.savePasswallSubscribe(it.guid, draft = draft) }
                addOpen = false
            },
        )
    }
    deleteConfigTarget?.let { section ->
        AlertDialog(
            onDismissRequest = { deleteConfigTarget = null },
            title = { Text(stringResource(R.string.dialog_passwall_delete_subscribe_title)) },
            text = { Text(stringResource(R.string.dialog_passwall_delete_subscribe_body, section.passwallOptionValue("remark", section.name))) },
            confirmButton = {
                Button(
                    onClick = {
                        selectedDevice?.let { viewModel.deletePasswallSubscribe(it.guid, section.name) }
                        deleteConfigTarget = null
                    },
                ) {
                    Text(stringResource(R.string.passwall_action_delete))
                }
            },
            dismissButton = { TextButton(onClick = { deleteConfigTarget = null }) { Text(stringResource(R.string.passwall_action_cancel)) } },
        )
    }
    deleteNodesTarget?.let { section ->
        val remark = section.passwallOptionValue("remark", section.name)
        AlertDialog(
            onDismissRequest = { deleteNodesTarget = null },
            title = { Text(stringResource(R.string.dialog_passwall_delete_subscribe_nodes_title)) },
            text = { Text(stringResource(R.string.dialog_passwall_delete_subscribe_nodes_body, remark)) },
            confirmButton = {
                Button(
                    onClick = {
                        selectedDevice?.let { viewModel.deletePasswallSubscribeNodes(it.guid, remark) }
                        deleteNodesTarget = null
                    },
                ) {
                    Text(stringResource(R.string.passwall_action_delete))
                }
            },
            dismissButton = { TextButton(onClick = { deleteNodesTarget = null }) { Text(stringResource(R.string.passwall_action_cancel)) } },
        )
    }
    if (deleteAllSubscribeNodes) {
        AlertDialog(
            onDismissRequest = { deleteAllSubscribeNodes = false },
            title = { Text(stringResource(R.string.dialog_passwall_delete_all_subscribe_nodes_title)) },
            text = { Text(stringResource(R.string.dialog_passwall_delete_all_subscribe_nodes_body)) },
            confirmButton = {
                Button(
                    onClick = {
                        selectedDevice?.let { viewModel.deleteAllPasswallSubscribeNodes(it.guid) }
                        deleteAllSubscribeNodes = false
                    },
                ) {
                    Text(stringResource(R.string.passwall_action_delete))
                }
            },
            dismissButton = { TextButton(onClick = { deleteAllSubscribeNodes = false }) { Text(stringResource(R.string.passwall_action_cancel)) } },
        )
    }
}

@Composable
private fun PasswallTopBarTextTab(
    text: String,
    selected: Boolean,
    onClick: () -> Unit,
) {
    TextButton(
        onClick = onClick,
        modifier = Modifier.height(48.dp),
        contentPadding = PaddingValues(horizontal = 8.dp),
    ) {
        Text(
            text = text,
            color = if (selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant,
            fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Normal,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
    }
}

@Composable
private fun PasswallSubscribeSettingsCard(
    section: PasswallConfigSection,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    onManualAll: () -> Unit,
    onDeleteAllNodes: () -> Unit,
) {
    val sectionName = section.name.ifBlank { "@global_subscribe[0]" }
    val values = section.rows.associate { it.key to it.value }
    val rows = listOf(
        InfoRow(
            label = stringResource(R.string.passwall_filter_keyword_mode),
            value = values["filter_keyword_mode"].orEmpty().ifBlank { "0" },
            key = "filter_keyword_mode",
        ),
        InfoRow(
            label = stringResource(R.string.passwall_filter_discard_list),
            value = values["filter_discard_list"].orEmpty(),
            key = "filter_discard_list",
            isList = true,
        ),
        InfoRow(
            label = stringResource(R.string.passwall_filter_keep_list),
            value = values["filter_keep_list"].orEmpty(),
            key = "filter_keep_list",
            isList = true,
        ),
        InfoRow(
            label = stringResource(R.string.passwall_shadowsocks_node_use_type),
            value = values["ss_type"].orEmpty(),
            key = "ss_type",
        ),
        InfoRow(
            label = stringResource(R.string.passwall_trojan_node_use_type),
            value = values["trojan_type"].orEmpty(),
            key = "trojan_type",
        ),
        InfoRow(
            label = stringResource(R.string.passwall_vmess_node_use_type),
            value = values["vmess_type"].orEmpty(),
            key = "vmess_type",
        ),
        InfoRow(
            label = stringResource(R.string.passwall_vless_node_use_type),
            value = values["vless_type"].orEmpty(),
            key = "vless_type",
        ),
        InfoRow(
            label = stringResource(R.string.passwall_hysteria2_node_use_type),
            value = values["hysteria2_type"].orEmpty(),
            key = "hysteria2_type",
        ),
    )
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(stringResource(R.string.passwall_subscribe_settings), fontWeight = FontWeight.SemiBold)
            rows.forEach { row ->
                val coreOptions = passwallSubscribeCoreTypeOptions(row.key, includeGlobal = false)
                if (row.key == "filter_keyword_mode") {
                    PasswallListOptionRow(
                        title = row.label,
                        value = row.value,
                        options = passwallFilterKeywordModeOptions(includeGlobal = false),
                        selectedDevice = selectedDevice,
                        onSelected = { value ->
                            selectedDevice?.let {
                                viewModel.setPasswallSectionOption(
                                    deviceGuid = it.guid,
                                    sectionName = sectionName,
                                    option = row.key,
                                    value = value,
                                    restart = false,
                                )
                            }
                        },
                    )
                } else if (coreOptions != null) {
                    PasswallListOptionRow(
                        title = row.label,
                        value = row.value,
                        options = coreOptions,
                        selectedDevice = selectedDevice,
                        onSelected = { value ->
                            selectedDevice?.let {
                                viewModel.setPasswallSectionOption(
                                    deviceGuid = it.guid,
                                    sectionName = sectionName,
                                    option = row.key,
                                    value = value,
                                    restart = false,
                                )
                            }
                        },
                    )
                } else if (row.isList) {
                    PasswallDynamicListOptionRow(
                        title = row.label,
                        value = row.value,
                        presets = passwallSubscribeKeywordPresets(row.key),
                        selectedDevice = selectedDevice,
                        onSave = { value ->
                            selectedDevice?.let {
                                viewModel.setPasswallSectionOption(
                                    deviceGuid = it.guid,
                                    sectionName = sectionName,
                                    option = row.key,
                                    value = value,
                                    asList = true,
                                    restart = false,
                                )
                            }
                        },
                    )
                } else {
                    PasswallEditableOptionRow(
                        row = row,
                        selectedDevice = selectedDevice,
                        onSave = { changedRow, value ->
                            selectedDevice?.let {
                                viewModel.setPasswallSectionOption(
                                    deviceGuid = it.guid,
                                    sectionName = sectionName,
                                    option = changedRow.key,
                                    value = value,
                                    asList = changedRow.isList,
                                    restart = false,
                                )
                            }
                        }
                    )
                }
            }
            PasswallButtonOptionRow(
                title = stringResource(R.string.passwall_delete_all_subscribe_nodes),
                buttonText = stringResource(R.string.passwall_delete_all_subscribe_nodes),
                selectedDevice = selectedDevice,
                onClick = onDeleteAllNodes,
            )
            PasswallButtonOptionRow(
                title = stringResource(R.string.passwall_manual_subscribe_all_links),
                buttonText = stringResource(R.string.passwall_manual_subscribe_all_links),
                selectedDevice = selectedDevice,
                onClick = onManualAll,
            )
        }
    }
}

@Composable
private fun PasswallButtonOptionRow(
    title: String,
    buttonText: String,
    selectedDevice: Device?,
    onClick: () -> Unit,
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(
            title,
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier.weight(1f),
        )
        OutlinedButton(onClick = onClick, enabled = selectedDevice != null) {
            Text(buttonText)
        }
    }
}

@Composable
private fun PasswallDynamicListOptionRow(
    title: String,
    value: String,
    presets: List<String>,
    selectedDevice: Device?,
    onSave: (String) -> Unit,
) {
    var items by remember(value) { mutableStateOf(passwallDynamicListValues(value)) }
    var input by remember(value) { mutableStateOf("") }
    var presetExpanded by remember { mutableStateOf(false) }
    fun save(next: List<String>) {
        val normalized = next.map { it.trim() }.filter { it.isNotBlank() }.distinct()
        items = normalized
        onSave(normalized.joinToString("\n"))
    }
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(title, fontWeight = FontWeight.SemiBold)
        if (items.isEmpty()) {
            Text("-", color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
        } else {
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                items.forEach { item ->
                    OutlinedButton(
                        onClick = { save(items - item) },
                        enabled = selectedDevice != null,
                        contentPadding = PaddingValues(horizontal = 10.dp, vertical = 0.dp),
                        modifier = Modifier.height(32.dp),
                    ) {
                        Text(item, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    }
                }
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            OutlinedTextField(
                value = input,
                onValueChange = { input = it },
                label = { Text(stringResource(R.string.passwall_keyword_custom)) },
                singleLine = true,
                modifier = Modifier.weight(1f),
            )
            Spacer(Modifier.width(8.dp))
            Button(
                onClick = {
                    save(items + input)
                    input = ""
                },
                enabled = selectedDevice != null && input.trim().isNotBlank(),
            ) {
                Text(stringResource(R.string.passwall_action_add))
            }
        }
        Box {
            OutlinedButton(onClick = { presetExpanded = true }, enabled = selectedDevice != null) {
                Text(stringResource(R.string.passwall_keyword_presets))
            }
            DropdownMenu(expanded = presetExpanded, onDismissRequest = { presetExpanded = false }) {
                presets.forEach { preset ->
                    DropdownMenuItem(
                        text = { Text(preset) },
                        onClick = {
                            presetExpanded = false
                            save(items + preset)
                        },
                    )
                }
            }
        }
    }
}

private fun passwallDynamicListValues(value: String): List<String> =
    value.split('\n', ',')
        .map { it.trim() }
        .filter { it.isNotBlank() }
        .distinct()

private fun passwallSubscribeKeywordPresets(key: String): List<String> = when (key) {
    "filter_keep_list" -> listOf("香港", "台湾", "日本", "新加坡", "美国", "韩国", "倍率", "低倍率", "0.1x", "0.2x")
    else -> listOf("官网", "剩余流量", "流量", "套餐", "过期", "到期", "失效", "重置", "Expire", "Traffic")
}

@Composable
private fun passwallFilterKeywordModeOptions(includeGlobal: Boolean): List<Pair<String, String>> {
    val options = listOf(
        "0" to stringResource(R.string.passwall_option_close),
        "1" to stringResource(R.string.passwall_option_discard_list),
        "2" to stringResource(R.string.passwall_option_keep_list),
        "3" to stringResource(R.string.passwall_option_discard_keep_first),
        "4" to stringResource(R.string.passwall_option_keep_discard_first),
    )
    return if (includeGlobal) {
        options + ("5" to stringResource(R.string.passwall_option_use_global))
    } else {
        options
    }
}

@Composable
private fun passwallSubscribeCoreTypeOptions(key: String, includeGlobal: Boolean): List<Pair<String, String>>? {
    val options = when (key) {
        "ss_type" -> listOf(
            "shadowsocks-rust" to "shadowsocks-rust",
            "sing-box" to "sing-box",
            "xray" to "xray",
        )
        "trojan_type", "vmess_type", "vless_type" -> listOf(
            "sing-box" to "sing-box",
            "xray" to "xray",
        )
        "hysteria2_type" -> listOf(
            "sing-box" to "sing-box",
            "xray" to "xray",
            "hysteria2" to "hysteria2",
        )
        else -> return null
    }
    val first = if (includeGlobal) {
        listOf("global" to stringResource(R.string.passwall_option_use_global))
    } else {
        listOf("" to stringResource(R.string.passwall_option_auto))
    }
    return first + options
}

@Composable
private fun PasswallSubscribeGlobalActionsCard(
    selectedDevice: Device?,
    onManualAll: () -> Unit,
    onDeleteAllNodes: () -> Unit,
) {
    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(stringResource(R.string.passwall_subscribe_all), fontWeight = FontWeight.SemiBold)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(onClick = onManualAll, enabled = selectedDevice != null) {
                    Text(stringResource(R.string.passwall_manual_subscribe_all_links))
                }
                OutlinedButton(onClick = onDeleteAllNodes, enabled = selectedDevice != null) {
                    Text(stringResource(R.string.passwall_delete_all_subscribe_nodes))
                }
            }
        }
    }
}

@Composable
private fun PasswallSubscribeCard(
    section: PasswallConfigSection,
    nodeCount: Int,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    onUpdate: (() -> Unit)?,
    onDeleteConfig: () -> Unit,
    onDeleteNodes: () -> Unit,
) {
    val remark = section.passwallOptionValue("remark", section.name)
    val traffic = section.passwallOptionValue("rem_traffic")
    val expiredDate = section.passwallOptionValue("expired_date")
    var detailsExpanded by remember(section.name) { mutableStateOf(false) }
    val info = listOf(
        stringResource(R.string.passwall_subscribe_node_count, nodeCount),
        traffic,
        expiredDate,
    ).filter { it.isNotBlank() }.joinToString(" / ")
    val editableRows = passwallSubscribeDetailRows(section)
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text(remark, fontWeight = FontWeight.SemiBold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                    Text(info, color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
                }
                TextButton(onClick = { detailsExpanded = !detailsExpanded }) {
                    Text(stringResource(if (detailsExpanded) R.string.passwall_collapse_detail else R.string.passwall_expand_detail))
                }
                TextButton(onClick = { onUpdate?.invoke() }, enabled = onUpdate != null) {
                    Text(stringResource(R.string.passwall_manual_subscribe))
                }
            }
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedButton(onClick = onDeleteNodes, enabled = selectedDevice != null) {
                    Text(stringResource(R.string.passwall_delete_subscribe_nodes))
                }
                OutlinedButton(onClick = onDeleteConfig, enabled = selectedDevice != null) {
                    Text(stringResource(R.string.passwall_action_delete))
                }
            }
            if (detailsExpanded) {
                Text(stringResource(R.string.passwall_subscribe_detail), fontWeight = FontWeight.SemiBold)
                editableRows.forEach { row ->
                    if (row.key == "filter_keyword_mode") {
                        PasswallListOptionRow(
                            title = row.label,
                            value = row.value,
                            options = passwallFilterKeywordModeOptions(includeGlobal = true),
                            selectedDevice = selectedDevice,
                            onSelected = { value ->
                                selectedDevice?.let {
                                    viewModel.setPasswallSectionOption(
                                        deviceGuid = it.guid,
                                        sectionName = section.name,
                                        option = row.key,
                                        value = value,
                                    )
                                }
                            },
                        )
                    } else if (row.isList) {
                        PasswallDynamicListOptionRow(
                            title = row.label,
                            value = row.value,
                            presets = passwallSubscribeKeywordPresets(row.key),
                            selectedDevice = selectedDevice,
                            onSave = { value ->
                                selectedDevice?.let {
                                    viewModel.setPasswallSectionOption(
                                        deviceGuid = it.guid,
                                        sectionName = section.name,
                                        option = row.key,
                                        value = value,
                                        asList = true,
                                    )
                                }
                            },
                        )
                    } else {
                        PasswallEditableOptionRow(
                            row = row,
                            selectedDevice = selectedDevice,
                            onSave = { changedRow, value ->
                                selectedDevice?.let {
                                    viewModel.setPasswallSectionOption(
                                        deviceGuid = it.guid,
                                        sectionName = section.name,
                                        option = changedRow.key,
                                        value = value,
                                        asList = changedRow.isList,
                                    )
                                }
                            }
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun passwallSubscribeDetailRows(section: PasswallConfigSection): List<InfoRow> =
    listOf(
        InfoRow(stringResource(R.string.label_remark), section.passwallOptionValue("remark"), "remark"),
        InfoRow(stringResource(R.string.passwall_subscribe_url), section.passwallOptionValue("url"), "url"),
        InfoRow(stringResource(R.string.passwall_domain_dns_resolve), section.passwallOptionValue("domain_resolver"), "domain_resolver"),
        InfoRow("DNS", section.passwallOptionValue("domain_resolver_dns"), "domain_resolver_dns"),
        InfoRow("DNS DoH", section.passwallOptionValue("domain_resolver_dns_https"), "domain_resolver_dns_https"),
        InfoRow(stringResource(R.string.passwall_domain_strategy), section.passwallOptionValue("domain_strategy"), "domain_strategy"),
        InfoRow(stringResource(R.string.passwall_allow_insecure), section.passwallOptionValue("allowInsecure", "0"), "allowInsecure"),
        InfoRow(stringResource(R.string.passwall_filter_keyword_mode), section.passwallOptionValue("filter_keyword_mode", "5"), "filter_keyword_mode"),
        InfoRow(stringResource(R.string.passwall_filter_discard_list), section.passwallOptionValue("filter_discard_list"), "filter_discard_list", isList = true),
        InfoRow(stringResource(R.string.passwall_filter_keep_list), section.passwallOptionValue("filter_keep_list"), "filter_keep_list", isList = true),
        InfoRow(stringResource(R.string.passwall_shadowsocks_node_use_type), section.passwallOptionValue("ss_type", "global"), "ss_type"),
        InfoRow(stringResource(R.string.passwall_trojan_node_use_type), section.passwallOptionValue("trojan_type", "global"), "trojan_type"),
        InfoRow(stringResource(R.string.passwall_vmess_node_use_type), section.passwallOptionValue("vmess_type", "global"), "vmess_type"),
        InfoRow(stringResource(R.string.passwall_vless_node_use_type), section.passwallOptionValue("vless_type", "global"), "vless_type"),
        InfoRow(stringResource(R.string.passwall_hysteria2_node_use_type), section.passwallOptionValue("hysteria2_type", "global"), "hysteria2_type"),
        InfoRow(stringResource(R.string.passwall_hysteria_up_mbps), section.passwallOptionValue("hysteria_up_mbps", "100"), "hysteria_up_mbps"),
        InfoRow(stringResource(R.string.passwall_hysteria_down_mbps), section.passwallOptionValue("hysteria_down_mbps", "100"), "hysteria_down_mbps"),
        InfoRow(stringResource(R.string.passwall_update_once_on_boot), section.passwallOptionValue("boot_update", "0"), "boot_update"),
        InfoRow(stringResource(R.string.passwall_auto_update_subscribe), section.passwallOptionValue("auto_update", "0"), "auto_update"),
        InfoRow(stringResource(R.string.passwall_update_mode), section.passwallOptionValue("week_update", "7"), "week_update"),
        InfoRow(stringResource(R.string.passwall_update_time_daily), section.passwallOptionValue("time_update", "0"), "time_update"),
        InfoRow(stringResource(R.string.passwall_update_interval_hour), section.passwallOptionValue("interval_update", "2"), "interval_update"),
        InfoRow(stringResource(R.string.passwall_subscribe_access_method), section.passwallOptionValue("access_mode"), "access_mode"),
        InfoRow("User-Agent", section.passwallOptionValue("user_agent", "passwall"), "user_agent"),
        InfoRow(stringResource(R.string.passwall_chain_proxy), section.passwallOptionValue("chain_proxy"), "chain_proxy"),
        InfoRow(stringResource(R.string.passwall_preproxy_node), section.passwallOptionValue("preproxy_node"), "preproxy_node"),
        InfoRow(stringResource(R.string.passwall_landing_node), section.passwallOptionValue("to_node"), "to_node"),
        InfoRow(stringResource(R.string.passwall_outbound_interface), section.passwallOptionValue("outbound_iface"), "outbound_iface"),
    )

@Composable
private fun PasswallSubscribeDialog(
    title: String,
    nodes: List<PasswallNode>,
    onDismiss: () -> Unit,
    onSave: (PasswallSubscribeDraft) -> Unit,
    initial: PasswallSubscribeDraft = PasswallSubscribeDraft("", ""),
) {
    var remark by remember(initial) { mutableStateOf(initial.remark) }
    var url by remember(initial) { mutableStateOf(initial.url) }
    var domainResolver by remember(initial) { mutableStateOf(initial.domainResolver) }
    var domainResolverDns by remember(initial) { mutableStateOf(initial.domainResolverDns) }
    var domainResolverDnsHttps by remember(initial) { mutableStateOf(initial.domainResolverDnsHttps) }
    var domainStrategy by remember(initial) { mutableStateOf(initial.domainStrategy) }
    var allowInsecure by remember(initial) { mutableStateOf(initial.allowInsecure) }
    var filterKeywordMode by remember(initial) { mutableStateOf(initial.filterKeywordMode.ifBlank { "5" }) }
    var filterDiscardList by remember(initial) { mutableStateOf(initial.filterDiscardList) }
    var filterKeepList by remember(initial) { mutableStateOf(initial.filterKeepList) }
    var ssType by remember(initial) { mutableStateOf(initial.ssType.ifBlank { "global" }) }
    var trojanType by remember(initial) { mutableStateOf(initial.trojanType.ifBlank { "global" }) }
    var vmessType by remember(initial) { mutableStateOf(initial.vmessType.ifBlank { "global" }) }
    var vlessType by remember(initial) { mutableStateOf(initial.vlessType.ifBlank { "global" }) }
    var hysteria2Type by remember(initial) { mutableStateOf(initial.hysteria2Type.ifBlank { "global" }) }
    var hysteriaUpMbps by remember(initial) { mutableStateOf(initial.hysteriaUpMbps.ifBlank { "100" }) }
    var hysteriaDownMbps by remember(initial) { mutableStateOf(initial.hysteriaDownMbps.ifBlank { "100" }) }
    var bootUpdate by remember(initial) { mutableStateOf(initial.bootUpdate) }
    var autoUpdate by remember(initial) { mutableStateOf(initial.autoUpdate) }
    var weekUpdate by remember(initial) { mutableStateOf(initial.weekUpdate.ifBlank { "7" }) }
    var timeUpdate by remember(initial) { mutableStateOf(initial.timeUpdate.ifBlank { "0" }) }
    var intervalUpdate by remember(initial) { mutableStateOf(initial.intervalUpdate.ifBlank { "2" }) }
    var accessMode by remember(initial) { mutableStateOf(initial.accessMode) }
    var userAgent by remember(initial) { mutableStateOf(initial.userAgent.ifBlank { "passwall" }) }
    var chainProxy by remember(initial) { mutableStateOf(initial.chainProxy) }
    var preproxyNode by remember(initial) { mutableStateOf(initial.preproxyNode) }
    var toNode by remember(initial) { mutableStateOf(initial.toNode) }
    var outboundIface by remember(initial) { mutableStateOf(initial.outboundIface) }
    val enabledDevice = Device()
    val canSave = remark.trim().isNotBlank() && url.replace(Regex("\\s+"), "").isNotBlank()

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title) },
        text = {
            Column(
                modifier = Modifier.verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                Text(stringResource(R.string.passwall_subscribe_basic), fontWeight = FontWeight.SemiBold)
                OutlinedTextField(
                    value = remark,
                    onValueChange = { remark = it },
                    label = { Text(stringResource(R.string.label_remark)) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = url,
                    onValueChange = { url = it },
                    label = { Text(stringResource(R.string.passwall_subscribe_url)) },
                    minLines = 4,
                    maxLines = 6,
                    modifier = Modifier.fillMaxWidth(),
                )
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_domain_dns_resolve),
                    value = domainResolver,
                    options = listOf("" to stringResource(R.string.passwall_option_auto), "tcp" to "TCP", "udp" to "UDP", "https" to "DoH"),
                    selectedDevice = enabledDevice,
                    onSelected = { domainResolver = it },
                )
                if (domainResolver == "tcp" || domainResolver == "udp") {
                    OutlinedTextField(
                        value = domainResolverDns,
                        onValueChange = { domainResolverDns = it },
                        label = { Text("DNS") },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                if (domainResolver == "https") {
                    OutlinedTextField(
                        value = domainResolverDnsHttps,
                        onValueChange = { domainResolverDnsHttps = it },
                        label = { Text("DNS") },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_domain_strategy),
                    value = domainStrategy,
                    options = listOf(
                        "" to stringResource(R.string.passwall_option_auto),
                        "UseIPv4v6" to stringResource(R.string.passwall_prefer_ipv4),
                        "UseIPv6v4" to stringResource(R.string.passwall_prefer_ipv6),
                        "UseIPv4" to stringResource(R.string.passwall_ipv4_only),
                        "UseIPv6" to stringResource(R.string.passwall_ipv6_only),
                    ),
                    selectedDevice = enabledDevice,
                    onSelected = { domainStrategy = it },
                )
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_allow_insecure),
                    checked = allowInsecure,
                    selectedDevice = enabledDevice,
                    onCheckedChange = { allowInsecure = it },
                )
                Text(stringResource(R.string.passwall_subscribe_filter), fontWeight = FontWeight.SemiBold)
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_filter_keyword_mode),
                    value = filterKeywordMode,
                    options = listOf(
                        "0" to stringResource(R.string.passwall_option_close),
                        "1" to stringResource(R.string.passwall_option_discard_list),
                        "2" to stringResource(R.string.passwall_option_keep_list),
                        "3" to stringResource(R.string.passwall_option_discard_keep_first),
                        "4" to stringResource(R.string.passwall_option_keep_discard_first),
                        "5" to stringResource(R.string.passwall_option_use_global),
                    ),
                    selectedDevice = enabledDevice,
                    onSelected = { filterKeywordMode = it },
                )
                if (filterKeywordMode in setOf("1", "3", "4")) {
                    OutlinedTextField(
                        value = filterDiscardList,
                        onValueChange = { filterDiscardList = it },
                        label = { Text(stringResource(R.string.passwall_filter_discard_list)) },
                        minLines = 2,
                        maxLines = 4,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                if (filterKeywordMode in setOf("2", "3", "4")) {
                    OutlinedTextField(
                        value = filterKeepList,
                        onValueChange = { filterKeepList = it },
                        label = { Text(stringResource(R.string.passwall_filter_keep_list)) },
                        minLines = 2,
                        maxLines = 4,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                Text(stringResource(R.string.passwall_subscribe_core_type), fontWeight = FontWeight.SemiBold)
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_shadowsocks_node_use_type),
                    value = ssType,
                    options = passwallSubscribeCoreTypeOptions("ss_type", includeGlobal = true).orEmpty(),
                    selectedDevice = enabledDevice,
                    onSelected = { ssType = it },
                )
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_trojan_node_use_type),
                    value = trojanType,
                    options = passwallSubscribeCoreTypeOptions("trojan_type", includeGlobal = true).orEmpty(),
                    selectedDevice = enabledDevice,
                    onSelected = { trojanType = it },
                )
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_vmess_node_use_type),
                    value = vmessType,
                    options = passwallSubscribeCoreTypeOptions("vmess_type", includeGlobal = true).orEmpty(),
                    selectedDevice = enabledDevice,
                    onSelected = { vmessType = it },
                )
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_vless_node_use_type),
                    value = vlessType,
                    options = passwallSubscribeCoreTypeOptions("vless_type", includeGlobal = true).orEmpty(),
                    selectedDevice = enabledDevice,
                    onSelected = { vlessType = it },
                )
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_hysteria2_node_use_type),
                    value = hysteria2Type,
                    options = passwallSubscribeCoreTypeOptions("hysteria2_type", includeGlobal = true).orEmpty(),
                    selectedDevice = enabledDevice,
                    onSelected = { hysteria2Type = it },
                )
                OutlinedTextField(
                    value = hysteriaUpMbps,
                    onValueChange = { hysteriaUpMbps = it.filter { char -> char.isDigit() }.take(5) },
                    label = { Text(stringResource(R.string.passwall_hysteria_up_mbps)) },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    modifier = Modifier.fillMaxWidth(),
                )
                OutlinedTextField(
                    value = hysteriaDownMbps,
                    onValueChange = { hysteriaDownMbps = it.filter { char -> char.isDigit() }.take(5) },
                    label = { Text(stringResource(R.string.passwall_hysteria_down_mbps)) },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    modifier = Modifier.fillMaxWidth(),
                )
                Text(stringResource(R.string.passwall_subscribe_update), fontWeight = FontWeight.SemiBold)
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_update_once_on_boot),
                    checked = bootUpdate,
                    selectedDevice = enabledDevice,
                    onCheckedChange = { bootUpdate = it },
                )
                PasswallSwitchOptionRow(
                    title = stringResource(R.string.passwall_auto_update_subscribe),
                    checked = autoUpdate,
                    selectedDevice = enabledDevice,
                    onCheckedChange = { autoUpdate = it },
                )
                if (autoUpdate) {
                    PasswallListOptionRow(
                        title = stringResource(R.string.passwall_update_mode),
                        value = weekUpdate,
                        options = passwallOptionsForKey("week_update", weekUpdate).orEmpty(),
                        selectedDevice = enabledDevice,
                        onSelected = { weekUpdate = it },
                    )
                    PasswallListOptionRow(
                        title = stringResource(if (weekUpdate == "8") R.string.passwall_update_interval_hour else R.string.passwall_update_time_daily),
                        value = if (weekUpdate == "8") intervalUpdate else timeUpdate,
                        options = passwallOptionsForKey(if (weekUpdate == "8") "interval_update" else "time_update", "").orEmpty(),
                        selectedDevice = enabledDevice,
                        onSelected = {
                            if (weekUpdate == "8") intervalUpdate = it else timeUpdate = it
                        },
                    )
                }
                Text(stringResource(R.string.passwall_subscribe_access), fontWeight = FontWeight.SemiBold)
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_subscribe_access_method),
                    value = accessMode,
                    options = passwallOptionsForKey("access_mode", accessMode).orEmpty(),
                    selectedDevice = enabledDevice,
                    onSelected = { accessMode = it },
                )
                OutlinedTextField(
                    value = userAgent,
                    onValueChange = { userAgent = it },
                    label = { Text("User-Agent") },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                PasswallListOptionRow(
                    title = stringResource(R.string.passwall_chain_proxy),
                    value = chainProxy,
                    options = listOf(
                        "" to stringResource(R.string.passwall_close_not_use),
                        "1" to stringResource(R.string.passwall_preproxy_node),
                        "2" to stringResource(R.string.passwall_landing_node),
                        "3" to stringResource(R.string.passwall_outbound_interface),
                    ),
                    selectedDevice = enabledDevice,
                    onSelected = { chainProxy = it },
                )
                if (chainProxy == "1") {
                    PasswallNodeSelectorRow(
                        title = stringResource(R.string.passwall_preproxy_node),
                        value = preproxyNode,
                        nodes = nodes,
                        includeSameAsTcp = false,
                        selectedDevice = enabledDevice,
                        onSelected = { preproxyNode = it },
                    )
                }
                if (chainProxy == "2") {
                    PasswallNodeSelectorRow(
                        title = stringResource(R.string.passwall_landing_node),
                        value = toNode,
                        nodes = nodes,
                        includeSameAsTcp = false,
                        selectedDevice = enabledDevice,
                        onSelected = { toNode = it },
                    )
                }
                if (chainProxy == "3") {
                    OutlinedTextField(
                        value = outboundIface,
                        onValueChange = { outboundIface = it },
                        label = { Text(stringResource(R.string.passwall_outbound_interface)) },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
            }
        },
        confirmButton = {
            Button(
                enabled = canSave,
                onClick = {
                    onSave(
                        PasswallSubscribeDraft(
                            remark = remark,
                            url = url,
                            domainResolver = domainResolver,
                            domainResolverDns = domainResolverDns,
                            domainResolverDnsHttps = domainResolverDnsHttps,
                            domainStrategy = domainStrategy,
                            allowInsecure = allowInsecure,
                            filterKeywordMode = filterKeywordMode,
                            filterDiscardList = filterDiscardList,
                            filterKeepList = filterKeepList,
                            ssType = ssType,
                            trojanType = trojanType,
                            vmessType = vmessType,
                            vlessType = vlessType,
                            hysteria2Type = hysteria2Type,
                            hysteriaUpMbps = hysteriaUpMbps,
                            hysteriaDownMbps = hysteriaDownMbps,
                            bootUpdate = bootUpdate,
                            autoUpdate = autoUpdate,
                            weekUpdate = weekUpdate,
                            timeUpdate = timeUpdate,
                            intervalUpdate = intervalUpdate,
                            accessMode = accessMode,
                            userAgent = userAgent,
                            chainProxy = chainProxy,
                            preproxyNode = preproxyNode,
                            toNode = toNode,
                            outboundIface = outboundIface,
                        ),
                    )
                },
            ) {
                Text(stringResource(R.string.passwall_action_save))
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) {
                Text(stringResource(R.string.passwall_action_cancel))
            }
        },
    )
}

private fun passwallSubscribeDraft(section: PasswallConfigSection): PasswallSubscribeDraft =
    PasswallSubscribeDraft(
        remark = section.passwallOptionValue("remark"),
        url = section.passwallOptionValue("url"),
        domainResolver = section.passwallOptionValue("domain_resolver"),
        domainResolverDns = section.passwallOptionValue("domain_resolver_dns"),
        domainResolverDnsHttps = section.passwallOptionValue("domain_resolver_dns_https"),
        domainStrategy = section.passwallOptionValue("domain_strategy"),
        allowInsecure = section.passwallOptionValue("allowInsecure").passwallEnabled(),
        filterKeywordMode = section.passwallOptionValue("filter_keyword_mode", "5"),
        filterDiscardList = section.passwallOptionValue("filter_discard_list").replace(", ", "\n"),
        filterKeepList = section.passwallOptionValue("filter_keep_list").replace(", ", "\n"),
        ssType = section.passwallOptionValue("ss_type", "global"),
        trojanType = section.passwallOptionValue("trojan_type", "global"),
        vmessType = section.passwallOptionValue("vmess_type", "global"),
        vlessType = section.passwallOptionValue("vless_type", "global"),
        hysteria2Type = section.passwallOptionValue("hysteria2_type", "global"),
        hysteriaUpMbps = section.passwallOptionValue("hysteria_up_mbps", "100"),
        hysteriaDownMbps = section.passwallOptionValue("hysteria_down_mbps", "100"),
        bootUpdate = section.passwallOptionValue("boot_update").passwallEnabled(),
        autoUpdate = section.passwallOptionValue("auto_update").passwallEnabled(),
        weekUpdate = section.passwallOptionValue("week_update", "7"),
        timeUpdate = section.passwallOptionValue("time_update", "0"),
        intervalUpdate = section.passwallOptionValue("interval_update", "2"),
        accessMode = section.passwallOptionValue("access_mode"),
        userAgent = section.passwallOptionValue("user_agent", "passwall"),
        chainProxy = section.passwallOptionValue("chain_proxy"),
        preproxyNode = section.passwallOptionValue("preproxy_node"),
        toNode = section.passwallOptionValue("to_node"),
        outboundIface = section.passwallOptionValue("outbound_iface"),
    )

@Composable
private fun PasswallAdvancedContent(
    sections: List<PasswallConfigSection>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    val delaySection = sections.firstOrNull { it.type.equals("global_delay", ignoreCase = true) }
        ?: PasswallConfigSection("@global_delay[0]", "global_delay", emptyList())
    val forwardingSection = sections.firstOrNull { it.type.equals("global_forwarding", ignoreCase = true) }
        ?: PasswallConfigSection("@global_forwarding[0]", "global_forwarding", emptyList())
    val xraySection = sections.firstOrNull { it.type.equals("global_xray", ignoreCase = true) }
        ?: PasswallConfigSection("@global_xray[0]", "global_xray", emptyList())
    val singBoxSection = sections.firstOrNull { it.type.equals("global_singbox", ignoreCase = true) }
        ?: PasswallConfigSection("@global_singbox[0]", "global_singbox", emptyList())
    val xrayNoiseSections = sections.filter { it.type.equals("xray_noise_packets", ignoreCase = true) }

    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            PasswallAdvancedSectionCard(
                title = stringResource(R.string.passwall_section_delay),
                section = delaySection,
                rows = passwallAdvancedDelayRows(delaySection),
                selectedDevice = selectedDevice,
                viewModel = viewModel,
            )
        }
        item {
            PasswallAdvancedSectionCard(
                title = stringResource(R.string.passwall_section_forwarding),
                section = forwardingSection,
                rows = passwallAdvancedForwardingRows(forwardingSection),
                selectedDevice = selectedDevice,
                viewModel = viewModel,
            )
        }
        item {
            PasswallAdvancedSectionCard(
                title = stringResource(R.string.passwall_section_xray),
                section = xraySection,
                rows = passwallAdvancedXrayRows(xraySection),
                selectedDevice = selectedDevice,
                viewModel = viewModel,
            )
        }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                if (xrayNoiseSections.isEmpty()) {
                    PasswallAdvancedSectionCard(
                        title = stringResource(R.string.passwall_section_xray_noise),
                        description = stringResource(R.string.passwall_xray_noise_tip),
                        section = PasswallConfigSection("@xray_noise_packets[0]", "xray_noise_packets", emptyList()),
                        rows = emptyList(),
                        selectedDevice = selectedDevice,
                        viewModel = viewModel,
                    )
                } else {
                    xrayNoiseSections.forEach { section ->
                        PasswallAdvancedSectionCard(
                            title = passwallConfigSectionTitle(section),
                            description = stringResource(R.string.passwall_xray_noise_tip),
                            section = section,
                            rows = passwallAdvancedXrayNoiseRows(section),
                            selectedDevice = selectedDevice,
                            viewModel = viewModel,
                        )
                    }
                }
            }
        }
        item {
            PasswallAdvancedSectionCard(
                title = stringResource(R.string.passwall_section_singbox),
                section = singBoxSection,
                rows = passwallAdvancedSingBoxRows(singBoxSection),
                selectedDevice = selectedDevice,
                viewModel = viewModel,
            )
        }
    }
}

@Composable
private fun PasswallAdvancedSectionCard(
    title: String,
    description: String = "",
    section: PasswallConfigSection,
    rows: List<InfoRow>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    val sectionName = section.name.ifBlank { "@${section.type}[0]" }
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(
                title,
                fontWeight = FontWeight.SemiBold,
                style = MaterialTheme.typography.titleMedium,
            )
            if (description.isNotBlank()) {
                Text(
                    description,
                    color = MaterialTheme.colorScheme.error,
                    style = MaterialTheme.typography.bodySmall,
                )
            }
            if (rows.isEmpty()) {
                Text(stringResource(R.string.msg_no_data), color = MaterialTheme.colorScheme.onSurfaceVariant)
            } else {
                rows.forEach { row ->
                    PasswallAdvancedOptionRow(
                        row = row,
                        selectedDevice = selectedDevice,
                        onSave = { changedRow, value ->
                            selectedDevice?.let {
                                viewModel.setPasswallSectionOption(
                                    deviceGuid = it.guid,
                                    sectionName = sectionName,
                                    option = changedRow.key,
                                    value = value,
                                    asList = changedRow.isList,
                                )
                            }
                        },
                    )
                }
            }
        }
    }
}

@Composable
private fun PasswallAdvancedOptionRow(
    row: InfoRow,
    selectedDevice: Device?,
    onSave: (InfoRow, String) -> Unit,
) {
    val presets = passwallAdvancedPresets(row.key)
    val options = passwallOptionsForKey(row.key, row.value)
    when {
        presets != null -> PasswallPresetTextOptionRow(
            title = row.label,
            value = row.value,
            presets = presets,
            selectedDevice = selectedDevice,
            onSave = { onSave(row, it) },
        )
        options != null -> PasswallListOptionRow(
            title = row.label,
            value = row.value,
            options = options,
            selectedDevice = selectedDevice,
            onSelected = { onSave(row, it) },
        )
        row.isPasswallBooleanOption() -> PasswallSwitchOptionRow(
            title = row.label,
            checked = row.value.passwallEnabled(),
            selectedDevice = selectedDevice,
            onCheckedChange = { onSave(row, if (it) "1" else "0") },
        )
        else -> PasswallTextOptionRow(
            title = row.label,
            value = row.value,
            selectedDevice = selectedDevice,
            keyboardNumeric = row.isPasswallNumericOption(),
            allowBlank = true,
            onSave = { onSave(row, it) },
        )
    }
}

@Composable
private fun passwallAdvancedDelayRows(section: PasswallConfigSection): List<InfoRow> = listOf(
    InfoRow(stringResource(R.string.passwall_start_daemon), section.passwallOptionValue("start_daemon", "1"), "start_daemon"),
    InfoRow(stringResource(R.string.passwall_start_delay), section.passwallOptionValue("start_delay", "1"), "start_delay"),
    InfoRow(stringResource(R.string.passwall_stop_auto_mode), section.passwallOptionValue("stop_week_mode"), "stop_week_mode"),
    InfoRow(stringResource(R.string.passwall_stop_time_daily), section.passwallOptionValue("stop_time_mode", "0"), "stop_time_mode"),
    InfoRow(stringResource(R.string.passwall_stop_interval_hour), section.passwallOptionValue("stop_interval_mode", "2"), "stop_interval_mode"),
    InfoRow(stringResource(R.string.passwall_start_auto_mode), section.passwallOptionValue("start_week_mode"), "start_week_mode"),
    InfoRow(stringResource(R.string.passwall_start_time_daily), section.passwallOptionValue("start_time_mode", "0"), "start_time_mode"),
    InfoRow(stringResource(R.string.passwall_start_interval_hour), section.passwallOptionValue("start_interval_mode", "2"), "start_interval_mode"),
    InfoRow(stringResource(R.string.passwall_restart_auto_mode), section.passwallOptionValue("restart_week_mode"), "restart_week_mode"),
    InfoRow(stringResource(R.string.passwall_restart_time_daily), section.passwallOptionValue("restart_time_mode", "0"), "restart_time_mode"),
    InfoRow(stringResource(R.string.passwall_restart_interval_hour), section.passwallOptionValue("restart_interval_mode", "2"), "restart_interval_mode"),
)

@Composable
private fun passwallAdvancedForwardingRows(section: PasswallConfigSection): List<InfoRow> = listOf(
    InfoRow(stringResource(R.string.passwall_tcp_no_redir_ports), section.passwallOptionValue("tcp_no_redir_ports", "disable"), "tcp_no_redir_ports"),
    InfoRow(stringResource(R.string.passwall_udp_no_redir_ports), section.passwallOptionValue("udp_no_redir_ports", "disable"), "udp_no_redir_ports"),
    InfoRow(stringResource(R.string.passwall_tcp_proxy_drop_ports), section.passwallOptionValue("tcp_proxy_drop_ports", "disable"), "tcp_proxy_drop_ports"),
    InfoRow(stringResource(R.string.passwall_udp_proxy_drop_ports), section.passwallOptionValue("udp_proxy_drop_ports", "443"), "udp_proxy_drop_ports"),
    InfoRow(stringResource(R.string.passwall_tcp_redir_ports), section.passwallOptionValue("tcp_redir_ports", "22,25,53,80,143,443,465,587,853,873,993,995,5222,8080,8443,9418"), "tcp_redir_ports"),
    InfoRow(stringResource(R.string.passwall_udp_redir_ports), section.passwallOptionValue("udp_redir_ports", "1:65535"), "udp_redir_ports"),
    InfoRow(stringResource(R.string.passwall_prefer_firewall_tools), section.passwallOptionValue("prefer_nft", "1"), "prefer_nft"),
    InfoRow(stringResource(R.string.passwall_tcp_proxy_way), section.passwallOptionValue("tcp_proxy_way", "redirect"), "tcp_proxy_way"),
    InfoRow("IPv6 TProxy", section.passwallOptionValue("ipv6_tproxy", "0"), "ipv6_tproxy"),
    InfoRow(stringResource(R.string.passwall_accept_icmp), section.passwallOptionValue("accept_icmp", "0"), "accept_icmp"),
    InfoRow(stringResource(R.string.passwall_accept_icmpv6), section.passwallOptionValue("accept_icmpv6", "0"), "accept_icmpv6"),
)

@Composable
private fun passwallAdvancedXrayRows(section: PasswallConfigSection): List<InfoRow> = listOf(
    InfoRow(stringResource(R.string.passwall_fragment), section.passwallOptionValue("fragment", "0"), "fragment"),
    InfoRow(stringResource(R.string.passwall_fragment_packets), section.passwallOptionValue("fragment_packets", "tlshello"), "fragment_packets"),
    InfoRow(stringResource(R.string.passwall_fragment_length), section.passwallOptionValue("fragment_length", "100-200"), "fragment_length"),
    InfoRow(stringResource(R.string.passwall_fragment_delay), section.passwallOptionValue("fragment_delay", "10-20"), "fragment_delay"),
    InfoRow(stringResource(R.string.passwall_fragment_max_split), section.passwallOptionValue("fragment_maxSplit", "100-200"), "fragment_maxSplit"),
    InfoRow(stringResource(R.string.passwall_noise), section.passwallOptionValue("noise", "0"), "noise"),
    InfoRow(stringResource(R.string.passwall_sniffing_override_dest), section.passwallOptionValue("sniffing_override_dest", "0"), "sniffing_override_dest"),
    InfoRow(stringResource(R.string.passwall_excluded_domains), section.passwallOptionValue("excluded_domains"), "excluded_domains", isList = true),
    InfoRow(stringResource(R.string.passwall_buffer_size), section.passwallOptionValue("buffer_size"), "buffer_size"),
)

@Composable
private fun passwallAdvancedXrayNoiseRows(section: PasswallConfigSection): List<InfoRow> = listOf(
    InfoRow(stringResource(R.string.status_enabled), section.passwallOptionValue("enabled", "1"), "enabled"),
    InfoRow(stringResource(R.string.label_node_type), section.passwallOptionValue("type", "rand"), "type"),
    InfoRow(stringResource(R.string.passwall_noise_packet), section.passwallOptionValue("packet"), "packet"),
    InfoRow(stringResource(R.string.passwall_delay_ms), section.passwallOptionValue("delay"), "delay"),
)

@Composable
private fun passwallAdvancedSingBoxRows(section: PasswallConfigSection): List<InfoRow> = listOf(
    InfoRow(stringResource(R.string.passwall_tls_record_fragment), section.passwallOptionValue("record_fragment", "0"), "record_fragment"),
    InfoRow(stringResource(R.string.passwall_tls_tcp_fragment), section.passwallOptionValue("fragment", "0"), "fragment"),
)

@Composable
private fun passwallAdvancedPresets(key: String): List<Pair<String, String>>? = when (key) {
    "tcp_no_redir_ports", "udp_no_redir_ports", "tcp_proxy_drop_ports" -> listOf(
        "disable" to stringResource(R.string.passwall_no_patterns),
        "1:65535" to stringResource(R.string.passwall_all_ports),
    )
    "udp_proxy_drop_ports" -> listOf(
        "disable" to stringResource(R.string.passwall_no_patterns),
        "443" to "QUIC",
    )
    "tcp_redir_ports" -> listOf(
        "1:65535" to stringResource(R.string.passwall_all_ports),
        "22,25,53,80,143,443,465,587,853,873,993,995,5222,8080,8443,9418" to stringResource(R.string.passwall_common_use),
        "80,443" to stringResource(R.string.passwall_only_web),
    )
    "udp_redir_ports" -> listOf(
        "1:65535" to stringResource(R.string.passwall_all_ports),
        "53" to "DNS",
    )
    else -> null
}

@Composable
private fun PasswallAppUpdateContent(
    sections: List<PasswallConfigSection>,
    components: List<PasswallComponent>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    onTopBarActionsChange: (PasswallTopBarActions?) -> Unit,
    modifier: Modifier = Modifier,
) {
    var selected by remember { mutableStateOf(PasswallAppUpdateTab.Version) }
    val topBarActions: PasswallTopBarActions = {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(2.dp)) {
            PasswallTopBarTextTab(
                text = PasswallAppUpdateTab.Version.title,
                selected = selected == PasswallAppUpdateTab.Version,
                onClick = { selected = PasswallAppUpdateTab.Version },
            )
            PasswallTopBarTextTab(
                text = PasswallAppUpdateTab.Path.title,
                selected = selected == PasswallAppUpdateTab.Path,
                onClick = { selected = PasswallAppUpdateTab.Path },
            )
        }
    }
    SideEffect {
        onTopBarActionsChange(topBarActions)
    }
    DisposableEffect(Unit) {
        onDispose { onTopBarActionsChange(null) }
    }
    when (selected) {
        PasswallAppUpdateTab.Version -> {
            LazyColumn(
                modifier = modifier.fillMaxWidth(),
                contentPadding = PaddingValues(vertical = 2.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                if (components.isEmpty()) {
                    item { EmptyCard(stringResource(R.string.msg_no_data)) }
                } else {
                    items(components, key = { it.key }) { component ->
                        PasswallComponentCard(component, selectedDevice, viewModel)
                    }
                }
            }
        }
        PasswallAppUpdateTab.Path -> {
            LazyColumn(
                modifier = modifier.fillMaxWidth(),
                contentPadding = PaddingValues(vertical = 2.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                item {
                    PasswallAppPathContent(sections, selectedDevice, viewModel)
                }
            }
        }
    }
}

@Composable
private fun PasswallAppPathContent(
    sections: List<PasswallConfigSection>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
) {
    val section = sections.firstOrNull { it.type.equals("global_app", ignoreCase = true) }
    if (section == null || section.rows.isEmpty()) {
        EmptyCard(stringResource(R.string.no_passwall_config_data))
        return
    }
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            section.rows.forEach { row ->
                PasswallEditableOptionRow(
                    row = row,
                    selectedDevice = selectedDevice,
                    onSave = { changedRow, value ->
                        selectedDevice?.let {
                            viewModel.setPasswallSectionOption(
                                deviceGuid = it.guid,
                                sectionName = section.name.ifBlank { "@global_app[0]" },
                                option = changedRow.key,
                                value = value,
                            )
                        }
                    },
                )
            }
        }
    }
}

@Composable
private fun PasswallRulesContent(
    configSections: List<PasswallConfigSection>,
    ruleLists: List<PasswallRuleList>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    onTopBarActionsChange: (PasswallTopBarActions?) -> Unit,
    modifier: Modifier = Modifier,
) {
    var selected by remember { mutableStateOf(PasswallRulesPageTab.Manage) }
    val topBarActions: PasswallTopBarActions = {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(2.dp)) {
            PasswallTopBarTextTab(
                text = PasswallRulesPageTab.Manage.title,
                selected = selected == PasswallRulesPageTab.Manage,
                onClick = { selected = PasswallRulesPageTab.Manage },
            )
            PasswallTopBarTextTab(
                text = PasswallRulesPageTab.List.title,
                selected = selected == PasswallRulesPageTab.List,
                onClick = { selected = PasswallRulesPageTab.List },
            )
        }
    }
    SideEffect {
        onTopBarActionsChange(topBarActions)
    }
    DisposableEffect(Unit) {
        onDispose { onTopBarActionsChange(null) }
    }
    Column(modifier = modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        when (selected) {
            PasswallRulesPageTab.Manage -> PasswallRuleManageContent(
                sections = passwallSectionsForTab(configSections, PasswallTab.RuleManage),
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                modifier = Modifier.weight(1f),
            )
            PasswallRulesPageTab.List -> PasswallRuleListContent(
                sections = passwallSectionsForTab(configSections, PasswallTab.RuleList),
                ruleLists = ruleLists,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                modifier = Modifier.weight(1f),
            )
        }
    }
}

@Composable
private fun PasswallRuleManageContent(
    sections: List<PasswallConfigSection>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    val globalRules = sections.filter { it.type.equals("global_rules", ignoreCase = true) }
    val shuntRules = sections.filter { it.type.equals("shunt_rules", ignoreCase = true) }
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            PasswallRuleUpdateOptionsCard(
                onUpdate = { target -> selectedDevice?.let { viewModel.updatePasswallRule(it.guid, target) } },
                enabled = selectedDevice != null,
            )
        }
        if (globalRules.isEmpty() && shuntRules.isEmpty()) {
            item { EmptyCard(stringResource(R.string.msg_no_data)) }
        } else {
            items(globalRules, key = { "${it.type}:${it.name}" }) { section ->
                PasswallEditableSectionCard(
                    section = section,
                    selectedDevice = selectedDevice,
                    viewModel = viewModel,
                )
            }
            items(shuntRules, key = { "${it.type}:${it.name}" }) { section ->
                PasswallEditableSectionCard(
                    section = section,
                    selectedDevice = selectedDevice,
                    viewModel = viewModel,
                )
            }
        }
    }
}

@Composable
private fun PasswallAccessContent(
    sections: List<PasswallConfigSection>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    var selected by remember { mutableStateOf(PasswallAccessTab.Global) }
    PasswallTabbedSections(
        modifier = modifier,
        tabs = PasswallAccessTab.entries.map { it.title },
        selectedTitle = selected.title,
        onSelected = { title -> selected = PasswallAccessTab.entries.first { it.title == title } },
    ) {
        when (selected) {
            PasswallAccessTab.Global -> {
                val global = sections.firstOrNull { it.type.equals("global", ignoreCase = true) }
                val rows = global?.rows.orEmpty().filter { it.key == "acl_enable" }
                if (rows.isEmpty()) {
                    EmptyCard(stringResource(R.string.msg_no_data))
                } else {
                    PasswallEditableSectionCard(
                        section = (global ?: PasswallConfigSection("@global[0]", "global", rows)).copy(rows = rows),
                        selectedDevice = selectedDevice,
                        viewModel = viewModel,
                        title = "ACLs",
                    )
                }
            }
            PasswallAccessTab.Rules -> PasswallSectionList(sections.filter { it.type.equals("acl_rule", ignoreCase = true) }, selectedDevice, viewModel)
        }
    }
}

@Composable
private fun PasswallServerContent(
    sections: List<PasswallConfigSection>,
    log: String,
    userStatuses: Map<String, Boolean>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    var selected by remember { mutableStateOf(PasswallServerTab.Global) }
    PasswallTabbedSections(
        modifier = modifier,
        tabs = PasswallServerTab.entries.map { it.title },
        selectedTitle = selected.title,
        onSelected = { title -> selected = PasswallServerTab.entries.first { it.title == title } },
    ) {
        when (selected) {
            PasswallServerTab.Global -> PasswallSectionList(
                sections.filter { it.type.equals("global", ignoreCase = true) },
                selectedDevice,
                viewModel,
                configName = "passwall_server",
            )
            PasswallServerTab.Users -> {
                val users = sections.filter { it.type.equals("user", ignoreCase = true) }
                if (users.isEmpty()) {
                    EmptyCard(stringResource(R.string.msg_no_data))
                } else {
                    users.forEach { section ->
                        val statusText = when (userStatuses[section.name]) {
                            true -> stringResource(R.string.status_running)
                            false -> stringResource(R.string.status_not_running)
                            null -> "-"
                        }
                        PasswallEditableSectionCard(
                            section = section,
                            selectedDevice = selectedDevice,
                            viewModel = viewModel,
                            configName = "passwall_server",
                            title = "${passwallConfigSectionTitle(section)}  $statusText",
                        )
                    }
                }
            }
            PasswallServerTab.Logs -> PasswallLogContent(
                log = log,
                modifier = Modifier.fillMaxWidth().height(420.dp),
                onClear = selectedDevice?.let { device -> { viewModel.clearPasswallLog(device.guid, server = true) } },
            )
        }
    }
}

@Composable
private fun PasswallTabbedSections(
    modifier: Modifier = Modifier,
    tabs: List<String>,
    selectedTitle: String,
    onSelected: (String) -> Unit,
    content: @Composable ColumnScope.() -> Unit,
) {
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        item {
            AppTabStrip {
                tabs.forEach { title ->
                    AppTabChip(
                        selected = selectedTitle == title,
                        onClick = { onSelected(title) },
                        label = { Text(title) },
                    )
                }
            }
        }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
                content()
            }
        }
    }
}

@Composable
private fun PasswallSectionList(
    sections: List<PasswallConfigSection>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    configName: String = "passwall",
) {
    if (sections.isEmpty()) {
        EmptyCard(stringResource(R.string.no_passwall_config_data))
    } else {
        sections.forEach { section ->
            PasswallEditableSectionCard(
                section = section,
                selectedDevice = selectedDevice,
                viewModel = viewModel,
                configName = configName,
            )
        }
    }
}

@Composable
private fun PasswallComponentCard(component: PasswallComponent, selectedDevice: Device?, viewModel: MainViewModel) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(horizontal = 12.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text("${component.name} 版本", fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                TextButton(
                    onClick = { viewModel.refreshPasswallComponentVersion(selectedDevice?.guid, component.key) },
                    enabled = selectedDevice != null,
                    modifier = Modifier.height(40.dp),
                    contentPadding = PaddingValues(horizontal = 6.dp),
                ) {
                    Text("读取版本")
                }
                TextButton(
                    onClick = { viewModel.refreshPasswallComponentCheck(selectedDevice?.guid, component.key) },
                    enabled = selectedDevice != null,
                    modifier = Modifier.height(40.dp),
                    contentPadding = PaddingValues(horizontal = 6.dp),
                ) {
                    Text("检查更新")
                }
            }
            Text("路径：${component.path.ifBlank { "-" }}", color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text("当前版本：${component.version.ifBlank { "未读取" }}", color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall, maxLines = 1, overflow = TextOverflow.Ellipsis)
            if (component.status.isNotBlank()) {
                Text(component.status, color = MaterialTheme.colorScheme.primary, style = MaterialTheme.typography.bodySmall, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }
    }
}

@Composable
private fun PasswallRuleUpdateOptionsCard(onUpdate: (String) -> Unit, enabled: Boolean) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("更新选项", fontWeight = FontWeight.SemiBold)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("gfwlist", "chnroute", "chnroute6", "chnlist", "geoip", "geosite").forEach {
                    AssistChip(onClick = { onUpdate(it) }, enabled = enabled, label = { Text(it) })
                }
            }
        }
    }
}

@Composable
private fun PasswallMenuConfigContent(sections: List<PasswallConfigSection>, modifier: Modifier = Modifier) {
    LazyColumn(
        modifier = modifier.fillMaxWidth(),
        contentPadding = PaddingValues(vertical = 2.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        if (sections.isEmpty()) {
            item { EmptyCard(stringResource(R.string.no_passwall_config_data)) }
        }
        items(sections, key = { "${it.type}:${it.name}" }) { section ->
            InfoSectionCard(title = passwallConfigSectionTitle(section), rows = section.rows)
        }
    }
}

@Composable
private fun PasswallRuleListContent(
    sections: List<PasswallConfigSection>,
    ruleLists: List<PasswallRuleList>,
    selectedDevice: Device?,
    viewModel: MainViewModel,
    modifier: Modifier = Modifier,
) {
    var selected by remember { mutableStateOf(PasswallRuleListTab.Direct) }
    PasswallTabbedSections(
        modifier = modifier,
        tabs = PasswallRuleListTab.entries.map { it.title },
        selectedTitle = selected.title,
        onSelected = { title -> selected = PasswallRuleListTab.entries.first { it.title == title } },
    ) {
        val visibleLists = ruleLists.filter { it.group == selected.group }
        if (visibleLists.isEmpty() && sections.isEmpty()) {
            EmptyCard(stringResource(R.string.msg_no_data))
        } else {
            visibleLists.forEach { item ->
                PasswallRuleListCard(item)
            }
            if (selected == PasswallRuleListTab.Direct) {
                sections.forEach { section ->
                    PasswallEditableSectionCard(
                        section = section,
                        selectedDevice = selectedDevice,
                        viewModel = viewModel,
                    )
                }
            }
        }
    }
}

@Composable
private fun PasswallRuleListCard(item: PasswallRuleList) {
    OutlinedCard(modifier = Modifier.fillMaxWidth()) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Text(item.name, fontWeight = FontWeight.SemiBold)
            Text(
                stringResource(R.string.label_line_count, item.content.lineSequence().filter { it.isNotBlank() }.count()),
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall,
            )
            SelectionContainer {
                Text(
                    item.content,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 80,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        }
    }
}

@Composable
private fun passwallConfigSectionTitle(section: PasswallConfigSection): String {
    val title = when (section.type) {
        "global" -> stringResource(R.string.passwall_section_global)
        "socks" -> stringResource(R.string.passwall_section_socks)
        "global_other" -> stringResource(R.string.passwall_section_node_options)
        "global_subscribe" -> stringResource(R.string.passwall_section_subscribe_global)
        "subscribe_list" -> stringResource(R.string.passwall_section_subscribe_item)
        "global_delay" -> stringResource(R.string.passwall_section_delay)
        "global_forwarding" -> stringResource(R.string.passwall_section_forwarding)
        "global_xray" -> stringResource(R.string.passwall_section_xray)
        "xray_noise_packets" -> stringResource(R.string.passwall_section_xray_noise)
        "global_singbox" -> stringResource(R.string.passwall_section_singbox)
        "global_app" -> stringResource(R.string.passwall_section_app_update)
        "global_rules" -> stringResource(R.string.passwall_section_global_rules)
        "shunt_rules" -> stringResource(R.string.passwall_section_shunt_rules)
        "acl_rule" -> stringResource(R.string.passwall_section_acl_rule)
        "user" -> stringResource(R.string.passwall_section_server_user)
        else -> section.type
    }
    return if (section.name == section.type || section.name.startsWith("@")) title else "$title  ${section.name}"
}

private fun PasswallConfigSection.passwallOptionValue(key: String, defaultValue: String = ""): String =
    rows.firstOrNull { it.key == key }?.value.orEmpty().ifBlank { defaultValue }

@Composable
private fun PasswallNodeCard(
    node: PasswallNode,
    columns: Int,
    onClick: () -> Unit,
) {
    val cardHeight = when (columns) {
        1 -> 112.dp
        2 -> 112.dp
        4 -> 72.dp
        else -> 132.dp
    }
    val contentPadding = when (columns) {
        1 -> 8.dp
        2 -> 8.dp
        4 -> 8.dp
        else -> 10.dp
    }
    val showSummaryRows = columns != 4
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .height(cardHeight)
            .clickable(onClick = onClick),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(
            Modifier
                .fillMaxSize()
                .padding(contentPadding),
            verticalArrangement = Arrangement.spacedBy(if (columns == 1) 3.dp else 5.dp),
        ) {
            Row(verticalAlignment = Alignment.Top) {
                Column(Modifier.weight(1f)) {
                    Text(
                        remarkWithLeadingFlag(node.remark),
                        fontWeight = FontWeight.SemiBold,
                        maxLines = if (columns == 4) 2 else 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
                FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    if (node.activeTcp) PasswallActiveBadge("TCP")
                    if (node.activeUdp) PasswallActiveBadge("UDP")
                }
            }
            if (showSummaryRows) {
                PasswallNodeSummaryRow(stringResource(R.string.label_node_type), passwallNodeTypeText(node))
                PasswallNodeSummaryRow(stringResource(R.string.label_subscription_group), passwallNodeGroupText(node))
                PasswallNodeSummaryRow(stringResource(R.string.label_delay), node.testResult.ifBlank { "-" })
            }
        }
    }
}

@Composable
private fun PasswallNodeSummaryRow(label: String, value: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(
            label,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            style = MaterialTheme.typography.bodySmall,
            modifier = Modifier.width(76.dp),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        Text(
            value,
            style = MaterialTheme.typography.bodySmall,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.weight(1f),
        )
    }
}

@Composable
private fun PasswallActiveBadge(text: String) {
    Surface(
        shape = MaterialTheme.shapes.small,
        color = MaterialTheme.colorScheme.secondaryContainer,
        contentColor = MaterialTheme.colorScheme.onSecondaryContainer,
    ) {
        Text(
            text,
            modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp),
            style = MaterialTheme.typography.labelSmall,
            fontWeight = FontWeight.SemiBold,
        )
    }
}

private fun remarkWithLeadingFlag(remark: String): String {
    var index = 0
    while (index < remark.length) {
        val first = Character.codePointAt(remark, index)
        val firstSize = Character.charCount(first)
        val secondIndex = index + firstSize
        if (secondIndex < remark.length && isRegionalIndicator(first)) {
            val second = Character.codePointAt(remark, secondIndex)
            if (isRegionalIndicator(second)) {
                val end = secondIndex + Character.charCount(second)
                val flag = remark.substring(index, end)
                val rest = (remark.substring(0, index) + " " + remark.substring(end))
                    .trim()
                    .replace(Regex("\\s+"), " ")
                return if (rest.isBlank()) flag else "$flag $rest"
            }
        }
        index += firstSize
    }
    return remark
}

private fun isRegionalIndicator(codePoint: Int): Boolean = codePoint in 0x1F1E6..0x1F1FF

@Composable
private fun IdentitiesScreen(state: AppUiState, viewModel: MainViewModel, padding: PaddingValues) {
    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .padding(padding),
        contentPadding = PaddingValues(12.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        if (state.identities.isEmpty()) item { EmptyCard(stringResource(R.string.empty_identities)) }
        items(state.identities, key = { it.guid }) { identity ->
            var edit by remember(identity.guid) { mutableStateOf(false) }
            OutlinedCard {
                Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(identity.name, fontWeight = FontWeight.SemiBold)
                        Text(identity.username, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    TextButton(onClick = { edit = true }) { Text(stringResource(R.string.action_edit)) }
                    TextButton(onClick = { viewModel.deleteIdentity(identity) }) { Text(stringResource(R.string.action_delete)) }
                }
            }
            if (edit) {
                IdentityDialog(
                    identity = identity,
                    onDismiss = { edit = false },
                    onSave = { viewModel.saveIdentity(it); edit = false },
                )
            }
        }
    }
}

@Composable
private fun IdentityListContent(state: AppUiState, viewModel: MainViewModel) {
    if (state.identities.isEmpty()) {
        SettingsEmptyRow(stringResource(R.string.empty_identities))
    }
    state.identities.forEach { identity ->
        var edit by remember(identity.guid) { mutableStateOf(false) }
        SettingsPreferenceRow(
            title = identity.name,
            description = identity.username,
            trailingContent = {
                TextButton(onClick = { edit = true }) { Text(stringResource(R.string.action_edit)) }
                TextButton(onClick = { viewModel.deleteIdentity(identity) }) { Text(stringResource(R.string.action_delete)) }
            },
        )
        if (edit) {
            IdentityDialog(
                identity = identity,
                onDismiss = { edit = false },
                onSave = { viewModel.saveIdentity(it); edit = false },
            )
        }
    }
}

@Composable
private fun SettingsScreen(
    state: AppUiState,
    viewModel: MainViewModel,
    padding: PaddingValues,
    onAddIdentity: () -> Unit,
    onAddDevice: () -> Unit,
) {
    var autoRefreshDialog by remember { mutableStateOf(false) }
    Column(
        Modifier
            .fillMaxSize()
            .padding(padding)
            .background(MaterialTheme.colorScheme.surfaceContainer)
            .padding(horizontal = 16.dp, vertical = 12.dp)
            .verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        SettingsPreferenceRow(
            title = stringResource(R.string.setting_dark_mode),
            description = stringResource(R.string.setting_dark_mode_desc),
            icon = TrafficMaterialSymbols.Brightness6,
            trailingContent = {
                Switch(
                    checked = state.darkTheme,
                    onCheckedChange = { viewModel.setDarkTheme(it) },
                )
            },
        )
        SettingsPreferenceRow(
            title = stringResource(R.string.setting_auto_refresh),
            description = stringResource(R.string.setting_auto_refresh_desc),
            icon = TrafficMaterialSymbols.ModeFan2,
            trailingContent = {
                Switch(
                    checked = state.autoRefresh,
                    onCheckedChange = { viewModel.setAutoRefresh(it) },
                )
            },
        )
        SettingsPreferenceRow(
            title = stringResource(R.string.setting_interval),
            description = "${state.autoRefreshSeconds}s",
            onClick = { autoRefreshDialog = true },
            trailingContent = {
                TextButton(onClick = { autoRefreshDialog = true }) {
                    Text(stringResource(R.string.action_select))
                }
            },
        )
        SettingsPreferenceRow(
            title = stringResource(R.string.nav_devices),
            icon = TrafficMaterialSymbols.Router,
            trailingContent = {
                TextButton(onClick = onAddDevice) { Text(stringResource(R.string.action_add)) }
            },
        )
        DeviceListContent(state, viewModel)
        SettingsPreferenceRow(
            title = stringResource(R.string.nav_identities),
            icon = TrafficMaterialSymbols.ArticlePerson,
            trailingContent = {
                TextButton(onClick = onAddIdentity) { Text(stringResource(R.string.action_add)) }
            },
        )
        IdentityListContent(state, viewModel)
        SettingsPreferenceRow(
            title = stringResource(R.string.setting_version),
            description = BuildConfig.VERSION_NAME,
            icon = TrafficMaterialSymbols.Commit,
        )
    }
    if (autoRefreshDialog) {
        AutoRefreshIntervalDialog(
            seconds = state.autoRefreshSeconds,
            onDismiss = { autoRefreshDialog = false },
            onSave = {
                viewModel.setAutoRefresh(state.autoRefresh, it)
                autoRefreshDialog = false
            },
        )
    }
}

@Composable
private fun SettingsPreferenceRow(
    title: String,
    modifier: Modifier = Modifier,
    description: String? = null,
    icon: ImageVector? = null,
    onClick: (() -> Unit)? = null,
    trailingContent: @Composable (() -> Unit)? = null,
) {
    Surface(
        modifier = modifier
            .fillMaxWidth()
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (icon != null) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    modifier = Modifier.size(24.dp),
                    tint = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                Spacer(Modifier.width(16.dp))
            }
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Text(title, fontWeight = FontWeight.SemiBold)
                if (description != null) {
                    Text(
                        description,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.bodyMedium,
                    )
                }
            }
            if (trailingContent != null) {
                Spacer(Modifier.width(12.dp))
                trailingContent()
            }
        }
    }
}

@Composable
private fun SettingsEmptyRow(text: String) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurfaceVariant,
        shape = MaterialTheme.shapes.large,
    ) {
        Text(text, modifier = Modifier.padding(16.dp))
    }
}

@Composable
private fun DeviceListContent(state: AppUiState, viewModel: MainViewModel) {
    if (state.devices.isEmpty()) {
        SettingsEmptyRow(stringResource(R.string.empty_devices))
    }
    state.devices.forEach { device ->
        var edit by remember(device.guid) { mutableStateOf(false) }
        val description = listOfNotNull(
            device.baseUrl(),
            device.wifiDevices.takeIf { it.isNotEmpty() }?.let {
                stringResource(R.string.label_wifi_interfaces, it.joinToString())
            },
        ).joinToString("\n")
        SettingsPreferenceRow(
            title = device.displayName.ifBlank { stringResource(R.string.nav_devices) },
            description = description,
            trailingContent = {
                TextButton(onClick = { edit = true }) { Text(stringResource(R.string.action_edit)) }
                TextButton(onClick = { viewModel.deleteDevice(device) }) { Text(stringResource(R.string.action_delete)) }
            },
        )
        if (edit) {
            DeviceDialog(
                device = device,
                identities = state.identities,
                onDismiss = { edit = false },
                onSave = { viewModel.saveDevice(it); edit = false },
            )
        }
    }
}

@Composable
private fun AutoRefreshIntervalDialog(
    seconds: Int,
    onDismiss: () -> Unit,
    onSave: (Int) -> Unit,
) {
    var value by remember(seconds) { mutableStateOf(seconds.coerceIn(3, 60).toFloat()) }
    val rounded = value.toInt().coerceIn(3, 60)
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.setting_interval)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Text("${rounded}s", style = MaterialTheme.typography.titleMedium)
                Slider(
                    value = value,
                    onValueChange = { value = it },
                    valueRange = 3f..60f,
                    steps = 56,
                )
            }
        },
        confirmButton = { Button(onClick = { onSave(rounded) }) { Text(stringResource(R.string.action_save)) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun OverviewSectionView(section: OverviewSection, titleIcon: ImageVector? = null) {
    InfoSectionCard(
        title = section.title,
        rows = section.rows,
        titleIcon = titleIcon,
    )
}

@Composable
private fun InfoSectionCard(title: String, rows: List<InfoRow>, titleIcon: ImageVector? = null) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurface,
        shape = MaterialTheme.shapes.large,
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                titleIcon?.let {
                    Icon(
                        imageVector = it,
                        contentDescription = null,
                        modifier = Modifier.size(22.dp),
                    )
                    Spacer(Modifier.width(8.dp))
                }
                Text(title, fontWeight = FontWeight.SemiBold)
            }
            if (title == stringResource(R.string.label_port_status)) {
                PortStatusRows(rows)
            } else {
                rows.forEach { row ->
                    Row(verticalAlignment = Alignment.Top) {
                        TrafficText(
                            text = row.label,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.width(110.dp),
                        )
                        SelectionContainer {
                            TrafficText(row.value, modifier = Modifier.weight(1f))
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun PortStatusRows(rows: List<InfoRow>) {
    rows.forEach { row ->
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.Top,
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Text(
                row.label,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.width(72.dp),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            FlowRow(
                modifier = Modifier.weight(1f),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(4.dp),
            ) {
                row.value.split(" / ")
                    .map { it.trim() }
                    .filter { it.isNotBlank() }
                    .forEach { part ->
                        SelectionContainer {
                            TrafficText(part)
                        }
                    }
            }
        }
    }
}

@Composable
private fun TrafficText(
    text: String,
    modifier: Modifier = Modifier,
    color: androidx.compose.ui.graphics.Color = androidx.compose.ui.graphics.Color.Unspecified,
) {
    val segments = trafficTextSegments(text)
    if (segments.size == 1 && segments.first().first == null) {
        Text(text, modifier = modifier, color = color)
        return
    }
    Row(
        modifier = modifier,
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(3.dp),
    ) {
        segments.forEach { (icon, value) ->
            icon?.let {
                Icon(
                    imageVector = it,
                    contentDescription = null,
                    modifier = Modifier.size(18.dp),
                    tint = color,
                )
            }
            if (value.isNotEmpty()) {
                Text(value, color = color)
            }
        }
    }
}

private fun trafficTextSegments(text: String): List<Pair<ImageVector?, String>> {
    val pattern = Regex("接收|发送|速率|速度|Received|Sent|Rate|Speed", RegexOption.IGNORE_CASE)
    val materialPattern = Regex("\\u63a5\\u6536|\\u53d1\\u9001|\\u901f\\u7387|\\u901f\\u5ea6|Received|Sent|Rate|Speed", RegexOption.IGNORE_CASE)
    val matches = materialPattern.findAll(text).toList()
    if (matches.isEmpty()) return listOf(null to text)
    val result = mutableListOf<Pair<ImageVector?, String>>()
    var index = 0
    matches.forEach { match ->
        if (match.range.first > index) {
            result += null to text.substring(index, match.range.first)
        }
        val token = match.value
        result += trafficIconForToken(token) to trafficVisibleToken(token)
        index = match.range.last + 1
    }
    if (index < text.length) {
        result += null to text.substring(index)
    }
    return result
}

private fun trafficIconForToken(token: String): ImageVector =
    when {
        token.equals("\u63a5\u6536", ignoreCase = true) || token.equals("Received", ignoreCase = true) ->
            TrafficMaterialSymbols.ArrowCircleDown
        token.equals("\u53d1\u9001", ignoreCase = true) || token.equals("Sent", ignoreCase = true) ->
            TrafficMaterialSymbols.ArrowCircleUp
        token.equals("接收", ignoreCase = true) || token.equals("Received", ignoreCase = true) ->
            TrafficMaterialSymbols.ArrowCircleDown
        token.equals("发送", ignoreCase = true) || token.equals("Sent", ignoreCase = true) ->
            TrafficMaterialSymbols.ArrowCircleUp
        else -> TrafficMaterialSymbols.ReadinessScore
    }

private fun trafficVisibleToken(token: String): String =
    if (
        token.equals("\u63a5\u6536", ignoreCase = true) ||
        token.equals("\u53d1\u9001", ignoreCase = true) ||
        token.equals("Received", ignoreCase = true) ||
        token.equals("Sent", ignoreCase = true)
    ) {
        ""
    } else {
        token
    }

private fun networkStatusSectionIcon(title: String): ImageVector? {
    val normalized = title.trim().lowercase()
    return when {
        normalized == "loopback" || normalized == "lo" -> TrafficMaterialSymbols.AllInclusive
        normalized == "wan" || normalized.startsWith("wan ") || normalized.startsWith("wan_") -> PasswallMaterialSymbols.GlobeAsia
        normalized == "lan" || normalized.startsWith("lan ") || normalized.startsWith("lan_") -> PasswallMaterialSymbols.Graph2
        else -> null
    }
}

private fun overviewSectionIcon(type: OverviewType, title: String): ImageVector? {
    val normalized = title.trim().lowercase()
    return when (type) {
        OverviewType.NetworkStatus -> networkStatusSectionIcon(title)
        OverviewType.Routes -> when {
            normalized.startsWith("ipv4") -> MaterialSymbols.Counter4
            normalized.startsWith("ipv6") -> MaterialSymbols.Counter6
            else -> null
        }
        else -> null
    }
}

private fun OverviewType.isLogOverview(): Boolean =
    this == OverviewType.SystemLog || this == OverviewType.KernelLog

@Composable
private fun TagFilterRow(state: AppUiState, viewModel: MainViewModel) {
    val tags = state.devices.mapNotNull { it.tag.ifBlank { null } }.distinct().sorted()
    if (tags.isEmpty()) return
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = MaterialTheme.colorScheme.surfaceContainer,
        contentColor = MaterialTheme.colorScheme.onSurface,
    ) {
        LazyRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            contentPadding = PaddingValues(8.dp),
        ) {
            item {
                AppTabChip(
                    selected = state.selectedTag == null,
                    onClick = { viewModel.selectTag(null) },
                    label = { Text(stringResource(R.string.action_all)) },
                )
            }
            items(tags) { tag ->
                AppTabChip(
                    selected = state.selectedTag == tag,
                    onClick = { viewModel.selectTag(tag) },
                    label = { Text(tag) },
                )
            }
        }
    }
}

@Composable
private fun AppTabStrip(content: @Composable () -> Unit) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = MaterialTheme.colorScheme.surfaceContainer,
        contentColor = MaterialTheme.colorScheme.onSurface,
    ) {
        FlowRow(
            modifier = Modifier.padding(8.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            content()
        }
    }
}

@Composable
private fun AppTabChip(
    selected: Boolean,
    onClick: () -> Unit,
    label: @Composable () -> Unit,
) {
    FilterChip(
        selected = selected,
        onClick = onClick,
        label = label,
        colors = FilterChipDefaults.filterChipColors(
            containerColor = nextPlayerOptionContainerColor(),
            labelColor = MaterialTheme.colorScheme.onSurface,
            selectedContainerColor = nextPlayerSelectedOptionContainerColor(),
            selectedLabelColor = MaterialTheme.colorScheme.primary,
        ),
        border = FilterChipDefaults.filterChipBorder(
            enabled = true,
            selected = selected,
            borderColor = Color.Transparent,
            selectedBorderColor = MaterialTheme.colorScheme.primary,
        ),
    )
}

@Composable
private fun PrimaryOptionGrid(
    modifier: Modifier = Modifier,
    content: androidx.compose.foundation.lazy.grid.LazyGridScope.() -> Unit,
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        color = MaterialTheme.colorScheme.surfaceContainer,
        contentColor = MaterialTheme.colorScheme.onSurface,
    ) {
        LazyVerticalGrid(
            columns = GridCells.Fixed(2),
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(8.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
            content = content,
        )
    }
}

@Composable
private fun IdentityDialog(identity: Identity, onDismiss: () -> Unit, onSave: (Identity) -> Unit) {
    var displayName by remember { mutableStateOf(identity.displayName) }
    var username by remember { mutableStateOf(identity.username) }
    var password by remember { mutableStateOf(identity.password) }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(if (identity.username.isBlank()) R.string.dialog_add_identity else R.string.dialog_edit_identity)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                OutlinedTextField(displayName, { displayName = it }, label = { Text(stringResource(R.string.field_display_name)) }, singleLine = true)
                OutlinedTextField(username, { username = it }, label = { Text(stringResource(R.string.field_username)) }, singleLine = true)
                OutlinedTextField(password, { password = it }, label = { Text(stringResource(R.string.field_password)) }, singleLine = true)
            }
        },
        confirmButton = {
            Button(onClick = { onSave(identity.copy(displayName = displayName, username = username, password = password)) }) {
                Text(stringResource(R.string.action_save))
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun DeviceDialog(device: Device, identities: List<Identity>, onDismiss: () -> Unit, onSave: (Device) -> Unit) {
    var displayName by remember { mutableStateOf(device.displayName) }
    var address by remember { mutableStateOf(device.address) }
    var port by remember { mutableStateOf(device.port) }
    var tag by remember { mutableStateOf(device.tag) }
    var identityGuid by remember { mutableStateOf(device.identityGuid.ifBlank { identities.firstOrNull()?.guid.orEmpty() }) }
    var secure by remember { mutableStateOf(device.useSecureConnection) }
    var ignoreCert by remember { mutableStateOf(device.ignoreBadCertificate) }
    var menuOpen by remember { mutableStateOf(false) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(if (device.address.isBlank()) R.string.dialog_add_device else R.string.dialog_edit_device)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.verticalScroll(rememberScrollState())) {
                if (identities.isEmpty()) Text(stringResource(R.string.create_identity_first), color = MaterialTheme.colorScheme.error)
                OutlinedTextField(displayName, { displayName = it }, label = { Text(stringResource(R.string.field_display_name)) }, singleLine = true)
                OutlinedTextField(address, { address = it }, label = { Text(stringResource(R.string.field_address)) }, singleLine = true)
                OutlinedTextField(port, { port = it }, label = { Text(stringResource(R.string.field_port)) }, singleLine = true)
                OutlinedTextField(tag, { tag = it }, label = { Text(stringResource(R.string.field_tag)) }, singleLine = true)
                OutlinedButton(onClick = { menuOpen = true }, enabled = identities.isNotEmpty()) {
                    Text(identities.firstOrNull { it.guid == identityGuid }?.name ?: stringResource(R.string.select_identity))
                }
                DropdownMenu(expanded = menuOpen, onDismissRequest = { menuOpen = false }) {
                    identities.forEach {
                        DropdownMenuItem(
                            text = { Text(it.name) },
                            onClick = { identityGuid = it.guid; menuOpen = false },
                        )
                    }
                }
                CheckRow(stringResource(R.string.field_use_https), secure) { secure = it }
                CheckRow(stringResource(R.string.field_ignore_bad_cert), ignoreCert) { ignoreCert = it }
            }
        },
        confirmButton = {
            Button(
                enabled = identities.isNotEmpty() && address.isNotBlank(),
                onClick = {
                    onSave(
                        device.copy(
                            displayName = displayName,
                            address = address,
                            port = port,
                            tag = tag,
                            identityGuid = identityGuid,
                            useSecureConnection = secure,
                            ignoreBadCertificate = ignoreCert,
                            pinnedCertificateHash = if (ignoreCert) device.pinnedCertificateHash else null,
                        )
                    )
                },
            ) { Text(stringResource(R.string.action_save)) }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun AddOverviewDialog(state: AppUiState, onDismiss: () -> Unit, onSave: (String, OverviewType) -> Unit) {
    var deviceGuid by remember { mutableStateOf(state.devices.firstOrNull()?.guid.orEmpty()) }
    var type by remember { mutableStateOf(OverviewType.SystemInfo) }
    var deviceMenu by remember { mutableStateOf(false) }
    var typeMenu by remember { mutableStateOf(false) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.dialog_add_overview)) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                if (state.devices.isEmpty()) Text(stringResource(R.string.create_device_first), color = MaterialTheme.colorScheme.error)
                OutlinedButton(onClick = { deviceMenu = true }, enabled = state.devices.isNotEmpty()) {
                    Text(state.devices.firstOrNull { it.guid == deviceGuid }?.name ?: stringResource(R.string.select_device))
                }
                DropdownMenu(expanded = deviceMenu, onDismissRequest = { deviceMenu = false }) {
                    state.devices.forEach { device ->
                        DropdownMenuItem(text = { Text(device.name) }, onClick = { deviceGuid = device.guid; deviceMenu = false })
                    }
                }
                OutlinedButton(onClick = { typeMenu = true }) { Text(overviewTitle(type)) }
                DropdownMenu(expanded = typeMenu, onDismissRequest = { typeMenu = false }) {
                    statusOverviewTypes().forEach { option ->
                        DropdownMenuItem(text = { Text(overviewTitle(option)) }, onClick = { type = option; typeMenu = false })
                    }
                }
            }
        },
        confirmButton = {
            Button(enabled = deviceGuid.isNotBlank(), onClick = { onSave(deviceGuid, type) }) { Text(stringResource(R.string.action_add)) }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) } },
    )
}

@Composable
private fun DetailDialog(title: String, text: String, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title) },
        text = {
            SelectionContainer {
                Text(
                    text,
                    modifier = Modifier
                        .height(420.dp)
                        .verticalScroll(rememberScrollState()),
                )
            }
        },
        confirmButton = { Button(onClick = onDismiss) { Text(stringResource(R.string.action_close)) } },
    )
}

@Composable
private fun OverviewConfigDialog(
    display: OverviewDisplay,
    selected: Set<String>,
    onDismiss: () -> Unit,
    onSave: (Set<String>) -> Unit,
) {
    var current by remember(display.card.guid) {
        mutableStateOf(if (selected.isEmpty()) display.configOptions.toSet() else selected)
    }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.dialog_overview_config, overviewTitle(display.card.type))) },
        text = {
            Column(Modifier.verticalScroll(rememberScrollState())) {
                display.configOptions.forEach { option ->
                    CheckRow(option, option in current) { checked ->
                        current = if (checked) current + option else current - option
                    }
                }
            }
        },
        confirmButton = { Button(onClick = { onSave(current) }) { Text(stringResource(R.string.action_save)) } },
        dismissButton = {
            Row {
                TextButton(onClick = { current = display.configOptions.toSet() }) { Text(stringResource(R.string.action_all)) }
                TextButton(onClick = onDismiss) { Text(stringResource(R.string.action_cancel)) }
            }
        },
    )
}

@Composable
private fun ServicesDialog(state: AppUiState, device: Device, viewModel: MainViewModel) {
    var query by remember(device.guid) { mutableStateOf("") }
    val visibleServices = state.services.filter { service ->
        query.isBlank() || service.name.contains(query, ignoreCase = true)
    }
    AlertDialog(
        onDismissRequest = viewModel::closeServices,
        title = { Text(stringResource(R.string.action_services)) },
        text = {
            Column(
                Modifier
                    .height(520.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                if (state.services.isNotEmpty()) {
                    OutlinedTextField(
                        value = query,
                        onValueChange = { query = it },
                        label = { Text(stringResource(R.string.field_search_service)) },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
                if (visibleServices.isEmpty()) Text(stringResource(R.string.no_startup_service_data))
                visibleServices.forEach { service ->
                    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f)) {
                                Text("${service.index}  ${service.name}", fontWeight = FontWeight.SemiBold)
                                Text(if (service.enabled) stringResource(R.string.status_enabled) else stringResource(R.string.status_disabled), color = MaterialTheme.colorScheme.onSurfaceVariant)
                            }
                            TextButton(
                                onClick = {
                                    viewModel.setServiceAction(
                                        device,
                                        service.name,
                                        if (service.enabled) "disable" else "enable",
                                    )
                                },
                            ) {
                                Text(if (service.enabled) stringResource(R.string.action_disable) else stringResource(R.string.action_enable))
                            }
                        }
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            AssistChip(onClick = { viewModel.setServiceAction(device, service.name, "start") }, label = { Text(stringResource(R.string.action_start)) })
                            AssistChip(onClick = { viewModel.setServiceAction(device, service.name, "restart") }, label = { Text(stringResource(R.string.action_restart)) })
                            AssistChip(onClick = { viewModel.setServiceAction(device, service.name, "reload") }, label = { Text(stringResource(R.string.action_reload)) })
                            AssistChip(onClick = { viewModel.setServiceAction(device, service.name, "stop") }, label = { Text(stringResource(R.string.action_stop)) })
                        }
                    }
                    HorizontalDivider()
                }
            }
        },
        confirmButton = { Button(onClick = viewModel::closeServices) { Text(stringResource(R.string.action_close)) } },
    )
}

@Composable
private fun InterfacesDialog(state: AppUiState, device: Device, viewModel: MainViewModel) {
    AlertDialog(
        onDismissRequest = viewModel::closeInterfaces,
        title = { Text(stringResource(R.string.action_interfaces)) },
        text = {
            Column(
                Modifier
                    .height(480.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                if (state.interfaces.isEmpty()) Text(stringResource(R.string.no_interface_data))
                state.interfaces.forEach { item ->
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        networkStatusSectionIcon(item.name)?.let { icon ->
                            Icon(
                                imageVector = icon,
                                contentDescription = null,
                                modifier = Modifier.size(24.dp),
                            )
                            Spacer(Modifier.width(10.dp))
                        }
                        Column(Modifier.weight(1f)) {
                            Text(item.name, fontWeight = FontWeight.SemiBold)
                            Text("${if (item.up) stringResource(R.string.status_up) else stringResource(R.string.status_down)}  ${item.device}  ${item.address}  ${item.uptimeSeconds}s")
                        }
                        TextButton(onClick = { viewModel.restartInterface(device, item.name) }) { Text(stringResource(R.string.action_restart)) }
                    }
                    HorizontalDivider()
                }
            }
        },
        confirmButton = { Button(onClick = viewModel::closeInterfaces) { Text(stringResource(R.string.action_close)) } },
    )
}

@Composable
private fun WifiClientsDialog(state: AppUiState, device: Device, viewModel: MainViewModel) {
    AlertDialog(
        onDismissRequest = viewModel::closeWifiClients,
        title = { Text(stringResource(R.string.action_wifi_clients)) },
        text = {
            Column(
                Modifier
                    .height(500.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                if (state.wifiClients.isEmpty()) Text(stringResource(R.string.no_connected_wifi_clients))
                state.wifiClients.forEach { client ->
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text(client.hostname.ifBlank { client.mac }, fontWeight = FontWeight.SemiBold)
                            Text("${client.interfaceName}  ${client.mac}")
                            Text("${client.ipAddress}  ${client.signal} dBm  ${client.connectedSeconds}s", color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        TextButton(onClick = { viewModel.disconnectWifiClient(device, client.interfaceName, client.mac) }) {
                            Text(stringResource(R.string.action_disconnect))
                        }
                    }
                    HorizontalDivider()
                }
            }
        },
        confirmButton = { Button(onClick = viewModel::closeWifiClients) { Text(stringResource(R.string.action_close)) } },
    )
}

@Composable
private fun EmptyCard(text: String) {
    Surface(
        color = nextPlayerOptionContainerColor(),
        contentColor = MaterialTheme.colorScheme.onSurfaceVariant,
        shape = MaterialTheme.shapes.large,
    ) {
        Text(text, modifier = Modifier.padding(18.dp), color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
private fun StatusDot(status: ReplyStatus?) {
    val color = when (status) {
        ReplyStatus.Ok -> MaterialTheme.colorScheme.primary
        null -> MaterialTheme.colorScheme.outline
        else -> MaterialTheme.colorScheme.error
    }
    Surface(shape = MaterialTheme.shapes.small, color = color, modifier = Modifier.size(14.dp), content = {})
}

@Composable
private fun CheckRow(label: String, checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Checkbox(checked = checked, onCheckedChange = onCheckedChange)
        Text(label)
    }
}

private fun statusText(status: ReplyStatus): String = when (status) {
    ReplyStatus.Ok -> "OK"
    ReplyStatus.Forbidden -> "Forbidden"
    ReplyStatus.Timeout -> "Timeout"
    ReplyStatus.NetworkError -> "Network error"
    ReplyStatus.Error -> "Error"
    ReplyStatus.HandshakeError -> "TLS error"
    ReplyStatus.NotFound -> "Not found"
}

@Composable
private fun sectionTitle(section: Section): String = when (section) {
    Section.Overview -> stringResource(R.string.nav_overview)
    Section.System -> stringResource(R.string.nav_system)
    Section.Passwall -> stringResource(R.string.nav_network)
    Section.Settings -> stringResource(R.string.nav_settings)
}

private fun navIcon(section: Section): ImageVector = when (section) {
    Section.Overview -> MaterialSymbols.NestWifiPoint
    Section.System -> PasswallMaterialSymbols.SmartToy
    Section.Passwall -> TrafficMaterialSymbols.Travel
    Section.Settings -> MaterialSymbols.Settings
}

private fun navIconSize(section: Section): androidx.compose.ui.unit.Dp = when (section) {
    Section.Overview,
    Section.System -> 30.dp
    else -> 26.dp
}

@Composable
private fun networkTopPageTitle(page: NetworkTopPage): String = when (page) {
    NetworkTopPage.Interfaces -> stringResource(R.string.nav_interfaces)
    NetworkTopPage.Wireless -> stringResource(R.string.nav_wireless)
    NetworkTopPage.DhcpDns -> stringResource(R.string.nav_dhcp_dns)
    NetworkTopPage.Hostnames -> stringResource(R.string.nav_hostnames)
    NetworkTopPage.StaticRoutes -> stringResource(R.string.nav_static_routes)
    NetworkTopPage.Firewall -> stringResource(R.string.nav_firewall)
    NetworkTopPage.Diagnostics -> stringResource(R.string.nav_diagnostics)
    NetworkTopPage.Passwall -> stringResource(R.string.nav_passwall)
}

@Composable
private fun networkInterfacesPageTitle(page: NetworkInterfacesPage): String = when (page) {
    NetworkInterfacesPage.Interfaces -> stringResource(R.string.nav_interfaces)
    NetworkInterfacesPage.Devices -> stringResource(R.string.nav_devices)
    NetworkInterfacesPage.GlobalOptions -> stringResource(R.string.network_global_options)
}

private fun networkTopPageIcon(page: NetworkTopPage): ImageVector? = when (page) {
    NetworkTopPage.Interfaces -> PasswallMaterialSymbols.Graph2
    NetworkTopPage.Wireless -> PasswallMaterialSymbols.CellTower
    NetworkTopPage.DhcpDns -> PasswallMaterialSymbols.Dns
    NetworkTopPage.Hostnames -> MaterialSymbols.IdCard
    NetworkTopPage.StaticRoutes -> PasswallMaterialSymbols.Route
    NetworkTopPage.Firewall -> PasswallMaterialSymbols.Security
    NetworkTopPage.Diagnostics -> PasswallMaterialSymbols.ContentPasteSearch
    NetworkTopPage.Passwall -> TrafficMaterialSymbols.AirplaneTicket
}

@Composable
private fun systemPageTitle(page: SystemPage): String = when (page) {
    SystemPage.System -> stringResource(R.string.system_page_system)
    SystemPage.Administration -> stringResource(R.string.system_page_administration)
    SystemPage.Software -> stringResource(R.string.system_page_software)
    SystemPage.Startup -> stringResource(R.string.system_page_startup)
    SystemPage.ScheduledTasks -> stringResource(R.string.system_page_scheduled_tasks)
    SystemPage.MountPoints -> stringResource(R.string.system_page_mount_points)
    SystemPage.LedConfiguration -> stringResource(R.string.system_page_leds)
    SystemPage.BackupFlash -> stringResource(R.string.system_page_backup_flash)
    SystemPage.Reboot -> stringResource(R.string.system_page_reboot)
}

private fun systemPageIcon(page: SystemPage): ImageVector? = when (page) {
    SystemPage.System -> PasswallMaterialSymbols.SmartToy
    SystemPage.Administration -> PasswallMaterialSymbols.ManageAccounts
    SystemPage.Software -> PasswallMaterialSymbols.Box
    SystemPage.Startup -> PasswallMaterialSymbols.PersonPlay
    SystemPage.ScheduledTasks -> PasswallMaterialSymbols.AddTask
    SystemPage.MountPoints -> PasswallMaterialSymbols.HardDisk
    SystemPage.LedConfiguration -> PasswallMaterialSymbols.LocalFireDepartment
    SystemPage.BackupFlash -> PasswallMaterialSymbols.Backup
    SystemPage.Reboot -> PasswallMaterialSymbols.Power
}

private fun overviewTypeIcon(type: OverviewType): ImageVector? = when (type) {
    OverviewType.SystemInfo -> PasswallMaterialSymbols.SmartToy
    OverviewType.NetworkStatus -> PasswallMaterialSymbols.SettingsEthernet
    OverviewType.NetworkTraffic -> TrafficMaterialSymbols.ReadinessScore
    OverviewType.WifiStatus -> MaterialSymbols.NestWifiPoint
    OverviewType.DhcpLeases -> PasswallMaterialSymbols.Timer10Alt1
    OverviewType.ActiveConnections -> PasswallMaterialSymbols.Deskphone
    OverviewType.Firewall -> PasswallMaterialSymbols.Security
    OverviewType.Routes -> PasswallMaterialSymbols.Route
    OverviewType.SystemLog -> PasswallMaterialSymbols.Hub
    OverviewType.KernelLog -> PasswallMaterialSymbols.Orbit
    OverviewType.Processes -> PasswallMaterialSymbols.BrowseActivity
    OverviewType.ChannelAnalysis -> PasswallMaterialSymbols.CellTower
    OverviewType.RealtimeLoad -> MaterialSymbols.DeliveryTruckSpeed
}

@Composable
private fun overviewTitle(type: OverviewType): String = when (type) {
    OverviewType.SystemInfo -> stringResource(R.string.overview_system_info)
    OverviewType.NetworkStatus -> stringResource(R.string.overview_network_status)
    OverviewType.NetworkTraffic -> stringResource(R.string.overview_network_traffic)
    OverviewType.WifiStatus -> stringResource(R.string.overview_wifi_status)
    OverviewType.DhcpLeases -> stringResource(R.string.overview_dhcp_leases)
    OverviewType.ActiveConnections -> stringResource(R.string.overview_active_connections)
    OverviewType.Firewall -> stringResource(R.string.overview_firewall)
    OverviewType.Routes -> stringResource(R.string.overview_routes)
    OverviewType.SystemLog -> stringResource(R.string.overview_system_log)
    OverviewType.KernelLog -> stringResource(R.string.overview_kernel_log)
    OverviewType.Processes -> stringResource(R.string.overview_processes)
    OverviewType.ChannelAnalysis -> stringResource(R.string.overview_channel_analysis)
    OverviewType.RealtimeLoad -> stringResource(R.string.overview_realtime_load)
}

@Composable
private fun overviewGroupTitle(type: OverviewType): String = when (type) {
    OverviewType.RealtimeLoad,
    OverviewType.NetworkTraffic,
    OverviewType.WifiStatus,
    OverviewType.ActiveConnections -> stringResource(R.string.status_group_realtime_graphs)
    else -> stringResource(R.string.nav_overview)
}
