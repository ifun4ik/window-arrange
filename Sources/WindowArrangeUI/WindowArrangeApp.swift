import SwiftUI
import WindowArrangeCore

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    let model = SettingsModel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        
        let contentView = ContentView()
            .environmentObject(model)
        
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 340, height: 440),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered, defer: false)
        
        window.center()
        window.setFrameAutosaveName("Main Window")
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: contentView)
        window.setContentSize(window.contentView!.fittingSize)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.backgroundColor = .white
        window.isOpaque = true
        window.makeKeyAndOrderFront(nil)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            window.makeKeyAndOrderFront(nil)
        }
        return true
    }
}

@main
struct WindowArrangePreferencesApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

// MARK: - Root Layout

struct ContentView: View {
    @EnvironmentObject private var model: SettingsModel
    @State private var showingAppRules = false
    @State private var showingMargins = false
    @State private var showingAbout = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Desktop Scope
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Desktop scope")
                        .font(.system(size: 14, weight: .medium, design: .default))
                        .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                    Spacer()
                    Button(action: {
                        HapticManager.playClickHaptic()
                        showingAbout = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "info.circle")
                            Text("About")
                        }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                        .padding(.vertical, 3)
                        .padding(.horizontal, 8)
                        .background(Color.black.opacity(0.04))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .onHover { hover in
                        if hover { HapticManager.playLightHaptic() }
                    }
                }
                
                VStack(alignment: .leading, spacing: 1) {
                    RadioOption(label: "All desktops", isSelected: model.desktopMode == .all) {
                        model.desktopMode = .all
                    }
                    RadioOption(label: "Active desktop", isSelected: model.desktopMode == .activeOnly) {
                        model.desktopMode = .activeOnly
                    }
                    RadioOption(label: "Specific desktops", isSelected: model.desktopMode == .specific) {
                        model.desktopMode = .specific
                    }
                    
                    if model.desktopMode == .specific {
                        DesktopPickerRow()
                            .padding(.top, 4)
                            .padding(.bottom, 6)
                    }
                }
            }
            
            // App Rules
            VStack(alignment: .leading, spacing: 10) {
                Text("App rules")
                    .font(.system(size: 14, weight: .medium, design: .default))
                    .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                
                Button(action: { showingAppRules = true }) {
                    HStack {
                        Text("Configure app rules...")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                        Spacer()
                        Text("\(model.appRules.count) assigned")
                            .font(.system(size: 12))
                            .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color.black.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 1, x: 0, y: 1)
                    .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 2)
                }
                .buttonStyle(KowalskiButtonStyle())
                .sheet(isPresented: $showingAppRules) {
                    AppRulesView()
                        .environmentObject(model)
                }
            }
            
            // Layout Settings
            VStack(alignment: .leading, spacing: 10) {
                Text("Margins & Layout")
                    .font(.system(size: 14, weight: .medium, design: .default))
                    .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                
                Button(action: { showingMargins = true }) {
                    HStack {
                        Text("Configure margins...")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .stroke(Color.black.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 1, x: 0, y: 1)
                    .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 2)
                }
                .buttonStyle(KowalskiButtonStyle())
                .sheet(isPresented: $showingMargins) {
                    MarginsView()
                        .environmentObject(model)
                }
            }
            
            // Hotkey
            VStack(alignment: .leading, spacing: 10) {
                Text("Global hotkey")
                    .font(.system(size: 14, weight: .medium, design: .default))
                    .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                
                HotkeyInput()
            }
            
            Divider()
                .background(Color(red: 233/255, green: 233/255, blue: 233/255))
                .padding(.vertical, 2)
            
            // Status text
            if !model.statusText.isEmpty && model.statusText != "Ready" {
                Text(model.statusText)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(model.statusText.lowercased().contains("fail") ? Color.red : Color(red: 105/255, green: 105/255, blue: 105/255))
                    .lineLimit(1)
            }
            
            // Buttons
            HStack(spacing: 16) {
                Button("Clear hotkey") { model.clearHotkey() }
                    .buttonStyle(ClearButtonStyle())
                
                Button("Apply layout") { model.runArrange() }
                    .buttonStyle(SaveButtonStyle())
            }
        }
        .padding(16)
        .frame(width: 340)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color.white)
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
    }
}

