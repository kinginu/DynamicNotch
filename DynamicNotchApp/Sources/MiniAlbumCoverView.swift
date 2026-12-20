import Foundation
import AppKit
import SwiftUI
import Combine
import Observation
// closed-notch media artwork (leading side of the `.media` live activity). The row is
//   not hit-testable, so the original Button/hover handlers are dropped.
// Hierarchy: Color.clear (square box) > overlay(image fit | placeholder) > scaleEffect(quickPeekScaling)
//   > animation(bouncySmooth, value: concatenatedTrackId). The image never sizes the box, so the side width is fixed.

struct MiniAlbumCoverView: Equatable, View {

    private var mediaManager = MediaManager.shared

    // this screen's state (per-screen states); was DynamicNotchState.shared
    @Environment(\.dynamicNotchState) private var envDynamicNotchState
    private var dynamicNotchState: DynamicNotchState { envDynamicNotchState ?? .shared }

    @StoredSetting(.mediaLiveActivitySettings) private var settings

    var body: some View {
        let radius = min(max(settings.albumCornerRadius, 0), 10)
        let art = mediaManager.track.albumArtImage
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let art {
                    Image(nsImage: art)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                        .transition(.scaleAndBlur)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(Color.white.opacity(0.12))
                        Image(systemName: "music.note")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.nonShockingWhite)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                }
            }
            .scaleEffect(quickPeekScaling)  // quickPeekScaling from DynamicNotchState.quickPeeks
            .animation(.bouncySmooth, value: concatenatedTrackId)
    }

    // views hold only singletons/namespace; treat all instances as equal
    static func == (lhs: Self, rhs: Self) -> Bool { true }

    // MARK: - Quick Peek Scaling

    // 1.05 when the first quick peek is anchored .topLeading, else 1.0
    private var quickPeekScaling: Double {
        guard let quickPeeks = dynamicNotchState.quickPeeks else { return 1.0 }
        return quickPeeks.first?.anchor == .topLeading ? 1.05 : 1.0
    }

    // MARK: - Animation value

    private var concatenatedTrackId: String {
        let track = mediaManager.track
        return track.id + track.metaId + String(describing: track.isPlaying) + track.albumId + track.title
    }
}
