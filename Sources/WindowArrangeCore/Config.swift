import CoreGraphics
import Foundation

public let defaultConfigJSON = """
{
  "pollIntervalSeconds": 2,
  "ignoredApps": [
    "Dock",
    "SystemUIServer",
    "Control Center",
    "Notification Center",
    "System Settings"
  ],
  "desktopScope": {
    "activeDesktopOnly": true
  },
  "classification": {
    "narrowMaxWidthRatio": 0.42,
    "rightColumnMinXRatio": 0.56,
    "rightColumnMaxWidthRatio": 0.56,
    "minimumWidthRatio": 0.12,
    "minimumHeightRatio": 0.25,
    "minimumVisibleAreaRatio": 0.10,
    "includeOffscreenWindows": false,
    "ignoredSubroles": ["AXSystemDialog", "AXFloatingWindow"]
  },
  "appRules": [],
  "layouts": {
    "external": {
      "targetDisplay": "largestExternal",
      "wideFrame": { "x": 0.015, "y": 0.018, "width": 0.735, "height": 0.958 },
      "narrowFrame": { "x": 0.758, "y": 0.018, "width": 0.227, "height": 0.958 },
      "fullscreenFrame": { "x": 0.015, "y": 0.018, "width": 0.970, "height": 0.958 }
    },
    "internal": {
      "targetDisplay": "builtin",
      "wideFrame": { "x": 0.015, "y": 0.018, "width": 0.700, "height": 0.958 },
      "narrowFrame": { "x": 0.730, "y": 0.018, "width": 0.255, "height": 0.958 },
      "fullscreenFrame": { "x": 0.015, "y": 0.018, "width": 0.970, "height": 0.958 }
    }
  }
}
"""

public struct Config: Codable {
    public var pollIntervalSeconds: Double?
    public var ignoredApps: [String]?
    public var desktopScope: DesktopScope?
    public var classification: ClassificationConfig?
    public var hotkey: HotkeyConfig?
    public var appRules: [AppRule]?
    public var layouts: [String: Layout]

    public init(
        pollIntervalSeconds: Double? = nil,
        ignoredApps: [String]? = nil,
        desktopScope: DesktopScope? = nil,
        classification: ClassificationConfig? = nil,
        hotkey: HotkeyConfig? = nil,
        appRules: [AppRule]? = nil,
        layouts: [String: Layout]
    ) {
        self.pollIntervalSeconds = pollIntervalSeconds
        self.ignoredApps = ignoredApps
        self.desktopScope = desktopScope
        self.classification = classification
        self.hotkey = hotkey
        self.appRules = appRules
        self.layouts = layouts
    }

    public static func builtIn() throws -> Config {
        try JSONDecoder().decode(Config.self, from: Data(defaultConfigJSON.utf8))
    }
}

public struct DesktopScope: Codable {
    public var activeDesktopOnly: Bool?

    public init(activeDesktopOnly: Bool? = true) {
        self.activeDesktopOnly = activeDesktopOnly
    }
}

public struct HotkeyConfig: Codable, Equatable {
    public var keyCode: UInt32
    public var carbonModifiers: UInt32
    public var displayText: String

    public init(keyCode: UInt32, carbonModifiers: UInt32, displayText: String) {
        self.keyCode = keyCode
        self.carbonModifiers = carbonModifiers
        self.displayText = displayText
    }
}

public struct AppRule: Codable, Identifiable, Equatable {
    public var id: UUID
    public var appName: String
    public var role: AppRole

    public init(id: UUID = UUID(), appName: String, role: AppRole) {
        self.id = id
        self.appName = appName
        self.role = role
    }
}

public enum AppRole: String, Codable, CaseIterable, Identifiable {
    case auto
    case wide
    case narrow
    case fullscreen
    case ignore

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .auto:
            "Auto"
        case .wide:
            "Wide"
        case .narrow:
            "Narrow"
        case .fullscreen:
            "Full"
        case .ignore:
            "Ignore"
        }
    }
}

public struct Layout: Codable {
    public var targetDisplay: DisplaySelector?
    public var wideFrame: RelativeFrame?
    public var narrowFrame: RelativeFrame?
    public var fullscreenFrame: RelativeFrame?

    public init(
        targetDisplay: DisplaySelector? = nil,
        wideFrame: RelativeFrame? = nil,
        narrowFrame: RelativeFrame? = nil,
        fullscreenFrame: RelativeFrame? = nil
    ) {
        self.targetDisplay = targetDisplay
        self.wideFrame = wideFrame
        self.narrowFrame = narrowFrame
        self.fullscreenFrame = fullscreenFrame
    }
}

public enum DisplaySelector: String, Codable {
    case main
    case builtin
    case largest
    case largestExternal
}

public struct ClassificationConfig: Codable {
    public var narrowMaxWidthRatio: Double?
    public var rightColumnMinXRatio: Double?
    public var rightColumnMaxWidthRatio: Double?
    public var minimumWidthRatio: Double?
    public var minimumHeightRatio: Double?
    public var minimumVisibleAreaRatio: Double?
    public var includeOffscreenWindows: Bool?
    public var ignoredSubroles: [String]?

    public init(
        narrowMaxWidthRatio: Double? = nil,
        rightColumnMinXRatio: Double? = nil,
        rightColumnMaxWidthRatio: Double? = nil,
        minimumWidthRatio: Double? = nil,
        minimumHeightRatio: Double? = nil,
        minimumVisibleAreaRatio: Double? = nil,
        includeOffscreenWindows: Bool? = nil,
        ignoredSubroles: [String]? = nil
    ) {
        self.narrowMaxWidthRatio = narrowMaxWidthRatio
        self.rightColumnMinXRatio = rightColumnMinXRatio
        self.rightColumnMaxWidthRatio = rightColumnMaxWidthRatio
        self.minimumWidthRatio = minimumWidthRatio
        self.minimumHeightRatio = minimumHeightRatio
        self.minimumVisibleAreaRatio = minimumVisibleAreaRatio
        self.includeOffscreenWindows = includeOffscreenWindows
        self.ignoredSubroles = ignoredSubroles
    }

    public var narrowMaxWidth: CGFloat { CGFloat(narrowMaxWidthRatio ?? 0.42) }
    public var rightColumnMinX: CGFloat { CGFloat(rightColumnMinXRatio ?? 0.56) }
    public var rightColumnMaxWidth: CGFloat { CGFloat(rightColumnMaxWidthRatio ?? 0.56) }
    public var minimumWidth: CGFloat { CGFloat(minimumWidthRatio ?? 0.12) }
    public var minimumHeight: CGFloat { CGFloat(minimumHeightRatio ?? 0.25) }
    public var minimumVisibleArea: CGFloat { CGFloat(minimumVisibleAreaRatio ?? 0.10) }
    public var includeOffscreen: Bool { includeOffscreenWindows ?? false }
    public var ignoredSubroleSet: Set<String> {
        Set(ignoredSubroles ?? ["AXSystemDialog", "AXFloatingWindow"])
    }
}

public struct RelativeFrame: Codable, Equatable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public func absolute(in visibleFrame: CGRect) -> CGRect {
        let raw = CGRect(
            x: visibleFrame.minX + CGFloat(x) * visibleFrame.width,
            y: visibleFrame.minY + CGFloat(y) * visibleFrame.height,
            width: CGFloat(width) * visibleFrame.width,
            height: CGFloat(height) * visibleFrame.height
        )
        return CGRect(
            x: raw.origin.x.rounded(),
            y: raw.origin.y.rounded(),
            width: raw.width.rounded(),
            height: raw.height.rounded()
        )
    }
}
