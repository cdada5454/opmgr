import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language

    var body: some View {
        Group {
            if viewModel.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .alert("OpenWrt Manager".appLocalized(language), isPresented: messagePresented) {
            Button("OK".appLocalized(language)) { viewModel.clearMessage() }
        } message: {
            AppText(viewModel.message)
        }
    }

    private var messagePresented: Binding<Bool> {
        Binding(
            get: { !viewModel.message.isEmpty },
            set: { if !$0 { viewModel.clearMessage() } }
        )
    }
}

private struct MainTabView: View {
    @EnvironmentObject private var viewModel: AppViewModel
    @Environment(\.appLanguageID) private var language

    var body: some View {
        TabView(selection: $viewModel.selectedSection) {
            OverviewScreen()
                .tabItem {
                    Label {
                        Text(verbatim: "Status".appLocalized(language))
                    } icon: {
                        Image(systemName: "rectangle.grid.2x2")
                            .environment(\.symbolVariants, .none)
                    }
                }
                .tag(AppSection.overview)

            SystemScreen()
                .tabItem { Label("System".appLocalized(language), systemImage: "server.rack") }
                .tag(AppSection.system)

            ServicesScreen()
                .tabItem { Label("Services".appLocalized(language), systemImage: "wrench.and.screwdriver") }
                .tag(AppSection.services)

            NetworkScreen()
                .tabItem { Label("Network".appLocalized(language), systemImage: "network") }
                .tag(AppSection.network)
        }
        .onAppear {
            normalizeVisibleTabSelection()
        }
        .onChange(of: viewModel.selectedSection) {
            normalizeVisibleTabSelection()
        }
        .task {
            for device in viewModel.visibleDevices {
                viewModel.ensureDeviceCapabilities(device)
            }
        }
        .overlay(alignment: .top) {
            if viewModel.loading {
                ProgressView()
                    .padding(10)
                    .opmgrFloatingSurface()
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: detailPresented) {
            NavigationStack {
                Group {
                    if viewModel.detailTitle.localizedCaseInsensitiveContains("Kernel Log") {
                        LuCILogTextView(entries: Array(LuCILogEntry.entries(from: viewModel.detailText, kind: .kernel).prefix(300)))
                    } else if viewModel.detailTitle.localizedCaseInsensitiveContains("System Log") {
                        LuCILogTextView(entries: Array(LuCILogEntry.entries(from: viewModel.detailText, kind: .system).prefix(300)))
                    } else {
                        PaginatedLogTextView(text: viewModel.detailText)
                    }
                }
                .navigationTitle(viewModel.detailTitle.appLocalized(language))
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done".appLocalized(language)) { viewModel.clearDetail() }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }

    private var detailPresented: Binding<Bool> {
        Binding(
            get: { !viewModel.detailTitle.isEmpty || !viewModel.detailText.isEmpty },
            set: { if !$0 { viewModel.clearDetail() } }
        )
    }

    private func hasLuciCategory(_ category: String) -> Bool {
        guard !viewModel.visibleDevices.isEmpty else { return false }
        return viewModel.visibleDevices.contains { viewModel.hasLuciCategory(category, for: $0) }
    }

    private func normalizeVisibleTabSelection() {
        if viewModel.selectedSection == .vpn {
            viewModel.selectedSection = .overview
        }
    }
}

private struct LoginView: View {
    @Environment(\.appLanguageID) private var language
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer(minLength: 0)

                selectionRows

                statusContent

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 420)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("OpenWrt Manager".appLocalized(language))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Settings".appLocalized(language)) {
                        showingSettings = true
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                NavigationStack {
                    SettingsContent(embedded: false)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done".appLocalized(language)) {
                                    showingSettings = false
                                    viewModel.normalizeLoginSelection()
                                }
                            }
                        }
                }
            }
            .onAppear {
                viewModel.normalizeLoginSelection()
            }
        }
    }

    private var canLogin: Bool {
        !viewModel.loginDeviceGuid.isEmpty
            && !viewModel.loginIdentityGuid.isEmpty
            && !viewModel.loginInProgress
    }

    private var selectionRows: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: "Select Device and Identity".appLocalized(language))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 16)

            VStack(spacing: 10) {
                Menu {
                    if viewModel.devices.isEmpty {
                        Text(verbatim: "No devices configured".appLocalized(language))
                    } else {
                        ForEach(viewModel.devices) { device in
                            Button(device.name) {
                                viewModel.setLoginDevice(device.guid)
                            }
                        }
                    }
                } label: {
                    LoginSelectionButtonLabel(
                        title: "Device",
                        value: selectedDeviceTitle,
                        systemImage: "server.rack"
                    )
                }
                .disabled(viewModel.devices.isEmpty || viewModel.loginInProgress)
                .buttonStyle(.plain)

                Menu {
                    if viewModel.identities.isEmpty {
                        Text(verbatim: "No identities configured".appLocalized(language))
                    } else {
                        ForEach(viewModel.identities) { identity in
                            Button(identity.name) {
                                viewModel.setLoginIdentity(identity.guid)
                            }
                        }
                    }
                } label: {
                    LoginSelectionButtonLabel(
                        title: "Identity",
                        value: selectedIdentityTitle,
                        systemImage: "person.crop.circle.fill"
                    )
                }
                .disabled(viewModel.identities.isEmpty || viewModel.loginInProgress)
                .buttonStyle(.plain)

                Button {
                    viewModel.login()
                } label: {
                    LoginSelectionButtonLabel(
                        title: "Login",
                        value: "Open selected device",
                        systemImage: "arrow.right.circle.fill",
                        accessorySystemImage: "chevron.right",
                        isLoading: viewModel.loginInProgress
                    )
                }
                .buttonStyle(.plain)
                .disabled(!canLogin)
            }
        }
    }

    private var selectedDeviceTitle: String {
        viewModel.selectedLoginDevice?.name ?? "No devices configured"
    }

    private var selectedIdentityTitle: String {
        viewModel.selectedLoginIdentity?.name ?? "No identities configured"
    }

    @ViewBuilder
    private var statusContent: some View {
        VStack(spacing: 10) {
            if viewModel.devices.isEmpty || viewModel.identities.isEmpty {
                Text(verbatim: "Add at least one device and one identity before logging in.".appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button("Open Settings".appLocalized(language)) {
                    showingSettings = true
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            if !viewModel.loginError.isEmpty {
                Text(verbatim: viewModel.loginError.appLocalized(language))
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(minHeight: 56, alignment: .top)
    }
}

private struct LoginSelectionButtonLabel: View {
    @Environment(\.appLanguageID) private var language
    var title: String
    var value: String
    var systemImage: String
    var accessorySystemImage = "chevron.up.chevron.down"
    var isLoading = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.body)
                .foregroundStyle(.blue)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: title.appLocalized(language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(verbatim: value.appLocalized(language))
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }

            Spacer()

            if isLoading {
                ProgressView()
            } else {
                Image(systemName: accessorySystemImage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: 76)
        .contentShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .loginGlassButtonSurface()
    }
}

private extension View {
    @ViewBuilder
    func loginGlassButtonSurface() -> some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        } else {
            self.overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(Color.secondary.opacity(0.22), lineWidth: 1)
            )
        }
    }
}
