//
//  EndToEndTestMacOSApp.swift
//  EndToEndTestMacOS
//
//  Created by 橋本純一 on 2026/12/20.
//

import AppKit
import SwiftUI

@main
struct EndToEndTestMacOSApp: App {
    @NSApplicationDelegateAdaptor(PanelController.self) private var controller

    var body: some Scene {
        MenuBarExtra("でかけどき", systemImage: "figure.walk") {
            Button("パネルを表示") { controller.show() }
            Button("パネルを隠す") { controller.hide() }
            Divider()
            Button("でかけどきを終了") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}

private final class DeparturePanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

@MainActor
private final class PanelController: NSObject, NSApplicationDelegate {
    private let panel = DeparturePanel(
        contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
        backing: .buffered, defer: false
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        let content = NSHostingView(rootView: ContentView(
            hide: { [weak self] in self?.hide() },
            announce: { [weak self] in self?.show() }
        ))
        panel.contentView = content
        panel.setContentSize(content.fittingSize)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        show()
    }

    func show() {
        if !panel.isVisible, let frame = NSScreen.main?.visibleFrame {
            panel.setFrameTopLeftPoint(NSPoint(x: frame.maxX - panel.frame.width - 18, y: frame.maxY - 16))
        }
        panel.orderFrontRegardless()
    }

    func hide() { panel.orderOut(nil) }
}
