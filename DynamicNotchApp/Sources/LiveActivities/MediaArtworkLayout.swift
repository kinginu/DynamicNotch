import CoreGraphics

/// Geometry of the closed-notch media artwork: keeps the artwork's aspect ratio and widens the
/// side so the whole image stays left of the camera housing.
enum MediaArtworkLayout {
    /// Wider artwork is centre-cropped to this aspect; taller artwork is centre-cropped to a square.
    static let maxAspect: CGFloat = 2

    /// Width / height of the artwork box: 1 when the size is unknown or invalid, else clamped to 1...maxAspect.
    static func displayAspect(imageSize: CGSize?) -> CGFloat {
        guard let size = imageSize, size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0 else { return 1 }
        let aspect = size.width / size.height
        guard aspect.isFinite else { return 1 }
        return min(max(aspect, 1), maxAspect)
    }

    /// Artwork height inside the closed-notch row (the row has a vertical inset on both sides).
    static func artworkHeight(notchHeight: CGFloat) -> CGFloat {
        max(notchHeight - 2 * ClosedNotchActivityLayout.verticalInset, 0)
    }

    /// Side width: the previous square width, or wider when the artwork needs it.
    static func sideWidth(notchHeight: CGFloat, imageSize: CGSize?) -> CGFloat {
        let square = max(notchHeight, 24) + 8
        let aspect = displayAspect(imageSize: imageSize)
        let wide = ClosedNotchActivityLayout.outerInset + ClosedNotchActivityLayout.innerInset
            + artworkHeight(notchHeight: notchHeight) * aspect
        return max(square, wide)
    }
}
