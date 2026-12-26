import Foundation
import SwiftUI
import Testing
import UIKit
@testable import md_Viewer

/// Contract of `WidthChangePositionKeeper` (T-2026-479): the passage at the
/// top of a text view survives a width change, on a real `UITextView`.
@MainActor
@Suite("Width change keeps the passage", .serialized)
struct WidthChangePositionTests {
    private static let narrow = CGRect(x: 0, y: 0, width: 360, height: 600)
    private static let wide = CGRect(x: 0, y: 0, width: 760, height: 500)

    private let window: UIWindow
    private let textView: FindableTextView

    init() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        window = UIWindow(windowScene: scene)
        window.rootViewController = UIViewController()
        window.isHidden = false
        textView = FindableTextView(frame: Self.narrow)
        textView.contentInsetAdjustmentBehavior = .never
        textView.font = .systemFont(ofSize: 17)
        textView.text = (1...200).map {
            "Paragraph \($0) begins here and is long enough to wrap onto several lines on a phone, so that a different width moves everything below it."
        }.joined(separator: "\n\n")
        window.rootViewController?.view.addSubview(textView)
        textView.layoutIfNeeded()
    }

    private func settle() async throws { try await Task.sleep(for: .seconds(1.3)) }

    private func resize(to frame: CGRect) async throws {
        textView.frame = frame
        textView.layoutIfNeeded()
        try await settle()
    }

    /// The paragraph number at the top edge.
    private func topParagraph() throws -> Int {
        let position = try #require(textView.closestPosition(
            to: CGPoint(x: 10, y: textView.contentOffset.y + 2)))
        let offset = textView.offset(from: textView.beginningOfDocument, to: position)
        let before = (textView.text as NSString).substring(to: min(offset + 1, textView.text.utf16.count))
        return before.components(separatedBy: "\n\n").count
    }

    @Test("the passage at the top stays, and repeated changes do not drift")
    func passageStays() async throws {
        textView.setContentOffset(CGPoint(x: 0, y: 6_000), animated: false)
        try await settle()
        let before = try topParagraph()
        #expect(before > 10)
        for _ in 1...3 {
            try await resize(to: Self.wide)
            #expect(try topParagraph() == before)
            try await resize(to: Self.narrow)
            #expect(try topParagraph() == before)
        }
        #expect(abs(textView.contentOffset.y - 6_000) < 40)
    }

    @Test("start stays start, end stays end")
    func edges() async throws {
        try await resize(to: Self.wide)
        #expect(textView.contentOffset.y <= 1)
        textView.setContentOffset(
            CGPoint(x: 0, y: textView.contentSize.height - textView.bounds.height), animated: false)
        try await settle()
        try await resize(to: Self.narrow)
        #expect(abs(textView.contentSize.height - textView.bounds.height - textView.contentOffset.y) <= 2)
    }

    @Test("text and selection are untouched")
    func invariant() async throws {
        let text = textView.text
        textView.selectedRange = NSRange(location: 900, length: 40)
        textView.setContentOffset(CGPoint(x: 0, y: 3_000), animated: false)
        try await resize(to: Self.wide)
        #expect(textView.text == text)
        #expect(textView.selectedRange == NSRange(location: 900, length: 40))
    }

    @Test("scrolling after a change gives the next change a new passage")
    func scrollingInBetween() async throws {
        textView.setContentOffset(CGPoint(x: 0, y: 3_000), animated: false)
        try await resize(to: Self.wide)
        textView.setContentOffset(CGPoint(x: 0, y: 6_000), animated: false)
        try await settle()
        let moved = try topParagraph()
        try await resize(to: Self.narrow)
        #expect(try topParagraph() == moved)
    }

    /// The document's text, open in the app.
    private func openSession(editing: Bool) async throws -> DocumentSession {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("width-\(UUID().uuidString).md")
        try textView.text.write(to: file, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: file) }
        textView.removeFromSuperview()
        let session = DocumentSession(source: .existing(file))
        session.loadIfNeeded()
        for _ in 0..<50 where !session.isLoaded { try await Task.sleep(for: .milliseconds(100)) }
        try #require(session.isLoaded)
        if editing { session.beginEditing() } else { session.isSelectingText = true }
        return session
    }

    /// Shows the document's own screen at `frame`.
    private func show(_ session: DocumentSession, frame: CGRect) async throws -> (UIViewController, UITextView) {
        let host = UIHostingController(rootView: NavigationStack {
            DocumentView(session: session, store: OpenDocumentsStore(defaults: nil),
                         imageAccessStore: ImageFolderAccessStore())
        })
        let root = try #require(window.rootViewController)
        root.addChild(host)
        host.view.frame = frame
        root.view.addSubview(host.view)
        host.didMove(toParent: root)
        window.makeKeyAndVisible()
        try await Task.sleep(for: .seconds(2))
        if session.isEditing {
            // The editor opens the keyboard and brings its caret into view
            // then. After a simulator start that takes several seconds.
            for _ in 0..<150 where KeyboardFrameTracker.shared.frame.height == 0 {
                try await Task.sleep(for: .milliseconds(100))
            }
            try #require(KeyboardFrameTracker.shared.frame.height > 0, "these tests need the on-screen keyboard")
        }
        try await settle()

        func find(_ view: UIView) -> UITextView? {
            (view as? UITextView) ?? view.subviews.lazy.compactMap(find).first
        }
        return (host, try #require(find(host.view)))
    }

    /// The paragraph number at the top edge of the app's text view.
    private func top(of shown: UITextView) throws -> Int {
        let y = shown.contentOffset.y + shown.adjustedContentInset.top + 6
        let position = try #require(shown.closestPosition(to: CGPoint(x: 10, y: y)))
        let offset = shown.offset(from: shown.beginningOfDocument, to: position)
        return (shown.text as NSString).substring(to: min(offset + 1, shown.text.utf16.count))
            .components(separatedBy: "Paragraph ").count
    }

    /// How much of the line at the top edge is above that edge.
    private func hiddenHeight(of shown: UITextView) throws -> CGFloat {
        let edge = shown.contentOffset.y + shown.adjustedContentInset.top
        let position = try #require(shown.closestPosition(to: CGPoint(x: 10, y: edge + 6)))
        return edge - shown.caretRect(for: position).minY
    }

    /// The app's own editor and text-selection screens, resized as a whole.
    @Test("the passage stays in the app's screens", arguments: [false, true])
    func passageStaysInTheApp(editing: Bool) async throws {
        let (host, shown) = try await show(openSession(editing: editing), frame: Self.narrow)
        shown.setContentOffset(CGPoint(x: 0, y: 6_000), animated: false)
        try await settle()
        let before = try top(of: shown)
        #expect((10...150).contains(before), "the test needs to be well inside the document")
        for round in 1...3 {
            for frame in [Self.wide, Self.narrow] {
                host.view.frame = frame
                host.view.layoutIfNeeded()
                try await settle()
                let now = try top(of: shown)
                #expect(abs(now - before) <= 1, "round \(round), width \(frame.width)")
            }
        }
    }

    /// Only the active tab has a view: switching to another document, folding
    /// there and coming back builds a new one at the other width.
    @Test("the passage stays when the width changes while another document is shown", arguments: [false, true])
    func widthChangesInAnotherTab(editing: Bool) async throws {
        let session = try await openSession(editing: editing)
        var frame = Self.narrow
        var (host, shown) = try await show(session, frame: frame)
        shown.setContentOffset(CGPoint(x: 0, y: 6_000), animated: false)
        if editing { shown.selectedRange = NSRange(location: 40, length: 5) }
        try await settle()
        shown.setContentOffset(CGPoint(x: 0, y: 6_000), animated: false)
        try await settle()
        let before = try top(of: shown)
        #expect((10...150).contains(before), "the test needs to be well inside the document")
        var previous = before
        for (step, next) in [Self.wide, Self.narrow, Self.narrow].enumerated() {
            let shownBefore = try hiddenHeight(of: shown)
            host.view.removeFromSuperview()
            host.removeFromParent()
            try await Task.sleep(for: .seconds(0.3))
            (host, shown) = try await show(session, frame: next)
            let now = try top(of: shown)
            #expect(abs(now - before) <= 1, "step \(step)")
            if next == frame {
                #expect(now == previous, "same width: same paragraph")
                #expect(abs(try hiddenHeight(of: shown) - shownBefore) <= 1, "same width: same line, to the point")
            }
            previous = now
            if editing { #expect(shown.selectedRange == NSRange(location: 40, length: 5), "step \(step)") }
            frame = next
        }
    }
}
