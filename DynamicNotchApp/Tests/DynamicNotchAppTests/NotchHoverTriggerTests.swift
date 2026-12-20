// NotchHoverTrigger (where hovering the closed notch opens it) and NotchHoverOpenGate (the dwell).
import CoreGraphics
import Foundation
import Testing
@testable import DynamicNotchApp

@Suite("Notch hover trigger area")
struct NotchHoverTriggerAreaTests {
    // A 14-inch MacBook Pro notch, closed and without live activities.
    let notch = CGSize(width: 185, height: 32)
    let half: CGFloat = 0.5

    @Test("At 50% the area is half the notch, centred, from the top edge")
    func halfArea() {
        let footprint = CGSize(width: notch.width + 2 * 60, height: notch.height)
        let rect = NotchHoverTrigger.rect(footprint: footprint, notch: notch, scale: half)
        #expect(rect.width == 92.5)
        #expect(rect.height == 16)
        #expect(rect.minY == 0)
        #expect(rect.midX == footprint.width / 2)
    }

    @Test("At 100% the area is the whole notch")
    func wholeNotch() {
        let footprint = CGSize(width: notch.width + 2 * 60, height: notch.height)
        let rect = NotchHoverTrigger.rect(footprint: footprint, notch: notch, scale: 1)
        #expect(rect == CGRect(x: 60, y: 0, width: notch.width, height: notch.height))
        #expect(NotchHoverTrigger.contains(CGPoint(x: 61, y: 31), footprint: footprint, notch: notch, scale: 1))
    }

    @Test("The middle and the top edge are inside")
    func middleAndTop() {
        #expect(NotchHoverTrigger.contains(CGPoint(x: 92.5, y: 8), footprint: notch, notch: notch, scale: half))
        #expect(NotchHoverTrigger.contains(CGPoint(x: 92.5, y: 0), footprint: notch, notch: notch, scale: half))
        #expect(NotchHoverTrigger.contains(CGPoint(x: 92.5, y: -1), footprint: notch, notch: notch, scale: half))
    }

    @Test("At 50% the side and bottom edges are outside")
    func edges() {
        // the area spans x 46.25...138.75, y 0...16
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 1, y: 8), footprint: notch, notch: notch, scale: half))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 45, y: 8), footprint: notch, notch: notch, scale: half))
        #expect(NotchHoverTrigger.contains(CGPoint(x: 47, y: 8), footprint: notch, notch: notch, scale: half))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 140, y: 8), footprint: notch, notch: notch, scale: half))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: notch.width - 1, y: 8), footprint: notch, notch: notch, scale: half))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 92.5, y: 17), footprint: notch, notch: notch, scale: half))
        #expect(!NotchHoverTrigger.contains(CGPoint(x: 92.5, y: notch.height - 1), footprint: notch, notch: notch, scale: half))
    }

    @Test("Live activity wings are outside at every size")
    func wings() {
        let footprint = CGSize(width: notch.width + 2 * 60, height: notch.height)
        for percent in GestureControlSettings.hoverTriggerPercentChoices {
            let scale = CGFloat(percent) / 100
            #expect(!NotchHoverTrigger.contains(CGPoint(x: 30, y: 10), footprint: footprint, notch: notch, scale: scale))
            #expect(!NotchHoverTrigger.contains(CGPoint(x: footprint.width - 30, y: 10), footprint: footprint, notch: notch, scale: scale))
            #expect(NotchHoverTrigger.contains(CGPoint(x: footprint.width / 2, y: 5), footprint: footprint, notch: notch, scale: scale))
        }
    }

    @Test("A small notch or scale keeps the minimum area, never more than the notch")
    func clamp() {
        let min = NotchHoverTrigger.minimumSize
        let tiny = CGSize(width: 60, height: 20)
        let rect = NotchHoverTrigger.rect(footprint: tiny, notch: tiny, scale: 0.33)
        #expect(rect.width == min.width)
        #expect(rect.height == min.height)
        #expect(rect.midX == tiny.width / 2)
        #expect(rect.minY == 0)
        let smaller = CGSize(width: 20, height: 8)
        let whole = NotchHoverTrigger.rect(footprint: smaller, notch: smaller, scale: 0.33)
        #expect(whole == CGRect(origin: .zero, size: smaller))
        let over = NotchHoverTrigger.rect(footprint: notch, notch: notch, scale: 2)
        #expect(over == CGRect(origin: .zero, size: notch))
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

    @Test("Hover-open settings decode tolerantly; the delay choices cover instant to one second")
    func setting() throws {
        let old = try JSONDecoder().decode(GestureControlSettings.self, from: Data(#"{"allowGestures":false}"#.utf8))
        #expect(old.hoverOpenDelayMilliseconds == 150)
        #expect(old.hoverOpenDelay == 0.15)
        #expect(!old.allowGestures)
        #expect(GestureControlSettings.hoverOpenDelayChoices.first == 0)
        #expect(GestureControlSettings.hoverOpenDelayChoices.last == 1000)
        #expect(old.hoverTriggerPercent == 50)
        #expect(old.hoverTriggerScale == 0.5)
        #expect(GestureControlSettings.hoverTriggerPercentChoices == [33, 50, 75, 100])
        var s = GestureControlSettings()
        s.hoverOpenDelayMilliseconds = 500
        s.hoverTriggerPercent = 75
        let roundTrip = try JSONDecoder().decode(GestureControlSettings.self, from: JSONEncoder().encode(s))
        #expect(roundTrip == s)
    }
}

@Suite("Settings stepped slider")
struct SettingsStepSliderIndexTests {
    @Test("A stored choice maps to its own index")
    func exactChoices() {
        let choices = GestureControlSettings.hoverTriggerPercentChoices
        for (index, value) in choices.enumerated() {
            #expect(choices.settingsNearestIndex(to: value) == index)
        }
    }

    @Test("A value outside the choices maps to the nearest one, the first on a tie")
    func nearest() {
        let delays = GestureControlSettings.hoverOpenDelayChoices
        #expect(delays.settingsNearestIndex(to: 120) == 1)
        #expect(delays.settingsNearestIndex(to: 125) == 1)
        #expect(delays.settingsNearestIndex(to: -50) == 0)
        #expect(delays.settingsNearestIndex(to: 5000) == delays.count - 1)
        #expect(GestureControlSettings.hoverTriggerPercentChoices.settingsNearestIndex(to: 40) == 0)
        #expect(GestureControlSettings.hoverTriggerPercentChoices.settingsNearestIndex(to: 90) == 3)
        #expect([Int]().settingsNearestIndex(to: 10) == 0)
    }

    @Test("Both hover sliders run from the smallest choice to the largest")
    func order() {
        #expect(GestureControlSettings.hoverTriggerPercentChoices == GestureControlSettings.hoverTriggerPercentChoices.sorted())
        #expect(GestureControlSettings.hoverOpenDelayChoices == GestureControlSettings.hoverOpenDelayChoices.sorted())
    }
}
