import AppKit
import Carbon
import Foundation
import WindowArrangeCore

enum DesktopMode: String {
    case all
    case activeOnly
    case specific
}

struct MarginSettings: Equatable {
    var marginX: Double
    var marginY: Double
    var gap: Double
    var splitRatio: Double
}

@MainActor
final class SettingsModel: ObservableObject {
    @Published var config: Config
    @Published var runningApps: [String] = []
    @Published var selectedRunningApp: String = ""
    @Published var statusText: String = "Ready"
    @Published var previewOutput: String = ""
    @Published var desktopMode: DesktopMode = .activeOnly {
        didSet { syncDesktopScopeToConfig() }
    }
    @Published var selectedDesktops: Set<Int> = [1] {
        didSet { syncDesktopScopeToConfig() }
    }

    let configURL: URL
    private let hotKeyCenter = HotKeyCenter()

    init() {
        configURL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config/window-arrange/layouts.json")
        config = (try? Self.loadConfig(from: configURL)) ?? (try! Config.builtIn())
        normalizeConfig()
        refreshRunningApps()
        installHotKey()

        hotKeyCenter.onPressed = { [weak self] in
            self?.runArrange()
        }
    }

    var activeDesktopOnly: Bool {
        get { config.desktopScope?.activeDesktopOnly ?? true }
        set {
            config.desktopScope = DesktopScope(activeDesktopOnly: newValue)
            save()
        }
    }

    var desktopScopeBadge: String {
        switch desktopMode {
        case .all: return "All"
        case .activeOnly: return "Active"
        case .specific:
            let sorted = selectedDesktops.sorted()
            return sorted.isEmpty ? "None" : sorted.map { "\($0)" }.joined(separator: ", ")
        }
    }

    func toggleDesktop(_ n: Int) {
        if selectedDesktops.contains(n) {
            selectedDesktops.remove(n)
        } else {
            selectedDesktops.insert(n)
        }
    }

    private func syncDesktopScopeToConfig() {
        switch desktopMode {
        case .all:
            config.desktopScope = DesktopScope(activeDesktopOnly: false)
        case .activeOnly:
            config.desktopScope = DesktopScope(activeDesktopOnly: true)
        case .specific:
            // Store as activeOnly false; specific desktop filtering handled by CLI
            config.desktopScope = DesktopScope(activeDesktopOnly: false)
        }
        save()
    }

    var appRules: [AppRule] {
        get { config.appRules ?? [] }
        set {
            config.appRules = newValue
            save()
        }
    }

    var hotkeyText: String {
        config.hotkey?.displayText ?? "Set shortcut"
    }

    func setHotkey(_ hotkey: HotkeyConfig) {
        config.hotkey = hotkey
        save()
        installHotKey()
    }

    func clearHotkey() {
        config.hotkey = nil
        hotKeyCenter.unregister()
        save()
        statusText = "Hotkey cleared"
    }

    func addRule(appName: String? = nil, role: AppRole = .wide) {
        let name = (appName ?? selectedRunningApp).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            statusText = "Choose an app first"
            return
        }

        var rules = appRules
        if let index = rules.firstIndex(where: { $0.appName.caseInsensitiveCompare(name) == .orderedSame }) {
            rules[index].role = role
        } else {
            rules.append(AppRule(appName: name, role: role))
        }

