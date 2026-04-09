# TamaPet

A Tamagotchi-style virtual pet that lives on your iOS home screen as a WidgetKit widget.

## Features

- Virtual pet with hunger, happiness, and energy stats that decay in real time
- Feed, play with, and put your pet to sleep
- Evolution system: Egg → Baby → Child → Teen → Adult
- Home screen widget (small & medium) showing pet status
- Dark mode UI with glowing pet display

## Project Structure

```
TamaPet/
├── Package.swift              # SPM manifest (shared code reference)
├── Shared/
│   ├── PetModel.swift         # Pet struct, mood, evolution, decay logic
│   └── PetStore.swift         # UserDefaults persistence via App Groups
├── TamaPetApp/
│   ├── TamaPetApp.swift       # App entry point
│   └── ContentView.swift      # Main UI: pet display, stats, actions
└── TamaPetWidget/
    └── TamaPetWidget.swift    # Widget timeline, small & medium views
```

## Xcode Setup

### 1. Create the Xcode Project

1. Open Xcode → File → New → Project → iOS App
2. Product Name: **TamaPet**, Interface: **SwiftUI**, Language: **Swift**
3. Bundle Identifier: `com.tamapet.app`

### 2. Add Widget Extension

1. File → New → Target → Widget Extension
2. Product Name: **TamaPetWidget**
3. Uncheck "Include Configuration App Intent" (we use `StaticConfiguration`)

### 3. Configure App Groups

Both targets need the same App Group to share pet data.

1. Select the **TamaPet** app target → Signing & Capabilities → + Capability → App Groups
2. Add group: `group.com.tamapet.shared`
3. Select the **TamaPetWidget** target → same steps → add the same group
4. Make sure both targets have the App Group enabled and checked

### 4. Add Shared Files to Both Targets

Select `Shared/PetModel.swift` and `Shared/PetStore.swift` in the file inspector and check **both** the TamaPet app target and TamaPetWidget target under "Target Membership".

### 5. Build & Run

- Select the **TamaPet** scheme to run the app
- Long-press the home screen → add the TamaPet widget (small or medium)

## Pet Stats & Decay

| Stat      | Decay Rate   | Feed   | Play    | Sleep  |
|-----------|-------------|--------|---------|--------|
| Hunger    | -10%/hr     | +40%   | -10%    | —      |
| Happiness | -8%/hr      | —      | +30%    | —      |
| Energy    | -6%/hr      | -5%    | -15%    | +50%   |

Sleep also pauses energy decay for 2 hours.

## Evolution Timeline

| Stage | Day |
|-------|-----|
| Egg   | 0   |
| Baby  | 1   |
| Child | 3   |
| Teen  | 7   |
| Adult | 14  |

## Requirements

- iOS 17.0+
- Xcode 15+
- Swift 5.9+
