# Window Arrange

A tiny macOS utility for an automated two-column workflow. 

![App Icon](WindowArrange.app/Contents/Resources/AppIcon.png)

Window Arrange manages your workspace by classifying windows into two distinct groups:
- **Wide Group**: Large windows (browsers, IDEs, terminal) that occupy the left side.
- **Narrow Group**: Slender windows (chat apps, playlists, tools) that dock on the right.

It automatically scales and repositions these groups when you switch between an external display and your laptop's built-in screen.

## ✨ Features

- **Native & Lightweight**: Built with Swift and Accessibility APIs. No background bloat.
- **Display-Aware**: Intelligent scaling between monitor setups.
- **Customizable**: Define your own classification ratios and layout frames.
- **Haptic-Ready GUI**: A beautiful macOS preferences app with tactile feedback.
- **Raycast Support**: Control your layout directly from Raycast.

## 🚀 Getting Started

### 1. Build and Run GUI
The easiest way to manage your settings is via the included app:
```sh
swift build -c release --product window-arrange-ui
# The app bundle is located at ./WindowArrange.app
```

### 2. Command Line Interface
```sh
swift run window-arrange list
swift run window-arrange apply
```

### 3. Permissions
On the first run, macOS will prompt for **Accessibility Permissions**. You can grant them in:
`System Settings > Privacy & Security > Accessibility`

## 🛠️ Configuration

Configuration is stored in `~/.config/window-arrange/layouts.json`. You can customize:
- `narrowMaxWidthRatio`: How thin a window must be to join the right column.
- `targetDisplay`: Which display to prioritize (e.g., `largestExternal`).
- `wideFrame` / `narrowFrame`: Precise coordinates for each column.

## 🧡 Support & Connect

Done in open source by **Harry Alexandroff**.

- **Twitter**: [@alexandroff_h](https://x.com/alexandroff_h)
- **LinkedIn**: [Harry Alexandroff](https://linkedin.com/in/alexandroff-i)

### Tip Jar
If you find this tool useful, feel free to drop a tip:
- **Solana**: `89WUDPHs4ut6JmpPY9QjsaJq5BrHhcywf4c5SXfNCGm9`
- **EVM (Ethereum/Base/Polygon)**: `0x00c35F09B9A4a1bEF15D0ddac9e21E5000c6f89F`

## 📄 License
MIT License. See [LICENSE](LICENSE) for details.
