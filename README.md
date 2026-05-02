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

### 1. Installation (Build from Source)
Since this is an open-source project and not distributed via the App Store, the easiest way to install it is to build it locally:

```sh
# Clone the repository
git clone https://github.com/ifun4ik/window-arrange.git
cd window-arrange

# Build and package the app
./scripts/build_app.sh
```

The build script will automatically compile the app, generate its icon and bundle, and move it to your `/Applications` folder.

### 2. Permissions & Security
Because the app is built locally and uses macOS Accessibility APIs:

1.  **Accessibility Permissions**: On first run, macOS will block the app's ability to move windows. Go to:
    `System Settings > Privacy & Security > Accessibility`
    Enable **WindowArrange** in the list.
2.  **Unidentified Developer**: If macOS prevents you from opening the app because it's not signed by a paid developer account:
    - Open your `Applications` folder in Finder.
    - Right-click `WindowArrange.app` and select **Open**.
    - Click **Open** again in the dialog that appears.

### 3. Usage
- **GUI**: Run `open /Applications/WindowArrange.app` to access the preferences and status menu.
- **CLI**: Use the built-in CLI for automation:
  ```sh
  # List all windows and their groups
  /Applications/WindowArrange.app/Contents/MacOS/window-arrange list

  # Apply the layout based on your config
  /Applications/WindowArrange.app/Contents/MacOS/window-arrange apply
  ```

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
