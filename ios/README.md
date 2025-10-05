# EXITON Task Shell - iOS

Native iOS conversion of the EXITON Task Shell terminal-style task management application.

## Features

- ✅ Terminal-style interface with cyberpunk aesthetic
- ✅ SwiftUI + SwiftData for modern iOS development
- ✅ Offline-first, no network dependencies
- ✅ 4 built-in themes (terminal, neon, ocean, dusk)
- ✅ Task management with due dates (YYYYMMDD format)
- ✅ Command-line style interface with shortcuts
- ✅ Persistent storage using SwiftData
- ✅ Haptic feedback on task add/remove
- ✅ Landscape-optimized, portrait-supported
- ✅ Authentic terminal look: black background, neon green monospaced font

## Requirements

- Xcode 17.0+
- iOS 17.0+
- iPhone or iPad (physical device or simulator)

## Build & Run

### Using Xcode

1. Open the project:
   ```bash
   cd ios
   open EXITONTaskShell.xcodeproj
   ```

2. Select your target device (iPhone 13 Pro or any device running iOS 17+)

3. Set your Development Team:
   - Select the project in the navigator
   - Go to "Signing & Capabilities"
   - Choose your development team

4. Build and run: `Cmd+R`

### Using Command Line

```bash
cd ios

# Build for simulator
xcodebuild -project EXITONTaskShell.xcodeproj \
  -scheme EXITONTaskShell \
  -destination 'platform=iOS Simulator,name=iPhone 13 Pro' \
  build

# Run tests
xcodebuild test -project EXITONTaskShell.xcodeproj \
  -scheme EXITONTaskShell \
  -destination 'platform=iOS Simulator,name=iPhone 13 Pro'
```

### Deploy to Physical Device

1. Connect your iPhone via USB
2. Trust the device if prompted
3. In Xcode, select your device from the device menu
4. Set your development team (Signing & Capabilities)
5. Build and run (`Cmd+R`)
6. On first run, go to Settings > General > VPN & Device Management
7. Trust your developer certificate

## Available Commands

| Command | Description |
|---------|-------------|
| `help` | Shows all available commands |
| `info` | Displays application information |
| `ls` | Lists all tasks in aligned columns |
| `add <task> [-d YYYYMMDD]` | Adds a new task with optional due date |
| `rm <id>` | Deletes task by exact ID match |
| `search <query>` | Case-insensitive task search |
| `theme list` | Lists all available themes |
| `theme set <name>` | Sets active theme (terminal/neon/ocean/dusk) |
| `clear` | Clears terminal history |
| `exit` | Shows exit message (app cannot self-close on iOS) |

## Architecture

```
EXITONTaskShell/
├── EXITONTaskShellApp.swift    # App entry point with SwiftData container
├── Models/
│   ├── TaskEntity.swift         # SwiftData model for tasks
│   ├── OutputLine.swift         # Log entry types (plain/markdown/error)
│   └── Theme.swift              # Theme definitions + Color extensions
├── Services/
│   ├── CommandParser.swift      # Command parsing & execution logic
│   ├── ThemeManager.swift       # Theme persistence via UserDefaults
│   └── CommandHistory.swift     # Up/Down navigation (10 commands max)
├── Views/
│   ├── RootView.swift           # Main container view
│   ├── TerminalView.swift       # Scrollable log display
│   └── CommandBarView.swift     # Input + shortcut buttons
└── Resources/
    ├── HelpContent.swift        # Markdown help text
    ├── InfoContent.swift        # Markdown info text
    └── WelcomeMessage.swift     # ASCII art banner

EXITONTaskShellTests/
└── EXITONTaskShellTests.swift   # Unit tests for parser & commands
```

## Key Implementation Details

### ID Generation
- Random IDs in range 1000-9999
- Collision detection with retry

### Theme Persistence
- Active theme name saved to UserDefaults
- Restored on app launch

### Log Management
- Max 200 log entries
- Oldest entries trimmed automatically

### Markdown Rendering
- `help` and `info` use AttributedString(markdown:)
- Task lists use monospaced formatting

### Haptics
- `.light` haptic on task add (success)
- `.soft` haptic on task remove

## Testing

Run unit tests:

```bash
cd ios
xcodebuild test -project EXITONTaskShell.xcodeproj \
  -scheme EXITONTaskShell \
  -destination 'platform=iOS Simulator,name=iPhone 13 Pro'
```

Tests cover:
- ✅ Theme switching (valid/invalid)
- ✅ Task add (simple, with date, invalid date)
- ✅ Task list (empty, with data)
- ✅ Task remove (existing, nonexistent, invalid ID)
- ✅ Search (found, not found, case-insensitive)
- ✅ Help/Info markdown rendering
- ✅ Unknown command handling
- ✅ Unique ID generation (100 tasks)
- ✅ LS formatting (with date, alignment, no crashes)

## Terminal Font Setup

The app now uses a monospaced system font (SF Mono equivalent) at size 16 for the terminal body text. This ensures proper column alignment for `ls` and `search` commands.

**Current Setup:**
- Font: `.font(.system(size: 16, weight: .regular, design: .monospaced))`
- Color: Neon green `#00ff00`
- Background: Black across all safe areas
- Line spacing: 2px for tight terminal feel

**Optional: Add Orbitron Font**
To use the Orbitron font from the web version:
1. Add `Orbitron-*.ttf` files to the project
2. Update `Info.plist` with "Fonts provided by application"
3. Change terminal text to `.font(.custom("Orbitron", size: 16))`
4. Keep banner/logo using Orbitron, body text should stay monospaced for alignment

## Known Limitations

2. **Exit command** - iOS apps cannot programmatically close themselves. The `exit` command displays a message instead.

3. **Up/Down navigation** - Not implemented in UI (keyboard shortcuts only work with external keyboard). CommandHistory class supports it but requires keyboard event handling.

4. **No outer shell** - Web version has a two-level shell system. iOS version launches directly into task shell.

## Differences from Web Version

| Feature | Web | iOS |
|---------|-----|-----|
| Font | Orbitron (Google Fonts) | SF Mono (system) |
| Outer shell | Yes (exiton command) | No (direct launch) |
| Keyboard nav | Tab autocomplete, Up/Down | Tap shortcuts only |
| rm partial ID | Shows matches if ambiguous | Exact match only |
| init command | Clears all tasks | Not implemented |
| sudo command | Easter egg message | Not implemented |
| Network | Can use API keys | Offline only |

## Future Enhancements

- [ ] Custom Orbitron font integration
- [ ] Keyboard toolbar for Up/Down/Tab
- [ ] Swipe actions on terminal log entries
- [ ] Export tasks to Files app
- [ ] Widget support
- [ ] Dark mode override (currently theme-controlled)

## License

Converted from web version by iOS Conversion Engineer, 2025-10-05.

Original EXITON Task Shell - Terminal-style task manager with cyberpunk aesthetic.
