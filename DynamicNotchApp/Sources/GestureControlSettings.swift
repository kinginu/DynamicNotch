import Foundation
import AppKit
import SwiftUI
import Combine
import Observation
import Foundation

struct GestureControlSettings: Preferences, Codable, Equatable, Hashable {
    var allowGestures: Bool = true
    var controlMedia: Bool = true
    var controlOpenState: Bool = true
    var invertMediaGestures: Bool = false
    /// Dwell before hovering opens the closed notch; 0 opens at once.
    var hoverOpenDelayMilliseconds: Int = 150

    static let hoverOpenDelayChoices = [0, 100, 150, 200, 300, 500, 750, 1000]
    var hoverOpenDelay: TimeInterval { TimeInterval(max(0, hoverOpenDelayMilliseconds)) / 1000 }
    /// Share of the notch's width and height, centred, that opens it on hover; 100 is the whole notch.
    var hoverTriggerPercent: Int = 50

    static let hoverTriggerPercentChoices = [33, 50, 75, 100]
    var hoverTriggerScale: CGFloat { CGFloat(min(100, max(0, hoverTriggerPercent))) / 100 }

    // Preferences requires init(); defaults are the property initialisers
    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        allowGestures = try container.decodeIfPresent(Bool.self, forKey: .allowGestures) ?? true
        controlMedia = try container.decodeIfPresent(Bool.self, forKey: .controlMedia) ?? true
        controlOpenState = try container.decodeIfPresent(Bool.self, forKey: .controlOpenState) ?? true
        invertMediaGestures = try container.decodeIfPresent(Bool.self, forKey: .invertMediaGestures) ?? false
        hoverOpenDelayMilliseconds = try container.decodeIfPresent(Int.self, forKey: .hoverOpenDelayMilliseconds) ?? 150
        hoverTriggerPercent = try container.decodeIfPresent(Int.self, forKey: .hoverTriggerPercent) ?? 50
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(allowGestures, forKey: .allowGestures)
        try container.encode(controlMedia, forKey: .controlMedia)
        try container.encode(controlOpenState, forKey: .controlOpenState)
        try container.encode(invertMediaGestures, forKey: .invertMediaGestures)
        try container.encode(hoverOpenDelayMilliseconds, forKey: .hoverOpenDelayMilliseconds)
        try container.encode(hoverTriggerPercent, forKey: .hoverTriggerPercent)
    }

    enum CodingKeys: String, CodingKey, CustomStringConvertible, CustomDebugStringConvertible, Equatable, Hashable {
        case allowGestures
        case controlMedia
        case controlOpenState
        case invertMediaGestures
        case hoverOpenDelayMilliseconds
        case hoverTriggerPercent
    }
}