// MARK: - Animations & Haptics

struct HapticManager {
    static func playLightHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .default)
    }
    
    static func playClickHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .default)
    }
}

struct HoverableButtonContent<Content: View>: View {
    let content: Content
    let isPressed: Bool
    @State private var isHovered = false
    
    var body: some View {
        content
            .scaleEffect(isPressed ? 0.98 : (isHovered ? 1.01 : 1))
            .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isPressed)
            .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isHovered)
            .onHover { hover in
                isHovered = hover
                if hover { HapticManager.playLightHaptic() }
            }
            .onChange(of: isPressed) { pressed in
                if pressed { HapticManager.playClickHaptic() }
            }
    }
}

struct KowalskiButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        HoverableButtonContent(content: configuration.label, isPressed: configuration.isPressed)
    }
}

// MARK: - Components

struct GlitchSegmentedControl: View {
    @Binding var selection: String
    let options: [(String, String)]
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.0) { option in
                SegmentButton(
                    label: option.1,
                    isSelected: selection == option.0,
                    action: { selection = option.0 }
                )
            }
        }
        .padding(4)
        .background(Color(red: 240/255, green: 240/255, blue: 240/255))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.08), lineWidth: 1))
    }
}

struct SegmentButton: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovered = false
    
    var body: some View {
        Button(action: {
            HapticManager.playClickHaptic()
            action()
        }) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isSelected ? Color(red: 27/255, green: 27/255, blue: 27/255) : Color(red: 105/255, green: 105/255, blue: 105/255))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(isSelected ? Color.white : (isHovered ? Color.black.opacity(0.04) : Color.clear))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(isSelected ? Color.black.opacity(0.12) : Color.clear, lineWidth: 1)
                )
                .shadow(color: isSelected ? Color.black.opacity(0.08) : .clear, radius: 1, x: 0, y: 1)
        }
        .buttonStyle(.plain)
        .onHover { hover in
            isHovered = hover
            if hover && !isSelected { HapticManager.playLightHaptic() }
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isSelected)
        .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isHovered)
    }
}

struct RadioOption: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticManager.playClickHaptic()
            action()
        }) {
            HStack(spacing: 10) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(LinearGradient(colors: [Color(red: 48/255, green: 149/255, blue: 254/255), Color(red: 2/255, green: 117/255, blue: 244/255)], startPoint: .top, endPoint: .bottom))
                            .frame(width: 14, height: 14)
                            .overlay(Circle().stroke(Color(red: 3/255, green: 118/255, blue: 244/255), lineWidth: 1))
                            .shadow(color: Color(red: 3/255, green: 118/255, blue: 244/255).opacity(0.3), radius: 0.5, x: 0, y: 0.5)
                            .shadow(color: Color(red: 3/255, green: 118/255, blue: 244/255).opacity(0.2), radius: 2, x: 0, y: 1.5)
                            .shadow(color: Color(red: 3/255, green: 118/255, blue: 244/255).opacity(0.15), radius: 4, x: 0, y: 3)
                            .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1).offset(y: 0.5).mask(Circle()))
                        Circle()
                            .fill(Color.white)
                            .frame(width: 6, height: 6)
                            .shadow(color: Color(red: 3/255, green: 118/255, blue: 244/255), radius: 0.5, x: 0, y: 0)
                    } else {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().stroke(Color(red: 27/255, green: 27/255, blue: 27/255).opacity(0.1), lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.08), radius: 1, x: 0, y: 1)
                            .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 2)
                    }
                }
                
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(isSelected ? Color(red: 27/255, green: 27/255, blue: 27/255) : Color(red: 105/255, green: 105/255, blue: 105/255))
                
                Spacer()
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(KowalskiButtonStyle())
    }
}

