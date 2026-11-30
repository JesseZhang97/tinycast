import AppKit
import SwiftUI

struct GlassEffectView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        if #available(macOS 26.0, *) {
            return NSGlassEffectView()
        }
        let view = NSVisualEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        view.isEmphasized = false
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

/// Groups glass shapes so they can morph. macOS 15 has no glass container.
struct GlassGrouping<Content: View>: View {
    var spacing: CGFloat = 0
    @ViewBuilder var content: () -> Content

    var body: some View {
        if #available(macOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) { content() }
        } else {
            content()
        }
    }
}

/// The palette's square backdrop. Identity keeps the glass in the tree while the bar is compact.
struct PaletteGlassBackdrop: View {
    var isIdentity: Bool

    var body: some View {
        if #available(macOS 26.0, *) {
            Color.clear.glassEffect(isIdentity ? .identity : .regular, in: Rectangle())
        } else {
            GlassEffectView().opacity(isIdentity ? 0 : 1)
        }
    }
}
