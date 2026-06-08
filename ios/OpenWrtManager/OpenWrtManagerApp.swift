import SwiftUI

@main
struct OpenWrtManagerApp: App {
    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .preferredColorScheme(viewModel.darkTheme ? .dark : nil)
                .environment(\.locale, Locale(identifier: viewModel.appLanguage))
                .environment(\.appLanguageID, viewModel.appLanguage)
        }
    }
}
