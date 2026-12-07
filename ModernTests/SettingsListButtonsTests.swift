//
//  SettingsListButtonsTests.swift
//  ModernTests
//
//  The segmented + and − that stand in for a classic editor's square buttons in the new
//  Settings window.
//

import XCTest
@testable import iTerm2SharedARC

private final class Clicks: NSObject {
    var adds = 0
    var removes = 0
    var loads = 0

    @objc func add(_ sender: Any?) {
        adds += 1
    }

    @objc func remove(_ sender: Any?) {
        removes += 1
    }

    @objc func load(_ sender: Any?) {
        loads += 1
    }
}

final class SettingsListButtonsTests: XCTestCase {
    private let clicks = Clicks()
    private var container: NSView!
    private var add: NSButton!
    private var remove: NSButton!
    private var load: NSButton!

    override func setUp() {
        super.setUp()
        container = NSView(frame: NSRect(x: 0, y: 0, width: 500, height: 300))
        func square(_ frame: NSRect, image: NSImage.Name?, title: String, action: Selector) -> NSButton {
            let button = NSButton(frame: frame)
            button.bezelStyle = .smallSquare
            button.title = title
            if let image {
                button.image = NSImage(named: image)
            }
            button.target = clicks
            button.action = action
            container.addSubview(button)
            return button
        }
        add = square(NSRect(x: 20, y: 20, width: 23, height: 22), image: NSImage.addTemplateName, title: "", action: #selector(Clicks.add(_:)))
        remove = square(NSRect(x: 43, y: 20, width: 23, height: 22), image: NSImage.removeTemplateName, title: "", action: #selector(Clicks.remove(_:)))
        load = square(NSRect(x: 66, y: 20, width: 300, height: 22), image: nil, title: "Load Defaults", action: #selector(Clicks.load(_:)))
        load.autoresizingMask = [.width]
    }

    private func standIn() throws -> SettingsListButtons {
        let replaced = SettingsListButtons.replaceSquareButtons(in: container)
        XCTAssertEqual(replaced.count, 1)
        return try XCTUnwrap(replaced.first)
    }

    private func click(_ segment: SettingsListButtons.Segment, on control: SettingsListButtons) {
        control.selectedSegment = segment.rawValue
        control.sendAction(control.action, to: control.target)
    }

    func testReplacesThePairAndClicksThroughToIt() throws {
        let control = try standIn()
        XCTAssertTrue(add.isHidden)
        XCTAssertTrue(remove.isHidden)
        XCTAssertTrue(control.superview === container)
        XCTAssertEqual(control.frame.minX, 20)
        click(.add, on: control)
        click(.remove, on: control)
        click(.remove, on: control)
        XCTAssertEqual(clicks.adds, 1)
        XCTAssertEqual(clicks.removes, 2)
    }

    func testFollowsTheButtonsEnabledState() throws {
        remove.isEnabled = false
        let control = try standIn()
        XCTAssertTrue(control.isEnabled(.add))
        XCTAssertFalse(control.isEnabled(.remove))
        remove.isEnabled = true
        add.isEnabled = false
        XCTAssertTrue(control.isEnabled(.remove))
        XCTAssertFalse(control.isEnabled(.add))
    }

    func testTitledButtonAfterThePairFitsItsTitle() throws {
        let control = try standIn()
        XCTAssertEqual(load.bezelStyle, .push)
        XCTAssertLessThan(load.frame.width, 200)
        XCTAssertFalse(load.autoresizingMask.contains(.width))
        XCTAssertEqual(load.frame.minX, control.frame.maxX + 8)
        XCTAssertEqual(load.frame.midY, control.frame.midY, accuracy: 1)
    }

    func testLeavesOtherButtonsAlone() {
        let other = NSButton(frame: NSRect(x: 400, y: 200, width: 80, height: 22))
        other.bezelStyle = .smallSquare
        other.title = "Elsewhere"
        container.addSubview(other)
        _ = SettingsListButtons.replaceSquareButtons(in: container)
        XCTAssertEqual(other.bezelStyle, .smallSquare)
        XCTAssertEqual(other.frame, NSRect(x: 400, y: 200, width: 80, height: 22))
    }

    func testNestedPairsAreFound() throws {
        let outer = NSView(frame: container.frame)
        outer.addSubview(container)
        XCTAssertEqual(SettingsListButtons.replaceSquareButtons(in: outer).count, 1)
    }
}
