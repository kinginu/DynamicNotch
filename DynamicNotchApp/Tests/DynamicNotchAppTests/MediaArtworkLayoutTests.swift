// MediaArtworkLayout: closed-notch artwork aspect and side width.
import CoreGraphics
import Testing
@testable import DynamicNotchApp

@Suite("Closed notch media artwork layout")
struct MediaArtworkLayoutTests {
    @Test("Square or unknown artwork keeps the previous width", arguments: [24.0, 32.0, 37.5])
    func square(height: Double) {
        let h = CGFloat(height)
        let expected = max(h, 24) + 8
        #expect(MediaArtworkLayout.sideWidth(notchHeight: h, imageSize: CGSize(width: 300, height: 300)) == expected)
        #expect(MediaArtworkLayout.sideWidth(notchHeight: h, imageSize: nil) == expected)
    }

    @Test("16:9 artwork fits beside the notch")
    func wide() {
        let h: CGFloat = 37
        let size = CGSize(width: 1280, height: 720)
        let aspect = MediaArtworkLayout.displayAspect(imageSize: size)
        #expect(abs(aspect - 16.0 / 9.0) < 0.0001)
        let side = MediaArtworkLayout.sideWidth(notchHeight: h, imageSize: size)
        let room = side - ClosedNotchActivityLayout.outerInset - ClosedNotchActivityLayout.innerInset
        #expect(room >= MediaArtworkLayout.artworkHeight(notchHeight: h) * aspect - 0.0001)
    }

    @Test("Aspect is clamped and invalid sizes fall back to square")
    func aspect() {
        #expect(MediaArtworkLayout.displayAspect(imageSize: CGSize(width: 9, height: 16)) == 1)
        #expect(MediaArtworkLayout.displayAspect(imageSize: CGSize(width: 300, height: 100)) == 2)
        #expect(MediaArtworkLayout.displayAspect(imageSize: .zero) == 1)
        #expect(MediaArtworkLayout.displayAspect(imageSize: CGSize(width: -4, height: 3)) == 1)
        #expect(MediaArtworkLayout.displayAspect(imageSize: CGSize(width: CGFloat.nan, height: 3)) == 1)
        #expect(MediaArtworkLayout.displayAspect(imageSize: CGSize(width: CGFloat.infinity, height: 3)) == 1)
    }

    @Test("Side width never shrinks as the aspect grows")
    func monotonic() {
        var last: CGFloat = 0
        for w in stride(from: 100.0, through: 400.0, by: 25.0) {
            let side = MediaArtworkLayout.sideWidth(notchHeight: 37, imageSize: CGSize(width: w, height: 100))
            #expect(side >= last)
            last = side
        }
    }
}
