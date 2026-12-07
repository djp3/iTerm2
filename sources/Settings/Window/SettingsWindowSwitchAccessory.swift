//
//  SettingsWindowSwitchAccessory.swift
//  iTerm2SharedARC
//
//  A button in the title bar of each Settings window that switches to the other one (the new
//  window or the classic one), turning the useNewSettingsWindow advanced setting on or off.
//

import AppKit

@objc(iTermSettingsWindowSwitchAccessory)
final class SettingsWindowSwitchAccessory: NSTitlebarAccessoryViewController {
    private let button: NSButton

    /// `toNewWindow` says which way it switches: from the classic window to the new one, or back.
    @objc(initSwitchingToNewWindow:)
    init(toNewWindow: Bool) {
        let title = toNewWindow
            ? String(localized: "Settings.Window.UseNewSettings",
                     defaultValue: "Use New Settings",
                     comment: "Button in the classic Settings window's title bar that switches to the new Settings window")
            : String(localized: "Settings.Window.UseClassicSettings",
                     defaultValue: "Use Classic Settings",
                     comment: "Button in the new Settings window's title bar that switches to the classic Settings window")
        button = NSButton(title: title, target: nil, action: nil)
        super.init(nibName: nil, bundle: nil)
        layoutAttribute = .right
        button.controlSize = .small
        button.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        button.bezelStyle = .rounded
        button.target = self
        button.action = toNewWindow ? #selector(switchToNewWindow(_:)) : #selector(switchToClassicWindow(_:))
    }

    required init?(coder: NSCoder) {
        it_fatalError("init(coder:) has not been implemented")
    }

    /// The room it takes in the title bar, for other accessories to leave.
    @objc var width: CGFloat {
        button.fittingSize.width + 2 * Self.margin
    }

    private static let margin: CGFloat = 6

    override func loadView() {
        let size = button.fittingSize
        let container = NSView(frame: NSRect(x: 0, y: 0, width: size.width + 2 * Self.margin, height: size.height + 8))
        // Its text level with the donate link's, which is 4 points from the top and shorter.
        button.frame = NSRect(x: Self.margin, y: 7.5, width: size.width, height: size.height)
        // At the top, as the donate link is, so they line up.
        button.autoresizingMask = [.minYMargin]
        container.addSubview(button)
        view = container
    }

    @objc private func switchToNewWindow(_ sender: Any?) {
        SettingsRouter.switchToNewWindow()
    }

    @objc private func switchToClassicWindow(_ sender: Any?) {
        SettingsRouter.switchToClassicWindow()
    }
}
