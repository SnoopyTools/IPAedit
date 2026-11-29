import SwiftUI
import UniformTypeIdentifiers

enum Route: Hashable {
    case workspace(UUID)
    case folder(URL)
    case file(URL, Viewer)
    case search(UUID)
    case text(title: String, body: String)
}

final class Navigator: ObservableObject {
    @Published var path = NavigationPath()
    func push(_ route: Route) { path.append(route) }
}

enum IPATypes {
    static var importable: [UTType] {
        var types: [UTType] = []
        if let t = UTType("com.apple.itunes.ipa") { types.append(t) }
        if let t = UTType(filenameExtension: "ipa") { types.append(t) }
        if let t = UTType(filenameExtension: "tipa") { types.append(t) }
        types.append(.zip)
        return types
    }
}

/// The screen for each navigation route. Shared by the IPAedit app and the
/// SnoopKit "IPAedit" tool so both push exactly the same views.
struct RouteDestination: View {
    @EnvironmentObject var store: WorkspaceStore
    let route: Route

    var body: some View {
        switch route {
        case .workspace(let id):
            WorkspaceView(workspaceID: id)
        case .folder(let url):
            FileBrowserView(directory: url)
        case .file(let url, let viewer):
            FileViewerHost(url: url, initialViewer: viewer)
        case .search(let id):
            if let ws = store.workspace(id: id) { SearchView(workspace: ws) }
        case .text(let title, let body):
            ReadOnlyTextView(title: title, text: body)
        }
    }
}

extension View {
    /// Busy overlay, error alert and "IPA built" sheet for a workspace store.
    func storeChrome(_ store: WorkspaceStore) -> some View {
        modifier(StoreChrome(store: store))
    }
}

private struct StoreChrome: ViewModifier {
    @ObservedObject var store: WorkspaceStore

    func body(content: Content) -> some View {
        content
            .overlay {
                if let busy = store.busy { BusyOverlay(info: busy) }
            }
            .alert("Something went wrong", isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.errorMessage ?? "")
            }
            .sheet(item: Binding(
                get: { store.lastExport.map(IdentifiableURL.init) },
                set: { if $0 == nil { store.lastExport = nil } })) { item in
                ExportDoneSheet(url: item.url)
            }
    }
}
