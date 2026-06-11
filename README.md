# RoboRally

RoboRally is an iOS board-game prototype built with SpriteKit. The current app focuses on a single-robot programming loop: deal movement cards, drag them into five registers, then animate execution across a tile-map-backed board.

## Current State

The project currently includes:

- A UIKit app shell that presents a SpriteKit scene from `GameViewController`
- A `GameScene` composed from `GameScene.sks` plus code-driven UI/layout
- Drag-and-drop card programming for five registers
- Animated robot execution for movement and rotation cards
- Board rendering from a Tiled `.tmx` map using [SKTiled](https://github.com/mpoul1/SKTiled)
- HUD readouts for health, lives, checkpoints, and facing

## TODO:

- ~~‼️ Loading the tilemap causes the GPU to render 1GB of textures~~ Should be fixed
- ⚠️ Resolve walls, hazards, conveyors, and other board effects from tile metadata
- ⚠️ Add damage, respawn, and checkpoint progression rules
- ⚠️ Support multiple robots and turn order
- ⚠️ Add online state server to support multi-client
- 📝 Introduce tests around card resolution and board-coordinate rules

## Tech Stack

- Swift 5
- UIKit
- SpriteKit
- [SKTiled](https://github.com/mpoul1/SKTiled) via Swift Package Manager
- Tiled map assets in `TileMaps/`

## Requirements

- Xcode 26 or newer
- iOS 18.0 SDK or newer

The project target currently sets `IPHONEOS_DEPLOYMENT_TARGET = 18.0`.

## Running The App

1. Open [RoboRally.xcodeproj](/Users/matthew/RoboRally/RoboRally.xcodeproj).
2. Let Xcode resolve the `SKTiled` package dependency.
3. Select the `RoboRally` scheme.
4. Run on an iPhone or iPad simulator.

You can also build from Terminal:

```sh
xcodebuild -project RoboRally.xcodeproj -scheme RoboRally -configuration Debug build
```

## How It Works

### Scene Composition

`GameViewController` creates an `SKView` and presents `GameScene`. The scene loads authored nodes from `GameScene.sks`, then binds named buckets/layers for:

- the board viewport
- the robot layer
- the status HUD
- the hand area
- the register area

Layout is recalculated in code when the scene size changes.

### Programming Phase

At the start of each round:

- `CardManager` generates a nine-card hand
- `RegisterManager` clears previous assignments
- the hand cards are laid out into authored slot anchors

While the game is in the programming phase, the player can drag cards from the hand into one of five register slots. When all five registers are assigned, execution begins automatically after a short delay.

### Execution Phase

Execution runs register-by-register:

1. The active register is highlighted.
2. `GameEngine` resolves the selected `CardType` into robot actions.
3. `RobotController` animates movement and rotation with SpriteKit actions.
4. The HUD updates as the displayed robot state changes.
5. After register five, a new programming round starts.

### Board Rendering

The board is loaded from [TileMaps/Map01.tmx](/Users/matthew/RoboRally/TileMaps/Map01.tmx) using `SKTilemap.load(...)`. `BoardManager` translates between board coordinates and scene positions so robot placement and animations stay aligned with the scaled tile map.

The code currently checks for conveyor tiles through the `"Conveyers"` layer in the map, which is a useful extension point for future board effects.

## Project Structure

```text
RoboRally/
├── RoboRally/
│   ├── Controllers/    # Scene-level controllers such as robot animation
│   ├── Managers/       # Card, board, register, and phase state
│   ├── Models/         # Robot, cards, directions, board coordinates
│   ├── Nodes/          # Custom SpriteKit node subclasses
│   ├── Scenes/         # GameScene behavior split by concern
│   ├── Utilities/      # Procedural textures and shared helpers
│   ├── Assets.xcassets/
│   └── GameScene.sks   # Authored scene shell and layout anchors
└── TileMaps/
    ├── Map01.tmx
    ├── TileSets/
    └── *.tiled-*
```

## Core Files

- [RoboRally/GameViewController.swift](/Users/matthew/RoboRally/RoboRally/GameViewController.swift): app entry into SpriteKit
- [RoboRally/Scenes/GameScene.swift](/Users/matthew/RoboRally/RoboRally/Scenes/GameScene.swift): scene bootstrap and shared state
- [RoboRally/Scenes/BoardLayerScene.swift](/Users/matthew/RoboRally/RoboRally/Scenes/BoardLayerScene.swift): board loading and coordinate mapping
- [RoboRally/Scenes/HandLayerScene.swift](/Users/matthew/RoboRally/RoboRally/Scenes/HandLayerScene.swift): card dealing and hand layout
- [RoboRally/Scenes/RegisterLayerScene.swift](/Users/matthew/RoboRally/RoboRally/Scenes/RegisterLayerScene.swift): register assignment and execution loop
- [RoboRally/Scenes/InteractionScene.swift](/Users/matthew/RoboRally/RoboRally/Scenes/InteractionScene.swift): drag-and-drop interaction
- [RoboRally/Models/Robot.swift](/Users/matthew/RoboRally/RoboRally/Models/Robot.swift): robot state and card resolution engine

## Map Editing Workflow

Board content lives under [TileMaps/](/Users/matthew/RoboRally/TileMaps). To change the board:

1. Edit `Map01.tmx` in Tiled.
2. Keep referenced tilesets inside `TileMaps/TileSets/`.
3. Rebuild and rerun the app so `SKTiled` reloads the map resource.

If you rename layers in Tiled, update the corresponding strings in code as well. The current implementation depends on a layer named `"Conveyers"`.

## Notes For Development

- `GameViewController` currently enables `showsFPS` and `showsNodeCount` for debugging.
- `AssetCatalog.swift` generates the robot and card textures procedurally, so those visuals are code-driven rather than image-backed.
- The repo currently has active local changes in map and asset files; review those before assuming the board asset layout is stable.

