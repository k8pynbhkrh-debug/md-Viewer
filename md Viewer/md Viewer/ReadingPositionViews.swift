import MarkdownUI
import SwiftUI
import UIKit

// View wiring for "keep my place when the view changes" (T-2026-345) and for
// "the line being typed stays visible above the keyboard" (T-2026-337). The
// position arithmetic is in `ReadingPosition.swift`.
//
// Every view of a document registers with its `DocumentSession` as the
// "position source"; the session asks it for the place right before the view
// is swapped, and the next view scrolls to that place once it is on screen.

/// Delays (seconds after the view appeared) at which a restore is applied.
/// More than one, because the layout is not final at once: text views refine
/// their height estimates, the keyboard slides in, images load.
private let restoreDelays: [TimeInterval] = [0, 0.12, 0.4, 0.9]

private extension UIScrollView {
    var minOffsetY: CGFloat { -adjustedContentInset.top }
    var maxOffsetY: CGFloat {
        max(minOffsetY, contentSize.height + adjustedContentInset.bottom - bounds.height)
    }
    var isUserScrolling: Bool { isTracking || isDragging || isDecelerating }

    /// - Postcondition: `minOffsetY ≤ contentOffset.y ≤ maxOffsetY`.
    func scrollVertically(to y: CGFloat) {
        let clamped = min(maxOffsetY, max(minOffsetY, y))
        guard abs(clamped - contentOffset.y) > 0.5 else { return }
        setContentOffset(CGPoint(x: contentOffset.x, y: clamped), animated: false)
    }
}

/// Notes whether the reader scrolled a view by hand (finger, trackpad, mouse
/// wheel) since `watch` — also when the gesture is already over. The restore
/// passes stop then instead of pulling the view back. The scroll offset is no
/// substitute: text views shift it themselves while they refine their layout.
@MainActor
final class UserScrollWatcher: NSObject {
    private(set) var userScrolled = false
    private weak var scrollView: UIScrollView?

    /// - Postcondition: `userScrolled == false`, watching `scrollView` only.
    func watch(_ scrollView: UIScrollView) {
        stop()
        userScrolled = false
        self.scrollView = scrollView
        scrollView.panGestureRecognizer.addTarget(self, action: #selector(panned(_:)))
    }

    func stop() {
        scrollView?.panGestureRecognizer.removeTarget(self, action: #selector(panned(_:)))
        scrollView = nil
    }

    @objc private func panned(_ recognizer: UIPanGestureRecognizer) {
        if recognizer.state == .began || recognizer.state == .changed { userScrolled = true }
    }
}

// MARK: - Text views (editor, "Select Text", Mac selectable preview)

/// Remembers and restores the reading position of one `UITextView`.
///
/// ## Contract
/// - Precondition: `appeared()` once the text view is in a window,
///   `disappearing()` before it leaves.
/// - Postcondition (restore): the passage of `session.readingAnchor` is the
///   first line under the top edge (start / end stay start / end); in the
///   editor the caret is placed there too. Back in the same kind of view
///   with the same text (tab switch), the editor's selection is the
///   remembered one, and at the same width the line sits exactly as before.
/// - Invariant: never changes the text. Nothing is captured before the
///   restore has run, so a half-built view cannot overwrite the remembered
///   place with "top of document".
@MainActor
final class TextViewPositionKeeper {
    private weak var textView: UITextView?
    private weak var session: DocumentSession?
    private let kind: ReadingAnchor.ViewKind
    private var didRestore = false
    /// Bumped on every appearance, so restore passes of an earlier one stop.
    private var generation = 0
    /// Editor: the selection the restore set — a different one means the user
    /// moved the caret, and later passes must not pull the view back.
    private var restoredSelection: NSRange?
    private var restoredTextLength = 0
    private let scrollWatcher = UserScrollWatcher()

    init(textView: UITextView, session: DocumentSession, kind: ReadingAnchor.ViewKind) {
        self.textView = textView
        self.session = session
        self.kind = kind
    }

    func appeared() {
        guard let session, let textView else { return }
        generation += 1
        didRestore = false
        scrollWatcher.watch(textView)
        session.registerPositionSource(owner: self) { [weak self] in self?.capture() }
        guard let anchor = session.readingAnchor else {
            didRestore = true
            return
        }
        let generation = generation
        for (pass, delay) in restoreDelays.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self, self.generation == generation else { return }
                self.restore(anchor, isFirstPass: pass == 0)
            }
        }
    }

    func disappearing() {
        generation += 1
        scrollWatcher.stop()
        session?.unregisterPositionSource(owner: self)
    }

