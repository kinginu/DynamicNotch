import Foundation
import AppKit
import SwiftUI
import Combine
import Observation

//   transition, semibold system font, nonShockingWhite). Used by the Files tab header and by the
//   `.files` live activity (LiveActivityView calls it without arguments → live count).
struct FilesCountView: View {
    var count: Int? = nil

    var body: some View {
        HStack(spacing: 3) {
            Text("\(count ?? FilesStore.shared.files.count)")
                .contentTransition(.numericText())
                .monospacedDigit()
            Image(systemName: "doc.fill")
                .imageScale(.small)
        }
        .font(.system(size: 12, weight: .semibold, design: .default))
        .foregroundStyle(Color.nonShockingWhite)
        .fixedSize()
    }
}
