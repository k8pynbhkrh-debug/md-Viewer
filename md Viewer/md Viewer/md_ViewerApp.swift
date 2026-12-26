//
//  md_ViewerApp.swift
//  md Viewer
//
//  Created by Eric Bertrand on 20.08.26.
//

import SwiftUI
import UniformTypeIdentifiers

@main
struct md_ViewerApp: App {
    /// The open documents (tabs). Files handed to us by the OS, "Open…" and
    /// new drafts all land here as tabs; open files are restored on launch.
    @State private var store: OpenDocumentsStore
    /// Folder access grants for relative images — shared by all tabs.
    @State private var imageAccessStore: ImageFolderAccessStore

    /// Drives the "Folder Access" sheet (start screen link, document list,
    /// app menu).
    @State private var showFolderAccess = false

    init() {
        #if DEBUG
        // UI tests: clear persisted state before the stores read it.
        UITestSupport.resetIfRequested()
        #endif
        _ = KeyboardFrameTracker.shared // from the start, see there
        _store = State(initialValue: OpenDocumentsStore())
        _imageAccessStore = State(initialValue: ImageFolderAccessStore())
        #if targetEnvironment(macCatalyst)
        // md Viewer hat eigene Tabs im Fenster. Die macOS-Fenster-Tabs
        // („Vorherigen Tab anzeigen", „Tableiste einblenden", „Alle Fenster
        // zusammenführen" …) doppeln das nur und werden abgeschaltet. AppKit
        // ist unter Catalyst nicht direkt importierbar, daher per KVC auf die
        // Klasseneigenschaft `NSWindow.allowsAutomaticWindowTabbing` — muss
        // vor dem ersten Fenster passieren.
        (NSClassFromString("NSWindow") as? NSObject.Type)?
            .setValue(false, forKey: "allowsAutomaticWindowTabbing")
        #endif
    }