    private func capture() -> ReadingAnchor? {
        guard didRestore, let textView, textView.window != nil else { return nil }
        let length = (textView.text as NSString).length
        let position: ReadingPosition
        var line: ReadingAnchor.Line?
        if textView.contentOffset.y <= textView.minOffsetY + 1 {
            position = .start
        } else if textView.contentOffset.y >= textView.maxOffsetY - 1 {
            position = .end
        } else {
            // A text view's coordinates are its content coordinates.
            let top = CGPoint(x: textView.textContainerInset.left + 2,
                              y: textView.contentOffset.y + textView.adjustedContentInset.top + 2)
            guard let textPosition = textView.closestPosition(to: top) else { return nil }
            let offset = textView.offset(from: textView.beginningOfDocument, to: textPosition)
            let skeleton = TextSkeleton(textView.text)
            position = skeleton.position(atIndex: skeleton.index(atOrAfterUTF16Offset: offset))
            // Measured from the place `restore` will look up.
            let found = skeleton.utf16Offset(atIndex: skeleton.index(of: position))
            if let start = textView.position(from: textView.beginningOfDocument, offset: found) {
                line = .init(hiddenHeight: textView.contentOffset.y + textView.adjustedContentInset.top
                                 - textView.caretRect(for: start).minY,
                             viewWidth: textView.bounds.width)
            }
        }
        return ReadingAnchor(
            position: position,
            view: kind,
            contentOffsetY: textView.contentOffset.y,
            textLength: length,
            selection: kind == .editor ? textView.selectedRange : nil,
            line: line
        )
    }

    private func restore(_ anchor: ReadingAnchor, isFirstPass: Bool) {
        guard let textView, textView.window != nil else { return }
        defer { didRestore = true }
        let length = (textView.text as NSString).length
        if !isFirstPass {
            // The reader took over — scrolling, typing or moving the caret.
            guard !textView.isUserScrolling, !scrollWatcher.userScrolled,
                  length == restoredTextLength else { return }
            if kind == .editor, textView.selectedRange != restoredSelection { return }
        }
        textView.layoutIfNeeded()

        let sameView = anchor.view == kind && anchor.textLength == length
        var caret: NSRange?
        let targetY: CGFloat
        switch anchor.position.edge {
        case .start:
            targetY = textView.minOffsetY
            caret = NSRange(location: 0, length: 0)
        case .end:
            targetY = textView.maxOffsetY
            caret = NSRange(location: length, length: 0)
        case nil:
            let skeleton = TextSkeleton(textView.text)
            let offset = skeleton.utf16Offset(atIndex: skeleton.index(of: anchor.position))
            guard let textPosition = textView.position(from: textView.beginningOfDocument, offset: offset) else {
                return
            }
            var hiddenHeight: CGFloat = -4
            if sameView, let line = anchor.line, abs(line.viewWidth - textView.bounds.width) <= 0.5 {
                hiddenHeight = line.hiddenHeight
            }
            targetY = textView.caretRect(for: textPosition).minY - textView.adjustedContentInset.top + hiddenHeight
            // The caret goes to the start of that (wrapped) line, not into a
            // word — and not to the paragraph start, which may be off screen.
            let lineStart = textView.tokenizer.position(
                from: textPosition, toBoundary: .line,
                inDirection: UITextDirection(rawValue: UITextStorageDirection.backward.rawValue))
            let caretOffset = lineStart.map { textView.offset(from: textView.beginningOfDocument, to: $0) } ?? offset
            caret = NSRange(location: min(offset, max(0, caretOffset)), length: 0)
        }
        if sameView { caret = anchor.selection }
        if kind == .editor, isFirstPass, let caret, caret.location + caret.length <= length {
            textView.selectedRange = caret
        }
        if isFirstPass {
            restoredSelection = textView.selectedRange
            restoredTextLength = length
        }
        textView.scrollVertically(to: targetY)
    }
}

// MARK: - Editor: caret stays above the keyboard (T-2026-337)

/// Where the on-screen keyboard is right now. Watches from app start: an
/// editor that opens while the keyboard is already up (switching documents)
/// gets no notification of its own.
@MainActor
final class KeyboardFrameTracker {
    static let shared = KeyboardFrameTracker()

    /// In screen coordinates, `.null` while hidden.
    private(set) var frame = CGRect.null
    private var observers: [NSObjectProtocol] = []

