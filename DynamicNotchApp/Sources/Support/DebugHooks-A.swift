// DEBUG-only DebugHooks commands of the Widgets settings / sample data (registered with
// DebugCommandRegistry by DebugHooks.install).
//   widgetstab:<general|widgets|dropArea>  select a tab of Settings ▸ Widgets
//   widgetsselect:<NotchWidget rawValue>   select a widget in Settings ▸ Widgets ▸ Manage (and show that tab)
//   widgetsset:<a,b,c>                     set WidgetsSettings.widgets (comma-separated raw values; empty = none)
//   samplenote:<text>                      insert a note (SwiftData)
//   sampletimer:<seconds>                  start a timer in WidgetsTimersStore.shared
//   deletesample:<title prefix>            delete notes whose title starts with the prefix
//   NOTE: the SwiftData store (~/Library/Application Support/default.store) is shared by every
//   instance, including the user's; delete sample data after testing.
#if DEBUG
import AppKit
import SwiftUI
import SwiftData

extension DebugHooks {
    @MainActor static func registerCommandsA() {
        let r = DebugCommandRegistry.self
        r.register("widgetstab", usage: "widgetstab:<general|widgets|dropArea>", "select a tab of Settings ▸ Widgets") { arg in
            if let tab = WidgetsSettingsNavigation.Tab(rawValue: arg) { WidgetsSettingsNavigation.shared.tab = tab }
        }
        r.register("widgetsselect", usage: "widgetsselect:<NotchWidget rawValue>", "select a widget in Settings ▸ Widgets ▸ Manage") { arg in
            if let widget = NotchWidget(rawValue: arg) {
                WidgetsSettingsNavigation.shared.tab = .widgets
                WidgetsSettingsNavigation.shared.widget = widget
            }
        }
        r.register("widgetsset", usage: "widgetsset:<a,b,c>", "set the Widgets tab's widgets (raw values; empty = none)") { arg in
            SettingsStore[.widgetsSettings].widgets = arg.split(separator: ",").compactMap { NotchWidget(rawValue: String($0)) }
        }
        r.register("samplenote", usage: "samplenote:<text>", "insert a note (SwiftData; \\n = newline)") { arg in
            #if !DN_CLT_HARNESS
            if let context = WidgetsModelContainer.shared?.mainContext {
                let note = Note()
                note.richText = NSAttributedString(string: arg.replacingOccurrences(of: "\\n", with: "\n"))
                context.insert(note)
                try? context.save()
            }
            #endif
        }
        r.register("deletesample", usage: "deletesample:<title prefix>", "delete notes whose title starts with the prefix") { arg in
            #if !DN_CLT_HARNESS
            if let context = WidgetsModelContainer.shared?.mainContext, !arg.isEmpty {
                for note in (try? context.fetch(FetchDescriptor<Note>())) ?? [] where note.title.hasPrefix(arg) {
                    context.delete(note)
                }
                try? context.save()
            }
            #endif
        }
        r.register("sampletimer", usage: "sampletimer:<seconds>", "start a timer in WidgetsTimersStore") { arg in
            WidgetsTimersStore.shared.add(label: "", totalSeconds: Int(arg) ?? 60)
        }
    }
}
#endif
