# Night Mart · a playable 2D convenience store

Open the door, walk the clerk past the threshold, then scan an item. Close the door and try the same walk. These two actions let you test the scene’s collision and audio before moving a single sprite into your game.

[Try the browser preview](https://small-hours-assets.vercel.app/late-night-store) · [Download the MIT starter](https://github.com/yaotao3000/late-night-store-2d-assets-free/releases/tag/v2.0.0)

## First shift

Extract the ZIP, import the root project.godot into Godot 4.6 and press F5. Both the entry scene and the reusable pieces have been tested in 4.6 stable.

| Key | Action |
| --- | --- |
| 1 / 2 | Open the glass door / change the lightbox |
| 4 / 5 | Scan an item / lift the shutter |
| Left / Right | Walk the clerk |
| A / D | Pan along the street |
| M / Esc | Toggle rain / finish the shift |

The MIT edition includes 20 shop and street pieces with 23 states, 16 clerk frames, 78 PNGs, 39 SVGs, 6 WAVs, a skyline and two atlas scales. You can use these assets in commercial games under the [MIT license](LICENSE). Keep its notice with copies. The separate [complete shop](https://yaotao3000.itch.io/late-night-store) adds the rest of the street, customers, chiller and sound library. Its files are outside this release.

## Build your own scene

assets/png/1x/ and 2x/ use identical category folders and filenames.
A 2x file has twice the width and height; draw it at the same world size.
assets/svg/ contains the corresponding editable paths and shapes.
catalog.json gives base pixel size, category and family for each sprite.
assets/backgrounds/ contains the approved skyline and its smaller JPEG.

Godot: drag pieces/<family>.tscn into a Node2D scene. Position the bottom
center at the desired foot point. Single pieces and state families work
independently of the showroom. For example, call
    $slider.set_state("slider_open")
The argument is an ID from catalog.json. Unknown IDs return false.
demo/layout.json contains the showroom placements in a 1280 x 720 world.
x and y in its boxes refer to the top left. Front doors use same-size
replacement sprites. The renderer pans the background separately.

Unity: copy engines/Unity/Editor/NightMartImporter.cs into an Editor folder
under Assets. Choose Tools > Small Hours > Import Night Mart kit, then pick
the extracted folder containing catalog.json. The tool copies 1x sprites,
audio and the skyline JPEG to Assets/SmallHours/NightMart/Starter.
Sprites use a bottom-center origin and 100 pixels per unit. Alternatively
drag loose PNGs into the project and choose Sprite (2D and UI).

GameMaker and Construct: use the loose sprites or horizontal PNG strips in
engines/Animation-strips/. Each character cell is 54 x 84 at native size.
Set the origin to bottom center. See the two engines/*.txt import guides.
engines/animations.json lists frame order and playback speed.

Web: load a PNG atlas and its sibling JSON from atlas/1x or atlas/2x.
engines/Web/atlas.mjs exports drawSprite(ctx, image, atlas, id, x, y).
The JSON is hash-form TexturePacker-style with top-left pixel coordinates.
Each frame has a 2-base-pixel extruded gutter. The frame rectangle excludes
the gutter. PNG pixels use straight alpha. Each category has its own page.

Audio
-----
audio/ contains mono PCM WAV at 48 kHz, 16 bit. audio/index.json lists
duration, loop flag and estimated true peak (8x oversampled, from final PCM).
Loop the entire file for IDs ending in _loop. Keep one-shots unlooped.
The demo uses a quiet rain bed so the foreground cues remain audible.

## Production notes

Gemini generated the rainy storefront key art and the midnight skyline. Small Hours selected and reviewed them. Codex assisted with editable vector sprites, animations, sound design, code, documentation and marketing text. The WAVs were synthesized locally using Python DSP. The playable Godot scene uses modular sprites, distinct from the storefront illustration. No synthetic speech.