    private init() {
        for name in [UIResponder.keyboardWillChangeFrameNotification,
                     UIResponder.keyboardDidChangeFrameNotification,
                     UIResponder.keyboardWillHideNotification] {
            observers.append(NotificationCenter.default.addObserver(
                forName: name, object: nil, queue: .main
            ) { [weak self] note in
                let frame = (note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue
                let hides = note.name == UIResponder.keyboardWillHideNotification
                let screen = note.object as? UIScreen
                MainActor.assumeIsolated {
                    // After hiding, the system also reports a frame that is
                    // parked below the screen.
                    let isOnScreen = frame.map { frame in
                        frame.height > 0 && (screen.map { frame.intersects($0.bounds) } ?? true)
                    } ?? false
                    self?.frame = hides || !isOnScreen ? .null : (frame ?? .null)
                }
            })
        }
    }
}

/// Keeps the line being typed visible above the on-screen keyboard.
///
/// SwiftUI's `TextEditor` normally shrinks with the keyboard and its text view
/// follows the caret — but that rests on the system's own keyboard avoidance,
/// and the caret line then sits flush against the keyboard. This does it
/// explicitly: whatever part of the text view the keyboard covers becomes
/// bottom inset, and after every change of the text the caret is scrolled
/// into the free area with a line of air below it.
///
/// One look per change is not enough (T-2026-479): after fast Returns or a
/// long paste the text view finishes its layout later and moves the text
/// again. So the caret is followed for a moment after each change.
///
/// ## Contract
/// - Precondition: `textView` is the editor's text view.
/// - Postcondition (after each text change while it has focus): the caret
///   rectangle lies inside the part of the text view not covered by the
///   keyboard, also once the layout has settled.
/// - Postcondition: once the reader drags the text, nothing scrolls it back
///   until the text changes or the keyboard opens anew. A keyboard that goes
///   and returns while the editor keeps its focus does not count as anew.
/// - Invariant: never changes text or selection.
@MainActor
final class CaretVisibilityKeeper {
    private weak var textView: UITextView?
    private var observers: [NSObjectProtocol] = []
    private var contentSizeObservation: NSKeyValueObservation?
    private let scrollWatcher = UserScrollWatcher()
    private var isFollowing = false
    private var generation = 0
    /// The keyboard last reacted to, `.null` while hidden.
    private var keyboardFrame = CGRect.null
    /// The keyboard went away without the editor losing its focus (folding),
    /// while the reader was reading elsewhere.
    private var hidWhileReading = false
    /// Air between the last line and the keyboard / bottom edge.
    private static let bottomGap: CGFloat = 12

