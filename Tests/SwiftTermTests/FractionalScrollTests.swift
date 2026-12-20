#if os(macOS)
import AppKit
import Testing
@testable import SwiftTerm

@MainActor
struct FractionalScrollTests {
    private func makeView() -> TerminalView {
        let view = TerminalView(frame: CGRect(x: 0, y: 0, width: 320, height: 160))
        view.feed(text: String(repeating: "line\r\n", count: 100))
        return view
    }

    @Test func reverseAtBottomAndHitTest() {
        let view = makeView()
        let buffer = view.terminal.displayBuffer
        let last = buffer.yDisp
        let height = view.cellDimension.height
        #expect(last > 0)
        view.scrollByPoints(height / 4)
        #expect(buffer.yDisp == last - 1)
        #expect(view.scrollInset == height * 0.75)
        let point = CGPoint(x: 2, y: view.frame.height - height / 2)
        #expect(view.calculateMouseHit(at: point).grid.row == last)
        view.scrollByPoints(-height / 4)
        #expect(buffer.yDisp == last)
        #expect(view.scrollInset == 0)
        #expect(!view.terminal.userScrolling)
    }

    @Test func partialLastRowKeepsCaretAndOnlyUncoveredMargin() {
        let view = makeView()
        let height = view.cellDimension.height
        view.setFrameSize(CGSize(width: 320, height: 8 * height + 4))
        view.feed(text: "\u{1b}[?25h\u{1b}[8;1H")
        view.updateCursorPosition()
        #expect(view.bottomMarginHeight == 4)
        #expect(view.caretView.superview === view)
        let bottom = view.caretView.frame.minY
        view.scrollByPoints(2)
        #expect(view.bottomMarginHeight == 2)
        #expect(view.caretView.superview === view)
        #expect(view.caretView.frame.minY == bottom - 2)
        view.scrollByPoints(4)
        #expect(view.bottomMarginHeight == 0)
        #expect(view.caretView.superview === view)
        view.scrollByPoints(height * 2)
        #expect(view.caretView.superview == nil)
    }

    @Test func clampsAndResetsOnProgrammaticNavigation() {
        let view = makeView()
        view.scrollByPoints(1_000_000)
        #expect(view.terminal.displayBuffer.yDisp == 0)
        #expect(view.scrollInset == 0)
        view.scrollByPoints(-2)
        #expect(view.scrollInset == 2)
        view.scrollTo(row: 0)
        #expect(view.scrollInset == 0)
        view.scrollByPoints(-1_000_000)
        #expect(!view.terminal.userScrolling)
    }
}
#endif
