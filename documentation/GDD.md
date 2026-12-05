# Little Sparks - Game Design (condensed)
**Theme:** Re-imagine the Everyday. **Genre:** 2D top-down narrative adventure / exploration / environmental puzzles. **Length:** 30-45 min. **Message:** "The world hasn't necessarily changed. Luna has simply started noticing it again."

## Cast
- **Luna** - quiet, withdrawn girl, dark hair, pink bow. Little dialogue; expressed through animation.
- **Electrical Spirit** - player in Prologue/Ch1-3. Cyan/white glow. Solves routing puzzles, influences appliances.
- **Cat** - stray; spirit bonds to it in Ch3. Squeezes through gaps, pushes light objects, follows the bird.
- **Bird** - completely ordinary; draws attention to small things (never a quest marker).

## Structure
| Chapter | Place | Min | Core beat |
|---|---|---|---|
| Prologue | Bedroom | 3-4 | Alarm, grayscale, sketchbook + pencil, lamp puzzle |
| 1 The Routine | Apartment | 5-6 | Appliances, blackout, no milk, decides to go out |
| 2 The Little Things | Neighbourhood | 6-7 | Bird: crack flower, puddle, wind chime; colour creeps in |
| 3 An Unexpected Friend | Convenience store | 4-5 | Tuna, stray cat, spirit-cat bond |
| 4 Through New Eyes | Neighbourhood | 7-8 | Play as cat: gaps, pushables, hidden details, bird |
| 5 A Little Spark | Home | 5-6 | Cat leads Luna to pencil; she draws; full colour; window scene |

## Colour (ColorManager)
Stages 1-6 = per-group saturation targets (see `color_manager.gd`). Colour is storytelling, never a meter; puzzle info never relies on colour alone.

## Puzzles
Abstract pipe-routing grids (rotate pieces, source IN -> goal OUT). Lit pieces: thicker line + white core + spark dots. R reset, H hint, Esc leave.

## Tone rules
No instant cure. Progress is small: a warm lamp, a shoulder drop, a pencil picked up. Ending is quiet and hopeful.