    init(textView: UITextView) {
        self.textView = textView
        let center = NotificationCenter.default
        observers.append(center.addObserver(
            forName: UITextView.textDidChangeNotification, object: textView, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.textChanged() }
        })
        for name in [UIResponder.keyboardWillChangeFrameNotification,
                     UIResponder.keyboardDidChangeFrameNotification,
                     UIResponder.keyboardWillHideNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                MainActor.assumeIsolated { self?.keyboardChanged() }
            })
        }
        // Focused again (tapped): a keyboard that comes now opens anew.
        observers.append(center.addObserver(
            forName: UITextView.textDidBeginEditingNotification, object: textView, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.hidWhileReading = false }
        })
        contentSizeObservation = textView.observe(\.contentSize) { [weak self] _, _ in
            MainActor.assumeIsolated {
                guard let self, self.isFollowing else { return }
                let generation = self.generation
                DispatchQueue.main.async { [weak self] in self?.followCaret(generation) }
            }
        }
        keyboardFrame = KeyboardFrameTracker.shared.frame
        applyBottomInset()
    }

    isolated deinit {
        for observer in observers { NotificationCenter.default.removeObserver(observer) }
    }

    private func keyboardChanged() {
        // Asked now, before the new keyboard covers anything.
        let wasWriting = isFollowing || caretIsVisible
        // On the next turn: the tracker gets the same notification.
        DispatchQueue.main.async { [weak self] in
            guard let self, let textView = self.textView else { return }
            self.applyBottomInset()
            let frame = KeyboardFrameTracker.shared.frame
            let previous = self.keyboardFrame
            self.keyboardFrame = frame
            // The system repeats itself, also late; and a reader who has left
            // the caret behind stays put when the suggestion bar or another
            // keyboard changes the height (T-2026-479).
            guard frame != previous else { return }
            let opensAnew = previous.isNull && !self.hidWhileReading
            self.hidWhileReading = frame.isNull && !wasWriting && textView.isFirstResponder
            guard wasWriting || opensAnew else { return }
            // Dragging the text down also moves the keyboard away; the
            // reader's scrolling then goes on undisturbed.
            guard !textView.isUserScrolling else { return }
            self.startFollowing()
        }
    }

    /// Whether any part of the caret is inside the free area.
    private var caretIsVisible: Bool {
        guard let textView, let caret = textView.selectedTextRange.map({ textView.caretRect(for: $0.end) }),
              !caret.isNull, !caret.isInfinite else { return false }
        return caret.intersects(textView.bounds.inset(by: textView.adjustedContentInset))
    }

    private func textChanged() { startFollowing() }

    /// Reveals the caret now and again while the layout settles.
    private func startFollowing() {
        guard let textView, textView.isFirstResponder else { return }
        generation += 1
        isFollowing = true
        scrollWatcher.watch(textView)
        let generation = generation
        for (pass, delay) in restoreDelays.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.followCaret(generation)
                if pass == restoreDelays.count - 1 { self?.stopFollowing(generation) }
            }
        }
    }

    private func followCaret(_ generation: Int) {
        guard isFollowing, generation == self.generation else { return }
        // The reader took over.
        if scrollWatcher.userScrolled { return stopFollowing(generation) }
        revealCaret()
    }

    private func stopFollowing(_ generation: Int) {
        guard generation == self.generation else { return }
        isFollowing = false
        scrollWatcher.stop()
    }

    /// How much of the text view's bottom the keyboard covers.
    private func keyboardOverlap(in textView: UITextView) -> CGFloat {
        let keyboardFrame = KeyboardFrameTracker.shared.frame
        guard !keyboardFrame.isNull, let window = textView.window else { return 0 }
        let keyboardInWindow = window.convert(keyboardFrame, from: window.screen.coordinateSpace)
        let visibleFrame = textView.convert(textView.bounds, to: window)
        return max(0, min(visibleFrame.height, visibleFrame.maxY - keyboardInWindow.minY))
    }

    private func applyBottomInset() {
        guard let textView else { return }
        let inset = keyboardOverlap(in: textView) + Self.bottomGap
        guard abs(textView.contentInset.bottom - inset) > 0.5 else { return }
        textView.contentInset.bottom = inset
        textView.verticalScrollIndicatorInsets.bottom = max(0, inset - Self.bottomGap)
    }

    /// Scrolls just far enough that the caret line is inside the free area.
    func revealCaret() {
        guard let textView, textView.isFirstResponder, textView.window != nil,
              // Typing while the text still coasts brings the caret back; a
              // finger on the text does not lose its grip.
              !textView.isTracking, !textView.isDragging,
              let selection = textView.selectedTextRange else { return }
        applyBottomInset()
        textView.layoutIfNeeded()
        let caret = textView.caretRect(for: selection.end)
        guard !caret.isNull, !caret.isInfinite else { return }
        let top = textView.contentOffset.y + textView.adjustedContentInset.top
        let bottom = textView.contentOffset.y + textView.bounds.height - textView.adjustedContentInset.bottom
        if caret.maxY > bottom {
            // Not `scrollVertically`: its lower limit is `contentSize`, which
            // the text view can leave too small after fast Returns or a long
            // paste — the caret then stayed behind the keyboard (T-2026-479).
            // The caret itself proves that there is text down to here.
            textView.setContentOffset(
                CGPoint(x: textView.contentOffset.x, y: textView.contentOffset.y + caret.maxY - bottom),
                animated: false)
        } else if caret.minY < top {
            textView.scrollVertically(to: textView.contentOffset.y - (top - caret.minY))
        }
    }
}

// MARK: - Text views: same passage after a width change (T-2026-479)

/// Keeps the passage at the top of a text view when its *width* changes while
/// it stays on screen — folding or unfolding the iPhone Duo, rotating,
/// resizing a window. The text rewraps then, and an unchanged pixel offset
/// would show a different passage.
///
/// ## Contract
/// - Precondition: `layoutChanged()` is called after every layout pass of the
///   text view.
/// - Postcondition (width changed): the line holding the character that was
///   first under the top edge is there again (start / end stay start / end);
///   a caret that was visible while typing still is.
/// - Postcondition: changing the width back without scrolling in between
///   names the same character — folding repeatedly does not drift.
/// - Invariant: never changes text or selection.
@MainActor
final class WidthChangePositionKeeper: NSObject {
    /// What was on screen, as UTF-16 offsets into the text.
    private struct Place {
        var edge: ReadingPosition.Edge?
        var top: Int
        var bottom: Int
    }

    private weak var textView: UITextView?
    private let revealCaret: () -> Void
    private var offsetObservation: NSKeyValueObservation?
    private let scrollWatcher = UserScrollWatcher()
    private var settledWidth: CGFloat = 0
    private var place: Place?
    /// Where the last restore scrolled to; `place` stays valid while the view
    /// is still there.
    private var restoredOffsetY: CGFloat?
    private var isRestoring = false
    private var generation = 0

