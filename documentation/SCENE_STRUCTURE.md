# Scene structure (v0.5.1 node conversion)

Scripts now hold logic only. Every visible thing is a node in a `.tscn`.

## Levels (`scenes/levels/*.tscn`)
- `Tiles/`  TileMapLayers (8x8 tiles, `resources/tilesets/world_tiles.tres`) plus TextureRect strips for odd regions
- `Walls/`  StaticBody2D collision, `Props/` furniture and decor Sprite2D (+ collision), `Effects/` glows
- `Interactables/` instances of `scenes/objects/interactable.tscn`, `Actors/` character scenes
- `VignetteLayer`, `HUD`, `LevelTitle`, `FadeBlack` (and `FlashWhite` in shop_front)

TileSet sources: 0 wall, 1 wood, 2 kitchen, 3 bath, 4 grass, 5 pavement, 6 road.
Each 16x16 art tile is split into four 8x8 quadrants; paint by choosing the quadrant.

## Characters (`scenes/characters/`)
`luna`, `cat`, `spirit`, `bird`: each has an AnimatedSprite2D with a SpriteFrames resource in `resources/characters/`.

## UI
Autoload scenes: AudioManager, SceneTransition, Dialogue, PauseMenu (`scenes/ui/`).
Shared look: `resources/ui/little_sparks_theme.tres` (set in project settings).
Also scenes for the main menu, chapter card, ending, sketch overlay, pipe tile and board.

## Colour restoration
Shared ShaderMaterials in `resources/materials/`; ColorManager tweens their `saturation`.

## Known gaps
- `env_rug_table.png` is missing from the original assets. `RugTable` Sprite2D exists with no texture.
