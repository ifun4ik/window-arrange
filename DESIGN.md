# Design System Inspired by Glitch

## 1. Visual Theme & Atmosphere

The Window Arrange UI embraces a clean, modern macOS aesthetic heavily influenced by "Glitch" design concepts and Emil Kowalski's interaction patterns. The interface feels lightweight, native, and highly responsive. It prioritizes clarity and utility through sharp contrast, subtle 3D depth, and tactile micro-interactions. The overarching impression is a premium, developer-focused utility that feels like a natural extension of macOS but with an elevated, opinionated polish.

**Key Characteristics:**
- macOS system fonts (`SF Pro`) used exclusively to maintain native familiarity.
- 1px continuous borders (`#000000` at `0.12` or `0.08` opacity) to define boundaries without harshness.
- Emil Kowalski-inspired micro-interactions: spring-based scaling (`0.96` on press) and fluid state transitions.
- Multi-layer, subtle shadows to create tactile, physical button appearances.
- A highly restrained color palette focusing on deep charcoals, pure whites, and vivid system blue for primary actions.
- "Floating" aesthetic with a transparent titlebar seamlessly integrating traffic light controls into the top padding.

## 2. Color Palette & Roles

### Primary & Backgrounds
- **Pure White** (`#ffffff`): Main application background, primary button backgrounds.
- **Off-White / Base** (`#fafafa`): Used for secondary view backgrounds (like the Margins sheet) to provide contrast against white components.
- **Divider Gray** (`#e9e9e9`): Extremely subtle borders and dividers between major UI sections.

### Typography
- **Primary Dark** (`#1b1b1b`): Headings, primary labels, and active button text. Creates high contrast without the harshness of pure black `#000000`.
- **Secondary Gray** (`#696969`): Secondary text, captions, assigned rule counts, and placeholder text.
- **Accent Blue** (`#007aff`): The macOS standard blue used for the primary "Apply layout" CTA, active radio buttons, and interactive highlights.
- **Destructive Red** (`#ff3b30`): Used for error states or destructive actions (like removing an app rule).

### Interactive & Borders
- **Standard Border**: `Color.black.opacity(0.12)` or `0.08` for continuous, smooth boundaries.
- **Button Shadow**: 
  - Layer 1: `Color.black.opacity(0.08)`, radius 1, y: 1
  - Layer 2: `Color.black.opacity(0.04)`, radius 3, y: 2

## 3. Typography Rules

### Font Family
- **Primary**: macOS `.system` (San Francisco / SF Pro), defaulting to modern weights.
- **Monospace**: macOS `.monospaced` for specific numerical values (e.g., margin percentages).

### Hierarchy

| Role | Font | Size | Weight | Notes |
|------|------|------|--------|-------|
| Section Heading | System | 14px | Medium | Used for primary section titles (e.g., "Desktop scope", "App rules") |
| Button/Label | System | 13px | Medium | Primary interactive text, list items |
| Value / Secondary | System | 12px | Regular | Sub-text, counts (e.g., "5 assigned") |
| Monospace Value | Monospaced | 12px | Regular | Used in sliders to align percentage values perfectly |
| Micro / Icon | System | 10px | Semibold | Used for chevron icons and tiny supplementary glyphs |

## 4. Component Stylings

### Buttons

**Primary CTA (Apply Layout)**
- Background: System Blue (`#007aff`)
- Text: White (`#ffffff`), 13px Medium
- Radius: 6px continuous
- Interaction: Scales to `0.96` on press with `.spring(response: 0.3, dampingFraction: 0.6)`
- Use: The main action to execute the window arrangement.

**Standard Action (Configure rules, Configure margins)**
- Background: White (`#ffffff`)
- Text: Primary Dark (`#1b1b1b`), 13px Medium
- Radius: 6px continuous
- Border: `1px` stroke, `Color.black.opacity(0.12)`
- Shadow: Multi-layer subtle drop shadow
- Layout: Full width, chevron right-aligned

**Destructive/Clear Button**
- Background: White (`#ffffff`)
- Text: Primary Dark (`#1b1b1b`), 13px Medium
- Border: `1px` stroke, `Color.black.opacity(0.12)`
- Hover/Press: Subtle gray overlay or scale effect

### Cards & Inputs