    init(textView: UITextView, revealCaret: @escaping () -> Void = {}) {
        self.textView = textView
        self.revealCaret = revealCaret
        super.init()
        offsetObservation = textView.observe(\.contentOffset) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.scrolled() }
        }
        NotificationCenter.default.addObserver(
            self, selector: #selector(textChanged),
            name: UITextView.textDidChangeNotification, object: textView)
    }

    func layoutChanged() {
        guard let textView, textView.window != nil else { return }
        let width = textView.bounds.width
        guard width > 0, abs(width - settledWidth) > 0.5 else { return }
        let isFirstLayout = settledWidth == 0
        settledWidth = width
        guard !isFirstLayout, let place else {
            remember()
            return
        }
        if !isRestoring { scrollWatcher.watch(textView) }
        isRestoring = true
        generation += 1
        let generation = generation
        for (pass, delay) in restoreDelays.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self, self.generation == generation, self.isRestoring else { return }
                self.restore(place)
                if pass == restoreDelays.count - 1 { self.finishRestoring() }
            }
        }
    }

    private func finishRestoring() {
        isRestoring = false
        scrollWatcher.stop()
    }

    private func scrolled() {
        guard let textView else { return }
        if isRestoring {
            // The reader took over.
            guard textView.isUserScrolling || scrollWatcher.userScrolled else { return }
            finishRestoring()
        }
        if let restoredOffsetY, abs(textView.contentOffset.y - restoredOffsetY) <= 1 { return }
        remember()
    }

    @objc private func textChanged() {
        if isRestoring { finishRestoring() }
        // The caret's line is laid out (and scrolled to) after this turn.
        DispatchQueue.main.async { [weak self] in self?.remember() }
    }

    /// - Postcondition: `place` names a passage that really is on screen, or
    ///   is unchanged. Right after a jump the text view may not have laid out
    ///   the new part yet and answers with the end of the document; the
    ///   question is asked again then, up to `retries` times.
    private func remember(retries: Int = 3) {
        guard !isRestoring, let textView, textView.window != nil,
              abs(textView.bounds.width - settledWidth) <= 0.5 else { return }
        restoredOffsetY = nil
        let visible = textView.bounds.inset(by: textView.adjustedContentInset)
        let x = textView.textContainerInset.left + 2
        guard let top = textView.closestPosition(to: CGPoint(x: x, y: visible.minY + 2)),
              let bottom = textView.closestPosition(to: CGPoint(x: textView.bounds.width, y: visible.maxY - 2))
        else { return }
        let start = textView.beginningOfDocument
        var edge: ReadingPosition.Edge?
        if textView.contentOffset.y <= textView.minOffsetY + 1 {
            edge = .start
        } else if textView.contentOffset.y >= textView.maxOffsetY - 1 {
            edge = .end
        }
        let topLine = textView.caretRect(for: top)
        guard edge != nil || (textView.compare(top, to: bottom) != .orderedDescending
                              && topLine.maxY >= visible.minY && topLine.minY <= visible.maxY) else {
            guard retries > 0 else { return }
            DispatchQueue.main.async { [weak self] in
                self?.textView?.layoutIfNeeded()
                self?.remember(retries: retries - 1)
            }
            return
        }
        var bottomOffset = textView.offset(from: start, to: bottom)
        // After typing, `closestPosition` can stay one line behind
        // `caretRect`. Whether the caret is on screen is decided by its own
        // rectangle, the same measure `revealCaret` uses.
        if textView.isFirstResponder, let caret = textView.selectedTextRange?.end,
           textView.caretRect(for: caret).intersects(visible) {
            bottomOffset = max(bottomOffset, textView.offset(from: start, to: caret))
        }
        place = Place(edge: edge, top: textView.offset(from: start, to: top), bottom: bottomOffset)
    }

    private func restore(_ place: Place) {
        guard let textView, textView.window != nil else { return }
        textView.layoutIfNeeded()
        switch place.edge {
        case .start: textView.scrollVertically(to: textView.minOffsetY)
        case .end: scrollToEnd(of: textView)
        case nil: scrollToTop(place.top, in: textView)
        }
        if textView.isFirstResponder, let caret = textView.selectedTextRange?.end,
           (place.top...max(place.top, place.bottom))
            .contains(textView.offset(from: textView.beginningOfDocument, to: caret)) {
            revealCaret()
        }
        restoredOffsetY = textView.contentOffset.y
    }

    /// Scrolls the line holding the character at UTF-16 offset `top` under the
    /// top edge.
    ///
    /// After a width change `caretRect` is only an estimate for text that is
    /// not laid out yet. On the Mac it was several screens off and came just
    /// one screen closer with every look, so the passes ended at another
    /// passage. The layout is therefore asked to move to the character itself.
    ///
    /// - Postcondition: the line is at the top edge, or as close as the end of
    ///   the document allows.
    private func scrollToTop(_ top: Int, in textView: UITextView) {
        let start = textView.beginningOfDocument
        let length = textView.offset(from: start, to: textView.endOfDocument)
        let offset = min(top, length)
        guard let position = textView.position(from: start, offset: offset) else { return }
        func targetY() -> CGFloat {
            textView.caretRect(for: position).minY - textView.adjustedContentInset.top
        }
        for _ in 0..<4 {
            textView.scrollVertically(to: targetY())
            textView.layoutIfNeeded()
            // Laid out now: the line's real place, no longer the estimate.
            if abs(targetY() - textView.contentOffset.y) <= 1 { return }
            moveLayout(to: offset, in: textView)
        }
        textView.scrollVertically(to: targetY())
    }

    /// Scrolls to the end of the document. Like `caretRect`, the content
    /// height is only an estimate after a width change; on the Mac it was far
    /// too small, and its lower end showed text from the first pages.
    ///
    /// - Postcondition: the last line is laid out and the view is at
    ///   `maxOffsetY`.
    private func scrollToEnd(of textView: UITextView) {
        let length = textView.offset(from: textView.beginningOfDocument, to: textView.endOfDocument)
        for _ in 0..<4 {
            let previous = textView.contentOffset.y
            moveLayout(to: max(0, length - 1), in: textView)
            textView.scrollVertically(to: textView.maxOffsetY)
            textView.layoutIfNeeded()
            if abs(textView.contentOffset.y - previous) <= 1 { break }
        }
        textView.scrollVertically(to: textView.maxOffsetY)
    }

    /// Lays out the text around the character at UTF-16 offset `offset` and
    /// scrolls there. Does nothing for a text view without TextKit 2.
    private func moveLayout(to offset: Int, in textView: UITextView) {
        guard let layout = textView.textLayoutManager,
              let location = layout.textContentManager?.location(
                layout.documentRange.location, offsetBy: offset) else { return }
        let y = layout.textViewportLayoutController.relocateViewport(to: location)
        textView.scrollVertically(
            to: y + textView.textContainerInset.top - textView.adjustedContentInset.top)
        textView.layoutIfNeeded()
    }
}

