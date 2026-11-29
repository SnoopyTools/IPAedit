import SwiftUI

// The app is a thin shell: all of IPAedit lives in Sources/IPAEditKit, which
// SnoopKit also uses for its in-app IPAedit tool.
@main
struct IPAeditApp: App {
    var body: some Scene {
        WindowGroup {
            IPAEditRootView()
        }
    }
}