    var body: some Scene {
        WindowGroup {
            DocumentWorkspaceView(
                store: store,
                imageAccessStore: imageAccessStore,
                onManageFolderAccess: { showFolderAccess = true }
            )
            .environment(imageAccessStore)
            // Own anchor view: on the same view as the `.fileImporter` below,
            // SwiftUI presents only one of the two and "Folder Access" never
            // appeared (iOS).
            .background {
                Color.clear
                    .sheet(isPresented: $showFolderAccess) {
                        FolderAccessView().environment(imageAccessStore)
                    }
            }
            .onOpenURL { url in
                // A new tab — or the existing one if that file is already
                // open. Never replaces the document being worked on.
                store.open(url)
            }
            .fileImporter(
                isPresented: $store.isPresentingOpenDialog,
                allowedContentTypes: [markdownUTType, .plainText],
                allowsMultipleSelection: true
            ) { result in
                if case .success(let urls) = result {
                    for url in urls { store.open(url) }
                }
            }
            #if targetEnvironment(macCatalyst)
            // Fenster frei skalierbar machen. Ohne das `.frame` leitet SwiftUI
            // die Maximalgröße aus der „idealen" Größe des Inhalts ab (der
            // GeometryReader im Empty State meldet eine kleine feste Größe) —
            // das Fenster ließ sich dann nur verkleinern und nie über ~924×662
            // hinaus vergrößern. `.windowResizability` und `.defaultSize` dürfen
            // NICHT gesetzt sein: beide reaktivieren unter Mac Catalyst genau
            // diese Deckelung. Die Startgröße bestimmt macOS und merkt sie sich.
            .frame(minWidth: 480, idealWidth: 1080, maxWidth: .infinity,
                   minHeight: 400, idealHeight: 760, maxHeight: .infinity)
            #endif
            #if DEBUG
            // Screenshot-/Smoke-Test-Hook: „-mdviewerDraft <text>" öffnet beim
            // Start direkt einen Entwurf (die Zwischenablage lässt sich im
            // Simulator nicht zuverlässig per Skript in den PasteButton bringen),
            // „-mdviewerFolderAccess" die Ordnerzugriffe. Nur DEBUG.
            .task {
                DebugRemote.start(store: store)
                let args = ProcessInfo.processInfo.arguments
                if let i = args.firstIndex(of: "-mdviewerDraft") {
                    store.newDraft(text: i + 1 < args.count ? args[i + 1] : "")
                }
                if args.contains("-mdviewerFolderAccess") {
                    showFolderAccess = true
                }
                // UI-Test-Fixtures (Ordnerfreigaben, Testdateien), siehe UITestSupport.
                UITestSupport.applyFixtures(store: store, imageAccessStore: imageAccessStore)
            }
            #endif
        }
        .commands {
            // Ersetzt das Standard-„Ablage → Neu": md Viewer hat genau ein
            // Fenster mit Tabs; „Neu" startet einen Entwurf, „Öffnen …" einen
            // Dateidialog — beides als neuer Tab. Auf dem iPad greifen die
            // Kurzbefehle mit Hardware-Tastatur.
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .newItem) {
                Button("New Document") {
                    store.newDraft(text: "")
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("Open…") {
                    store.isPresentingOpenDialog = true
                }
                .keyboardShortcut("o", modifiers: .command)
            }
            // Ersetzt die System-Gruppe „Schließen / Alle schließen / Sichern":
            // ⌘W schließt den aktiven Tab (mit Rückfrage bei ungesicherten
            // Änderungen), nicht das Fenster.
            CommandGroup(replacing: .saveItem) {
                Button("Close Tab") {
                    if let id = store.activeID { store.userClose(id) }
                }
                .keyboardShortcut("w", modifiers: .command)
                .disabled(store.activeID == nil)
            }
            // „Bearbeiten → Suchen": eigene Befehle statt der System-Gruppe,
            // weil die nur greift, wenn schon ein Textfeld den Fokus hat — in
            // der formatierten Ansicht wäre ⌘F sonst tot. Wirkt auf den
            // aktiven Tab; Ersetzen nur im Editor (siehe
            // `DocumentSession.requestFind`).
            CommandGroup(replacing: .textEditing) {
                Button("Find…") { store.active?.requestFind(replace: false) }
                    .keyboardShortcut("f", modifiers: .command)
                    .disabled(!(store.active?.canFind ?? false))
                Button("Find and Replace…") { store.active?.requestFind(replace: true) }
                    .keyboardShortcut("f", modifiers: [.command, .option])
                    .disabled(!(store.active?.isEditing ?? false))
                Button("Find Next") { sendFindAction(#selector(UIResponder.findNext(_:))) }
                    .keyboardShortcut("g", modifiers: .command)
                    .disabled(!(store.active?.canFind ?? false))
                Button("Find Previous") { sendFindAction(#selector(UIResponder.findPrevious(_:))) }
                    .keyboardShortcut("g", modifiers: [.command, .shift])
                    .disabled(!(store.active?.canFind ?? false))
            }
            CommandGroup(after: .windowArrangement) {
                Button("Show Next Tab") { store.activateNeighbor(offset: 1) }
                    .keyboardShortcut(.tab, modifiers: .control)
                    .disabled(store.documents.count < 2)
                Button("Show Previous Tab") { store.activateNeighbor(offset: -1) }
                    .keyboardShortcut(.tab, modifiers: [.control, .shift])
                    .disabled(store.documents.count < 2)
            }
            CommandGroup(after: .appSettings) {
                Button("Folder Access…") {
                    showFolderAccess = true
                }
            }
        }
    }
}

/// ⌘G / ⇧⌘G: an den Ersthelfer (Textansicht bzw. Suchleiste) weiterreichen —
/// der springt zum nächsten/vorigen Treffer des aktuellen Suchbegriffs.
private func sendFindAction(_ action: Selector) {
    UIApplication.shared.sendAction(action, to: nil, from: nil, for: nil)
}