struct DesktopPickerRow: View {
    @EnvironmentObject private var model: SettingsModel
    let maxDesktops = 6

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...maxDesktops, id: \.self) { n in
                let isOn = model.selectedDesktops.contains(n)
                Button("\(n)") {
                    model.toggleDesktop(n)
                }
                .font(.system(size: 12, weight: .medium))
                .frame(width: 28, height: 28)
                .background(isOn ? Color(red: 27/255, green: 27/255, blue: 27/255) : Color.white)
                .foregroundStyle(isOn ? Color.white : Color(red: 105/255, green: 105/255, blue: 105/255))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isOn ? Color.clear : Color.black.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 1, x: 0, y: 1)
                .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 2)
                .buttonStyle(KowalskiButtonStyle())
            }
        }
        .padding(.leading, 24)
    }
}

struct RolePill: View {
    let role: AppRole
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(role.label)
                .font(.system(size: 10, weight: .medium))
                .fixedSize(horizontal: true, vertical: false)
                .foregroundStyle(isSelected ? Color(red: 27/255, green: 27/255, blue: 27/255) : Color(red: 105/255, green: 105/255, blue: 105/255))
                .padding(.vertical, 4)
                .padding(.horizontal, 6)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .stroke(isSelected ? Color(red: 3/255, green: 118/255, blue: 244/255) : Color.black.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(isSelected ? 0.15 : 0.08), radius: 1, x: 0, y: 1)
                .shadow(color: Color.black.opacity(isSelected ? 0.1 : 0.04), radius: 3, x: 0, y: 2)
        }
        .buttonStyle(KowalskiButtonStyle())
    }
}

struct KeyGlyphView: View {
    let key: String
    
    var glyph: String {
        switch key.lowercased() {
        case "command", "cmd", "⌘": return "⌘"
        case "option", "opt", "alt", "⌥": return "⌥"
        case "shift", "⇧": return "⇧"
        case "control", "ctrl", "⌃": return "⌃"
        case "return", "enter", "↩": return "↩"
        case "delete", "backspace", "⌫": return "⌫"
        case "escape", "esc", "⎋": return "⎋"
        default: return key.uppercased()
        }
    }
    
    var body: some View {
        Text(glyph)
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
            .padding(.horizontal, 5)
            .padding(.vertical, 3)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color(red: 27/255, green: 27/255, blue: 27/255).opacity(0.12), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.08), radius: 0.5, x: 0, y: 1)
    }
}

struct HotkeyInput: View {
    @EnvironmentObject private var model: SettingsModel
    @State private var isRecording = false
    
    var body: some View {
        ZStack {
            Button(action: { isRecording = true }) {
                HStack(spacing: 4) {
                    if isRecording {
                        Text("Press shortcut...")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color.blue)
                    } else if model.hotkeyText.isEmpty {
                        Text("None")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                    } else {
                        let keys = model.hotkeyText.split(separator: " ").map(String.init)
                        ForEach(keys, id: \.self) { key in
                            KeyGlyphView(key: key)
                        }
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(isRecording ? Color(red: 27/255, green: 27/255, blue: 27/255) : Color.black.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 1, x: 0, y: 1)
                .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 2)
            }
            .buttonStyle(KowalskiButtonStyle())
            
            KeyCaptureView(isRecording: $isRecording) { hotkey in
                model.setHotkey(hotkey)
                isRecording = false
            }
            .frame(width: 1, height: 1)
            .opacity(0.01)
        }
    }
}

// MARK: - Button Styles

struct ClearButtonContent<Content: View>: View {
    let content: Content
    let isPressed: Bool
    @State private var isHovered = false
    
