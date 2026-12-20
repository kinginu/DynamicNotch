// F9 (widget pages): the widget list of Settings ▸ Widgets ▸ Manage, with pages.
//
// Replaces WidgetsSettingsTabView's former `widgetList` (same rows, selection and add / remove).
// One page: exactly the previous list (drag to reorder). Several pages: one List section whose
// rows are a "Page n" header per page followed by its widgets, so `.onMove` can carry a widget
// across pages (WidgetPagesModel.moveRows); headers are not draggable. "Add Page" appends an empty
// page; a header's minus button removes its page (its widgets join the previous page).
import SwiftUI

struct NotchWidgetPagesSettingsList: View {
    @StoredSetting(.widgetsSettings) private var widgetsSettings
    @State private var navigation = WidgetsSettingsNavigation.shared

    private var selection: NotchWidget {
        navigation.widget ?? widgetsSettings.widgets.first ?? NotchWidget.allCases[0]
    }

    private var availableWidgets: [NotchWidget] {
        NotchWidget.allCases.filter { !widgetsSettings.widgets.contains($0) }
    }

    var body: some View {
        let pages = widgetsSettings.pages
        List(selection: Binding<NotchWidget?>(
            get: { selection },
            set: { navigation.widget = $0 }
        )) {
            Section {
                if pages.count == 1 && widgetsSettings.widgets.isEmpty {
                    Text("No widgets added")
                        .foregroundStyle(.secondary)
                }
                ForEach(WidgetPagesModel.rows(pages), id: \.self) { row in
                    switch row {
                    case .page(let p):
                        pageHeader(p, of: pages)
                            .moveDisabled(true)
                    case .item(let widget):
                        widgetRow(widget, active: true)
                            .tag(widget)
                    }
                }
                .onMove { from, to in
                    widgetsSettings.pages = WidgetPagesModel.moveRows(in: widgetsSettings.pages, fromOffsets: from, toOffset: to)
                }
                Button {
                    widgetsSettings.pages = WidgetPagesModel.addPage(widgetsSettings.pages)
                } label: {
                    Label("Add Page", systemImage: "plus.rectangle.on.rectangle")
                }
                .buttonStyle(.borderless)
                .help("Add a page of widgets to the Widgets tab (swipe or use the page dots to switch pages)")
                Text("Hold ⌥ and drag a widget to move it, or press and hold its header")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } header: {
                Text(pages.count > 1 ? "In the Widgets tab (drag between pages)" : "In the Widgets tab (drag to reorder)")
            }
            if !availableWidgets.isEmpty {
                Section {
                    ForEach(availableWidgets) { widget in
                        widgetRow(widget, active: false)
                            .tag(widget)
                    }
                } header: {
                    Text("Available")
                }
            }
        }
        .listStyle(.sidebar)
    }

    private func pageHeader(_ p: Int, of pages: [[NotchWidget]]) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "rectangle.split.3x1")
                .frame(width: 18)
                .foregroundStyle(.secondary)
            Text("Page \(p + 1)")
                .font(.subheadline.weight(.semibold))
            if pages[p].isEmpty {
                Text("Empty")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            Button {
                widgetsSettings.pages = WidgetPagesModel.removePage(p, from: widgetsSettings.pages)
            } label: {
                Image(systemName: "minus.circle")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .help(pages[p].isEmpty ? "Remove Page" : "Remove Page (its widgets move to the previous page)")
        }
        .padding(.top, p == 0 ? 0 : 6)
        .contentShape(Rectangle())
    }

    private func widgetRow(_ widget: NotchWidget, active: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: widget.icon)
                .frame(width: 18)
                .foregroundStyle(active ? Color.accentColor : .secondary)
            Text(LocalizedStringKey(widget.name))
                .foregroundStyle(active ? .primary : .secondary)
            Spacer()
            Button {
                active ? remove(widget) : add(widget)
            } label: {
                Image(systemName: active ? "minus.circle.fill" : "plus.circle.fill")
                    .foregroundStyle(active ? Color.red.opacity(0.85) : Color.green)
            }
            .buttonStyle(.plain)
            .help(active ? String(localized: "Remove from Widgets") : String(localized: "Add to Widgets"))
        }
        .contentShape(Rectangle())
    }

    /// Added widgets go to the last page; both go through `WidgetsSettings.pages` (shared with the
    /// detail pane's Add / Remove buttons in WidgetsSettingsTabView).
    private func add(_ widget: NotchWidget) {
        guard !widgetsSettings.widgets.contains(widget) else { return }
        widgetsSettings.addWidget(widget)
        navigation.widget = widget
    }

    private func remove(_ widget: NotchWidget) {
        widgetsSettings.removeWidget(widget)
    }
}
