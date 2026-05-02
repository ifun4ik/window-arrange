import AppKit
import ApplicationServices
import CoreGraphics
import Foundation
import WindowArrangeCore

struct DisplayInfo {
    let id: CGDirectDisplayID
    let name: String
    let isBuiltin: Bool
    let isMain: Bool
    let bounds: CGRect
    let visibleFrame: CGRect

    var area: CGFloat {
        bounds.width * bounds.height
    }

    var signature: String {
        "\(id):\(isBuiltin):\(isMain):\(Int(bounds.minX)),\(Int(bounds.minY)),\(Int(bounds.width)),\(Int(bounds.height))"
    }
}

enum AppError: Error, CustomStringConvertible {
    case noDisplays
    case noLayout(String)
    case invalidArguments(String)
    case config(String)

    var description: String {
        switch self {
        case .noDisplays:
            "No active displays were found."
        case .noLayout(let key):
            "No layout named '\(key)' exists in the config."
        case .invalidArguments(let message):
            message
        case .config(let message):
            message
        }
    }
}

struct CLIOptions {
    var command = "apply"
    var configPath: String?
    var dryRun = false
    var force = false
    var interval: Double?
    var quiet = false
}

func usage() -> String {
    """
    Usage:
      window-arrange apply [--config PATH] [--dry-run]
      window-arrange watch [--config PATH] [--interval SECONDS]
      window-arrange list [--config PATH]
      window-arrange doctor [--config PATH]
      window-arrange write-config [--config PATH] [--force]

    What it does:
      - Detects whether an external display is active.
      - Applies the "external" or "internal" layout from the config.
      - Classifies visible windows by shape into wide and narrow columns.
      - Scales those two column groups onto the target display.

    Default config path:
      ~/.config/window-arrange/layouts.json
    """
}

func parseArguments(_ arguments: [String]) throws -> CLIOptions {
    var options = CLIOptions()
    var args = Array(arguments.dropFirst())

    if let first = args.first, !first.hasPrefix("-") {
        options.command = first
        args.removeFirst()
    }

    while let arg = args.first {
        args.removeFirst()
        switch arg {
        case "--config":
            guard let value = args.first else {
                throw AppError.invalidArguments("--config needs a path.")
            }
            options.configPath = value
            args.removeFirst()
        case "--dry-run":
            options.dryRun = true
        case "--force":
            options.force = true
        case "--interval":
            guard let value = args.first, let seconds = Double(value), seconds > 0 else {
                throw AppError.invalidArguments("--interval needs a positive number of seconds.")
            }
            options.interval = seconds
            args.removeFirst()
        case "--quiet":
            options.quiet = true
        case "--help", "-h":
            print(usage())
            exit(0)
        default:
            throw AppError.invalidArguments("Unknown argument: \(arg)")
        }
    }

    return options
}

func expandTilde(_ path: String) -> String {
    if path == "~" {
        return FileManager.default.homeDirectoryForCurrentUser.path
    }
    if path.hasPrefix("~/") {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return home + String(path.dropFirst())
    }
    return path
}

func defaultConfigURL() -> URL {
    FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent(".config/window-arrange/layouts.json")
}

func loadConfig(path: String?) throws -> (config: Config, source: String) {
    let requestedURL = path.map { URL(fileURLWithPath: expandTilde($0)) }
    let defaultURL = defaultConfigURL()
    let urlToRead = requestedURL ?? (FileManager.default.fileExists(atPath: defaultURL.path) ? defaultURL : nil)

    if let url = urlToRead {
        do {
            let data = try Data(contentsOf: url)
            let config = try JSONDecoder().decode(Config.self, from: data)
            return (config, url.path)
        } catch {
            throw AppError.config("Could not read config at \(url.path): \(error)")
        }
    }

    return (try Config.builtIn(), "built-in defaults")
}