    var body: some View {
        content
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
            .frame(maxWidth: .infinity)
            .frame(height: 32)
            .background(isHovered ? Color(red: 245/255, green: 245/255, blue: 245/255) : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color.black.opacity(0.12), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(isHovered ? 0.1 : 0.08), radius: isHovered ? 2 : 1, x: 0, y: isHovered ? 2 : 1)
            .shadow(color: Color.black.opacity(isHovered ? 0.06 : 0.04), radius: isHovered ? 4 : 3, x: 0, y: isHovered ? 3 : 2)
            .scaleEffect(isPressed ? 0.98 : (isHovered ? 1.01 : 1))
            .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isPressed)
            .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isHovered)
            .onHover { hover in
                isHovered = hover
                if hover { HapticManager.playLightHaptic() }
            }
            .onChange(of: isPressed) { pressed in
                if pressed { HapticManager.playClickHaptic() }
            }
    }
}

struct ClearButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ClearButtonContent(content: configuration.label, isPressed: configuration.isPressed)
    }
}

struct SaveButtonContent<Content: View>: View {
    let content: Content
    let isPressed: Bool
    @State private var isHovered = false
    
    var body: some View {
        content
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(height: 32)
            .background(
                LinearGradient(colors: [
                    isHovered ? Color(red: 58/255, green: 159/255, blue: 255/255) : Color(red: 48/255, green: 149/255, blue: 254/255),
                    isHovered ? Color(red: 12/255, green: 127/255, blue: 254/255) : Color(red: 2/255, green: 117/255, blue: 244/255)
                ], startPoint: .top, endPoint: .bottom)
            )
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color(red: 3/255, green: 118/255, blue: 244/255), lineWidth: 1)
            )
            .shadow(color: Color(red: 3/255, green: 118/255, blue: 244/255).opacity(isHovered ? 0.4 : 0.3), radius: isHovered ? 2 : 1, x: 0, y: isHovered ? 2 : 1)
            .shadow(color: Color(red: 3/255, green: 118/255, blue: 244/255).opacity(isHovered ? 0.3 : 0.25), radius: isHovered ? 4 : 3, x: 0, y: isHovered ? 3 : 2)
            .shadow(color: Color(red: 3/255, green: 118/255, blue: 244/255).opacity(isHovered ? 0.2 : 0.15), radius: isHovered ? 8 : 6, x: 0, y: isHovered ? 5 : 4)
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    .offset(y: 0.5)
                    .mask(RoundedRectangle(cornerRadius: 6, style: .continuous))
            )
            .scaleEffect(isPressed ? 0.98 : (isHovered ? 1.01 : 1))
            .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isPressed)
            .animation(.spring(response: 0.25, dampingFraction: 0.65, blendDuration: 0), value: isHovered)
            .onHover { hover in
                isHovered = hover
                if hover { HapticManager.playLightHaptic() }
            }
            .onChange(of: isPressed) { pressed in
                if pressed { HapticManager.playClickHaptic() }
            }
    }
}

struct SaveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        SaveButtonContent(content: configuration.label, isPressed: configuration.isPressed)
    }
}

// MARK: - App Rules View

struct AppRulesView: View {
    @EnvironmentObject private var model: SettingsModel
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    
    var filteredApps: [String] {
        if searchText.isEmpty {
            return model.runningApps
        } else {
            return model.runningApps.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 0) {
                    let apps = filteredApps
                    ForEach(Array(apps.enumerated()), id: \.element) { index, appName in
                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                AppIconView(appName: appName)
                                    .frame(width: 24, height: 24)
                                
                                Text(appName)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                                    .lineLimit(1)
                                
                                Spacer()
                                
                                HStack(spacing: 4) {
                                    let currentRole = model.appRules.first(where: { $0.appName == appName })?.role
                                    ForEach(AppRole.allCases) { role in
                                        RolePill(role: role, isSelected: currentRole == role) {
                                            model.addRule(appName: appName, role: role)
                                        }
                                    }
                                }
                            }
                            .padding(10)
                            .background(Color.white)
                            
                            if index < apps.count - 1 {
                                Divider()
                            }
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.12), lineWidth: 1))
                .padding(.horizontal, 16)
                .padding(.top, 98)
                .padding(.bottom, 16)
            }
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("App Rules")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                    Spacer()
                    Button("Done") { dismiss() }
                        .buttonStyle(.plain)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.blue)
                }
                .padding()
                
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                    TextField("Search active apps...", text: $searchText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13, weight: .medium))
                }
                .padding(10)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.12), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.08), radius: 1, x: 0, y: 1)
                .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 2)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .background(
                VStack(spacing: 0) {
                    Color(red: 250/255, green: 250/255, blue: 250/255)
                    LinearGradient(
                        colors: [
                            Color(red: 250/255, green: 250/255, blue: 250/255),
                            Color(red: 250/255, green: 250/255, blue: 250/255).opacity(0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 32)
                }
            )
        }
        .frame(width: 440, height: 420)
        .background(Color(red: 250/255, green: 250/255, blue: 250/255))
    }
}

