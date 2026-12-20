// DEBUG-only DebugHooks commands of the Files tab and drops (registered with DebugCommandRegistry
// by DebugHooks.install).
//   filesadd:<path>[|<path>…] add file(s) through the drop code path (NotchDropController.handleDrop → Files)
//   filestext:<text>          drop a text clipping (materialized into a .txt item)
//   filesdrag[:<target>]      simulate a drag over the notch (mode .dragging; pointer over files|airdrop)
//   filesenddrag              end a simulated drag without dropping (→ closed)
//   filesselect:<index>       select item <index> (files order)
//   filesremove:<index>       remove item <index>
//   filesclear                remove everything
//   filesstate                print the Files contents / mode / live activities to stdout
#if DEBUG
import AppKit
import SwiftUI

extension DebugHooks {
    @MainActor static func registerCommandsC() {
        let r = DebugCommandRegistry.self
        for verb in ["filesadd", "filestext"] {
            r.register(verb, usage: verb == "filesadd" ? "filesadd:<path>[|<path>…]" : "filestext:<text>",
                       verb == "filesadd" ? "add file(s) through the drop code path" : "drop a text clipping (→ .txt item in Files)") { arg in
                let pasteboard = NSPasteboard(name: NSPasteboard.Name("dn.debug.drop.\(UUID().uuidString)"))
                pasteboard.clearContents()
                if verb == "filesadd" {
                    pasteboard.writeObjects(arg.split(separator: "|").map { URL(fileURLWithPath: String($0)) as NSURL })
                } else {
                    pasteboard.setString(arg, forType: .string)
                }
                guard let controller = NotchDropController.debugInstance else {
                    print("[DebugHooks-C] no NotchDropController"); return
                }
                controller.handleDrop(pasteboard: pasteboard, target: .files)
            }
        }
        r.register("filesdrag", usage: "filesdrag[:files|airdrop]", "simulate a drag over the notch") { arg in
            NotchDropController.debugInstance?.debugSimulateDrag(target: NotchDropTarget(rawValue: arg) ?? .files)
        }
        r.register("filesenddrag", "end a simulated drag without dropping") { _ in
            NotchDropController.debugInstance?.finish(close: true)
        }
        r.register("filesselect", usage: "filesselect:<index>", "select item <index> in Files") { arg in
            let filesStore = FilesStore.shared
            if let i = Int(arg), filesStore.files.indices.contains(i) { filesStore.selectFile(filesStore.files[i]) }
        }
        r.register("filesremove", usage: "filesremove:<index>", "remove item <index> from Files") { arg in
            let filesStore = FilesStore.shared
            if let i = Int(arg), filesStore.files.indices.contains(i) { filesStore.removeFile(filesStore.files[i]) }
        }
        r.register("filesclear", "remove everything from Files") { _ in
            FilesStore.shared.removeAll()
        }
        r.register("filesstate", "print the Files contents / mode / live activities to stdout") { _ in
            let filesStore = FilesStore.shared
            print("[DebugHooks-C] mode=\(DynamicNotchState.shared.mode.rawValue) files=\(filesStore.files.map(\.url.path)) "
                  + "items=\(filesStore.entries.count) selected=\(filesStore.selectedFiles.count) "
                  + "targets=\(NotchDropController.debugInstance?.viewModel.targetsCoords ?? [:]) coords=\(String(describing: NotchDropController.debugInstance?.viewModel.droppingCoords)) hovered=\(String(describing: NotchDropController.debugInstance?.viewModel.hoveredDropTargetID)) "
                  + "liveActivities=\(ActiveLiveActivitiesManager.shared.activeLiveActivities.map(\.id))")
            fflush(stdout)
        }
    }
}

extension NotchDropController {
    /// Pretends a drag hovers `target`: opens the notch in .dragging and puts droppingCoords at
    /// the target's centre once the targets have published their frames.
    func debugSimulateDrag(target: NotchDropTarget) {
        debugBeginDragging()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self, let frame = self.viewModel.targetsCoords[target.rawValue] else { return }
            self.viewModel.droppingCoords = CGPoint(x: frame.midX, y: frame.midY)
        }
    }
}
#endif