func activeDisplays() throws -> [DisplayInfo] {
    let maxDisplays: UInt32 = 32
    var displayIDs = [CGDirectDisplayID](repeating: 0, count: Int(maxDisplays))
    var displayCount: UInt32 = 0
    let error = CGGetActiveDisplayList(maxDisplays, &displayIDs, &displayCount)
    guard error == .success else {
        throw AppError.config("CGGetActiveDisplayList failed with error \(error.rawValue).")
    }

    let screensByDisplayID = Dictionary(uniqueKeysWithValues: NSScreen.screens.compactMap { screen -> (CGDirectDisplayID, NSScreen)? in
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        guard let number = screen.deviceDescription[key] as? NSNumber else {
            return nil
        }
        return (CGDirectDisplayID(number.uint32Value), screen)
    })

    let displays = displayIDs.prefix(Int(displayCount)).map { id -> DisplayInfo in
        let bounds = CGDisplayBounds(id)
        let screen = screensByDisplayID[id]
        let visibleFrame = screen.map { axVisibleFrame(for: $0, displayBounds: bounds) } ?? bounds
        let name = screen?.localizedName ?? "Display \(id)"
        return DisplayInfo(
            id: id,
            name: name,
            isBuiltin: CGDisplayIsBuiltin(id) != 0,
            isMain: CGDisplayIsMain(id) != 0,
            bounds: bounds,
            visibleFrame: visibleFrame
        )
    }

    guard !displays.isEmpty else {
        throw AppError.noDisplays
    }
    return displays
}

func axVisibleFrame(for screen: NSScreen, displayBounds: CGRect) -> CGRect {
    let screenFrame = screen.frame
    let visibleFrame = screen.visibleFrame

    let leftInset = visibleFrame.minX - screenFrame.minX
    let rightInset = screenFrame.maxX - visibleFrame.maxX
    let topInset = screenFrame.maxY - visibleFrame.maxY
    let bottomInset = visibleFrame.minY - screenFrame.minY

    return CGRect(
        x: displayBounds.minX + leftInset,
        y: displayBounds.minY + topInset,
        width: displayBounds.width - leftInset - rightInset,
        height: displayBounds.height - topInset - bottomInset
    )
}

func selectedLayoutKey(for displays: [DisplayInfo]) -> String {
    displays.contains { !$0.isBuiltin } ? "external" : "internal"
}

func selectDisplay(from displays: [DisplayInfo], selector: DisplaySelector?) -> DisplayInfo {
    let selector = selector ?? .main

    switch selector {
    case .main:
        return displays.first { $0.isMain } ?? displays[0]
    case .builtin:
        return displays.first { $0.isBuiltin } ?? displays.first { $0.isMain } ?? displays[0]
    case .largest:
        return displays.max(by: { $0.area < $1.area }) ?? displays[0]
    case .largestExternal:
        return displays.filter { !$0.isBuiltin }.max(by: { $0.area < $1.area })
            ?? displays.first { $0.isMain }
            ?? displays[0]
    }
}

func accessibilityTrusted(prompt: Bool) -> Bool {
    let options = ["AXTrustedCheckOptionPrompt": prompt] as CFDictionary
    return AXIsProcessTrustedWithOptions(options)
}

struct WindowSnapshot {
    let app: NSRunningApplication
    let window: AXUIElement
    let title: String
    let frame: CGRect
    let sourceDisplay: DisplayInfo
    let group: AppRole
}

struct VisibleWindowRecord {
    let processIdentifier: pid_t
    let frame: CGRect
}

struct WindowController {
    let config: Config
    let dryRun: Bool
    let quiet: Bool

    var classification: ClassificationConfig {
        config.classification ?? ClassificationConfig()
    }

    var ignoredApps: Set<String> {
        Set((config.ignoredApps ?? [
            "Dock",
            "SystemUIServer",
            "Control Center",
            "Notification Center",
            "System Settings"
        ]).map { $0.lowercased() })
    }

    var activeDesktopOnly: Bool {
        config.desktopScope?.activeDesktopOnly ?? true
    }

    func apply(layout: Layout, display: DisplayInfo, displays: [DisplayInfo]) {
        let windows = classifiedWindows(displays: displays)
        guard !windows.isEmpty else {
            log("No wide/narrow windows matched the classifier.")
            return
        }

        let frontmostPID = NSWorkspace.shared.frontmostApplication?.processIdentifier

        for snapshot in windows {
            let windowLayoutKey = snapshot.sourceDisplay.isBuiltin ? "internal" : "external"
            let windowLayout = config.layouts[windowLayoutKey] ?? layout

            guard let relativeFrame = targetRelativeFrame(for: snapshot.group, layout: windowLayout) else {
                log("skip \(describe(snapshot)): layout has no \(snapshot.group.rawValue)Frame")
                continue
            }

            let target = relativeFrame.absolute(in: snapshot.sourceDisplay.visibleFrame)
            if dryRun {
                log("\(snapshot.group.rawValue) \(describe(snapshot)): \(format(snapshot.frame)) -> \(format(target)) on \(snapshot.sourceDisplay.name)")
            } else {
                set(window: snapshot.window, frame: target)
                log("moved \(snapshot.group.rawValue) \(describe(snapshot)) to \(format(target)) on \(snapshot.sourceDisplay.name)")
            }
        }

        if !dryRun, let frontmostPID,
           let frontmost = NSRunningApplication(processIdentifier: frontmostPID) {
            frontmost.activate(options: [])
        }
    }

