# App Store Connect — Texte für "md Viewer"

Stand: 27.09.2026 · Alle Felder unten sind copy-paste-fertig für App Store Connect. Zeichenlimits sind Apples aktuelle Vorgaben (Stand August 2026).

> **Version 1.1 (02.09.2026):** Optionaler Edit-Modus (Datei direkt bearbeiten und
> überspeichern). **Am 04.09.2026 von Apple genehmigt und im Store** (Auto-Release).
> Editor-Bedienung final: **X** verwirft (mit Rückfrage), **Pfeil** (uturn) macht
> einzelne Tipp-Bursts schrittweise rückgängig, **roter Haken** speichert (mit
> Rückfrage).
>
> **Version 1.2: am 04.09.2026 von Apple genehmigt und im Store** (Auto-Release,
> `currentVersionReleaseDate` 2026-09-04). Neues Dokument aus eingefügtem Text +
> „Als .md speichern", `.txt`-Support. In ASC: Beschreibung, Werbetext, Keywords,
> „Neues in dieser Version", Untertitel („lesen, bearbeiten, erstellen"); 9er-
> Screenshot-Satz iPhone 6,9" + iPad 13"; Build 10. Prüf-Video + Übersicht:
> `docs/videos/` (`README.md`).
>
> **Version 1.3 / macOS 1.1 (in Arbeit, 08.09.2026) — Englische Lokalisierung.**
> Die App wird zweisprachig (Deutsch + Englisch, String Catalog, en als Basis;
> siehe `docs/archiv/` bzw. Memory `md-viewer-localization`). Anlass: der US-Store
> hatte keine „English (U.S.)"-Lokalisierung, zeigte im Untertitel-Slot die
> Kategorie („Productivity") statt eines Untertitels (30 indexierte Zeichen
> ungenutzt, am 08.09.2026 im Live-Store bestätigt). Mit 1.3 kommt eine
> vollständige **English (U.S.)**-ASC-Lokalisierung dazu (Untertitel, Keywords,
> Werbetext, Beschreibung). Mac-Polish in derselben Runde: Catalyst-Ersatz für den
> `PasteButton` im Leerzustand. Deutsche Store-Texte bleiben unverändert; nur die
> neue en-US-Lokalisierung + Build-/Versionsnummer ändern sich.
> Englische Felder: Abschnitt **„English (U.S.) — 1.3 / macOS 1.1"** unten.
>
> **08.09.2026 — ASC eingerichtet (per ASC-REST-API, Chrome-Login war nicht möglich).**
> Beide Builds verarbeitet: iOS **1.3 (11)** und macOS **1.1 (16)**, beide „VALID",
> Export-Compliance automatisch (`usesNonExemptEncryption` = false).
> - **en-US App-Name musste geändert werden:** „md Viewer" ist im englischen
>   Store-Namespace von einer fremden Entwickler-ID belegt (Apple prüft ohne
>   Rücksicht auf Groß/Klein + Leerzeichen: „md Viewer" = „MDViewer" = „MD Viewer").
>   Gewählt: **„md Viewer: Markdown"** (nur en-US; deutscher Name bleibt „md Viewer").
>   Untertitel en-US: „Read, edit & create Markdown".
> - **iOS 1.3:** Build 11 verknüpft. de-DE „Neu in Version" gesetzt (war leer),
>   de-DE Werbetext = 1.2-Wert wiederhergestellt (war beim Anlegen nicht mitgekommen),
>   sonst deutsche Felder unangetastet. en-US-Lokalisierung komplett (Beschreibung
>   ohne „ON THE MAC", Keywords, Werbetext, „Neu in Version"). Screenshots: de 9+9
>   (aus 1.2), en 7 iPhone 6,9" + 7 iPad 13". Prüf-Notizen enthalten bereits den
>   1.3-Abschnitt.
> - **macOS 1.1:** Version angelegt, Build 16 verknüpft. de-DE aus 1.0 automatisch
>   übernommen + nur „Neu in Version" ergänzt. en-US-Lokalisierung komplett
>   (Beschreibung **mit** „ON THE MAC"). Screenshots: de 6 (aus 1.0), en 6 Mac
>   (2560×1600), Reihenfolge wie de-Satz (Übersicht zuerst). Prüf-Notizen für
>   macOS 1.1 gesetzt.
> - Die en-US-**Mac**-Beschreibung nutzt „click" statt „tap" im geteilten
>   „CREATE, EDIT, SAVE"-Block („click Paste in the start window", „click Edit in
>   the top right", „click Paste" bei Datenschutz) — analog zur deutschen Mac-Fassung.
>   Die iOS-Fassung bleibt bei „tap".
> - **08.09.2026 10:18 UTC — beide zur Prüfung eingereicht** (per ASC-API,
>   `reviewSubmissions`; Erics Freigabe). iOS 1.3 Submission
>   `c4d41931-a91c-4859-be13-584fcde40f05`, macOS 1.1 Submission
>   `8b151a52-884e-4422-b359-5f08d37a9828`, beide Status **WAITING_FOR_REVIEW**.
>   Auto-Release nach Genehmigung. Getrennte Review-Queues (wie schon 1.2 / 1.0).
>
> **Version 1.4 (in Arbeit, 10.09.2026, iOS-Strang) — Textauswahl im Reader.**
> 1.3 ist seit ~09.09. genehmigt und live (`READY_FOR_SALE`). Ticket T-2026-003:
> in der Leseansicht ist Text jetzt auswählbar und kopierbar, ohne in den
> Bearbeiten-Modus zu wechseln — Toolbar-Button **„Text auswählen"** öffnet den
> Dokumenttext als reinen Text (`SelectableTextView`, read-only `UITextView`,
> volle System-Auswahl), plus **„Alles kopieren"** für das ganze Dokument.
> Build **1.4 (12)** und **1.4 (13)** in TestFlight (13 = Fix, nachdem
> `.textSelection(.enabled)` auf MarkdownUI sich auf iOS als untauglich
> herausstellte). Deutsche + englische Store-Texte: Abschnitt **„Version 1.4"**
> unten. Screenshots 04–07 (Reader-Toolbar geändert) neu für de + en, iPhone +
> iPad. **macOS bleibt bei 1.1** — die Maus-Auswahl-in-der-Vorschau + ⌘A/⌘C für
> den Mac ist Ticket **T-2026-005** und kommt danach als macOS 1.2.
>
> **macOS 1.2 (10.09.2026) — Textauswahl in der Vorschau (Mac). Ticket T-2026-005.**
> Auf dem Mac ist SwiftUIs `.textSelection(.enabled)` auf MarkdownUIs Ausgabe
> unter Catalyst wirkungslos (auf echtem Mac verifiziert) — die gerenderte
> Vorschau ist dort gar nicht auswählbar. Lösung: **zwei umschaltbare Ansichten**.
> Standard = `MarkdownAttributedText` (eine durchgehende, mit der Maus
> selektierbare `NSAttributedString`-`UITextView`: ⌘A wählt alles, ⌘C kopiert,
> ⌘C ohne Auswahl = ganzes Dokument als Klartext; Überschriften/fett/Code/Zitate/
> Listen/Links bleiben, Tabellen → Tab-Zeilen, Bilder aus). Toolbar-Umschalter
> **„Formatierte Ansicht"** (`doc.richtext`) → die volle MarkdownUI-Darstellung
> mit Tabellen-Rahmen, Syntax-Highlighting und Bildern (zum Lesen, unter Catalyst
> nicht auswählbar). iOS/iPad unverändert. Build **macOS 1.2 (18)** (Build 17 war
> eine verworfene Zwischenfassung — nur Attributed-Ansicht, ohne Umschalter).
> Deutsche Store-Texte, Beschreibung/Keywords/Werbetext aus macOS 1.1 übernommen;
> nur **„Neu in dieser Version"** (de + en, Abschnitt unten) ist neu. Mac-
> Screenshots: der 6er-Satz aus 1.0/1.1 bleibt (zeigt die „Formatierte Ansicht",
> unverändert). Prüf-Notizen auf 1.2 aktualisiert (Auswahl-Feature + Testschritte).
> **10.09.2026 — per ASC-API zur Prüfung eingereicht** (Erics Freigabe),
> Submission `383298fe-8440-44f7-8212-7f8bba6779bf`, Status **WAITING_FOR_REVIEW**,
> Auto-Release nach Genehmigung.
>
> **Version 1.5 (in Arbeit, 15.09.2026, iOS-Strang) — Bilder & Mermaid-Diagramme
> in der Vorschau.** Ticket **T-2026-006**: relative Bildpfade (security-scoped
> Bookmark auf den enthaltenden Ordner, sichtbarer Platzhalter mit „Ordner
> wählen"-Button bei fehlendem Zugriff statt stiller Leerstelle) und
> eingebettete `data:`-URI-Bilder (off-main-thread dekodiert, damit große Blobs
> die Darstellung nicht mehr nach dem ersten Bild abbrechen lassen) werden in
> der MarkdownUI-Vorschau jetzt angezeigt. Zusätzlich: `` ```mermaid``` ``-
> Codeblöcke rendern als Diagramm (offline über gebündeltes `mermaid.min.js`
> in einer unsichtbaren `WKWebView`), mit Fehler-Fallback auf den rohen
> Codeblock. Nebenbei ein Bugfix in der Mac-Textvorschau
> (`MarkdownAttributedText.swift`): der Absatzabstand war nur ein visuelles
> Attribut, keine echte Leerzeile im Text, wodurch ⌘C/Copy-All Absätze beim
> Einfügen zusammenlaufen ließ — jetzt eine echte `\n\n`. Commit `b493a46` auf
> `ticket/T-2026-006-…`, 61 Tests grün, auf dem iOS-Simulator gegen alle drei
> Fälle verifiziert. Deutsche + englische Store-Texte: Abschnitt **„Version
> 1.5"** unten. Neuer Screenshot 05 (Mermaid + eingebettetes Bild), Rest ab
> Position 5 um eins nach hinten.
>
> **16.09.2026 — Eric hat den Mac-Fix von Hand getestet** (Debug-Build, Mac
> Catalyst) und dabei einen zweiten, unabhängigen Bug gefunden: Maus-Ziehen
> zum Markieren funktionierte in der Standard-Vorschau **gar nicht** (nicht
> nur ⌘A/⌘C, wie der ursprüngliche Kommentar unterstellte) — `didMoveToWindow()`
> rief `becomeFirstResponder()` zu früh (synchron, vor dem Key-Window-Wechsel)
> auf, der Aufruf verpuffte wirkungslos. Fix: auf den nächsten Runloop-Tick
> verschoben (Commit `64602a5`). Nebenbei ein zweiter Fix: der asynchrone
> Bild-Ladepass in `MarkdownAttributedText` lief auch für bildlose Dokumente
> und setzte `attributedText` unnötig neu (löscht die Mausauswahl) — jetzt per
> Kurz-Check übersprungen. Beide Fixes von Eric live gegengeprüft (Drag +
> ⌘C, korrekt getrennte Absätze). **Daraufhin macOS 1.3 (Build 19) vorbereitet**
> und eingerichtet, Details unten unter **„macOS 1.3"**.
>
> **16.09.2026 10:48/10:49 UTC — beide zur Prüfung eingereicht** (Erics
> Freigabe, per ASC-API `reviewSubmissions`). iOS 1.5 Submission
> `0d055f8e-4c82-4880-8183-95a0b4923eec`, macOS 1.3 Submission
> `32be5cd5-9c28-4b25-992d-37ab68704f4a`, beide Status **WAITING_FOR_REVIEW**,
> Auto-Release nach Genehmigung. Getrennte Review-Queues wie bei allen
> vorigen Versionen.

---

## Nächste Version (iOS 1.6 / macOS 1.5) — Tabs, Suche, Offline-Härtung (T-2026-261, -274, -324, -325, -327)

> **30.09.2026 — per ASC-API eingetragen (Release-Koordination, Erics Auftrag):** iOS **1.6 (15)**
> Version `80974fc7-d037-4ebf-8641-f2af706755a0`, macOS **1.5 (23)** Version
> `5c8083e2-34bf-422a-8a4e-f036d40e2a6e` (Mac-Builds 21/22 waren Test-Builds aus T-2026-274).
> Beschreibung, „Neu in dieser Version", Werbetext (de/en) und Prüf-Notizen gesetzt und per
> Rücklesen verglichen; Prüf-Notizen nennen jetzt auch die NetworkImage-Abhängigkeit von
> swift-markdown-ui (Loader ungenutzt, eigene lokale Image-Provider). Screenshots iOS: 08
> „Sprachen" → „Suche", iPad 04 mit Tab-Leiste. **Mac-Screenshots unverändert** (Bildschirm
> war gesperrt; `screenshots-mac-tabs-find.sh` liegt bereit). Auto-Release nach Genehmigung.
> Release Notes ohne Halbgeviertstrich (Platzhalter „Externes Bild").
> **30.09.2026 — beide zur Prüfung eingereicht** (per `ci/asc-submit.sh`): iOS 1.6 Submission
> `7ed8a3b0-9ff8-4ec7-ac32-a542544e57ee`, macOS 1.5 Submission `a42745f9-26da-481b-9035-469100225b36`,
> beide **WAITING_FOR_REVIEW**.
> Anlass: ChatGPT-Prüfbericht vom 20.09.2026. Bis einschließlich iOS 1.5 lud die App
> `http(s)`-Bilder aus geöffneten Dokumenten per `URLSession` nach. Das widersprach
> „keine Netzwerkzugriffe" in Beschreibung, Review Notes und Datenschutzseite. (macOS
> war nicht betroffen, denn die Catalyst-Sandbox hatte kein `network.client`-Entitlement.
> **Nachtrag 30.09.2026:** Genau deshalb startete dort der Mermaid-WebView nie – Diagramme
> blieben auf dem Mac seit 1.3 leer (Ladekreis). macOS 1.5 bekommt `network.client`, nur
> damit WebKit starten kann; Netzwerkcode gibt es weiterhin keinen, CSP + Navigationssperre
> blocken jeden Abruf. Review-Notiz unten erklärt das.)
> Ab dieser Version: kein Netzwerkcode mehr in der App, externe Bilder zeigen einen
> Platzhalter, und der Mermaid-WebView sperrt jeden Abruf per Content-Security-Policy.
> Privacy Manifest deklariert jetzt `UserDefaults` (CA92.1) für die Ordner-Bookmarks.
>
> **ASC-Checkliste beim Release:**
> 1. Beschreibung de + en: die korrigierten Basistexte unten übernehmen (Zeile „Läuft
>    vollständig offline …" + Absatz DATENSCHUTZ/PRIVACY).
> 2. „Neu in dieser Version" de + en (unten).
> 3. Review Notes: den Absatz ABOUT THE APP durch die Fassung unten ersetzen und die
>    Versionsnotiz anhängen.
> 4. App Privacy: bleibt **„Keine Daten erfasst"**, nur prüfen, nicht ändern.
> 5. Im Release-Archive das Privacy Manifest prüfen (Xcode → Organizer → Archive →
>    rechte Maustaste → „Generate Privacy Report"): Haupt-App muss
>    „User Defaults — CA92.1" zeigen.
> 6. Datenschutzseite `docs/index.html` ist bereits angepasst (geht mit dem Merge live).
> 7. Vor dem Upload `docs/release-checkliste.md` durchgehen.
>
> **Ergänzt durch T-2026-274 (P1-Härtung, 29.09.2026):** „Ordnerzugriffe" (Startbildschirm,
> Mac: App-Menü) listet freigegebene Ordner nur mit Namen und entfernt einzelne oder alle.
> Neben dem Bookmark selbst wird nur noch der Ordnername als Anzeigetext gespeichert,
> kein separater Pfad mehr. Mermaid läuft mit
> `securityLevel: 'strict'`, Navigationssperre, Größenlimits (20.000 Zeichen / 4096 px)
> und Timeout; bei Überschreitung erscheint der Codeblock.

> **Ergänzt 30.09.2026 (Release-Koordination):** Tabs (T-2026-324, Mac-Tab-Leiste im
> Finder-Stil T-2026-327) und Suchen/Ersetzen (T-2026-325) kommen mit in diese Version.
> Die Beschreibung wurde aus den live-Texten (iOS 1.5 / macOS 1.4, per ASC-API gelesen)
> abgeleitet: zwei neue Funktionszeilen (Tabs, Suche), Offline-Zeile präzisiert
> („lädt nichts aus dem Internet, auch keine Bilder"), Datenschutz-Absatz nennt die lokal
> gemerkten Verweise auf offene Dokumente und freigegebene Ordner. macOS de-DE musste dafür
> gekürzt werden (doppelte Standard-App-Zeile und .txt-Satz raus, jetzt 3.994 Zeichen).
> Endfassungen der Beschreibungen: `docs/store-texte-ios16-mac15.json`.

### Neu in dieser Version / Release Notes (de-DE)

```
Tabs, Suche und mehr Privatsphäre

• Mehrere Dokumente gleichzeitig öffnen: auf Mac und iPad als Tabs, auf dem iPhone über die Liste „Geöffnete Dokumente". Offene Dateien sind nach einem Neustart wieder da.
• Suchen im Dokument mit ⌘F oder der Lupe. Beim Bearbeiten auch Suchen und Ersetzen; „Alle ersetzen" lässt sich in einem Schritt rückgängig machen.
• md Viewer lädt keine Bilder mehr aus dem Internet. Bindet ein Dokument ein Bild per http/https-Adresse ein, erscheint stattdessen ein Platzhalter „Externes Bild". Eingebettete Bilder und Bilder aus Ordnern auf deinem Gerät werden weiter angezeigt.
• Sehr große Bilder werden beim Anzeigen automatisch verkleinert, damit auch umfangreiche Dokumente flüssig bleiben.
• Neu: „Ordnerzugriffe" auf dem Startbildschirm zeigt, für welche Ordner du Bilder freigegeben hast. Einzelne oder alle Freigaben lassen sich dort jederzeit entfernen.
• Mermaid-Diagramme, die zu groß sind oder zu lange brauchen, erscheinen als Code, statt die Vorschau aufzuhalten.
```

Nur macOS 1.5, zusätzlich als letzte Zeile:

```
• Mermaid-Diagramme erscheinen auf dem Mac jetzt zuverlässig (bisher blieb die Grafik leer).
```

### What's New / Release Notes (en-US)

```
Tabs, Find, and more privacy

• Keep several documents open at once: as tabs on Mac and iPad, via the Open Documents list on iPhone. Open files come back after a restart.
• Find in the document with ⌘F or the magnifying glass. While editing, Find and Replace too; Replace All can be undone in one step.
• md Viewer no longer loads images from the internet. If a document references an image by an http/https address, you'll see an "External image" placeholder instead. Embedded images and images from folders on your device still appear.
• Very large images are automatically scaled down for display, so even big documents stay smooth.
• New: "Folder Access" on the start screen shows which folders you've allowed images from. Remove one or all of them there at any time.
• Mermaid diagrams that are too large or take too long now appear as code instead of holding up the preview.
```

macOS 1.5 only, as the last line:

```
• Mermaid diagrams now reliably appear on the Mac (previously the graphic stayed blank).
```

### App Review notes — ABOUT THE APP (ersetzt die bisherige Fassung)

```
ABOUT THE APP
md Viewer displays Markdown (.md / .markdown) and .txt files and lets the user edit and re-save them in place, or create a new document from pasted/typed text and save it as a .md file. No file manager, no account, no cloud, no backend, no analytics, no tracking, no in-app purchases, no ads, no user-generated content shared with anyone. Bundled open-source rendering libraries only (swift-markdown-ui, swift-cmark, Highlightr; Mermaid.js bundled as a local file), running on device. The app makes no network requests: remote (http/https) image references in documents are deliberately not loaded and show a placeholder instead, and the Mermaid rendering web view is locked down by a Content-Security-Policy that blocks all loads. Tapping a link in a document opens it in the system browser (user action only). No AI services. No ATT prompt. No location/contacts/camera prompts.
```

### App Review notes — Versionsnotiz (anhängen)

```
This version removes the only network code path the app had: images referenced by http/https URL in an opened document were previously fetched; they are now never loaded and a placeholder ("External image – not loaded") is shown. Local images (relative paths, security-scoped folder bookmark) and embedded data: images still render; all images are downsampled to at most 4096 px on decode. The privacy manifest now declares UserDefaults (reason CA92.1), used only to persist the user's own bookmarks: folders the user granted for images (the list shows the folder name only; no separate path string is stored) and the documents currently open as tabs, so they can be restored on the next launch; a new "Folder Access" screen on the start screen (Mac: app menu) lists them and lets the user remove one or all. The Mermaid web view now runs with securityLevel 'strict', cancels every navigation other than its local harness page, and falls back to the plain code block for oversized diagrams or on a render timeout. macOS only: the app now carries the com.apple.security.network.client entitlement. It is required solely because WebKit's WebContent process does not launch in a sandboxed app without it (the Mermaid web view stayed blank on the Mac before). The app contains no networking code and makes no requests; the web view only loads a bundled local page, its Content-Security-Policy blocks all loads, and every navigation other than that page is cancelled. New in this version: several documents can be open at once (tabs on Mac/iPad, a document list on iPhone), and Find (⌘F / magnifying glass) with Find and Replace in the editor, using the system find bar (UIFindInteraction); replacing only changes the in-app text until the user saves. No new permissions. No data collection.
```

---

## macOS 1.6: Stelle bleibt beim Ändern der Fenstergröße (T-2026-479, 26.12.2026)

Build: macOS **1.6 (26)**, gebaut mit Xcode 27.2 über `ci/testflight-mac.sh`, ab macOS 14.
Nur Release Notes neu, Beschreibung, Screenshots und Review Notes bleiben wie bei 1.5.1.
ASC-Version `123e1096-efc2-4acb-99e4-dc1138a38f24`.

> **26.12.2026: zur Prüfung eingereicht** (Erics Freigabe, per `ci/asc-submit.sh`):
> Submission `1bcb9a0d-21ff-4eb8-8174-3ff67649a016`, **WAITING_FOR_REVIEW**, Release
> automatisch nach Freigabe. Vorher grün: Unit-Tests Mac Catalyst (ohne
> `CaretVisibilityTests`, die brauchen die Bildschirmtastatur). Nicht gemacht: manuelle
> Mac-Punkte der Release-Checkliste, iOS-Test der geänderten Lesestelle (vor dem
> nächsten iOS-Release nachholen).

### Neu in dieser Version / Release Notes: macOS 1.6 (de-DE)

```
• Änderst du die Breite des Fensters, bleibst du beim Bearbeiten und in der auswählbaren Ansicht an derselben Stelle im Dokument.
```

### What's New / Release Notes: macOS 1.6 (en-US)

```
• When you change the width of the window, you now stay at the same spot in the document while editing and in the selectable view.
```

## iOS 1.7: iPhone Duo und iOS 27 (T-2026-479, 26.12.2026)

Build: iOS **1.7 (18)**, gebaut mit Xcode 27.2, von `main` ab Merge `7f5c337`. Nur iOS,
macOS folgt als 1.6 (siehe oben). ASC-Version `596d6e86-b5c7-4be8-9708-75035ee65f04`, Screenshots
von 1.6.1 übernommen.

> **26.12.2026: zur Prüfung eingereicht** (Erics Freigabe, per `ci/asc-submit.sh`):
> Submission `b1974817-501f-4d59-92d1-fdd85d97ca28`, **WAITING_FOR_REVIEW**, Release
> automatisch nach Freigabe.

### Neu in dieser Version / Release Notes: iOS 1.7 (de-DE)

```
• Angepasst an das iPhone Duo: Die Knöpfe sitzen in der Leiste an der Seite, und aufgeklappt nutzt die App den ganzen Bildschirm. Breite Tabellen zeigen dadurch mehr Spalten.
• Beim Auf- und Zuklappen und beim Drehen bleibst du an derselben Stelle im Dokument. Noch nicht gesicherter Text bleibt erhalten.
• Beim Schreiben bleibt die aktuelle Zeile zuverlässiger über der Tastatur sichtbar, auch bei schnellen Zeilenumbrüchen und nach dem Einfügen langer Texte.
```

### What's New / Release Notes: iOS 1.7 (en-US)

```
• Ready for iPhone Duo: the buttons sit in the bar at the side, and unfolded the app uses the whole screen, so wide tables show more columns.
• Folding, unfolding, and rotating keep you at the same spot in the document. Unsaved text is kept.
• While typing, the current line stays visible above the keyboard more reliably, even with quick line breaks and after pasting long text.
```

## iOS 1.6.1 / macOS 1.5.1 — Stelle merken, Schreibzeile über der Tastatur, große Dokumente (T-2026-337, -345, -328, 12.10.2026)

Builds: iOS **1.6.1 (17)**, macOS **1.5.1 (25)**, gemeinsam von `main` mit allen drei
Tickets. Die Builds 16 / 24 vom 12.10. enthalten T-2026-328 nicht und bleiben ungenutzt.
Nur Release Notes neu, Beschreibung, Screenshots und Review Notes bleiben wie bei 1.6 / 1.5.

ASC-Versionen: iOS `aa59c21d-8bb1-4915-bc52-7a6bd5748ba5`, macOS
`6dbe8aa1-16fe-463f-9c70-edb4969f500a`.

> **12.10.2026 — beide zur Prüfung eingereicht** (Erics Freigabe, per `ci/asc-submit.sh`):
> iOS 1.6.1 Submission `2edd5623-b7ee-466b-9749-3d9c74435e4e`, macOS 1.5.1 Submission
> `6d3eb6e2-7b19-4ec2-bddf-cfb9a7fa8831`, beide **WAITING_FOR_REVIEW**, Release
> automatisch nach Freigabe. Vorher grün: Unit-Tests Mac Catalyst und der komplette
> Simulator-Lauf inkl. UI-Tests.

### Neu in dieser Version / Release Notes — iOS 1.6.1 (de-DE)

```
• md Viewer merkt sich jetzt, wo du im Dokument bist: Beim Wechsel zwischen Lesen, Bearbeiten und „Text auswählen" bleibst du an derselben Stelle, statt wieder am Anfang zu landen. Das gilt auch, wenn du zwischen offenen Dokumenten wechselst.
• Beim Schreiben bleibt die aktuelle Zeile über der Tastatur sichtbar.
• Sehr große Dokumente öffnen sich jetzt sofort: Sie werden als einfacher Text angezeigt, statt die App auszubremsen. Mit „Formatiert anzeigen" bekommst du bei Bedarf die gewohnte Ansicht. Auch beim Teilen aus anderen Apps bleibt die Vorschau nicht mehr leer.
```

### What's New / Release Notes — iOS 1.6.1 (en-US)

```
• md Viewer now remembers where you are in a document: switching between reading, editing, and Select Text keeps you at the same spot instead of jumping back to the top. The same goes for switching between open documents.
• While typing, the current line stays visible above the keyboard.
• Very large documents now open right away: they are shown as plain text instead of slowing the app down. Tap Show Formatted to get the usual view when you need it. The preview no longer stays empty when sharing from other apps.
```

### Neu in dieser Version / Release Notes — macOS 1.5.1 (de-DE)

```
• md Viewer merkt sich jetzt, wo du im Dokument bist: Beim Wechsel zwischen Lesen und Bearbeiten, zwischen formatierter und auswählbarer Ansicht und zwischen Tabs bleibst du an derselben Stelle, statt wieder am Anfang zu landen.
• Sehr große Dokumente öffnen sich jetzt sofort: Sie werden als einfacher Text angezeigt, statt die App auszubremsen. Mit „Formatiert anzeigen" bekommst du bei Bedarf die gewohnte Ansicht.
```

### What's New / Release Notes — macOS 1.5.1 (en-US)

```
• md Viewer now remembers where you are in a document: switching between reading and editing, between the formatted and the selectable view, and between tabs keeps you at the same spot instead of jumping back to the top.
• Very large documents now open right away: they are shown as plain text instead of slowing the app down. Choose Show Formatted to get the usual view when you need it.
```

## Version 1.4 — geänderte Texte (iOS, 10.09.2026)

Nur der iOS-Strang. Beschreibung/Keywords/Werbetext/Untertitel bleiben wie 1.3
(2.1-Fassung mit English-(U.S.)-Lokalisierung); geändert wird **„Neu in dieser
Version"** (de + en) und die Screenshots. Optional: je eine Zeile in der
Funktions-/Features-Liste der Beschreibung (unten notiert).

### Neu in dieser Version / Release Notes — 1.4 (de-DE)

```
Text markieren und kopieren

• Neu in der Leseansicht: „Text auswählen" oben rechts zeigt den Dokumenttext als reinen Text. Dort lässt sich jeder Abschnitt wie gewohnt markieren und über „Kopieren" übernehmen, ohne in den Bearbeiten-Modus zu wechseln.
• „Alles kopieren" legt den gesamten Dokumenttext ohne Markdown-Zeichen in die Zwischenablage.
```

### What's New / Release Notes — 1.4 (en-US)

```
Select and copy text

• New in the reading view: "Select Text" in the top right shows the document as plain text. Select any part of it and copy it with the standard menu, without switching to edit mode.
• "Copy All" puts the whole document text on the clipboard with the Markdown syntax removed.
```

### Beschreibung — optionale Zusatzzeile (nicht zwingend)

In der Funktionsliste (de) nach der Rendering-Zeile einfügen:

```
• Textabschnitte in der Leseansicht markieren und kopieren, ohne zu bearbeiten; „Alles kopieren" für das ganze Dokument
```

Englisches Gegenstück in der FEATURES-Liste:

```
• Select and copy passages from the reading view without editing; "Copy All" for the whole document
```

### App-Prüfungs-Anmerkungen — 1.4 (englisch, ans Notes-Feld anhängen)

```
Version 1.4 adds text selection to the reading view: a "Select Text" toolbar action shows the document as plain text in a read-only, selectable text view (UITextView, isEditable = false), and a "Copy All" action copies the whole document (Markdown syntax stripped) to the clipboard via UIPasteboard. No new permissions, no network access, no background pasteboard reads. A short screen recording is attached, plus sample-markdown-files.zip.
```

### Screenshots — 1.4

Neu aufzunehmen: **04–07** je iPhone 6,9" (1320×2868) und iPad 13" (2064×2752),
für **de und en**. Grund: die Reader-Toolbar hat jetzt „Text auswählen" +
„Alles kopieren" neben dem Bearbeiten-Stift — die 1.2/1.3-Bilder 04–07 zeigen
die alte Toolbar. 01–03 (Leerzustand, Entwurf, Editor) unverändert; 08/09 (de,
Dateien-App / Teilen-Extension) unverändert. Erzeugen wie gehabt mit
`.claude/skills/run-md-viewer/screenshots-ios.sh` bzw. `driver.sh`.

---

## Version 1.5 — geänderte Texte (iOS, 15.09.2026)

Nur der iOS-Strang. Ticket **T-2026-006**: Bilder (relativer Pfad mit
Ordnerzugriff-Bookmark **und** eingebettete `data:`-URIs) sowie Mermaid-
Codeblöcke werden in der Vorschau jetzt tatsächlich dargestellt statt
wegzufallen bzw. als Code-Text zu erscheinen. Beschreibung/Keywords/Werbetext/
Untertitel bleiben wie 1.4; geändert wird **„Neu in dieser Version"** (de + en)
und die Screenshots (neuer Screenshot 05, Rest um eins nach hinten
verschoben). **macOS bleibt vorerst bei 1.2** — der im selben Commit
enthaltene Absatz-Kopier-Fix für die Mac-Textvorschau
(`MarkdownAttributedText.swift`: Absatzabstand war nur ein Attribut, keine
echte Leerzeile im Text, wodurch ⌘C/Copy-All Absätze beim Einfügen
zusammenlaufen ließ) wird von Eric von Hand auf einem echten Mac
gegengeprüft, bevor daraus eine macOS-Version wird.

### Neu in dieser Version / Release Notes — 1.5 (de-DE)

```
Bilder und Diagramme in der Vorschau

• Bilder aus .md-Dateien werden jetzt angezeigt — sowohl relative Pfade (z. B. ![](ordner/foto.jpg)) als auch eingebettete data:-Bilder. Bei relativen Pfaden fragt md Viewer bei Bedarf einmalig nach dem enthaltenden Ordner.
• ```mermaid```-Codeblöcke erscheinen als gerendertes Diagramm statt als Text; bei einem Fehler im Diagramm wird wie gewohnt der Code angezeigt.
```

### What's New / Release Notes — 1.5 (en-US)

```
Images and diagrams in the preview

• Images referenced from .md files are now shown — both relative paths (e.g. ![](folder/photo.jpg)) and embedded data: images. For relative paths, md Viewer asks once for access to the containing folder when needed.
• ```mermaid``` code blocks now render as diagrams instead of plain text; a diagram that fails to parse still shows the underlying code, as before.
```

### App-Prüfungs-Anmerkungen — 1.5 (englisch, ans Notes-Feld anhängen)

> **Korrektur 27.09.2026:** „no network access" stimmte für iOS 1.5 nicht, denn `http(s)`-Bilder
> wurden nachgeladen. Behoben ab der nächsten Version, siehe Abschnitt „Nächste Version" oben.

```
Version 1.5 adds image and diagram rendering to the reading view. Images referenced by relative path are resolved against the folder containing the opened .md file; the app requests read access to that folder via a security-scoped bookmark (UIDocumentPickerViewController, folder content type) only when a document actually contains a relative image reference, and only for reading. Embedded data: URI images are decoded off the main thread. Mermaid ("```mermaid```") code fences are rendered to a diagram via a bundled, offline copy of Mermaid.js (no network access) and rasterized locally; a diagram that fails to parse falls back to the plain code block. No new data collection, no network access.
```

### Screenshots — 1.5

Neuer Screenshot **05** je iPhone 6,9" (1320×2868) und iPad 13" (2064×2752),
für **de und en** — zeigt ein Mermaid-Flussdiagramm und ein eingebettetes
`data:`-Bild (Balkendiagramm) im selben Dokument. Alle bisherigen Bilder ab
Position 5 um eins nach hinten verschoben (de/iPad: 05–09 → 06–10, de wie
gehabt 10 Bilder inkl. 09/10 Dateien-App/Teilen-Extension; en: 05–07 → 06–08,
weiterhin ohne die beiden CLI-unscriptbaren Motive). Demo-Dokumente:
`demo-dokumente/de/Diagramme-Bilder.md` und `demo-dokumente/en/Diagrams-Images.md`
— fiktiver Sprint-Fortschritt (Balkendiagramm als eingebettetes PNG, per
`data:`-URI) + fiktiver Freigabe-Workflow (Mermaid-Flowchart), inhaltlich
passend zu den bestehenden Team-Notiz-Demodateien. Bewusst **nicht** über die
Ordnerzugriff-Variante gezeigt: der „Ordner wählen"-Button lässt sich im
Simulator nicht per Skript antippen (kein GUI-Klick-Harness), daher
demonstriert der Screenshot die `data:`-URI-Bildvariante, die keinen
Ordnerzugriff braucht. Aufgenommen mit `driver.sh build` +
`simctl openurl`/`screenshot` (iPad: `openurl` im Hintergrund + Kill nach 12 s,
siehe `ipad-manual.sh`-Muster); iPad-Aufnahmen mit `fix-bezel.py` vom
bekannten grauen Eckenartefakt befreit.

---

## macOS 1.2 — Textauswahl in der Vorschau (Mac, Ticket T-2026-005)

Nur der macOS-Strang. Beschreibung / Keywords / Werbetext / Untertitel bleiben
wie macOS 1.1 (de + en). Geändert wird **nur „Neu in dieser Version"** (de + en).
Screenshots: der 6er-Mac-Satz aus 1.0/1.1 bleibt (zeigt die „Formatierte
Ansicht", technisch unverändert). Build **macOS 1.2 (18)**.

### Neu in dieser Version / Release Notes — macOS 1.2 (de-DE)

```
Textauswahl in der Vorschau

• Auf dem Mac lässt sich der Text in der Vorschau jetzt direkt mit der Maus markieren und kopieren, ohne den Modus zu wechseln.
• ⌘A wählt das ganze Dokument aus, ⌘C kopiert. ⌘C ohne Auswahl kopiert den gesamten Text ohne Markdown-Zeichen.
• Für Tabellen mit Rahmen, Syntax-Farben und Bilder oben rechts auf „Formatierte Ansicht" umschalten.
```

### What's New / Release Notes — macOS 1.2 (en-US)

```
Text selection in the preview

• On the Mac you can now select and copy text in the preview directly with the mouse, without switching modes.
• Cmd-A selects the whole document, Cmd-C copies. Cmd-C with nothing selected copies the entire text with the Markdown syntax removed.
• Switch to Formatted View (top right) for bordered tables, syntax colors and images.
```

### App-Prüfungs-Anmerkungen — macOS 1.2

Das Notes-Feld wurde auf 1.2 aktualisiert (Abschnitt „WHAT CHANGED IN macOS 1.2"
beschreibt die selektierbare Vorschau + den „Formatierte Ansicht"-Umschalter,
plus Testschritte 3/4 für den Reviewer: mit der Maus markieren + ⌘C, ⌘A, Toggle).
Kein Anhang nötig (kein Guideline-2.1-Fall erwartet — reine UI-Änderung, keine
neuen Berechtigungen, kein Netz).

---

## macOS 1.3 — Bilder, Mermaid-Diagramme + zwei Auswahl-Fixes (16.09.2026)

Nur der macOS-Strang. Bringt den Mac auf den Funktionsstand von iOS 1.5
nach: Ticket **T-2026-006** (Bilder, relativ + eingebettet, sowie
Mermaid-Codeblöcke in der Vorschau) gilt auch für `MarkdownAttributedText.swift`
(Mac-Standardvorschau) — Bilder erscheinen dort jetzt ebenfalls; Mermaid-
Diagramme rendern in der „Formatierten Ansicht" (dieselbe `preview(markdown:)`-
Funktion wie auf iOS/iPadOS).

Zusätzlich zwei auf einem echten Mac gefundene und behobene Bugs in
derselben Datei (Commit `64602a5`, Details dort):
- **Absatz-Kopier-Fix:** der Absatzabstand in der Standard-Vorschau war nur
  ein visuelles Attribut, keine echte Leerzeile im Text — ⌘C/Copy-All ließen
  Absätze beim Einfügen zusammenlaufen. Jetzt eine echte `\n\n`.
- **Maus-Textauswahl-Fix:** `didMoveToWindow()` rief `becomeFirstResponder()`
  synchron auf; landete das vor dem Key-Window-Wechsel, verpuffte der Aufruf,
  die View bekam nie First-Responder-Status und Maus-Ziehen-zum-Markieren
  funktionierte in der Standardvorschau **gar nicht** (nicht nur ⌘A/⌘C, wie
  ursprünglich angenommen) — nur nach Wechsel in die „Formatierte Ansicht"
  und zurück ging es zufällig. Fix: auf den nächsten Runloop-Tick verschoben.
  Von Eric auf einem echten Mac verifiziert (Debug-Build, Mac Catalyst).

Build **macOS 1.3 (19)** — 1.2 war Build 18. Beschreibung / Keywords /
Werbetext / Untertitel bleiben wie 1.2; geändert wird **„Neu in dieser
Version"** (de + en). Screenshots: der bestehende 6er-Mac-Satz bleibt
(zeigt weiterhin nur die „Formatierte Ansicht" — für ein späteres Update
könnte ein Bild-/Mermaid-Motiv sinnvoll sein, hier bewusst ausgelassen, um
den Umfang klein zu halten).

### Neu in dieser Version / Release Notes — macOS 1.3 (de-DE)

```
Bilder, Diagramme und zwei Auswahl-Fixes

• Bilder aus .md-Dateien werden jetzt auch auf dem Mac angezeigt — relative Pfade und eingebettete data:-Bilder.
• Mermaid-Codeblöcke rendern in der Formatierten Ansicht als Diagramm statt als Text.
• Absätze bleiben beim Kopieren aus der Vorschau jetzt korrekt durch Leerzeilen getrennt.
• Maus-Ziehen zum Markieren in der Standard-Vorschau funktioniert jetzt zuverlässig.
```

### What's New / Release Notes — macOS 1.3 (en-US)

```
Images, diagrams and two selection fixes

• Images from .md files are now shown on the Mac too — relative paths and embedded data: images.
• Mermaid code blocks render as diagrams in Formatted View instead of plain text.
• Copying from the preview now keeps paragraphs correctly separated by blank lines.
• Mouse drag-to-select in the default preview now works reliably.
```

### App-Prüfungs-Anmerkungen — macOS 1.3 (englisch, ans Notes-Feld anhängen)

```
Version 1.3 brings the Mac preview up to parity with iOS: images referenced from Markdown (relative paths, resolved against a security-scoped folder bookmark the user grants once, and embedded data: URIs) now render in both the default (selectable) preview and Formatted View; Mermaid ("```mermaid```") code fences render as diagrams in Formatted View via a bundled, offline copy of Mermaid.js. Also two bug fixes found in manual Mac testing: the default preview's paragraph spacing is now a real blank line in the copied text (previously visual-only, so copy/paste merged paragraphs), and mouse drag-to-select in the default preview, which previously did not work at all due to a first-responder timing issue, now works reliably. No new permissions, no network access.
```

---

## macOS 1.4 — Formatierte Ansicht als Standard (19.09.2026)

Nur der macOS-Strang. iOS/iPadOS unverändert (dort war die formatierte Ansicht
schon immer der Standard; „Text auswählen" ist der Umweg zum Kopieren). Auf dem
Mac war es umgekehrt: Dokumente öffneten in der auswählbaren Textansicht
(`MarkdownAttributedText`, Tabellen als Tabulator-Zeilen), die Formatierte
Ansicht war der Umschalter. Jetzt `showFormattedPreview = true` als Startwert in
`DocumentView.swift`; der Toolbar-Umschalter bleibt (Formatierte Ansicht ↔
Auswählbarer Text). Build **macOS 1.4 (20)** — 1.3 war Build 19.
Beschreibung / Keywords / Werbetext / Untertitel / Screenshots bleiben; geändert
wird nur **„Neu in dieser Version"** (de + en).

**19.09.2026 — zur Prüfung eingereicht** (Erics Freigabe, per `ci/asc-submit.sh`).
Version-ID `6fcd817c-ea75-4c87-86ce-c8b2752b03be`, Submission
`00d77430-43bc-49a4-b605-498532640d4a`, Status **WAITING_FOR_REVIEW**,
Auto-Release nach Genehmigung. Notes-Feld auf 1.4 umgeschrieben (WHAT CHANGED /
HOW TO TEST). Nicht auf einem echten Mac von Hand getestet, nur im Release-Archive
kompiliert.

### Neu in dieser Version / Release Notes — macOS 1.4 (de-DE)

```
Dokumente öffnen in der Formatierten Ansicht

• Auf dem Mac öffnet sich eine Datei jetzt direkt in der formatierten Ansicht, mit Tabellen, Bildern und Diagrammen.
• Zum Markieren und Kopieren wechselst du mit "Auswählbarer Text" in die Textansicht und mit "Formatierte Ansicht" wieder zurück.
```

### What's New / Release Notes — macOS 1.4 (en-US)

```
Documents open in Formatted View

• On the Mac, a file now opens straight in the formatted view, with tables, images and diagrams.
• To select and copy text, switch to the text view with "Selectable Text", and back with "Formatted View".
```

### App-Prüfungs-Anmerkungen — macOS 1.4 (englisch, ans Notes-Feld anhängen)

```
Version 1.4 only changes the Mac default view: documents now open in Formatted View (rendered Markdown with tables, images and diagrams) instead of the selectable text view, matching iOS. The toolbar toggle ("Selectable Text" / "Formatted View") is unchanged. No new permissions, no network access.
```

---

## English (U.S.) — 1.3 / macOS 1.1

Neue ASC-Lokalisierung **English (U.S.)** für beide Plattformen. `en` ist die
Basissprache der App; diese Texte sind die englischen Store-Felder. Deutsche
Felder bleiben wie in 1.2 / macOS 1.0.

### App Name (max. 30)

```
md Viewer: Markdown
```
(19 Zeichen; nur en-US. „md Viewer" allein ist im englischen Store-Namespace von
einer fremden Entwickler-ID belegt — Apple prüft case-/whitespace-insensitiv, also
sind auch „MDViewer"/„MD Viewer" gesperrt. Der deutsche Name bleibt „md Viewer".)

### Subtitle (max. 30)

```
Read, edit & create Markdown
```
(28 Zeichen — nennt die drei Kernfunktionen direkt neben dem Namen; deckt
„read", „edit", „create", „Markdown" für die Suche ab. Deutsches Gegenstück:
„lesen, bearbeiten, erstellen".)

### Promotional Text (max. 170)

```
Read, edit and re-save Markdown files. New: start a document from clipboard text and save it as .md. Opens .txt too. No account, no cloud, works fully offline.
```
(157 Zeichen; jederzeit ohne Review änderbar)

### Keywords (max. 100, kommagetrennt, keine Leerzeichen)

```
markdown,editor,edit,paste,clipboard,txt,notes,readme,reader,table,code,offline,preview
```
(87 Zeichen — „viewer"/„md" weggelassen, stehen schon im App-Namen.)

### What's New / Release Notes — 1.3 (iOS) und macOS 1.1

```
md Viewer is now fully available in English.

This version adds a complete English localization of the app and the App Store listing. There are no functional changes.
```

Deutsche Fassung desselben Feldes (für die de-Lokalisierung von 1.3 / 1.1):

```
md Viewer gibt es jetzt vollständig auf Englisch.

Diese Version ergänzt eine komplette englische Lokalisierung der App und des Store-Eintrags. Es gibt keine funktionalen Änderungen.
```

(macOS 1.1 ist das erste Mac-Update, „Neues in dieser Version" ist dort also
nutzbar — anders als bei macOS 1.0.)

### Description (max. 4000) — English (U.S.)

Für **iOS 1.3**: der Text unten (ohne „ON THE MAC", mit „tap").
Für **macOS 1.1**: mit dem Abschnitt „ON THE MAC" (nach dem Intro, vor
„CREATE, EDIT, SAVE") **und** „tap" → „click" im „CREATE, EDIT, SAVE"-Block
(„click Paste in the start window", „click Edit in the top right") sowie bei
„click Paste" im Datenschutz-Absatz. Die „No file browser"-Zeile nennt auf dem
Mac zusätzlich den Finder. So in ASC eingetragen (08.09.2026).

```
md Viewer opens Markdown files, shows them cleanly formatted right away, and lets you edit that same text in place, create new documents, and save them back to the file.

No file browser. No account. No cloud. No tracking. Open a .md or .txt file from the Files app or the share menu. md Viewer renders headings, lists, tables, bold/italic, code blocks with syntax highlighting, and quotes. No raw text, no characters to decode.

ON THE MAC

md Viewer runs on iPhone, iPad, and Mac — one purchase for all three. On the Mac you can make md Viewer the default app for .md files with one click in the start window. After that, double-clicking a Markdown file in the Finder opens it directly in md Viewer instead of Preview or TextEdit. Use the File menu to start a draft with New Document (Cmd-N) or open a file with Open (Cmd-O). The window resizes freely.

CREATE, EDIT, SAVE

Start without a file: tap Paste on the start screen to take text from the clipboard, or choose Blank Document. The draft opens straight in the editor. The red checkmark saves it as a new .md file; you pick the folder and name in the Files dialog. After that, the checkmark writes to that same file as usual.

Existing files: tap Edit in the top right. The preview turns into a text editor. Save with the red checkmark; after a short confirmation the original file is overwritten. The X discards your changes (after a confirmation), and the arrow steps back through individual changes. No autosave, no export, no second copy.

.txt files open in the app and in the share extension too. When you edit a .txt, the app also offers Save as Markdown.

If you only want to read, none of this gets in the way. Every file opens in the formatted preview first.

WHY SO MINIMAL?

Most Markdown apps today are full editors with file management, cloud sync, and menus. Handy, but too much when you just want to read a file quickly, jot down a quick note, or fix a typo now and then. md Viewer deliberately does only that: tap a file, read, change or create if needed, done.

FEATURES

- Open via Open With in the Files app or straight from the share menu (mail attachments, AirDrop). The share extension shows the document formatted right away, without switching apps
- Create a new document from pasted or typed text and save it as a .md file
- Opens .md and .txt
- Clean Markdown rendering: headings, lists, task lists, tables (scroll horizontally), code blocks with syntax highlighting, quotes, links, images
- Edit and save in place in the open file, with a confirmation before overwriting and before closing with unsaved changes
- Full Unicode support: emoji, Arabic and Hebrew (right-to-left), Chinese, Japanese, and Korean characters
- Supports Dynamic Type and VoiceOver
- Automatic Dark Mode / Light Mode
- Works fully offline: loads nothing from the internet, not even images a document links to

PRIVACY

md Viewer collects no data. No analytics, no tracking, no account, no cloud sync. Files you open, edit, and create are processed only locally on your device. The only thing the app remembers on your device is which folders you have allowed it to show images from — you can see and remove them at any time under "Folder Access" on the start screen. The clipboard is read only when you explicitly tap Paste.

Who is it for? Anyone who regularly receives or manages .md or .txt files (notes, READMEs, technical docs, meeting notes) and wants to read them quickly and cleanly, edit them now and then, or jot down a new one, without opening a full editor.
```

### App Review notes — 1.3 / macOS 1.1 (englisch, ans bestehende Notes-Feld anhängen)

```
Version 1.3 (iOS) / 1.1 (macOS) adds a full English (en) localization of the app UI via a String Catalog; English is now the base development language and German is a complete translation. No functional or behavioral changes, no new permissions, no new network access.

On Mac Catalyst only: the empty-state "Paste" button is now a standard button instead of SwiftUI's PasteButton (which does not render under Mac Catalyst). It reads UIPasteboard only on an explicit tap, same as before.
```

### Screenshots — English (U.S.), 1.3

Eigener englischer Satz unter `App-Store-Screenshots/en/`, erzeugt mit
`.claude/skills/run-md-viewer/screenshots-ios.sh` (Sim auf `en`, Demo-Dokumente aus `demo-dokumente/en/`).
Der deutsche Satz (`App-Store-Screenshots/de/`, 9 Bilder aus 1.2) bleibt für die
de-Lokalisierung.

- **iPhone 6,9"** (1320×2868) und **iPad 13"** (2064×2752): je 7 Bilder
  `01-empty-state` (Leerzustand, „Paste" aktiv), `02-new-from-text` (Entwurf im
  Editor), `03-editing` (`Note.md` im Editor, Tastatur), `04-overview`
  (`Team-Note.md` gerendert), `05-table` (`Release-Matrix.md`), `06-code`
  (`Code-Examples.md`), `07-languages` (`Languages & Emoji.md`).
- Die Files-App-/Share-Extension-Bilder (`08/09` im de-Satz) sind nicht
  CLI-scriptbar und im en-Satz weggelassen (Apple erlaubt 1–10).
- **Mac** (2560×1600): 6 Bilder analog zum de-Mac-Satz, englische Demos.

---

## macOS 1.0 — Mac-Version (Mac Catalyst) + .md-Standard-App

> **macOS-Version 1.0: von Apple genehmigt und im Mac App Store** (eingereicht
> 04.09.2026 15:19, danach freigegeben; auf der iOS-Store-Seite erscheint der
> Button „Anzeigen in: Mac App Store"). Der Mac App Store bekommt einen **eigenen
> Versions-Strang ab 1.0** (erste Mac-Version); iOS/iPadOS bleibt bei 1.2. md Viewer
> läuft jetzt auch auf dem Mac (Mac Catalyst) — gleiches Listing / Universal Purchase,
> ein Kauf für iPhone, iPad und Mac. Auf dem Mac lässt sich md Viewer per Klick im
> Startfenster zur **Standard-App für `.md`** machen
> (`LSSetDefaultRoleHandlerForContentType`); danach öffnet ein Doppelklick im Finder
> die Datei in md Viewer. Menü „Ablage → Neues Dokument (⌘N) / Öffnen … (⌘O)", Fenster
> frei skalierbar. App sandboxed (Pflicht Mac App Store). Eingereichter Mac-Build
> **1.0 (15)** (inkl. Fenster-Skalier-Fix) — im Xcode-Projekt bleibt `MARKETING_VERSION`
> beim iOS-Strang (1.2), der Mac-Build überschreibt per `ci/testflight-mac.sh`.
> Vor der Einreichung auf echtem Mac getestet und von Eric bestätigt.
>
> **In ASC bereits eingetragen** (weitgehend per App-Store-Connect-REST-API,
> `scratchpad/asc.py`): macOS-Plattform (durch Build-Upload automatisch);
> `appStoreVersion` **1.0** (MAC_OS); de-DE-Beschreibung (mit „AUF DEM MAC"-Abschnitt,
> unten), Keywords, Werbetext, URLs; 6 Mac-Screenshots (2560×1600); Prüf-Notizen
> mit „FIRST macOS release (1.0)" + „HOW TO TEST (Mac)". „Neues in dieser Version"
> ist bei der ersten Mac-Version von ASC gesperrt (normal, keiner nötig).
>
> **Signing** (einmalig, per API): zwei `MAC_CATALYST_APP_STORE`-Profile +
> „Mac Installer Distribution"-Zertifikat. `ExportOptions-mac.plist` pinnt beide
> Zertifikate per SHA-1 (Xcode-`-exportArchive`-Bug). Details:
> `docs/archiv/mac-catalyst-feature-plan.md`.
>
> **iOS 1.2 ≠ macOS 1.0:** getrennte Review-Warteschlangen, blockierten sich nicht —
> beide Versionen sind inzwischen genehmigt und im Store.
>
> Optionaler Polish für ein späteres Update (kein Blocker): „Einsetzen"-Button fehlt im Mac-Empty-State
> (Catalyst rendert `PasteButton` dort nicht).

### Neu in dieser Version / Release Notes — macOS 1.0

Bei der **ersten Mac-Version** ist „Neues in dieser Version" in ASC gesperrt
(kein Vorgänger auf der Plattform). Der folgende Text wird daher **nicht**
verwendet, ist aber für ein späteres Mac-Update aufgehoben:

```
md Viewer für den Mac

• md Viewer gibt es jetzt auch auf dem Mac – im selben Kauf wie iPhone und iPad (Universal Purchase).
• Auf dem Mac: im Startfenster „md Viewer als Standard für .md festlegen" – danach öffnet ein Doppelklick im Finder deine Markdown-Datei direkt in md Viewer.
• Menü „Ablage": Neues Dokument (⌘N) und Öffnen … (⌘O). Fenster frei in der Größe verstellbar.
```

### Werbetext / Promotional Text (max. 170) — macOS 1.0, in ASC eingetragen

```
md Viewer jetzt auch für den Mac – ein Kauf für iPhone, iPad und Mac. Auf dem Mac Standard-App für .md. Lesen, bearbeiten, neu anlegen. Offline, kein Konto.
```

### Untertitel / Subtitle (max. 30 Zeichen) — macOS 1.0

Unverändert zur iOS-Fassung. Die Mac-Version ändert keine Kernfunktion, nur die Plattform.

### Beschreibung — macOS 1.0, „AUF DEM MAC"-Abschnitt (in ASC eingetragen)

Die Mac-Beschreibung ist die iOS-1.2-Beschreibung plus dieser Abschnitt (nach dem
Intro, vor „ERSTELLEN, BEARBEITEN, SPEICHERN") und „Finder" in der Aufzählung:

```
AUF DEM MAC

md Viewer läuft auf iPhone, iPad und Mac – ein Kauf für alle drei. Auf dem Mac kannst du md Viewer im Startfenster mit einem Klick zur Standard-App für .md-Dateien machen. Danach öffnet ein Doppelklick im Finder deine Markdown-Datei direkt in md Viewer, statt in Vorschau oder TextEdit. Über das Menü „Ablage" legst du mit „Neues Dokument" (⌘N) einen Entwurf an oder öffnest eine Datei mit „Öffnen …" (⌘O). Das Fenster ist frei skalierbar.
```

### Mac-Screenshots — macOS 1.0 (in ASC hochgeladen)

6 Stück, **2560×1600** (APP_DESKTOP), im Simulator-losen Catalyst-Lauf auf dem
Mac erzeugt (`scratchpad/macshots.py`: App starten, Fenster mittig auf
2560×1600-Leinwand komponiert). Reihenfolge:

1. `02-uebersicht` — Team-Notiz.md gerendert (Überschriften, Aufgabenliste, Tabelle mit Emoji)
2. `01-mac-standard-app` — Startfenster mit Button „md Viewer als Standard für .md festlegen"
3. `03-tabelle` — Release-Matrix.md (breite Tabelle)
4. `04-code` — Code-Beispiele.md (Syntax-Hervorhebung Swift/Python/Shell/JSON)
5. `05-sprachen` — Sprachen & Emoji.md (RTL, CJK, Emoji, Symbole)
6. `06-bearbeiten` — Editor mit Rohtext, Toolbar (X / Rückgängig / roter Haken)

### App-Prüfungs-Anmerkungen — macOS 1.0 (in ASC eingetragen)

Steht im **Notes-Feld** der macOS-1.0-Version: App Store Connect → md Viewer →
**Vertrieb** → **macOS 1.0** → Abschnitt **„App-Prüfungsinformationen"** → Feld
**„Anmerkungen"**. Direktlink-Muster:
`https://appstoreconnect.apple.com/apps/6806814038/distribution/macos/version/inflight`

Wortlaut (englisch, für Apples Prüfer):

```
ABOUT THE APP
md Viewer displays Markdown (.md / .markdown) and .txt files and lets the user edit and re-save them in place, or create a new document from pasted/typed text and save it as a .md file. No file manager, no account, no cloud, no backend, no analytics, no tracking, no in-app purchases, no ads, no user-generated content shared with anyone. Bundled open-source rendering libraries only (swift-markdown-ui, swift-cmark, Highlightr, NetworkImage), MIT-licensed, running on device. The only network request is if an opened Markdown file references a remote image URL. No AI services. No ATT prompt. No location/contacts/camera prompts.

This is the FIRST macOS release (version 1.0). The same app already ships on iOS/iPadOS (currently 1.2); this is a Mac Catalyst build distributed via Universal Purchase (one App Store listing).

MAC-SPECIFIC IN 1.0
On the empty-state screen the Mac build has one button not present on iOS: "md Viewer als Standard fuer .md festlegen". It calls LaunchServices (LSSetDefaultRoleHandlerForContentType) to register md Viewer as the default handler for the Markdown UTI net.daringfireball.markdown. macOS shows its own confirmation the first time; on failure the app shows an alert pointing to Finder > Get Info > Open With. The File menu has "Neues Dokument" (Cmd-N) and "Oeffnen ..." (Cmd-O); the window is resizable. The bundled Share extension also runs under Mac Catalyst. The app is sandboxed (com.apple.security.app-sandbox) with com.apple.security.files.user-selected.read-write for the save dialog; files opened by double-click get sandbox access via LaunchServices.

HOW TO TEST (Mac)
1. Launch the app. On the empty state, click "md Viewer als Standard fuer .md festlegen" (macOS may ask to confirm). 2. Double-click any .md file in Finder - it opens in md Viewer, rendered. 3. Click "Bearbeiten" (top right), change the text, click the red checkmark, confirm - the original file is overwritten. 4. File > Neues Dokument, type text, red checkmark, choose a location - a new .md file is written.

REGIONAL DIFFERENCES / REGULATED CONTENT
None. Identical behavior in all regions. The app only displays and edits files supplied by the user; no protected third-party content.

DEVICES TESTED
Mac (Apple silicon, macOS 26, Mac Catalyst); iPhone (physical device) and iPhone 17 Pro Max / iPad Pro 13-inch simulators, iOS/iPadOS 26.
```

---

## Version 1.2 — geänderte Texte (final, 04.09.2026)

> **Version 1.2:** Neues Dokument ohne Ausgangsdatei — im leeren Startbildschirm
> Text aus der Zwischenablage einfügen („Einsetzen") oder ein leeres Dokument
> beginnen, dann über den System-Dialog als neue `.md`-Datei sichern. Danach
> schreibt der rote Haken wie gewohnt in dieselbe Datei. Zusätzlich öffnen jetzt
> auch `.txt`-Dateien in der App und der Teilen-Erweiterung; beim Bearbeiten einer
> `.txt` gibt es „Als Markdown speichern".

### Neu in dieser Version / Release Notes (max. 4000 Zeichen) — 1.2

```
Neu in 1.2: Ohne Datei anfangen

• Auf dem Startbildschirm „Einsetzen" tippen: Text aus der Zwischenablage wird sofort als Markdown angezeigt und ist bearbeitbar. Oder „Leeres Dokument" für einen leeren Start.
• Mit dem roten Haken als neue .md-Datei sichern; du wählst Ordner und Name im Dateien-Dialog. Danach speichert der Haken wie gewohnt in diese Datei.
• .txt-Dateien lassen sich jetzt ebenfalls öffnen, in der App und über das Teilen-Menü. Beim Bearbeiten einer .txt gibt es „Als Markdown speichern".
```

### Schlüsselwörter / Keywords (max. 100 Zeichen) — 1.2

```
markdown,editor,bearbeiten,einfügen,zwischenablage,txt,notizen,readme,reader,tabelle,code,offline
```
(97 Zeichen — „leser", „dokument", „vorschau" raus; „einfügen", „zwischenablage",
„txt" rein für die neue Funktion.)

### Werbetext / Promotional Text (max. 170 Zeichen) — 1.2

```
Markdown lesen, bearbeiten und überspeichern. Neu: Text aus der Zwischenablage einfügen und als .md-Datei sichern. Auch .txt. Kein Konto, keine Cloud, offline.
```
(157 Zeichen, ohne Gedankenstriche)

### Untertitel / Subtitle (max. 30 Zeichen) — 1.2

```
lesen, bearbeiten, erstellen
```
(28 Zeichen — nennt alle drei Kernfunktionen. Ersetzt die 1.1-Fassung
„Markdown lesen & bearbeiten". Kleinschreibung ist Absicht.)

### Beschreibung (max. 4000 Zeichen) — 1.2

```
md Viewer öffnet Markdown-Dateien, zeigt sie sofort sauber formatiert an und lässt dich denselben Text direkt bearbeiten, neu anlegen und zurück in die Datei speichern.

Kein Datei-Browser. Kein Konto. Keine Cloud. Kein Tracking. Öffne eine .md- oder .txt-Datei über die Dateien-App oder das Teilen-Menü. md Viewer rendert Überschriften, Listen, Tabellen, fett/kursiv, Codeblöcke mit Syntax-Hervorhebung und Zitate. Kein Rohtext, keine Zeichen zum Entziffern.

ERSTELLEN, BEARBEITEN, SPEICHERN

Ohne Datei anfangen: auf dem Startbildschirm „Einsetzen" tippen und Text aus der Zwischenablage übernehmen, oder „Leeres Dokument" wählen. Der Entwurf öffnet direkt im Editor. Mit dem roten Haken sicherst du ihn als neue .md-Datei; Ordner und Name wählst du im Dateien-Dialog. Danach schreibt der Haken wie gewohnt in genau diese Datei.

Bestehende Dateien: oben rechts auf „Bearbeiten" tippen. Aus der Vorschau wird ein Texteditor. Mit dem roten Haken speichern, nach einer kurzen Rückfrage wird die Originaldatei überschrieben. Mit dem X verwirfst du die Änderungen (nach Rückfrage), mit dem Pfeil machst du einzelne Änderungen schrittweise rückgängig. Kein Zwischenspeichern, kein Export, keine zweite Kopie.

Auch .txt-Dateien öffnen jetzt in der App und in der Teilen-Erweiterung. Beim Bearbeiten einer .txt gibt es „Als Markdown speichern".

Wer nur lesen will, merkt davon nichts. Jede Datei öffnet zuerst in der formatierten Vorschau.

WARUM SO REDUZIERT?

Die meisten Markdown-Apps sind heute vollwertige Editoren mit Dateiverwaltung, Cloud-Sync und Menüs. Praktisch, aber überladen, wenn man eine Datei nur schnell lesen, kurz notieren oder gelegentlich korrigieren will. md Viewer macht bewusst nur das: Datei antippen, lesen, bei Bedarf ändern oder neu anlegen, fertig.

FUNKTIONEN

• Öffnen über „Öffnen mit" in der Dateien-App oder direkt aus dem Teilen-Menü (z. B. Mail-Anhänge, AirDrop). Die Teilen-Erweiterung zeigt das Dokument sofort formatiert an, ohne die App zu wechseln
• Neues Dokument aus eingefügtem oder eingetipptem Text erstellen und als .md-Datei sichern
• Öffnet .md und .txt
• Sauberes Markdown-Rendering: Überschriften, Listen, Aufgabenlisten, Tabellen (horizontal scrollbar), Codeblöcke mit Syntax-Hervorhebung, Zitate, Links, Bilder
• Bearbeiten und Überspeichern direkt in der geöffneten Datei, mit Rückfrage vor dem Überschreiben und beim Schließen mit ungespeicherten Änderungen
• Volle Unicode-Unterstützung: Emoji, arabische und hebräische Schrift (rechts-nach-links), chinesische, japanische und koreanische Zeichen
• Unterstützt Dynamic Type und VoiceOver
• Automatisches Dark Mode / Light Mode
• Läuft vollständig offline: lädt nichts aus dem Internet, auch keine in Dokumenten verlinkten Bilder

DATENSCHUTZ

md Viewer erhebt keine Daten. Keine Analyse-Software, kein Tracking, kein Konto, keine Cloud-Synchronisation. Geöffnete, bearbeitete und neu erstellte Dateien werden ausschließlich lokal auf deinem Gerät verarbeitet. Auf dem Gerät merkt sich die App nur, für welche Ordner du Bilder freigegeben hast – unter „Ordnerzugriffe" auf dem Startbildschirm siehst und entfernst du sie jederzeit. Die Zwischenablage wird nur gelesen, wenn du ausdrücklich auf „Einsetzen" tippst.

Für wen ist die App? Für alle, die regelmäßig .md- oder .txt-Dateien bekommen oder verwalten (Notizen, READMEs, technische Doku, Protokolle) und sie schnell und sauber lesen, ab und zu bearbeiten oder kurz neu anlegen wollen, ohne einen vollen Editor zu öffnen.
```
(ohne Gedankenstriche; nur Bindestriche in zusammengesetzten Wörtern)

### Kategorie / Altersfreigabe — 1.2

Unverändert: Primär Produktivität, sekundär Dienstprogramme, Altersfreigabe **4+**.
Die Zwischenablage wird nur auf ausdrücklichen Tipp des System-PasteButtons
gelesen, kein Hintergrundzugriff, kein UGC im Sinne geteilter/öffentlicher Inhalte.

### App-Prüfungs-Anmerkungen — 1.2

Ergänzen (englisch, ans bestehende Notes-Feld anhängen): „Version 1.2 adds a
system PasteButton on the empty state to start a new document from clipboard
text, a 'save as' dialog (`.fileExporter`) to write it as a new .md file, and
`.txt` support (`public.plain-text` document type). No background pasteboard
access; the clipboard is only read on an explicit tap of the system PasteButton.
A short screen recording of the new-document / save / .txt flow is attached, plus
`sample-markdown-files.zip` with test documents (incl. a .txt)."

### Screenshots — 1.2

Neuer Satz, **9 Bilder** je iPhone 6,9" (1320×2868) und iPad 13" (2064×2752),
feste Reihenfolge. Am 04.09.2026 im Simulator erzeugt (iPhone 17 Pro Max /
iPad Pro 13", Light Mode, Statusleiste 09:41). Grund für den kompletten Neu-Satz:
die alten Bilder 3–7 stammten vom 29.08. — **vor** dem Edit-Modus, zeigten also
`DocumentView` ohne den „Bearbeiten"-Stift oben rechts; der Leerzustand hatte
noch keine „Einsetzen"/„Leeres Dokument"-Buttons.

1. `01-leerzustand.png` — Startbildschirm v1.2: „Einsetzen" (System-PasteButton, aktiv) + „Leeres Dokument" + Datenschutz-Link. **Neu an Position 1**, weil hier sichtbar ist, dass man ohne Datei anfangen kann.
2. `02-neu-aus-text.png` — frischer Entwurf im Editor („Neues Dokument", Monospace, Toolbar X / Rückgängig / roter Haken = „als .md sichern"). Über DEBUG-Arg `-mdviewerDraft "<text>"`.
3. `03-bearbeiten.png` — bestehende `.md` im Editor (`Notiz.md`), Bearbeiten-Modus mit sichtbarer Änderung, roter Haken aktiv, **eingeblendete Tastatur** (iPhone + iPad). Über DEBUG-Arg `-mdviewerScreenshotEdit` + `openurl` + Software-Tastatur-Toggle.
4. `04-uebersicht.png` — gerendertes Dokument: Überschriften, Aufgabenliste, Tabelle, Zitat, Link — **mit Stift oben rechts**.
5. `05-tabelle.png` — breite Tabelle (auf iPhone horizontal scrollbar) + Kennzahlen-Tabelle.
6. `06-code.png` — Codeblöcke mit Syntax-Hervorhebung (Swift, Python, Shell, JSON).
7. `07-sprachen.png` — Emoji, Arabisch/Hebräisch (RTL), CJK, Devanagari, Thai, Mathe-Symbole.
8. `08-oeffnen-mit.png` — „Öffnen mit → md Viewer" in der Dateien-App. **Aus 1.1 übernommen** (zeigt die Dateien-App, keine veraltete App-UI).
9. `09-teilen-extension.png` — Teilen-Erweiterung rendert ein geteiltes Dokument („Fertig"-Blatt). **Aus 1.1 übernommen** (Extension unverändert, read-only).

iPad-Hinweis: der M5-iPad-Simulator zeichnet einen kleinen grauen Bogen in der
unteren rechten Ecke (Bezel-Artefakt, kein UI-Element); er wird beim Erzeugen
per Skript mit weißem Rand übermalt.

---

## Version 1.1 — geänderte Texte

### Neu in dieser Version / Release Notes (max. 4000 Zeichen)

```
Neu in 1.1: Bearbeiten-Modus

• Markdown-Dateien lassen sich jetzt direkt in der App bearbeiten. Oben rechts auf „Bearbeiten" tippen, Text ändern, mit dem roten Haken speichern. Nach einer kurzen Rückfrage wird die Originaldatei überschrieben.
• Mit dem X verwirfst du die Änderungen (nach Rückfrage), mit dem Pfeil machst du einzelne Änderungen schrittweise rückgängig.
• Wer nur lesen will, merkt nichts davon — jede Datei öffnet zuerst in der Vorschau.

(ASC-Fassung 03.09.2026; ohne Gedankenstriche.)
```

### Untertitel / Subtitle (max. 30 Zeichen) — 1.1

```
Markdown lesen & bearbeiten
```
(27 Zeichen — nennt beide Kernfunktionen direkt neben dem Namen. In ASC gesetzt
(03.09.2026); ersetzt die 1.0-Fassung „Reiner Markdown-Betrachter".)

### Werbetext / Promotional Text (max. 170 Zeichen) — 1.1

```
Markdown-Dateien schön formatiert lesen, mit Tabellen, Code und Listen. Und bei Bedarf direkt in der App bearbeiten und überspeichern. Kein Konto, keine Cloud, offline.
```
(163 Zeichen — ohne Gedankenstriche)

### Beschreibung (max. 4000 Zeichen) — 1.1

```
md Viewer öffnet Markdown-Dateien, zeigt sie sofort sauber formatiert an und lässt dich denselben Text direkt bearbeiten und zurück in die Datei speichern.

Kein Datei-Browser. Kein Konto. Keine Cloud. Kein Tracking. Öffne eine .md-Datei über die Dateien-App oder das Teilen-Menü. md Viewer rendert Überschriften, Listen, Tabellen, fett/kursiv, Codeblöcke mit Syntax-Hervorhebung und Zitate. Kein Rohtext, keine Zeichen zum Entziffern.

BEARBEITEN UND ÜBERSPEICHERN

Oben rechts auf „Bearbeiten" tippen. Aus der Vorschau wird ein Texteditor. Text ändern, mit dem roten Haken speichern. Nach einer kurzen Rückfrage wird die Originaldatei überschrieben. Mit dem X verwirfst du die Änderungen (nach Rückfrage), mit dem Pfeil machst du einzelne Änderungen schrittweise rückgängig. Kein Zwischenspeichern, kein Export, keine zweite Kopie. Die Änderung landet in genau der Datei, die du geöffnet hast.

Wer nur lesen will, merkt davon nichts. Jede Datei öffnet zuerst in der formatierten Vorschau.

WARUM SO REDUZIERT?

Die meisten Markdown-Apps sind heute vollwertige Editoren mit Dateiverwaltung, Cloud-Sync und Menüs. Praktisch, aber überladen, wenn man eine Datei nur schnell lesen und gelegentlich korrigieren will. md Viewer macht bewusst nur das: Datei antippen, lesen, bei Bedarf ändern, fertig.

FUNKTIONEN

• Öffnen über „Öffnen mit" in der Dateien-App oder direkt aus dem Teilen-Menü (z. B. Mail-Anhänge, AirDrop). Die Teilen-Erweiterung zeigt das Dokument sofort formatiert an, ohne die App zu wechseln
• Sauberes Markdown-Rendering: Überschriften, Listen, Aufgabenlisten, Tabellen (horizontal scrollbar), Codeblöcke mit Syntax-Hervorhebung, Zitate, Links, Bilder
• Bearbeiten und Überspeichern direkt in der geöffneten Datei, mit Rückfrage vor dem Überschreiben und beim Schließen mit ungespeicherten Änderungen
• Volle Unicode-Unterstützung: Emoji, arabische und hebräische Schrift (rechts-nach-links), chinesische, japanische und koreanische Zeichen
• Unterstützt Dynamic Type und VoiceOver
• Automatisches Dark Mode / Light Mode
• Läuft komplett offline, keine Netzwerkzugriffe im Code

DATENSCHUTZ

md Viewer erhebt keinerlei Daten. Keine Analyse-Software, kein Tracking, kein Konto, keine Cloud-Synchronisation. Geöffnete und bearbeitete Dateien werden ausschließlich lokal auf deinem Gerät verarbeitet.

Für wen ist die App? Für alle, die regelmäßig .md-Dateien bekommen oder verwalten (Notizen, READMEs, technische Doku, Protokolle) und sie schnell und sauber lesen und ab und zu bearbeiten wollen, ohne einen vollen Editor zu öffnen.
```
(ohne Gedankenstriche; nur Bindestriche in zusammengesetzten Wörtern)

### Schlüsselwörter / Keywords (max. 100 Zeichen) — 1.1

```
markdown,editor,bearbeiten,reader,leser,notizen,readme,text,dokument,tabelle,code,offline,vorschau
```
(98 Zeichen — „md" und „viewer" raus, weil im App-Namen schon indexiert; „editor" und „bearbeiten" neu für die Editier-Funktion)

### Kategorie — 1.1

Unverändert (Primär: Produktivität, Sekundär optional: Dienstprogramme). Die
Bearbeiten-Funktion erlaubt weiterhin die Altersfreigabe 4+ (kein UGC im Sinne
von geteilten/öffentlichen Inhalten — rein lokale Dateibearbeitung).

---

## Version 1.0 — Originaltexte (Referenz)

## App-Name (max. 30 Zeichen)

```
md Viewer
```
(9 Zeichen)

## Untertitel / Subtitle (max. 30 Zeichen)

```
Reiner Markdown-Betrachter
```
(26 Zeichen)

Alternative, falls ein zweiter Test gewünscht ist:
```
Schnell. Fokussiert. Privat.
```
(29 Zeichen)

## Werbetext / Promotional Text (max. 170 Zeichen, jederzeit ohne neues Review änderbar)

```
Fokussierter, werbefreier Markdown-Viewer: .md-Datei öffnen, sofort schön formatiert lesen — Tabellen, Code, Listen. Kein Editor, keine Ablenkung.
```
(146 Zeichen)

## Beschreibung (max. 4000 Zeichen)

```
md Viewer macht genau eine Sache richtig gut: Markdown-Dateien lesbar anzeigen.

Kein Editor. Kein Datei-Browser. Kein Konto. Keine Cloud. Kein Tracking. Öffne eine .md-Datei über die Dateien-App oder das Teilen-Menü — md Viewer zeigt sie sofort schön formatiert an: Überschriften, Listen, Tabellen, fett/kursiv, Codeblöcke mit Syntax-Hervorhebung und Zitate. Kein Rohtext, keine Symbole zum Entziffern.

WARUM SO REDUZIERT?

Weil die meisten Markdown-Viewer heute vollwertige Editoren mit Dateiverwaltung, Cloud-Sync und Menüs sind — praktisch, aber überladen, wenn man einfach nur eine Datei lesen will, die einem gerade geschickt wurde. md Viewer macht bewusst nichts anderes. Datei antippen, lesen, fertig.

FUNKTIONEN

• Öffnen über "Öffnen mit" in der Dateien-App oder direkt aus dem Teilen-Menü (z. B. aus Mail-Anhängen oder AirDrop) — die Teilen-Erweiterung zeigt das Dokument sofort formatiert an, ohne die App zu wechseln
• Sauberes Markdown-Rendering: Überschriften, Listen, Aufgabenlisten, Tabellen (horizontal scrollbar), Codeblöcke mit Syntax-Hervorhebung, Zitate, Links, Bilder
• Volle Unicode-Unterstützung: Emoji, arabische und hebräische Schrift (rechts-nach-links), chinesische, japanische und koreanische Zeichen
• Unterstützt Dynamic Type und VoiceOver
• Automatisches Dark Mode / Light Mode
• Läuft komplett offline, keine Netzwerkzugriffe im Code

DATENSCHUTZ

md Viewer erhebt keinerlei Daten. Keine Analyse-Software, kein Tracking, kein Konto, keine Cloud-Synchronisation. Geöffnete Dateien werden ausschließlich lokal auf deinem Gerät verarbeitet.

Für wen ist die App? Für alle, die regelmäßig .md-Dateien bekommen oder verwalten — Notizen, READMEs, technische Doku, Protokolle — und sie einfach nur schnell und sauber lesen wollen, ohne einen vollen Editor zu öffnen.
```
(1.664 Zeichen — deutlich unter dem 4000-Limit, Puffer für spätere Ergänzungen)

## Schlüsselwörter / Keywords (max. 100 Zeichen, kommagetrennt, keine Leerzeichen nach Komma)

```
markdown,md,viewer,reader,leser,text,dokument,tabelle,code,notizen,offline,privat,readme
```
(88 Zeichen)

## Kategorie

- **Primär:** Produktivität (Productivity)
- **Sekundär (optional):** Dienstprogramme (Utilities)

## Altersfreigabe

4+ — keine anstößigen Inhalte, alle Fragebogen-Punkte mit "Nein"/"Keine" beantwortbar (kein UGC, keine Werbung, keine Gewalt, kein Glücksspiel etc.)

## Copyright

```
© 2026 Eric Bertrand
```

## Support-URL

```
https://k8pynbhkrh-debug.github.io/md-Viewer/
```
(dieselbe Seite dient auch als Marketing-URL und Privacy-Policy-URL)

## Datenschutz-Fragebogen (App Privacy)

Bei allen Kategorien **"Nicht erfasst"** — die App hat (ab der Version nach iOS 1.5) keinen Netzwerkcode und sammelt nichts. Lokal gespeicherte Ordner-Bookmarks verlassen das Gerät nie und zählen nach Apples Definition nicht als „erfasst". Siehe `Projektplan-Markdown-Viewer.md` Abschnitt 2 für die Begründung.

## Exportkontrolle (bei Einreichung abgefragt)

Frage "Verwendet die App Verschlüsselung?" → **Nein** (nur Standard-iOS-Transportverschlüsselung, die nicht zählt).

---

## App Icon — final

`AppIcon.appiconset` enthält das finale Icon (Light/Dark/Tinted, 1024×1024, Primary ohne Alpha-Kanal): weiße Fläche, schwarzes Dokument-Glyph mit „MD" und Unterstrich. Erzeugt aus Erics Vorlage `App Icon.png` (Repo-Wurzel) — vollflächig zugeschnitten, ohne vorgerenderte Ecken/Schatten/Glow (die Apple ablehnt).

## Screenshots — vorhanden

In `App-Store-Screenshots/` (iPhone 6,9″: 1320×2868, iPad 13″: 2064×2752 — exakt Apples aktuelle Pflichtgrößen, geprüft per Pixelmaß). Light Mode, im Simulator (iPhone 17 Pro Max / iPad Pro 13″) aufgenommen. iPhone- und iPad-Set am 29.08.2026 komplett neu erzeugt (aktueller Build, saubere Statusleiste 09:41 / voller Akku / WLAN):

Reihenfolge (identisch für iPhone und iPad, je 8) — „Öffnen mit" an Position 1 (Einstieg in die App), der neue **Bearbeiten**-Screenshot an Position 2, damit die Editier-Funktion im Store sofort sichtbar ist:

- `01-oeffnen-mit.png` — „Öffnen mit → md Viewer" in der Dateien-App (Ordner „Downloads", Listenansicht). Zeigt den Einstieg in die App. Am 29.08.2026 im Simulator neu aufgenommen (iPhone **und** iPad, nativ, Light Mode, saubere Statusleiste, aktuelles App-Icon in der App-Liste) — ersetzt beim iPhone das alte hochskalierte Gerätefoto mit dem veralteten blauen Icon.
- `02-bearbeiten.png` — **NEU (1.1)**: Editor-Modus mit eingeblendeter Tastatur (inkl. Vorschlagszeile), monospace-Rohtext, Toolbar mit Auge (Vorschau), Kreispfeil (Zurücksetzen) und **rotem Haken** (Speichern/Überschreiben). Am 02.09.2026 im Simulator aufgenommen (Startargument `-mdviewerScreenshotEdit` `#if DEBUG`, Software-Tastatur per Cmd+K).
- `03-empty-state.png` — Startbildschirm mit Hinweis „Öffne über Teilen oder die Dateien-App" + Datenschutz-Link
- `04-uebersicht.png` — Dokument mit Überschriften, Aufgabenliste, Tabelle (Status-Emoji), Zitat, Links
- `05-tabelle.png` — breite 7-Spalten-Tabelle (horizontal scrollbar) + Kennzahlen-Tabelle
- `06-code.png` — Codeblöcke mit Syntax-Hervorhebung (Swift, Python, Shell, JSON)
- `07-sprachen.png` — Emoji (farbig), Arabisch/Hebräisch (RTL), CJK, Kyrillisch, Devanagari, Thai, Mathe-Symbole
- `08-teilen-extension.png` — die Teilen-Erweiterung zeigt ein geteiltes Dokument direkt im Teilen-Menü formatiert an („Fertig"-Blatt). Am 30.08.2026 im Simulator aufgenommen (iPhone + iPad).

Beispieldateien: `App-Store-Screenshots/demo-dokumente/` (reiner Show-Content, jetzt im Repo, damit ein Screenshot-Lauf reproduzierbar ist). Der Text füllt auf iPhone wie iPad die volle Breite (~24 pt Rand); MarkdownUI würde sonst auf die natürliche Inhaltsbreite schrumpfen und links kleben.

Der Kontextmenü-Flow für `06-oeffnen-mit.png` wurde manuell im Simulator geklickt (synthetische Klicks sind hier unzuverlässig): Demo-Dateien nach `<md-Viewer-Container>/Documents/Downloads/` legen (erscheint über `UIFileSharingEnabled` als „Auf meinem iPhone/iPad → md Viewer → Downloads"), Dateien-App → gedrückt halten → „Öffnen mit".
