import Foundation
import AppKit
import SwiftUI
import Combine
import Observation

//   Image + Text, nonShockingWhite foreground, opacity, scaleAndBlur transition).
struct FilesEmptyView: View {
    var body: some View {
        // restyle (2026-10-20): folder.badge.plus (hierarchical) + subheadline, secondary.
        VStack(spacing: 6) {
            Image(systemName: "folder.badge.plus")
                .font(.title.weight(.regular))
                .symbolRenderingMode(.hierarchical)
            Text("Drop files here")
                .font(.subheadline.weight(.medium))
        }
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .combine)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .transition(.scaleAndBlur)
    }
}