    func classifiedWindows(displays: [DisplayInfo]) -> [WindowSnapshot] {
        let visibleRecords = activeDesktopOnly ? visibleWindowRecords() : nil

        return NSWorkspace.shared.runningApplications
            .filter { app in
                app.activationPolicy == .regular &&
                    !app.isHidden &&
                    !ignoredApps.contains(appName(app).lowercased())
            }
            .flatMap { app in
                appWindows(app).compactMap { window in
                    snapshot(for: window, app: app, displays: displays, visibleRecords: visibleRecords)
                }
            }
            .sorted { left, right in
                if left.group != right.group {
                    return roleSortRank(left.group) < roleSortRank(right.group)
                }
                let leftName = appName(left.app)
                let rightName = appName(right.app)
                if leftName != rightName {
                    return leftName < rightName
                }
                return left.title < right.title
            }
    }

    func snapshot(
        for window: AXUIElement,
        app: NSRunningApplication,
        displays: [DisplayInfo],
        visibleRecords: [VisibleWindowRecord]?
    ) -> WindowSnapshot? {
        guard stringAttribute(window, "AXRole") == "AXWindow" else {
            return nil
        }

        if let subrole = stringAttribute(window, "AXSubrole"),
           classification.ignoredSubroleSet.contains(subrole) {
            return nil
        }

        if boolAttribute(window, "AXMinimized") == true {
            return nil
        }

        guard let frame = windowFrame(window), frame.width > 1, frame.height > 1 else {
            return nil
        }

        if let visibleRecords,
           !matchesVisibleWindow(app: app, frame: frame, records: visibleRecords) {
            return nil
        }

        guard let sourceDisplay = sourceDisplay(for: frame, displays: displays) else {
            return nil
        }

        let visibleRatio = intersectionArea(frame, sourceDisplay.visibleFrame) / max(1, frame.width * frame.height)
        if visibleRatio < classification.minimumVisibleArea && !(classification.includeOffscreen && visibleRatio == 0) {
            return nil
        }

        let appRule = rule(for: app)
        if appRule?.role == .ignore {
            return nil
        }

        guard let group = appRule?.role == nil || appRule?.role == .auto
            ? classify(frame: frame, sourceDisplay: sourceDisplay)
            : appRule?.role else {
            return nil
        }

        return WindowSnapshot(
            app: app,
            window: window,
            title: windowTitle(window),
            frame: frame,
            sourceDisplay: sourceDisplay,
            group: group
        )
    }

    func classify(frame: CGRect, sourceDisplay: DisplayInfo) -> AppRole? {
        let visibleFrame = sourceDisplay.visibleFrame
        let widthRatio = frame.width / max(1, visibleFrame.width)
        let heightRatio = frame.height / max(1, visibleFrame.height)
        let minXRatio = (frame.minX - visibleFrame.minX) / max(1, visibleFrame.width)
        let midXRatio = (frame.midX - visibleFrame.minX) / max(1, visibleFrame.width)

        guard widthRatio >= classification.minimumWidth,
              heightRatio >= classification.minimumHeight else {
            return nil
        }

        let narrowByWidth = widthRatio <= classification.narrowMaxWidth
        let narrowByRightColumn = (minXRatio >= classification.rightColumnMinX || midXRatio >= classification.rightColumnMinX) &&
            widthRatio <= classification.rightColumnMaxWidth

        return (narrowByWidth || narrowByRightColumn) ? .narrow : .wide
    }

    func rule(for app: NSRunningApplication) -> AppRule? {
        let name = appName(app).lowercased()
        return config.appRules?.first { $0.appName.lowercased() == name }
    }