// MARK: - Rendered preview (MarkdownUI in a SwiftUI ScrollView)

private let previewContentSpace = "mdPreviewContent"

struct RenderedBlocksKey: PreferenceKey {
    static let defaultValue: [RenderedBlock] = []
    static func reduce(value: inout [RenderedBlock], nextValue: () -> [RenderedBlock]) {
        value.append(contentsOf: nextValue())
    }
}

extension View {
    /// Reports this rendered block's text and vertical extent, so the preview
    /// can tell which passage is at the top of the screen.
    func reportsRenderedBlock(text: String) -> some View {
        background {
            GeometryReader { proxy in
                let frame = proxy.frame(in: .named(previewContentSpace))
                Color.clear.preference(
                    key: RenderedBlocksKey.self,
                    value: [RenderedBlock(text: text, minY: frame.minY, height: frame.height)]
                )
            }
        }
    }

    /// Makes the scroll content of the rendered preview keep its reading
    /// position through `controller`. Apply to the outermost view inside the
    /// `ScrollView`. `width` is the width the content is laid out for: when it
    /// changes, the passage at the top stays there.
    func keepsReadingPosition(with controller: PreviewPositionController, session: DocumentSession,
                              width: CGFloat) -> some View {
        coordinateSpace(name: previewContentSpace)
            .onPreferenceChange(RenderedBlocksKey.self) { blocks in
                controller.update(blocks: blocks)
            }
            .onChange(of: width, initial: true) { controller.layoutWidth = width }
            .background { PreviewScrollProbe(controller: controller, session: session) }
    }
}

/// Remembers and restores the reading position of the rendered preview.
///
/// ## Contract
/// - Postcondition (restore): the block containing the remembered passage is
///   at the top edge, interpolated inside the block; re-applied for a moment
///   while the layout still grows (images, diagrams), unless the reader
///   scrolls.
/// - Postcondition (width changed while on screen — fold, rotation, window
///   size): the passage at the top edge is there again; changing back without
///   scrolling in between returns to the same passage.
/// - Invariant: nothing is captured before the restore has been applied to a
///   laid-out document.
@MainActor
final class PreviewPositionController {
    private(set) var blocks: [RenderedBlock] = [] {
        didSet { if blocks != oldValue { layoutChanged() } }
    }
    /// The width the content is laid out for.
    var layoutWidth: CGFloat = 0 {
        didSet { if layoutWidth != oldValue { checkWidthSoon() } }
    }
    private var offsetObservation: NSKeyValueObservation?
    /// The last place and the layout it belongs to. Needed because new blocks,
    /// new width and a clamped offset arrive one by one in no fixed order; the
    /// passage can only be named from a set that belongs together.
    private struct Settled {
        var blocks: [RenderedBlock]
        var scrollWidth: CGFloat
        var layoutWidth: CGFloat
        var offsetY: CGFloat
        var insetTop: CGFloat
        var contentHeight: CGFloat
        var edge: ReadingPosition.Edge?
    }
    private var settled: Settled?
    private var widthCheckScheduled = false
    /// The anchor last restored and the offset that gave — reused for the
    /// next width change while the reader has not scrolled away.
    private var restored: (anchor: ReadingAnchor, offsetY: CGFloat)?
    private weak var scrollView: UIScrollView?
    private weak var session: DocumentSession?
    private var pending: ReadingAnchor?
    private var pendingUntil = Date.distantPast
    private var didRestore = false
    private var generation = 0
    private let scrollWatcher = UserScrollWatcher()

