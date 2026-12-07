//
//  SettingsListButtons.swift
//  iTerm2SharedARC
//
//  The + and − under a list in the new Settings window: one segmented control, as in the profile
//  list, rather than a pair of square buttons. A classic editor shown in the new window gets one
//  in place of its own square buttons (replaceSquareButtons(in:)); the classic window keeps them.
//

import AppKit

final class SettingsListButtons: NSSegmentedControl {
    enum Segment: Int {
        case add = 0
        case remove = 1
    }

    var onAdd: (() -> Void)?
    var onRemove: (() -> Void)?
    /// For a stand-in: what keeps it in step with the buttons it replaces.
    private var observations = [NSKeyValueObservation]()

    init(addName: String? = nil, removeName: String? = nil) {
        super.init(frame: .zero)
        segmentCount = 2
        trackingMode = .momentary
        let add = addName ?? String(localized: "Settings.ListButtons.Add",
                                    defaultValue: "Add",
                                    comment: "VoiceOver name of the + button under a list in Settings")
        let remove = removeName ?? String(localized: "Settings.ListButtons.Remove",
                                          defaultValue: "Remove",
                                          comment: "VoiceOver name of the − button under a list in Settings")
        setImage(NSImage(systemSymbolName: SFSymbol.plus.rawValue, accessibilityDescription: add),
                 forSegment: Segment.add.rawValue)
        setImage(NSImage(systemSymbolName: SFSymbol.minus.rawValue, accessibilityDescription: remove),
                 forSegment: Segment.remove.rawValue)
        setToolTip(add, forSegment: Segment.add.rawValue)
        setToolTip(remove, forSegment: Segment.remove.rawValue)
        target = self
        action = #selector(segmentClicked(_:))
    }

    required init?(coder: NSCoder) {
        it_fatalError("init(coder:) has not been implemented")
    }

    func setEnabled(_ enabled: Bool, for segment: Segment) {
        setEnabled(enabled, forSegment: segment.rawValue)
    }

    func isEnabled(_ segment: Segment) -> Bool {
        isEnabled(forSegment: segment.rawValue)
    }

    @objc private func segmentClicked(_ sender: NSSegmentedControl) {
        switch Segment(rawValue: sender.selectedSegment) {
        case .add:
            DLog("Add")
            onAdd?()
        case .remove:
            DLog("Remove")
            onRemove?()
        case nil:
            break
        }
    }

    // MARK: - Standing in for a classic editor's buttons

    /// Replaces each pair of square + and − buttons under `root` with a segmented control that
    /// clicks them, and is enabled when they are. A square button with a title just after the
    /// pair (Load Defaults, say) becomes an ordinary push button as wide as its title. Returns
    /// the stand-ins.
    @discardableResult
    static func replaceSquareButtons(in root: NSView) -> [SettingsListButtons] {
        var result = [SettingsListButtons]()
        for view in root.subviews {
            result += replaceSquareButtons(in: view)
        }
        let buttons = root.subviews.compactMap { $0 as? NSButton }.filter { !$0.isHidden && isSquare($0) }
        guard let add = buttons.first(where: { $0.image?.name() == NSImage.addTemplateName }),
              let remove = buttons.first(where: { $0.image?.name() == NSImage.removeTemplateName }),
              abs(add.frame.midY - remove.frame.midY) < 2 else {
            return result
        }
        let stand = SettingsListButtons(addName: add.accessibilityLabel(), removeName: remove.accessibilityLabel())
        stand.onAdd = { [weak add] in
            add?.performClick(nil)
        }
        stand.onRemove = { [weak remove] in
            remove?.performClick(nil)
        }
        stand.setEnabled(add.isEnabled, for: .add)
        stand.setEnabled(remove.isEnabled, for: .remove)
        stand.observations = [
            add.observe(\.isEnabled) { [weak stand] button, _ in
                stand?.setEnabled(button.isEnabled, for: .add)
            },
            remove.observe(\.isEnabled) { [weak stand] button, _ in
                stand?.setEnabled(button.isEnabled, for: .remove)
            },
        ]
        let pair = add.frame.union(remove.frame)
        stand.sizeToFit()
        stand.frame = NSRect(x: pair.minX,
                             y: (pair.midY - stand.frame.height / 2).rounded(),
                             width: stand.frame.width,
                             height: stand.frame.height)
        stand.autoresizingMask = add.autoresizingMask
        add.isHidden = true
        remove.isHidden = true
        root.addSubview(stand, positioned: .above, relativeTo: add)
        DLog("Replaced square buttons at \(pair) in \(root) with \(stand)")

        // Titled square buttons that followed the pair follow it still.
        var end = pair.maxX
        var x = stand.frame.maxX
        let followers = buttons.filter { $0 !== add && $0 !== remove && !$0.title.isEmpty }
            .sorted { $0.frame.minX < $1.frame.minX }
        for button in followers where abs(button.frame.minX - end) < 3 && abs(button.frame.midY - pair.midY) < 3 {
            end = button.frame.maxX
            button.bezelStyle = .push
            button.sizeToFit()
            button.autoresizingMask.remove(.width)
            button.frame.origin = NSPoint(x: x + 8, y: (pair.midY - button.frame.height / 2).rounded())
            x = button.frame.maxX
        }
        result.append(stand)
        return result
    }

    private static func isSquare(_ button: NSButton) -> Bool {
        [.smallSquare, .shadowlessSquare].contains(button.bezelStyle) && button.isBordered
    }
}
