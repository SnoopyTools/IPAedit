import SwiftUI

/// IPAedit for the app it's running inside, used by SnoopKit.dylib.
/// Browses and edits the live app bundle and data container, copies the app
/// into a workspace so it can be rebuilt as an IPA, and still opens other IPAs.
public struct IPAEditLiveView: View {
    @StateObject private var store: WorkspaceStore
    @StateObject private var nav = Navigator()
    @State private var importing = false
    private let onClose: (() -> Void)?

    /// - Parameters:
    ///   - storageDirectory: where workspaces and exports are kept. Defaults to
    ///     Library/IPAedit so the host app's Documents folder is left alone.
    ///   - onClose: shows a Close button that calls this when set.
    public init(storageDirectory: URL? = nil, onClose: (() -> Void)? = nil) {
        let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
        IPAEditConfig.baseDirectory = storageDirectory ?? library.appendingPathComponent("IPAedit", isDirectory: true)
        IPAEditConfig.exportLocationHint = "Saved in this app's Library/IPAedit/Exports. Use Share to save it to Files."
        _store = StateObject(wrappedValue: WorkspaceStore())
        self.onClose = onClose
    }

    private var bundleURL: URL { Bundle.main.bundleURL }
    private var homeURL: URL { URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true) }

    public var body: some View {
        NavigationStack(path: $nav.path) {
            List {
                Section {
                    NavigationLink(value: Route.folder(bundleURL)) {
                        Label { row("App bundle", bundleURL.lastPathComponent) } icon: { Image(systemName: "app.badge") }
                    }
                    NavigationLink(value: Route.folder(homeURL)) {
                        Label { row("Data container", "Documents, Library, tmp") } icon: { Image(systemName: "externaldrive") }
                    }
                    Button { store.importAppBundle(at: bundleURL) } label: {
                        Label { row("Copy app to a workspace", "Edit a copy and build it as an IPA") } icon: { Image(systemName: "doc.on.doc") }
                    }
                } header: {
                    Text("This app")
                } footer: {
                    Text("Changes in the app bundle or data container are made to the running app's real files. Relaunch the app to see them. Edits to its binary or frameworks need the app to be re-signed.")
                }

                Section("Workspaces") {
                    ForEach(store.workspaces) { ws in
                        NavigationLink(value: Route.workspace(ws.id)) {
                            HStack(spacing: 12) {
                                WorkspaceIconView(workspace: ws, size: 36)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ws.displayName).font(.headline)
                                    if let b = ws.bundleID { Text(b).font(.caption).foregroundStyle(.secondary) }
                                }
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) { store.delete(ws) } label: { Label("Delete", systemImage: "trash") }
                        }
                    }
                    Button { importing = true } label: { Label("Open IPA…", systemImage: "plus") }
                    NavigationLink(value: Route.folder(WorkspaceStore.exportsDir)) {
                        Label("Exports", systemImage: "tray.full")
                    }
                }
            }
            .navigationTitle("IPAedit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let onClose {
                    ToolbarItem(placement: .cancellationAction) { Button("Close", action: onClose) }
                }
            }
            .navigationDestination(for: Route.self) { route in
                RouteDestination(route: route)
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: IPATypes.importable) { result in
            if case .success(let url) = result { store.importIPA(from: url) }
            if case .failure(let error) = result { store.errorMessage = error.localizedDescription }
        }
        .storeChrome(store)
        .environmentObject(store)
        .environmentObject(nav)
    }

    private func row(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(detail).font(.caption).foregroundStyle(.secondary)
        }
    }
}