    func attach(scrollView: UIScrollView, session: DocumentSession) {
        self.scrollView = scrollView
        self.session = session
        didRestore = false
        restored = nil
        offsetObservation = scrollView.observe(\.contentOffset) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.scrolled() }
        }
        session.registerPositionSource(owner: self) { [weak self] in self?.capture() }
        guard let anchor = session.readingAnchor else {
            generation += 1
            didRestore = true
            settle()
            return
        }
        beginRestoring(anchor)
    }

    /// Applies `anchor` now and again while the layout settles.
    private func beginRestoring(_ anchor: ReadingAnchor) {
        guard let scrollView else { return }
        scrollWatcher.watch(scrollView)
        generation += 1
        pending = anchor
        pendingUntil = Date().addingTimeInterval(Self.restoreDuration)
        let generation = generation
        for delay in restoreDelays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self, self.generation == generation else { return }
                self.applyPending()
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.restoreDuration) { [weak self] in
            guard let self, self.generation == generation, self.didRestore else { return }
            self.pending = nil
            self.settle()
        }
    }

    private static let restoreDuration: TimeInterval = 1.5

    func update(blocks newBlocks: [RenderedBlock]) {
        blocks = newBlocks
        checkWidthSoon()
    }

    /// On the next turn, when SwiftUI has passed on the whole layout change.
    private func checkWidthSoon() {
        guard !widthCheckScheduled else { return }
        widthCheckScheduled = true
        DispatchQueue.main.async { [weak self] in
            self?.widthCheckScheduled = false
            self?.checkWidth()
        }
    }

    private var widthIsSettled: Bool {
        guard let settled, let scrollView else { return false }
        return abs(settled.scrollWidth - scrollView.bounds.width) <= 0.5
            && abs(settled.layoutWidth - layoutWidth) <= 0.5
    }

    private func checkWidth() {
        guard scrollView != nil, settled != nil else { return }
        if widthIsSettled {
            if pending == nil { settle() }
        } else {
            let anchor = anchorBeforeWidthChange()
            settle()
            if let anchor { beginRestoring(anchor) }
        }
    }

    private func anchorBeforeWidthChange() -> ReadingAnchor? {
        // Another width step of the same transition: keep aiming at the
        // original passage.
        if let pending, !scrollWatcher.userScrolled { return pending }
        guard didRestore, let settled else { return nil }
        if let restored, abs(restored.offsetY - settled.offsetY) <= 1 { return restored.anchor }
        let position: ReadingPosition
        switch settled.edge {
        case .start: position = .start
        case .end: position = .end
        case nil:
            let map = RenderedBlockMap(blocks: settled.blocks)
            guard !map.isEmpty else { return nil }
            position = map.position(atY: settled.offsetY + settled.insetTop)
        }
        return ReadingAnchor(position: position, view: .preview, contentOffsetY: settled.offsetY,
                             textLength: Int(settled.contentHeight), selection: nil)
    }

    private func scrolled() {
        guard let scrollView, pending == nil, let settled else { return }
        // iPadOS 27 reports the new content height before the new width: an
        // offset seen in between must not be filed under the old layout.
        let heightIsSettled = abs(settled.contentHeight - scrollView.contentSize.height) <= 0.5
        if widthIsSettled, heightIsSettled { settle() } else { checkWidthSoon() }
    }

    private func settle() {
        guard let scrollView else { return }
        var edge: ReadingPosition.Edge?
        if scrollView.contentOffset.y <= scrollView.minOffsetY + 1 {
            edge = .start
        } else if scrollView.contentOffset.y >= scrollView.maxOffsetY - 1 {
            edge = .end
        }
        settled = Settled(
            blocks: blocks, scrollWidth: scrollView.bounds.width, layoutWidth: layoutWidth,
            offsetY: scrollView.contentOffset.y, insetTop: scrollView.adjustedContentInset.top,
            contentHeight: scrollView.contentSize.height, edge: edge)
    }

    func detach() {
        generation += 1
        offsetObservation = nil
        settled = nil
        restored = nil
        scrollWatcher.stop()
        session?.unregisterPositionSource(owner: self)
        pending = nil
        scrollView = nil
    }

    private func layoutChanged() {
        guard pending != nil else { return }
        let generation = generation
        // The scroll view takes over the new content size after this pass.
        DispatchQueue.main.async { [weak self] in
            guard let self, self.generation == generation else { return }
            self.applyPending()
        }
    }

    private func applyPending() {
        guard let anchor = pending, let scrollView, scrollView.window != nil else { return }
        guard Date() < pendingUntil || !didRestore else {
            pending = nil
            return
        }
        if didRestore, scrollView.isUserScrolling || scrollWatcher.userScrolled {
            pending = nil
            settle()
            return
        }
        scrollView.layoutIfNeeded()
        let map = RenderedBlockMap(blocks: blocks)
        guard !map.isEmpty else { return }
        let targetY: CGFloat
        if anchor.view == .preview, anchor.textLength == Int(scrollView.contentSize.height) {
            targetY = anchor.contentOffsetY
        } else {
            switch anchor.position.edge {
            case .start: targetY = scrollView.minOffsetY
            case .end: targetY = scrollView.maxOffsetY
            case nil:
                guard let y = map.y(for: anchor.position) else { return }
                targetY = y - scrollView.adjustedContentInset.top
            }
        }
        scrollView.scrollVertically(to: targetY)
        restored = (anchor, scrollView.contentOffset.y)
        didRestore = true
    }

    private func capture() -> ReadingAnchor? {
        guard didRestore, let scrollView, scrollView.window != nil else { return nil }
        let position: ReadingPosition
        if scrollView.contentOffset.y <= scrollView.minOffsetY + 1 {
            position = .start
        } else if scrollView.contentOffset.y >= scrollView.maxOffsetY - 1 {
            position = .end
        } else {
            let map = RenderedBlockMap(blocks: blocks)
            guard !map.isEmpty else { return nil }
            position = map.position(atY: scrollView.contentOffset.y + scrollView.adjustedContentInset.top)
        }
        return ReadingAnchor(
            position: position,
            view: .preview,
            contentOffsetY: scrollView.contentOffset.y,
            textLength: Int(scrollView.contentSize.height),
            selection: nil
        )
    }
}

