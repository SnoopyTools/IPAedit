import SwiftUI

/// Settings for where IPAedit keeps its files. The standalone app uses the
/// defaults; SnoopKit changes them before showing `IPAEditLiveView` so it
/// doesn't fill the host app's Documents folder.
public enum IPAEditConfig {
    /// Folder that holds `Workspaces/` and `Exports/`.
    public static var baseDirectory: URL =
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]

    /// Shown after an IPA is built, to say where it was saved.
    public static var exportLocationHint =
        "Saved in Files › On My iPhone › IPAedit › Exports."
}

/// The full IPAedit app UI: the list of opened IPAs and everything below it.
public struct IPAEditRootView: View {
    @StateObject private var store = WorkspaceStore()
    @StateObject private var nav = Navigator()

    public init() {}

    public var body: some View {
        HomeView()
            .environmentObject(store)
            .environmentObject(nav)
            .onOpenURL { url in
                let ext = url.pathExtension.lowercased()
                if ["ipa", "tipa", "zip"].contains(ext) {
                    nav.path = NavigationPath()
                    store.importIPA(from: url)
                }
            }
    }
}
