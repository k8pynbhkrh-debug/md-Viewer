import SwiftUI
import Testing
import UIKit
import UIKit.UIGestureRecognizerSubclass
@testable import md_Viewer

/// Contract of `CaretVisibilityKeeper` (T-2026-337, T-2026-479 item 7): while
/// typing, the caret line is above the keyboard — in the app's real editor.
@MainActor
@Suite("Caret stays above the keyboard", .serialized)
struct CaretVisibilityTests {
    private final class Host {
        let window: UIWindow
        let textView: UITextView
        init(window: UIWindow, textView: UITextView) {
            self.window = window
            self.textView = textView
        }
        /// Upper edge of the system's on-screen keyboard — asked of the
        /// system, not of the code under test.
        @MainActor var keyboardTop: CGFloat {
            guard let view = window.rootViewController?.view else { return 0 }
            view.layoutIfNeeded()
            return view.convert(view.keyboardLayoutGuide.layoutFrame, to: window).minY
        }
    }

    private static func lines(_ count: Int) -> String {
        (1...count).map { "Line \($0) of the document" }.joined(separator: "\n")
    }

    private func pause(_ seconds: Double) async throws { try await Task.sleep(for: .seconds(seconds)) }

    private func editor(_ text: String) async throws -> Host {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let store = OpenDocumentsStore(defaults: nil)
        let session = DocumentSession(source: .draft(initialText: text))
        window.rootViewController = UIHostingController(rootView: NavigationStack {
            DocumentView(session: session, store: store, imageAccessStore: ImageFolderAccessStore())
        })
        window.makeKeyAndVisible()
        try await pause(1.2)
        func find(_ view: UIView) -> UITextView? {
            if let text = view as? UITextView, text.isEditable { return text }
            return view.subviews.lazy.compactMap(find).first
        }
        let textView = try #require(find(window))
        textView.becomeFirstResponder()
        try await pause(1)
        let host = Host(window: window, textView: textView)
        // The first keyboard after a simulator start can take longer.
        for _ in 0..<50 where window.bounds.height - host.keyboardTop <= 150 { try await pause(0.1) }
        try #require(window.bounds.height - host.keyboardTop > 150,
                     "these tests need the on-screen keyboard (no hardware keyboard connected)")
        return host
    }

    /// Points by which the caret's lower edge is above the keyboard.
    private func air(_ host: Host) throws -> CGFloat {
        let end = try #require(host.textView.selectedTextRange?.end)
        let caret = host.textView.convert(host.textView.caretRect(for: end), to: host.window)
        return host.keyboardTop - caret.maxY
    }

    private func setCaret(_ host: Host, _ offset: Int) {
        host.textView.selectedRange = NSRange(location: offset, length: 0)
    }

    @Test("Return at the end, slowly and in bursts", arguments: [0.0, 0.03, 0.25])
    func returns(interval: Double) async throws {
        let host = try await editor(Self.lines(80))
        setCaret(host, host.textView.text.utf16.count)
        try await pause(0.3)
        for _ in 1...15 {
            host.textView.insertText("\n")
            if interval > 0 { try await pause(interval) }
        }
        try await pause(0.4)
        #expect(try air(host) >= 0)
    }

    @Test("short document growing past the keyboard")
    func growing() async throws {
        let host = try await editor("Start")
        setCaret(host, 5)
        for index in 1...40 {
            host.textView.insertText("\nx")
            try await pause(0.05)
            let gap = try air(host)
            #expect(gap >= 0, "line \(index)")
        }
    }

    @Test("wrapping at the end of the line")
    func wrapping() async throws {
        let host = try await editor(Self.lines(80))
        setCaret(host, host.textView.text.utf16.count)
        for _ in 1...60 { host.textView.insertText("word "); try await pause(0.02) }
        try await pause(0.3)
        #expect(try air(host) >= 0)
    }

    @Test("pasting a long text, at the end and in the middle", arguments: [false, true])
    func pasting(middle: Bool) async throws {
        let host = try await editor(Self.lines(400))
        let length = host.textView.text.utf16.count
        setCaret(host, middle ? length / 2 : length)
        try await pause(0.3)
        host.textView.insertText("\n" + String(repeating: "A long pasted paragraph that wraps several times. ", count: 200)
            + Self.lines(300))
        try await pause(0.6)
        #expect(try air(host) >= 0)
    }

    @Test("new lines in the middle of a long document")
    func middle() async throws {
        let host = try await editor(Self.lines(2_000))
        setCaret(host, host.textView.text.utf16.count / 2)
        try await pause(0.3)
        for _ in 1...20 { host.textView.insertText("\n"); try await pause(0.04) }
        try await pause(0.3)
        #expect(try air(host) >= 0)
    }

    @Test("the keyboard grows (suggestions, emoji) while typing")
    func keyboardGrows() async throws {
        let host = try await editor(Self.lines(80))
        setCaret(host, host.textView.text.utf16.count)
        host.textView.insertText("\n")
        try await pause(0.2)
        let before = host.keyboardTop
        host.textView.inputAccessoryView = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 90))
        host.textView.reloadInputViews()
        try await pause(0.8)
        #expect(host.keyboardTop < before - 40)
        #expect(try air(host) >= 0)
    }

    @Test("the editor opens while the keyboard is already up")
    func keyboardAlreadyUp() async throws {
        let first = try await editor("other tab")
        #expect(first.textView.isFirstResponder)
        let host = try await editor(Self.lines(80))
        setCaret(host, host.textView.text.utf16.count)
        for _ in 1...5 { host.textView.insertText("\n"); try await pause(0.05) }
        try await pause(0.3)
        #expect(try air(host) >= 0)
    }

    @Test("the editor's frame shrinks while the caret is at the end")
    func frameChangesAfterTyping() async throws {
        let host = try await editor(Self.lines(80))
        setCaret(host, host.textView.text.utf16.count)
        host.textView.insertText("\n")
        try await pause(0.3)
        let controller = try #require(host.window.rootViewController)
        controller.additionalSafeAreaInsets.top = 120
        try await pause(0.6)
        #expect(try air(host) >= 0)
    }

    /// `coasting`: the text is still moving when the first key is pressed.
    @Test("typing right after scrolling away", arguments: [false, true])
    func typingAfterScrolling(coasting: Bool) async throws {
        let host = try await editor(Self.lines(200))
        setCaret(host, host.textView.text.utf16.count)
        host.textView.insertText("\n")
        try await pause(1.2)
        host.textView.setContentOffset(CGPoint(x: 0, y: 200), animated: coasting)
        try await pause(0.1)
        for _ in 1...5 { host.textView.insertText("\n"); try await pause(0.1) }
        try await pause(0.5)
        #expect(try air(host) >= 0)
    }

    /// Folding / unfolding the iPhone Duo with the keyboard open. The caret
    /// line starts just above the keyboard; at the narrower width the text
    /// above it needs more lines and would push it behind the keyboard.
    @Test("the width changes while writing, at the end and in the middle", arguments: [false, true])
    func widthChangesWhileWriting(middle: Bool) async throws {
        let paragraph = "This paragraph is long enough to wrap onto several lines on a phone, so that a different width moves everything below it."
        let host = try await editor((1...80).map { "\($0). \(paragraph)" }.joined(separator: "\n\n"))
        let height = host.window.bounds.height
        let length = host.textView.text.utf16.count
        setCaret(host, middle ? length / 2 : length)
        for (step, width) in [760.0, 360, 760, 360].enumerated() {
            for _ in 1...3 { host.textView.insertText("\nword"); try await pause(0.05) }
            // Until the app no longer follows the typing: from here on only
            // the width change can bring the caret back.
            try await pause(1.3)
            #expect(try air(host) >= 0, "typing, step \(step)")
            // Just above the keyboard the caret line is lost most easily.
            host.textView.contentOffset.y -= try air(host) - 14
            try await pause(0.3)
            try #require((0...40).contains(try air(host)), "step \(step)")
            let before = host.textView.bounds.width
            host.window.frame = CGRect(x: 0, y: 0, width: width, height: height)
            host.window.layoutIfNeeded()
            try await pause(1.3)
            try #require(abs(host.textView.bounds.width - before) > 20, "the width must really change")
            try #require(host.textView.isFirstResponder)
            #expect(try air(host) >= 0, "width \(width), step \(step)")
            let end = try #require(host.textView.selectedTextRange?.end)
            #expect(host.textView.caretRect(for: end).minY
                    >= host.textView.contentOffset.y + host.textView.adjustedContentInset.top - 1,
                    "above the top edge, width \(width), step \(step)")
        }
    }

    /// Keyboard put away, scrolled on, another line tapped: the system focuses
    /// the editor first and places the caret afterwards. `parked`: it also
    /// reports the hidden keyboard as a frame below the screen.
    @Test("a line tapped after the keyboard was put away", arguments: [false, true])
    func tappingAfterDismissing(parked: Bool) async throws {
        let host = try await editor(Self.lines(200))
        setCaret(host, host.textView.text.utf16.count)
        host.textView.insertText("\n")
        try await pause(1.2)
        host.textView.resignFirstResponder()
        try await pause(1)
        if parked {
            let screen = host.window.screen
            NotificationCenter.default.post(
                name: UIResponder.keyboardDidChangeFrameNotification, object: screen,
                userInfo: [UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: CGRect(
                    x: 0, y: screen.bounds.height, width: screen.bounds.width, height: 300))])
        }
        #expect(KeyboardFrameTracker.shared.frame.isNull, "a hidden keyboard has no frame")
        host.textView.setContentOffset(CGPoint(x: 0, y: 600), animated: false)
        try await pause(0.3)
        // A line in the lowest part of the screen, where the keyboard will be.
        let point = CGPoint(x: 40, y: host.textView.bounds.maxY - 80)
        let tapped = try #require(host.textView.closestPosition(to: point))
        let offset = host.textView.offset(from: host.textView.beginningOfDocument, to: tapped)
        host.textView.becomeFirstResponder()
        try await pause(0.15)
        setCaret(host, offset)
        try await pause(1.5)
        try #require(host.window.bounds.height - host.keyboardTop > 150, "the keyboard must be back")
        #expect(host.textView.selectedRange.location == offset)
        #expect(try air(host) >= 0)
    }

    @Test("reading further up is not interrupted without typing")
    func scrollingUpStays() async throws {
        let host = try await editor(Self.lines(200))
        setCaret(host, host.textView.text.utf16.count)
        host.textView.insertText("\n")
        try await pause(1.2)
        host.textView.setContentOffset(CGPoint(x: 0, y: 200), animated: false)
        try await pause(1)
        #expect(abs(host.textView.contentOffset.y - 200) < 2)
    }

    /// The moment the app still follows the caret (T-2026-345). A UI test
    /// cannot swipe that fast, so the finger is played on the recognizer.
    @Test("a finger that scrolls away right after a key press wins")
    func scrollingAwayRightAfterTyping() async throws {
        let host = try await editor(Self.lines(200))
        setCaret(host, host.textView.text.utf16.count)
        try await pause(1.2)
        host.textView.insertText("x")
        try await pause(0.05)
        let finger = host.textView.panGestureRecognizer
        finger.state = .began
        finger.state = .changed
        // UIKit reports it on the next frame; a real finger is reported
        // before the text moves.
        try await pause(0.05)
        host.textView.setContentOffset(CGPoint(x: 0, y: 200), animated: false)
        try await pause(0.05)
        finger.state = .ended
        try await pause(1.5)
        #expect(abs(host.textView.contentOffset.y - 200) < 2)
    }

    @Test("a keyboard that changes or repeats itself does not end reading further up")
    func keyboardChangesWhileReading() async throws {
        let host = try await editor(Self.lines(200))
        setCaret(host, host.textView.text.utf16.count)
        host.textView.insertText("\n")
        try await pause(1.2)
        host.textView.setContentOffset(CGPoint(x: 0, y: 200), animated: false)
        try await pause(0.3)
        let frame = KeyboardFrameTracker.shared.frame
        NotificationCenter.default.post(
            name: UIResponder.keyboardDidChangeFrameNotification, object: nil,
            userInfo: [UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: frame)])
        try await pause(0.8)
        #expect(abs(host.textView.contentOffset.y - 200) < 2, "same keyboard reported again")
        let taller = CGRect(x: frame.minX, y: frame.minY - 60, width: frame.width, height: frame.height + 60)
        NotificationCenter.default.post(
            name: UIResponder.keyboardWillChangeFrameNotification, object: nil,
            userInfo: [UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: taller)])
        try await pause(0.8)
        #expect(abs(host.textView.contentOffset.y - 200) < 2, "taller keyboard")
        // Folding can take the keyboard away and bring it back.
        NotificationCenter.default.post(name: UIResponder.keyboardWillHideNotification, object: nil)
        try await pause(0.3)
        try #require(host.textView.isFirstResponder)
        NotificationCenter.default.post(
            name: UIResponder.keyboardWillChangeFrameNotification, object: nil,
            userInfo: [UIResponder.keyboardFrameEndUserInfoKey: NSValue(cgRect: frame)])
        try await pause(1.2)
        #expect(abs(host.textView.contentOffset.y - 200) < 2, "keyboard gone and back")
    }
}