    func visibleWindowRecords() -> [VisibleWindowRecord]? {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]],
              !list.isEmpty else {
            return nil
        }

        let records = list.compactMap { info -> VisibleWindowRecord? in
            guard let pidNumber = info[kCGWindowOwnerPID as String] as? NSNumber,
                  let layerNumber = info[kCGWindowLayer as String] as? NSNumber,
                  let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                  let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary),
                  let pid = pid_t(exactly: pidNumber),
                  let layer = Int(exactly: layerNumber),
                  layer == 0,
                  frame.width > 1,
                  frame.height > 1 else {
                return nil
            }

            return VisibleWindowRecord(processIdentifier: pid, frame: frame)
        }

        return records.isEmpty ? nil : records
    }

    func matchesVisibleWindow(
        app: NSRunningApplication,
        frame: CGRect,
        records: [VisibleWindowRecord]
    ) -> Bool {
        records.contains { record in
            guard record.processIdentifier == app.processIdentifier else {
                return false
            }
            let overlap = intersectionArea(frame, record.frame)
            let smallerArea = max(1, min(frame.width * frame.height, record.frame.width * record.frame.height))
            return overlap / smallerArea > 0.72
        }
    }

    func sourceDisplay(for frame: CGRect, displays: [DisplayInfo]) -> DisplayInfo? {
        let ranked = displays
            .map { display in (display: display, area: intersectionArea(frame, display.visibleFrame)) }
            .sorted { $0.area > $1.area }

        if let best = ranked.first, best.area > 0 {
            return best.display
        }

        guard classification.includeOffscreen else {
            return nil
        }

        let center = CGPoint(x: frame.midX, y: frame.midY)
        return displays.min { left, right in
            distanceSquared(center, rectCenter(left.visibleFrame)) < distanceSquared(center, rectCenter(right.visibleFrame))
        }
    }

    func appWindows(_ app: NSRunningApplication) -> [AXUIElement] {
        let appElement = AXUIElementCreateApplication(app.processIdentifier)
        var value: CFTypeRef?
        let error = AXUIElementCopyAttributeValue(appElement, "AXWindows" as CFString, &value)
        guard error == .success, let windows = value as? [AXUIElement] else {
            return []
        }
        return windows
    }

    func windowSetSignature(displays: [DisplayInfo]) -> String {
        let grouped = Dictionary(grouping: classifiedWindows(displays: displays), by: { appName($0.app) })
        return grouped
            .map { "\($0.key):\($0.value.count)" }
            .sorted()
            .joined(separator: ",")
    }

    func targetRelativeFrame(for group: AppRole, layout: Layout) -> RelativeFrame? {
        switch group {
        case .auto:
            return nil
        case .wide:
            return layout.wideFrame
        case .narrow:
            return layout.narrowFrame
        case .fullscreen:
            return layout.fullscreenFrame ?? RelativeFrame(x: 0, y: 0, width: 1, height: 1)
        case .ignore:
            return nil
        }
    }

    func set(window: AXUIElement, frame: CGRect) {
        AXUIElementSetAttributeValue(window, "AXMinimized" as CFString, kCFBooleanFalse)

        var position = CGPoint(x: frame.minX, y: frame.minY)
        var size = CGSize(width: frame.width, height: frame.height)

        if let sizeValue = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(window, "AXSize" as CFString, sizeValue)
        }
        if let positionValue = AXValueCreate(.cgPoint, &position) {
            AXUIElementSetAttributeValue(window, "AXPosition" as CFString, positionValue)
        }
        if let sizeValue = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(window, "AXSize" as CFString, sizeValue)
        }
    }

    func describe(_ snapshot: WindowSnapshot) -> String {
        let title = snapshot.title.isEmpty ? "" : " \"\(truncated(snapshot.title, maxLength: 64))\""
        return "\(appName(snapshot.app))\(title)"
    }

    func log(_ message: String) {
        if !quiet {
            print(message)
        }
    }
}

func appName(_ app: NSRunningApplication) -> String {
    app.localizedName ?? "pid \(app.processIdentifier)"
}

func roleSortRank(_ role: AppRole) -> Int {
    switch role {
    case .wide:
        0
    case .narrow:
        1
    case .fullscreen:
        2
    case .auto:
        3
    case .ignore:
        4
    }
}

func windowTitle(_ window: AXUIElement) -> String {
    stringAttribute(window, "AXTitle") ?? ""
}

func stringAttribute(_ element: AXUIElement, _ attribute: String) -> String? {
    var value: CFTypeRef?
    let error = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
    guard error == .success else {
        return nil
    }
    return value as? String
}

