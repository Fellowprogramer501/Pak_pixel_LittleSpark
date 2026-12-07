# ART GUIDE (artist handover)
All current art is generated PLACEHOLDER (tools/gen_assets.py). Replace PNGs in place - same file name, same pixel size - no code changes needed.

## Resolution / tiles
View 384x216 (24x13.5 tiles), integer scaling, nearest filtering. Tile = 16x16. Outline colour navy-purple `#2B2150`.

## Palette (full-colour source art; the shader desaturates in early stages - so keep strong LUMINANCE contrast)
Outline #2B2150 - Wall #CEC4E6 / #A094CC - Wood #E2BC96 / #B0866E - Lavender #B4A0E8 - Pink #F4A0C4 - Cream #FCF2D6 - Yellow #FFDE6E - Sky #96D4F4 - Green #60C480 / #389664 - Cyan (spirit) #78F0FF - Terracotta #DE8C6E - Mint #E2F4F0 - Teal #46BEBE.

## Sprite sheets
| File | Size | Layout |
|---|---|---|
| characters/char_luna.png | 48x80 | 16x20 frames; 3 cols (idle, step A, step B) x 4 rows (down, left, right, up) |
| characters/char_spirit.png | 32x16 | 2 bobbing frames 16x16, cyan glow baked in |
| characters/char_shadow.png | 12x6 | soft ellipse |
| environments/env_*.png | see sheet | props sized to their footprint (bed 32x48, desk 48x24, fridge 24x40, table 48x32, counter 64x24, rug 64x40, window 32x24, lamp/plant/fan 16x24, nightstand 16x16, radio 16x12, bowl 12x12, carton 10x14) |
| env_floor_*.png, env_wall_tile.png | 16x16 | seamless tiles (repeat) |
| env_glow.png | 64x64 | white radial alpha, drawn additively as lamp light |
| characters/char_cat.png | 48x64 | 16x16 frames, 3 cols x 4 rows (down, left, right, up) |
| characters/char_bird.png | 48x16 | 3 frames: idle, beak open, wings up (faces right; flipped in code) |
| ui/ui_menu_bg.png | 384x216 | menu backdrop |

## Naming
`char_<name>.png`, `env_<object>[_state].png`, `ui_<name>.png`, `fx_<name>.png`, audio `sfx/<name>.wav`, `music/<name>.wav`.

## Import settings
Texture filter: Nearest (project default already). Mipmaps off. Compress: Lossless. Audio loops are set at runtime (16-bit mono WAV).

## Colour groups (set in code via SpriteUtil.sprite(..., group))
base, lamp, plant, window, luna, spirit (always full colour), cat, bird, tree, flower, water. Do not bake grey into art - it is applied by shader.

## Missing art (needed for later chapters)
Cat extra frames (sit/eat/crawl/push), bird extra frames (land/peck), proper neighbourhood + store tilesets (current ones are placeholders), bathroom/living-room props, Luna sitting/drawing frames, sketchbook drawing, UI nine-slice panels, pixel font, lighting overlays, particle sprites.