        rules.sort { $0.appName.localizedCaseInsensitiveCompare($1.appName) == .orderedAscending }
        appRules = rules
        statusText = "Saved rule for \(name)"
    }

    func updateRule(_ rule: AppRule) {
        var rules = appRules
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else {
            return
        }
        rules[index] = rule
        appRules = rules
    }

    func deleteRule(_ rule: AppRule) {
        appRules = appRules.filter { $0.id != rule.id }
        statusText = "Removed \(rule.appName)"
    }
    
    func getMarginSettings(for key: String) -> MarginSettings {
        guard let layout = config.layouts[key],
              let wide = layout.wideFrame,
              let narrow = layout.narrowFrame else {
            return MarginSettings(marginX: 0.015, marginY: 0.018, gap: 0.008, splitRatio: 0.75)
        }
        let gap = narrow.x - (wide.x + wide.width)
        let split = wide.width / max(0.01, wide.width + narrow.width)
        return MarginSettings(marginX: wide.x, marginY: wide.y, gap: gap, splitRatio: split)
    }

    func setMarginSettings(for key: String, settings: MarginSettings) {
        var layout = config.layouts[key] ?? Layout()
        
        let mx = settings.marginX
        let my = settings.marginY
        let g = settings.gap
        let split = settings.splitRatio
        
        let totalWidth = 1.0 - (mx * 2) - g
        let wideW = totalWidth * split
        let narrowW = totalWidth * (1.0 - split)
        
        layout.wideFrame = RelativeFrame(x: mx, y: my, width: wideW, height: 1.0 - (my * 2))
        layout.narrowFrame = RelativeFrame(x: mx + wideW + g, y: my, width: narrowW, height: 1.0 - (my * 2))
        layout.fullscreenFrame = RelativeFrame(x: mx, y: my, width: 1.0 - (mx * 2), height: 1.0 - (my * 2))
        
        config.layouts[key] = layout
        save()
    }

    func refreshRunningApps() {
        let names = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }
            .compactMap(\.localizedName)
            .filter { !$0.isEmpty }
        runningApps = Array(Set(names)).sorted {
            $0.localizedCaseInsensitiveCompare($1) == .orderedAscending
        }
        if selectedRunningApp.isEmpty {
            selectedRunningApp = runningApps.first ?? ""
        }
    }

    func preview() {
        runBinary(arguments: ["list"], captureOutput: true) { [weak self] output, success in
            self?.previewOutput = output
            self?.statusText = success ? "Preview updated" : "Preview failed"
        }
    }

    func runArrange() {
        runBinary(arguments: ["apply"], captureOutput: true) { [weak self] output, success in
            self?.previewOutput = output
            self?.statusText = success ? "Layout applied" : "Apply failed"
        }
    }

    func save() {
        do {
            try FileManager.default.createDirectory(
                at: configURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(config)
            try data.write(to: configURL, options: .atomic)
        } catch {
            statusText = "Save failed: \(error.localizedDescription)"
        }
    }

    private func installHotKey() {
        guard let hotkey = config.hotkey else {
            hotKeyCenter.unregister()
            return
        }

        do {
            try hotKeyCenter.register(keyCode: hotkey.keyCode, modifiers: hotkey.carbonModifiers)
            statusText = "Hotkey active: \(hotkey.displayText)"
        } catch {
            statusText = error.localizedDescription
        }
    }

    private func runBinary(
        arguments: [String],
        captureOutput: Bool,
        completion: @escaping @MainActor (String, Bool) -> Void
    ) {
        save()
        guard let binaryURL = Self.findArrangerBinary() else {
            completion("Could not find window-arrange. Build or install the command-line tool first.", false)
            return
        }

        let configPath = configURL.path
        Task.detached {
            let process = Process()
            process.executableURL = binaryURL
            process.arguments = arguments + ["--config", configPath]

            let pipe = Pipe()
            if captureOutput {
                process.standardOutput = pipe
                process.standardError = pipe
            }

            do {
                try process.run()
                process.waitUntilExit()
                let data = captureOutput ? pipe.fileHandleForReading.readDataToEndOfFile() : Data()
                let output = String(data: data, encoding: .utf8) ?? ""
                await completion(output.trimmingCharacters(in: .whitespacesAndNewlines), process.terminationStatus == 0)
            } catch {
                await completion(error.localizedDescription, false)
            }
        }
    }

    private func normalizeConfig() {
        if config.desktopScope == nil {
            config.desktopScope = DesktopScope(activeDesktopOnly: true)
        }
        if config.appRules == nil {
            config.appRules = []
        }
        // Sync desktopMode from loaded config
        let active = config.desktopScope?.activeDesktopOnly ?? true
        desktopMode = active ? .activeOnly : .all
    }

    private static func loadConfig(from url: URL) throws -> Config {
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(Config.self, from: data)
    }

    private static func findArrangerBinary() -> URL? {
        let fileManager = FileManager.default
        let installed = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".local/bin/window-arrange")
        if fileManager.isExecutableFile(atPath: installed.path) {
            return installed
        }

        let executable = URL(fileURLWithPath: CommandLine.arguments[0])
        let sibling = executable.deletingLastPathComponent().appendingPathComponent("window-arrange")
        if fileManager.isExecutableFile(atPath: sibling.path) {
            return sibling
        }

        let projectDebug = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent(".build/debug/window-arrange")
        if fileManager.isExecutableFile(atPath: projectDebug.path) {
            return projectDebug
        }

        return nil
    }
}

extension HotkeyConfig {
    static func from(event: NSEvent) -> HotkeyConfig? {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard !flags.isDisjoint(with: [.command, .option, .control, .shift]) else {
            return nil
        }

        let key = keyName(for: event)
        guard !key.isEmpty else {
            return nil
        }

        var carbonModifiers: UInt32 = 0
        if flags.contains(.command) {
            carbonModifiers |= UInt32(cmdKey)
        }
        if flags.contains(.option) {
            carbonModifiers |= UInt32(optionKey)
        }
        if flags.contains(.control) {
            carbonModifiers |= UInt32(controlKey)
        }
        if flags.contains(.shift) {
            carbonModifiers |= UInt32(shiftKey)
        }

        let display = modifierDisplay(flags: flags) + key
        return HotkeyConfig(
            keyCode: UInt32(event.keyCode),
            carbonModifiers: carbonModifiers,
            displayText: display
        )
    }

    private static func modifierDisplay(flags: NSEvent.ModifierFlags) -> String {
        var parts: [String] = []
        if flags.contains(.control) {
            parts.append("Control")
        }
        if flags.contains(.option) {
            parts.append("Option")
        }
        if flags.contains(.shift) {
            parts.append("Shift")
        }
        if flags.contains(.command) {
            parts.append("Command")
        }
        return parts.isEmpty ? "" : parts.joined(separator: " ") + " "
    }

    private static func keyName(for event: NSEvent) -> String {
        let characters = event.charactersIgnoringModifiers ?? ""
        if characters.count == 1 {
            return characters.uppercased()
        }

        switch event.keyCode {
        case 36:
            return "Return"
        case 48:
            return "Tab"
        case 49:
            return "Space"
        case 51:
            return "Delete"
        case 53:
            return "Escape"
        case 123:
            return "Left"
        case 124:
            return "Right"
        case 125:
            return "Down"
        case 126:
            return "Up"
        default:
            return characters.uppercased()
        }
    }
}
