// Where and when hovering the closed notch opens it: the trigger area (a centred share of the notch,
// Settings ▸ Gestures ▸ Hover area) and the dwell gate. Pure values, wired up in NotchView and NotchHover.
import CoreGraphics
import Foundation

enum NotchHoverTrigger {
    /// The area never shrinks below this, nor grows past the notch (notchless screens use a 200 × 24 pt one).
    static let minimumSize = CGSize(width: 40, height: 12)

    /// Trigger area in the closed footprint's local space (top-left origin, physical notch centred):
    /// `scale` of the notch's width and height, centred, its top the screen's top edge.
    static func rect(footprint: CGSize, notch: CGSize, scale: CGFloat) -> CGRect {
        let notchWidth = max(0, min(notch.width, footprint.width))
        let notchHeight = max(0, min(notch.height, footprint.height))
        let factor = min(1, max(0, scale))
        let width = min(notchWidth, max(minimumSize.width, notchWidth * factor))
        let height = min(notchHeight, max(minimumSize.height, notchHeight * factor))
        return CGRect(x: (footprint.width - width) / 2, y: 0, width: width, height: height)
    }

    /// Whether `point` (local space, see `rect`) is in the trigger area; points above the top edge count.
    static func contains(_ point: CGPoint, footprint: CGSize, notch: CGSize, scale: CGFloat) -> Bool {
        rect(footprint: footprint, notch: notch, scale: scale).contains(CGPoint(x: point.x, y: max(point.y, 0)))
    }
}

/// The dwell before a hover opens the closed notch. Times are seconds on one monotonic clock.
struct NotchHoverOpenGate: Equatable {
    /// When the pending open is due (nil: none pending).
    private(set) var deadline: TimeInterval?
    /// A mouse button was held during this hover (moving or resizing a window, clicking): no
    /// hover-open until the pointer has left the trigger area.
    private(set) var disarmed = false

    /// The pointer entered the trigger area; returns when to open (nil: not on this hover).
    mutating func enter(at now: TimeInterval, delay: TimeInterval, buttonsHeld: Bool) -> TimeInterval? {
        if buttonsHeld { disarmed = true }
        deadline = disarmed ? nil : now + max(0, delay)
        return deadline
    }

    /// The pointer left the trigger area: cancels the pending open and re-arms.
    mutating func exit() {
        deadline = nil
        disarmed = false
    }

    /// The dwell timer fired: true when the notch should open now (consumes the pending open).
    mutating func shouldOpen(at now: TimeInterval, inside: Bool, buttonsHeld: Bool) -> Bool {
        guard let due = deadline, !disarmed, inside else { return false }
        if buttonsHeld {
            disarmed = true
            deadline = nil
            return false
        }
        guard now >= due else { return false }
        deadline = nil
        return true
    }
}