**Search Fields / Text Fields**
- Background: White
- Border: `1px` stroke, `Color.black.opacity(0.1)`
- Radius: 8px
- Height: 36px
- Focus: Subtle blue ring (native focus ring)

**Radio Options**
- Custom implementations to replace standard macOS radios.
- Unselected: Empty circle with `0.15` black stroke.
- Selected: System Blue fill with a white inner circle.
- Text: 13px Medium, `#1b1b1b` (Selected) / `#696969` (Unselected)

**Modifier Key Glyphs**
- Custom rounded rectangle containers (4px radius).
- Background: White, with a `0.1` black stroke and `0.05` shadow for a physical keycap feel.
- Icons: System symbols for `⌘`, `⌥`, `⇧`, `⌃`.

**Utility Pills**
- Shape: Capsule (fully rounded sides).
- Use: Secondary information access (e.g., "About" button).
- Styling: `11pt` Semibold text, `0.04` black background, `#696969` text color.
- Interactive: Hover provides light haptics; click provides standard haptics.

## 5. Layout Principles

### Spacing System
- **Uniform Insets**: The main application interfaces use a strict uniform padding of **16pt** on all sides. 
- **Clearance**: The top padding sits *below* the traffic light safe area, providing an airy, uncrowded header.
- **Internal Spacing**: 
  - Major structural sections (e.g., a search field and the list below it, or Desktop Scope to App Rules) must be separated by exactly `16pt`.
  - Section titles are separated from their content by `10pt` or `14pt`.
  - Tightly grouped items (like radio buttons) use `1pt` to `4pt` spacing.

### Alignment & Sizing
- **Window Sizing**: The window uses `.fixedSize(horizontal: false, vertical: true)` combined with a fixed width of `340px`. This ensures the window perfectly hugs the content vertically without adding dead space.
- **Centering**: The window automatically centers on the screen upon launch.

## 6. Depth & Elevation

| Level | Treatment | Use |
|-------|-----------|-----|
| Level 0 (Flat) | No shadow, off-white background | Sheet backgrounds, inactive areas |
| Level 1 (Surface) | 1px border (`0.12` opacity) | Inputs, list containers, default buttons |
| Level 2 (Tactile) | 1px border + `0.08` y=1 shadow + `0.04` y=2 shadow | Action buttons, keycap glyphs |
| Level 3 (Focus) | Native blue focus ring | Active text inputs |

**Philosophy**: Shadows are used extremely sparingly and are strictly reserved for tactile affordances (making elements feel like physical pressable objects). Individual list rows or standard content elements should **never** have drop shadows. Instead, lists should be grouped within a single continuous rounded container with a `1px` stroke (`0.12` opacity) and rows separated by simple dividers.

## 7. Do's and Don'ts

### Do
- Use `.spring(response: 0.25, dampingFraction: 0.65)` for interactive hover and scaling animations.
- Maintain a strict 16pt uniform padding around main content blocks.
- Use continuous corner radii (`RoundedRectangle(style: .continuous)`) for smoother, Apple-like curves.
- Let the window automatically size its height based on the content.
- Hide the standard window title bar and blend the traffic lights seamlessly.
- For small tags or role pills, use a `10pt` font, tight padding (e.g., `4pt` vertical, `6pt` horizontal), and apply `.fixedSize(horizontal: true, vertical: false)` to prevent text from wrapping onto a second line.

### Don't
- Don't use heavy drop shadows or large blurs.
- Don't apply drop shadows to individual list rows; wrap the entire list in one container.
- Don't use bold typography for standard labels; stick to Medium.
- Don't force a fixed window height (`.frame(height: X)`).
- Don't use non-system fonts.
- Don't use pure black (`#000000`) for text; use `#1b1b1b`.

## 8. Interaction Guide

### Emil Kowalski Pattern
Every primary interactive element must implement the Kowalski scale pattern:
1. Normal state: `scale = 1.0`
2. Pressed state: `scale = 0.96`
3. Animation: Spring physics with a slight bounce, providing immediate tactile feedback.

### Reopening
The app runs as an `LSUIElement` (background utility). However, if the main window is closed via the red traffic light, clicking the app icon in the Dock or launching it via Spotlight will gracefully reopen the window via the `applicationShouldHandleReopen` delegate method, without requiring a full app restart.