func boolAttribute(_ element: AXUIElement, _ attribute: String) -> Bool? {
    var value: CFTypeRef?
    let error = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
    guard error == .success else {
        return nil
    }
    return (value as? NSNumber)?.boolValue
}

func windowFrame(_ window: AXUIElement) -> CGRect? {
    guard let position = pointAttribute(window, "AXPosition"),
          let size = sizeAttribute(window, "AXSize") else {
        return nil
    }
    return CGRect(origin: position, size: size)
}

func pointAttribute(_ element: AXUIElement, _ attribute: String) -> CGPoint? {
    var value: CFTypeRef?
    let error = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
    guard error == .success, let value,
          CFGetTypeID(value) == AXValueGetTypeID() else {
        return nil
    }

    let axValue = value as! AXValue
    var point = CGPoint.zero
    guard AXValueGetType(axValue) == .cgPoint,
          AXValueGetValue(axValue, .cgPoint, &point) else {
        return nil
    }
    return point
}

func sizeAttribute(_ element: AXUIElement, _ attribute: String) -> CGSize? {
    var value: CFTypeRef?
    let error = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
    guard error == .success, let value,
          CFGetTypeID(value) == AXValueGetTypeID() else {
        return nil
    }

    let axValue = value as! AXValue
    var size = CGSize.zero
    guard AXValueGetType(axValue) == .cgSize,
          AXValueGetValue(axValue, .cgSize, &size) else {
        return nil
    }
    return size
}

func intersectionArea(_ left: CGRect, _ right: CGRect) -> CGFloat {
    let intersection = left.intersection(right)
    if intersection.isNull || intersection.isEmpty {
        return 0
    }
    return intersection.width * intersection.height
}

func rectCenter(_ rect: CGRect) -> CGPoint {
    CGPoint(x: rect.midX, y: rect.midY)
}

func distanceSquared(_ left: CGPoint, _ right: CGPoint) -> CGFloat {
    let dx = left.x - right.x
    let dy = left.y - right.y
    return dx * dx + dy * dy
}

func truncated(_ value: String, maxLength: Int) -> String {
    guard value.count > maxLength else {
        return value
    }
    return String(value.prefix(maxLength - 1)) + "..."
}

func format(_ rect: CGRect) -> String {
    "x:\(Int(rect.minX)) y:\(Int(rect.minY)) w:\(Int(rect.width)) h:\(Int(rect.height))"
}

func apply(config: Config, options: CLIOptions, source: String) throws {
    let displays = try activeDisplays()
    let layoutKey = selectedLayoutKey(for: displays)
    guard let layout = config.layouts[layoutKey] else {
        throw AppError.noLayout(layoutKey)
    }
    let display = selectDisplay(from: displays, selector: layout.targetDisplay)

    if !options.quiet {
        print("config: \(source)")
        print("layout: \(layoutKey) -> \(display.name) (\(format(display.visibleFrame)))")
    }

    if !accessibilityTrusted(prompt: true) {
        print("macOS Accessibility permission is needed before windows can be inspected or moved.")
        print("Grant it in System Settings > Privacy & Security > Accessibility, then run this again.")
        return
    }

    let controller = WindowController(config: config, dryRun: options.dryRun, quiet: options.quiet)
    controller.apply(layout: layout, display: display, displays: displays)
}

