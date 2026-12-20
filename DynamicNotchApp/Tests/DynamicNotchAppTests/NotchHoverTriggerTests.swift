// NotchHoverTrigger (where hovering the closed notch opens it) and NotchHoverOpenGate (the dwell).
import CoreGraphics
import Foundation
import Testing
@testable import DynamicNotchApp

@Suite("Notch hover trigger area")
struct NotchHoverTriggerAreaTests {
    // A 14-inch MacBook Pro notch, closed and without live activities.
    let notch = CGSize(width: 185, height: 32)

    @Test("The middle and the top edge are inside")
    func middleAndTop() {
        #expect(NotchHoverTrigger.contains(CGPoint(x: 92.5, y: 16), footprint: notch, notch: notch))
        #expect(NotchHoverTrigger.contains(CGPoint(x: 92.5, y: 0), footprint: notch, notch: notch))
        #expect(NotchHoverTrigger.contains(CGPoint(x: 92.5, y: -1), footprint: notch, notch: notch))
    }

    @Test("The side and bottom edges are outside")
    func edges() {
        let side = NotchHoverTrigger.sideInset, bottom = NotchHoverTrigger.bottomInset
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 1, y: 10), footprint: notch, notch: notch))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: side - 1, y: 10), footprint: notch, notch: notch))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: notch.width - 1, y: 10), footprint: notch, notch: notch))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 92.5, y: notch.height - 1), footprint: notch, notch: notch))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 92.5, y: notch.height - bottom + 0.5), footprint: notch, notch: notch))
        #expect(NotchHoverTrigger.contains(CGPoint(x: side + 1, y: notch.height - bottom - 1), footprint: notch, notch: notch))
    }

    @Test("Live activity wings are outside; the notch stays centred")
    func wings() {
        let footprint = CGSize(width: notch.width + 2 * 60, height: notch.height)
        let rect = NotchHoverTrigger.rect(footprint: footprint, notch: notch)
        #expect(rect.minX == 60 + NotchHoverTrigger.sideInset)
        #expect(rect.maxX == 60 + notch.width - NotchHoverTrigger.sideInset)
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 30, y: 10), footprint: footprint, notch: notch))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: footprint.width - 30, y: 10), footprint: footprint, notch: notch))
        #expect(NotchHoverTrigger.contains(CGPoint(x: footprint.width / 2, y: 10), footprint: footprint, notch: notch))
    }

    @Test("Insets are clamped so a small notch keeps a usable area")
    func clamp() {
        let min = NotchHoverTrigger.minimumSize
        let tiny = CGSize(width: 44, height: 14)
        let rect = NotchHoverTrigger.rect(footprint: tiny, notch: tiny)
        #expect(rect.width == min.width)
        #expect(rect.height == min.height)
        #expect(rect.midX == tiny.width / 2)
        let smaller = CGSize(width: 20, height: 8)
        let whole = NotchHoverTrigger.rect(footprint: smaller, notch: smaller)
        #expect(whole == CGRect(origin: .zero, size: smaller))
    }
}

@Suite("Notch hover-open dwell")
struct NotchHoverOpenGateTests {
    // binary-exact delays (0.25) so deadlines compare exactly
    @Test("Opens once the delay has passed, not before")
    func firesAfterDelay() {
        var gate = NotchHoverOpenGate()
        do { let ok = gate.enter(at: 10, delay: 0.25, buttonsHeld: false) == 10.25; #expect(ok) }
        do { let ok = !gate.shouldOpen(at: 10.1, inside: true, buttonsHeld: false); #expect(ok) }
        do { let ok = gate.shouldOpen(at: 10.25, inside: true, buttonsHeld: false); #expect(ok) }
        // consumed: a second fire does nothing
        do { let ok = !gate.shouldOpen(at: 10.3, inside: true, buttonsHeld: false); #expect(ok) }
    }

    @Test("Leaving before the delay cancels the open")
    func leaveCancels() {
        var gate = NotchHoverOpenGate()
        _ = gate.enter(at: 0, delay: 0.2, buttonsHeld: false)
        gate.exit()
        #expect(gate.deadline == nil)
        do { let ok = !gate.shouldOpen(at: 0.2, inside: true, buttonsHeld: false); #expect(ok) }
        // a pointer that is no longer inside at fire time does not open either
        _ = gate.enter(at: 1, delay: 0.2, buttonsHeld: false)
        do { let ok = !gate.shouldOpen(at: 1.2, inside: false, buttonsHeld: false); #expect(ok) }
    }

    @Test("Delay 0 opens at once")
    func instant() {
        var gate = NotchHoverOpenGate()
        do { let ok = gate.enter(at: 5, delay: 0, buttonsHeld: false) == 5; #expect(ok) }
        do { let ok = gate.shouldOpen(at: 5, inside: true, buttonsHeld: false); #expect(ok) }
    }

    @Test("A held mouse button blocks the open until the pointer leaves and comes back")
    func buttonHeld() {
        var gate = NotchHoverOpenGate()
        // held on entry (dragging a window up to the menu bar)
        do { let ok = gate.enter(at: 0, delay: 0.15, buttonsHeld: true) == nil; #expect(ok) }
        do { let ok = !gate.shouldOpen(at: 1, inside: true, buttonsHeld: false); #expect(ok) }
        // released while still inside: a new hover-in report alone does not re-arm
        do { let ok = gate.enter(at: 1, delay: 0.15, buttonsHeld: false) == nil; #expect(ok) }
        gate.exit()
        do { let ok = gate.enter(at: 2, delay: 0.25, buttonsHeld: false) == 2.25; #expect(ok) }
        do { let ok = gate.shouldOpen(at: 2.25, inside: true, buttonsHeld: false); #expect(ok) }

        // pressed during the dwell
        _ = gate.enter(at: 3, delay: 0.15, buttonsHeld: false)
        do { let ok = !gate.shouldOpen(at: 3.15, inside: true, buttonsHeld: true); #expect(ok) }
        #expect(gate.disarmed)
        do { let ok = !gate.shouldOpen(at: 4, inside: true, buttonsHeld: false); #expect(ok) }
    }

    @Test("Hover-open settings decode tolerantly and the choices cover instant to one second")
    func setting() throws {
        let old = try JSONDecoder().decode(GestureControlSettings.self, from: Data(#"{"allowGestures":false}"#.utf8))
        #expect(old.hoverOpenDelayMilliseconds == 150)
        #expect(old.hoverOpenDelay == 0.15)
        #expect(!old.allowGestures)
        #expect(GestureControlSettings.hoverOpenDelayChoices.first == 0)
        #expect(GestureControlSettings.hoverOpenDelayChoices.last == 1000)
        var s = GestureControlSettings()
        s.hoverOpenDelayMilliseconds = 500
        let roundTrip = try JSONDecoder().decode(GestureControlSettings.self, from: JSONEncoder().encode(s))
        #expect(roundTrip == s)
    }
}