/// Finds the `UIScrollView` behind the preview's SwiftUI `ScrollView` and
/// hands it to the controller — iOS 17 has no SwiftUI API to read and set a
/// scroll offset.
private struct PreviewScrollProbe: UIViewRepresentable {
    let controller: PreviewPositionController
    let session: DocumentSession

    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.controller = controller
        view.session = session
        return view
    }

    func updateUIView(_ view: ProbeView, context: Context) {}

    final class ProbeView: UIView {
        var controller: PreviewPositionController?
        weak var session: DocumentSession?

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            isHidden = true
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

        override func willMove(toWindow newWindow: UIWindow?) {
            if newWindow == nil { controller?.detach() }
            super.willMove(toWindow: newWindow)
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.window != nil, let session = self.session else { return }
                var ancestor = self.superview
                while let current = ancestor {
                    if let scrollView = current as? UIScrollView {
                        self.controller?.attach(scrollView: scrollView, session: session)
                        return
                    }
                    ancestor = current.superview
                }
                assertionFailure("PreviewScrollProbe: no UIScrollView around the preview")
            }
        }
    }
}

extension View {
    /// Paragraphs and headings report their text and position like tables
    /// and code blocks do. The styles repeat MarkdownUI's default (`.basic`)
    /// theme verbatim — its block styles cannot be wrapped from outside — so
    /// the rendering is unchanged.
    func reportingTextBlocks() -> some View {
        markdownBlockStyle(\.paragraph) { configuration in
            configuration.label
                .fixedSize(horizontal: false, vertical: true)
                .relativeLineSpacing(.em(0.15))
                .reportsRenderedBlock(text: configuration.content.renderPlainText())
                .markdownMargin(top: .zero, bottom: .em(1))
        }
        .markdownBlockStyle(\.heading1) { reportingHeading($0, size: 2) }
        .markdownBlockStyle(\.heading2) { reportingHeading($0, size: 1.5) }
        .markdownBlockStyle(\.heading3) { reportingHeading($0, size: 1.17) }
        .markdownBlockStyle(\.heading4) { reportingHeading($0, size: 1) }
        .markdownBlockStyle(\.heading5) { reportingHeading($0, size: 0.83) }
        .markdownBlockStyle(\.heading6) { reportingHeading($0, size: 0.67) }
    }
}

@MainActor
private func reportingHeading(_ configuration: BlockConfiguration, size: CGFloat) -> some View {
    configuration.label
        .reportsRenderedBlock(text: configuration.content.renderPlainText())
        .markdownMargin(top: .rem(1.5), bottom: .rem(1))
        .markdownTextStyle {
            FontWeight(.semibold)
            FontSize(.em(size))
        }
}