func list(config: Config, source: String) throws {
    let displays = try activeDisplays()
    let layoutKey = selectedLayoutKey(for: displays)
    let layout = config.layouts[layoutKey]
    let display = layout.map { selectDisplay(from: displays, selector: $0.targetDisplay) }

    print("config: \(source)")
    print("selected layout: \(layoutKey)")
    if let display {
        print("target display: \(display.name)")
    }
    print("")
    print("displays:")
    for display in displays {
        let markers = [
            display.isMain ? "main" : nil,
            display.isBuiltin ? "built-in" : "external"
        ].compactMap { $0 }.joined(separator: ", ")
        print("- \(display.name) [\(markers)] visible \(format(display.visibleFrame))")
    }

    guard let layout else {
        print("")
        print("No matching layout named \(layoutKey).")
        return
    }

    if let wideFrame = layout.wideFrame, let display {
        print("")
        print("wide target: \(format(wideFrame.absolute(in: display.visibleFrame)))")
    }
    if let narrowFrame = layout.narrowFrame, let display {
        print("narrow target: \(format(narrowFrame.absolute(in: display.visibleFrame)))")
    }

    let trusted = accessibilityTrusted(prompt: false)
    guard trusted else {
        print("")
        print("Accessibility is not trusted yet, so windows cannot be classified.")
        return
    }

    let controller = WindowController(config: config, dryRun: true, quiet: true)
    let windows = controller.classifiedWindows(displays: displays)

    print("")
    print("classified windows:")
    if windows.isEmpty {
        print("- none")
        return
    }

    for window in windows {
        let windowLayoutKey = window.sourceDisplay.isBuiltin ? "internal" : "external"
        let windowLayout = config.layouts[windowLayoutKey] ?? layout ?? Layout()
        
        let target = controller
            .targetRelativeFrame(for: window.group, layout: windowLayout)?
            .absolute(in: window.sourceDisplay.visibleFrame)
        let targetText = target.map { " -> \(format($0))" } ?? ""

        print("- \(window.group.rawValue) \(controller.describe(window)): \(format(window.frame)) on \(window.sourceDisplay.name)\(targetText)")
    }
}

func doctor(config: Config, source: String) throws {
    let displays = try activeDisplays()
    let key = selectedLayoutKey(for: displays)
    print("config: \(source)")
    print("accessibility: \(accessibilityTrusted(prompt: false) ? "trusted" : "not trusted")")
    print("active displays: \(displays.count)")
    print("selected layout: \(key)")
    guard let layout = config.layouts[key] else {
        print("problem: config does not contain a '\(key)' layout")
        return
    }
    if layout.wideFrame == nil {
        print("problem: '\(key)' layout is missing wideFrame")
    }
    if layout.narrowFrame == nil {
        print("problem: '\(key)' layout is missing narrowFrame")
    }
}

func writeConfig(options: CLIOptions) throws {
    let url = URL(fileURLWithPath: expandTilde(options.configPath ?? defaultConfigURL().path))

    if FileManager.default.fileExists(atPath: url.path), !options.force {
        print("Config already exists at \(url.path). Use --force to overwrite it.")
        return
    }

    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try defaultConfigJSON.write(to: url, atomically: true, encoding: .utf8)
    print("Wrote \(url.path)")
}

func watch(config: Config, options: CLIOptions, source: String) throws {
    if !accessibilityTrusted(prompt: true) {
        print("Waiting for Accessibility permission. Grant it, then this watcher will continue.")
    }

    let interval = options.interval ?? config.pollIntervalSeconds ?? 2
    var lastSignature: String?

    while true {
        do {
            let displays = try activeDisplays()
            let key = selectedLayoutKey(for: displays)
            let layout = config.layouts[key]
            let display = layout.map { selectDisplay(from: displays, selector: $0.targetDisplay) }
            let controller = WindowController(config: config, dryRun: true, quiet: true)
            let runningSignature = accessibilityTrusted(prompt: false)
                ? controller.windowSetSignature(displays: displays)
                : ""
            let signature = ([key] + displays.map(\.signature) + [runningSignature]).joined(separator: "|")

            if signature != lastSignature {
                lastSignature = signature
                if accessibilityTrusted(prompt: true) {
                    try apply(config: config, options: options, source: source)
                } else {
                    print("Accessibility is still not trusted; will retry.")
                }
            } else if display == nil {
                print("No display selected for layout \(key).")
            }
        } catch {
            print("watch error: \(error)")
        }

        Thread.sleep(forTimeInterval: interval)
    }
}

do {
    let options = try parseArguments(CommandLine.arguments)

    switch options.command {
    case "apply":
        let loaded = try loadConfig(path: options.configPath)
        try apply(config: loaded.config, options: options, source: loaded.source)
    case "watch":
        let loaded = try loadConfig(path: options.configPath)
        try watch(config: loaded.config, options: options, source: loaded.source)
    case "list":
        let loaded = try loadConfig(path: options.configPath)
        try list(config: loaded.config, source: loaded.source)
    case "doctor":
        let loaded = try loadConfig(path: options.configPath)
        try doctor(config: loaded.config, source: loaded.source)
    case "write-config":
        try writeConfig(options: options)
    case "help":
        print(usage())
    default:
        throw AppError.invalidArguments("Unknown command: \(options.command)")
    }
} catch {
    fputs("error: \(error)\n\n\(usage())\n", stderr)
    exit(1)
}