struct AppIconView: View {
    let appName: String
    
    var body: some View {
        if let app = NSWorkspace.shared.runningApplications.first(where: { $0.localizedName == appName }),
           let icon = app.icon {
            Image(nsImage: icon)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: "app.dashed")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.gray)
        }
    }
}

// MARK: - Margins View

struct MarginsView: View {
    @EnvironmentObject private var model: SettingsModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedLayout: String = "external"
    @State private var margins: MarginSettings = MarginSettings(marginX: 0.015, marginY: 0.018, gap: 0.008, splitRatio: 0.75)
    
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 20) {
                    // Layout Picker
                    GlitchSegmentedControl(selection: $selectedLayout, options: [
                        ("external", "External Display"),
                        ("internal", "Built-in Display")
                    ])
                    .padding(.horizontal, 16)
                    .onChange(of: selectedLayout) { newValue in
                        margins = model.getMarginSettings(for: newValue)
                    }
                    
                    // Sliders
                    VStack(spacing: 16) {
                        SliderRow(title: "Horizontal Margin", value: $margins.marginX, range: 0...0.1, formatter: { "\(Int($0 * 100))%" })
                        SliderRow(title: "Vertical Margin", value: $margins.marginY, range: 0...0.1, formatter: { "\(Int($0 * 100))%" })
                        SliderRow(title: "Gap between Windows", value: $margins.gap, range: 0...0.1, formatter: { "\(Int($0 * 100))%" })
                        SliderRow(title: "Wide Window Split", value: $margins.splitRatio, range: 0.4...0.9, formatter: { "\(Int($0 * 100))%" })
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.12), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.08), radius: 1, x: 0, y: 1)
                    .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 2)
                    .padding(.horizontal, 16)
                }
                .padding(.top, 62)
                .padding(.bottom, 20)
            }
            
            // Header
            HStack {
                Text("Margins & Layout")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                Spacer()
                Button("Done") { dismiss() }
                    .buttonStyle(.plain)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.blue)
            }
            .padding()
            .background(
                VStack(spacing: 0) {
                    Color(red: 250/255, green: 250/255, blue: 250/255)
                    LinearGradient(
                        colors: [
                            Color(red: 250/255, green: 250/255, blue: 250/255),
                            Color(red: 250/255, green: 250/255, blue: 250/255).opacity(0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 32)
                }
            )
        }
        .frame(width: 440, height: 420)
        .background(Color(red: 250/255, green: 250/255, blue: 250/255))
        .onAppear {
            margins = model.getMarginSettings(for: selectedLayout)
        }
        .onChange(of: margins) { newValue in
            model.setMarginSettings(for: selectedLayout, settings: newValue)
        }
    }
}

struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let formatter: (Double) -> String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                Spacer()
                Text(formatter(value))
                    .font(.system(size: 12, weight: .regular, design: .monospaced))
                    .foregroundStyle(Color.gray)
            }
            Slider(value: $value, in: range)
                .tint(Color.blue)
        }
    }
}

