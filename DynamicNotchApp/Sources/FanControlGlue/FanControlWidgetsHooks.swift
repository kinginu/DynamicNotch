#if os(macOS)
// Part of DynamicNotch's Fan Control glue (Sources/FanControlGlue/): host-specific
// glue on top of FanControlUI.
//
// "Pause When Widgets Are Hidden" (fan-control-integration.md (b-2)): the host's Widgets tab open /
// close hook (`FanControlWidgetsVisibility`) and the widgets' appear / disappear fallback
// (`FanControlWidgetPresence`, used by the Fan Control and Temperature widgets).

import Foundation
import FanControlCore
import FanControlKit
import FanControlUI

/// Host hook for "Pause When Widgets Are Hidden" (fan-control-integration.md (b)):
/// call `widgetsVisibilityChanged(isVisible:)` from the host's Widgets tab open / close
/// handling. Pausing is driven by the Widgets tab itself, not by the Fan Control widget's

/// always cleared when the Widgets tab opens again. Turning the setting off resumes
/// polling (`FanControlAlertCoordinator.syncManagerSettings`).
@MainActor
enum FanControlWidgetsVisibility {
    static func widgetsVisibilityChanged(isVisible: Bool) {
        // The host reports Widgets tab visibility; the widget's own appear/disappear becomes a fallback only.
        FanControlWidgetPresence.hostReportsVisibility = true
        let general = FanControlSettingKey.general.value
        FanControlManager.shared.setMonitoringPaused(!isVisible && general.isEnabled && general.pauseWhenWidgetsHidden)
    }
}

// MARK: - Presence (pause fallback)

/// How many Fan Control widgets are on screen (one per screen whose Widgets tab is open), and whether
/// the host reports Widgets tab visibility itself. `hostReportsVisibility` is meant to be set by the
/// host hook (`FanControlWidgetsVisibility.widgetsVisibilityChanged`, below —
/// one line: `FanControlWidgetPresence.hostReportsVisibility = true`); until then the widget's
/// fallback pause only fires when the last visible widget disappears.
/// Shared by the Fan Control and Temperature widgets (both need live readings).
@MainActor
enum FanControlWidgetPresence {
    static var visibleCount = 0
    static var hostReportsVisibility = false

    /// A Fan Control / Temperature widget appeared: count it and (when the feature is on) make
    /// sure monitoring runs and is not paused. With "Start Monitoring at Launch" off, monitoring
    /// starts the first time a widget is shown.
    static func widgetAppeared(isPreview: Bool) {
        if !isPreview { visibleCount += 1 }
        guard FanControlSettingKey.general.value.isEnabled else { return }
        let manager = FanControlManager.shared
        if !manager.isMonitoring {
            manager.startMonitoring()
        }
        manager.setMonitoringPaused(false)
    }

    /// Fallback only (fan-control-integration.md (b-2)): pausing is driven by the host's
    /// FanControlWidgetsVisibility hook, which sees every screen's Widgets tab. A widget's own disappear
    /// runs after that hook (the Widgets tab content fades out), so it must never re-pause while a
    /// Fan Control / Temperature widget is still shown on another screen, and it stays out of
    /// the way once a host has reported Widgets tab visibility.
    static func widgetDisappeared(isPreview: Bool) {
        guard !isPreview else { return }
        visibleCount = max(visibleCount - 1, 0)
        if FanControlSettingKey.general.value.pauseWhenWidgetsHidden,
           !hostReportsVisibility,
           visibleCount == 0 {
            FanControlManager.shared.setMonitoringPaused(true)
        }
    }
}
#endif