// MARK: - About View

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background pattern
            GeometryReader { proxy in
                Path { path in
                    let w = proxy.size.width
                    let h = proxy.size.height
                    let step: CGFloat = 20
                    for x in stride(from: 0, to: w, by: step) {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: h))
                    }
                    for y in stride(from: 0, to: h, by: step) {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: w, y: y))
                    }
                }
                .stroke(Color.black.opacity(0.03), lineWidth: 1)
            }
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Text("About")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                    Spacer()
                    Button("Done") {
                        HapticManager.playClickHaptic()
                        dismiss()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.blue)
                    .onHover { h in if h { HapticManager.playLightHaptic() } }
                }
                
                Spacer().frame(height: 10)
                
                // Icon
                if let iconUrl = Bundle.main.url(forResource: "EXPORT ME", withExtension: "png", subdirectory: "AppIcon.xcassets/AppIcon.imageset"),
                   let nsImage = NSImage(contentsOf: iconUrl) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .frame(width: 84, height: 84)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                } else {
                    Image(systemName: "app.dashed")
                        .resizable()
                        .frame(width: 84, height: 84)
                        .foregroundStyle(Color.gray)
                }
                
                // Text
                VStack(spacing: 6) {
                    Text("Window Arrange")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                    
                    Text("Done in open source by **Harry Alexandroff**.")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                        .multilineTextAlignment(.center)
                }
                
                // Links
                HStack(spacing: 16) {
                    LinkButton(icon: "Twitter", title: "Twitter", url: "https://x.com/alexandroff_h")
                    LinkButton(icon: "Linked", title: "LinkedIn", url: "https://linkedin.com/in/alexandroff-i")
                }
                
                // Tip jar
                VStack(spacing: 8) {
                    Text("Tip jar")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(red: 105/255, green: 105/255, blue: 105/255))
                        .textCase(.uppercase)
                    
                    VStack(spacing: 8) {
                        WalletButton(title: "Solana", icon: "Solana", address: "89WUDPHs4ut6JmpPY9QjsaJq5BrHhcywf4c5SXfNCGm9", color: .purple)
                        WalletButton(title: "EVM", icon: "EVM", address: "0x00c35F09B9A4a1bEF15D0ddac9e21E5000c6f89F", color: .blue)
                    }
                }
                .padding(.top, 10)
            }
            .padding(24)
        }
        .frame(width: 360, height: 480)
        .background(Color(red: 250/255, green: 250/255, blue: 250/255))
    }
}

struct WalletButton: View {
    let title: String
    let icon: String
    let address: String
    let color: Color
    @State private var justCopied = false
    
    var body: some View {
        Button(action: {
            HapticManager.playClickHaptic()
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(address, forType: .string)
            withAnimation { justCopied = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation { justCopied = false }
            }
        }) {
            HStack {
                CustomIcon(name: icon, size: 16)
                    .clipShape(Circle())
                
                Text(address)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
                    .lineLimit(1)
                    .truncationMode(.middle)
                
                Spacer()
                
                Image(systemName: justCopied ? "checkmark.circle.fill" : "doc.on.doc")
                    .foregroundStyle(justCopied ? Color.green : Color.gray)
            }
            .padding(10)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.12), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(KowalskiButtonStyle())
    }
}

struct LinkButton: View {
    let icon: String
    let title: String
    let url: String
    
    var body: some View {
        Button(action: {
            HapticManager.playClickHaptic()
            if let target = URL(string: url) {
                NSWorkspace.shared.open(target)
            }
        }) {
            HStack(spacing: 8) {
                CustomIcon(name: icon, size: 14)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(Color(red: 27/255, green: 27/255, blue: 27/255))
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Color.black.opacity(0.12), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(KowalskiButtonStyle())
    }
}

struct CustomIcon: View {
    let name: String
    let size: CGFloat
    
    var body: some View {
        if let url = Bundle.main.url(forResource: name, withExtension: "svg"),
           let nsImage = NSImage(contentsOf: url) {
            let _ = { nsImage.size = NSSize(width: size, height: size) }()
            Image(nsImage: nsImage)
                .resizable()
                .renderingMode(.original)
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            // Fallback to SF Symbol if possible or empty
            Image(systemName: "questionmark.circle")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(Color.gray.opacity(0.3))
        }
    }
}
