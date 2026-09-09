# Design: the lit island

Date: 2026-09-09. Status: written for review. Supersedes the island half of
`docs/art-direction.md` and the bible's "How it looks" (`site/index.html#look`).

## What changed and why

The user judged the paper island "simple and cheap" and asked for a real, rendered, lit 3D place
in the manner of Firewatch and Outer Wilds: many trees, darkness, light and shadow, cold blue and
green lights, a fully controllable first-person body with jump, a furnished cabin, and a menu in
the same look. The scrapbook thesis is not discarded: it moves to Heaven. He walks a real island;
when he passes the gate the world becomes the Guide's paper, at twelve frames a second.

Engine stays Godot 4.7.2. Unreal and Unity were considered and declined (2026-09-09); the
decision may be revisited later.

## Non-negotiables carried forward

- No jump-scares, no stings, no lunges. Hell is domestic. Creepy comes from placement, light and
  things that move only unseen.
- `GameState` rules stand: take / accept / refuse / squint / earn, the fuse 0–3 never shown as a
  number, rewards earned then found later.
- Scene changes only through `SceneRouter.blink_to()` / `reset_loop_to()`.
- Lines live in a JSON per scene. Hotspot labels are stable and named in the system voice.
- Red is the only reserved colour: his hands, progressively. Airline blue and green lose their
  reservation (the environment is full of both now).
- Placeholders stay visibly placeholders until the user's Blender models replace them.

## Renderer

| Setting | Desktop | Web |
|---|---|---|
| `rendering_method` | `forward_plus` | `gl_compatibility` (per-platform override `.web`) |
| Shadows (directional + omni) | yes | yes |
| Depth fog, sky, glow, tonemap | yes | yes |
| Volumetric fog, SSAO, SSIL | yes | off |
| Threads in web export | n/a | off, as before |

A `Look` autoload reads `RenderingServer.get_current_rendering_method()` once and exposes
`has_volumetric_fog`, `has_ssao`. Every scene builds its `Environment` through `Look.environment()`
so the fallback lives in one place. The deploy workflow is unchanged.

## The look

Rules, in place of the old anti-template checklist:

1. **One light source rules the sky: the moon.** A `DirectionalLight3D` with shadows, cold
   blue-white, low over the sea. Everything else is a placed point light with a story reason.
2. **Fog is the second material.** Blue-black depth fog thick enough that the far trees dissolve.
   On desktop, volumetric fog so the moon beams between trunks.
3. **Cold and warm.** Cold blue and sick green for the island's lights (lanterns in the trees, the
   well behind the cabin, under the hatch). Warm tallow only from the cabin window, the lamp and the
   fire. Warm means someone is there.
4. **Simple shapes, hard shadows, painted sky.** Low-poly forms with flat shading and one roughness
   value; no PBR texture packs, no normal maps on placeholders. The detail is in the silhouette and
   the light, not the surface.
5. **Dark on purpose.** Exposure sits low. Three lit steps remain the rule for readability: the
   thing you can reach is lit; the thing you should notice is lit differently; the rest is fog.
6. **Nothing moves while watched.** The dog leads, the old man turns, the photo shifts, as before.
7. **The squint shows the paper.** Holding the squint bleeds the Heaven look (posterize, palette
   pull, grain) over the 3D island: a glimpse of what the Guide sees.
8. **Placeholders are honest.** A placeholder mesh is flat-coloured and carries a small pencilled
   `placeholder` label on its material name and in the dev bar's slot list. No stock models.

Post-processing allowed now: glow, tonemap (ACES), adjustments (contrast, saturation), grain,
vignette (light). Still forbidden: screen shake, glitch overlays, chromatic aberration.

### The moon

A fat crescent with a face, after Soul Eater: one heavy-lidded eye, a long nose, and a grin full of
square teeth. Dark drool runs from the mouth's corners and drips, slowly, on a shader clock. It is a
large unlit quad far in the sky, billboarded to the player, drawn at runtime by `moon.gd` into a
texture (crescent, face, teeth as layered polygons; scan-replaceable by a `moon.png` in
`assets/models/`). The directional light's direction is derived from the moon's position so the
shadows agree with it.

The grin widens with `GameState.fuse()`: closed lips at 0, teeth showing at 1, full grin at 2, the
drool at 3. The fuse is never shown as a number; it is shown as the moon.

## Palette

`palette.gd` is rewritten. Names, not hex, still rule. Provisional values, tuned on screenshots.

| Name | Use |
|---|---|
| `NIGHT` | sky zenith, the deepest shadow |
| `FOG` | fog colour, horizon |
| `MOON` | the moon's face; the directional light is `MOON` cooled |
| `COLD` | the blue lantern light |
| `SICK` | the green light: the well, under the hatch |
| `TALLOW` | warm light: window, lamp, fire (kept) |
| `BARK`, `MOSS`, `EARTH`, `STONE` | trees, ground, rocks |
| `PAPER`, `PAPER_DEEP`, `GRAPHITE`, `INK`, `INK_SOFT`, `PHOTOFADE`, `KITCHEN`, `BROWN_PAPER` | kept for Heaven and the UI |
| `RED` | his hands. reserved |

`Palette.nearest()` stays for the Heaven look shader.

## Architecture

```
scenes/world/            the new 3D base (everything the island, boat, menu and later floors share)
  player.tscn/.gd        CharacterBody3D: capsule, camera at eye height, mouse-look, jump, gravity
  world_station.tscn/.gd base scene: environment, moon, ground, player, HUD, zones, interactables
  prop.gd                a model slot: placeholder mesh now, glTF later, by name
  forest.gd              scatter: MultiMesh trees/rocks from noise with exclusion shapes
  terrain.gd             ground from noise, flattened paths, collision
  moon.gd                the moon quad, the face texture, the drool, the grin by fuse
  lamp.gd                a placed light with flicker and colour from the palette
  look.gd (autoload)     renderer capabilities and environment builder
scenes/prologue/         plane.gd + prologue.json, kitchen.gd (the flashback)
scenes/island/           island.gd + island.json (story logic, ported), boat.gd + boat.json
scenes/menu/             the shore at night behind the title
scenes/heaven/paper/     the old kit, moved whole: paper_station, flat, crayon, drawings, shaders
scenes/heaven/gate.tscn  the first paper scene: the moon in crayon, twelve frames, the loop ends
assets/models/           the user's glTF files; a slot named `stove` loads `stove.glb`
assets/shaders/          moon_drool, squint_paper (the look shader, reused), water
tools/shots.gd           runs the game windowed, jumps to each spawn spot, saves a PNG per spot
```

### Player

- `CharacterBody3D`, capsule 1.7 m, eye at 1.6 m, walk 3.2 m/s, jump 4.2 m/s, gravity from the
  project. Head bob none (the slow camera roll of the paper station is gone).
- Click grabs the mouse. Mouse turns him fully, no yaw limit; pitch clamped to ±85°. WASD walks,
  Space jumps, `E` or left click interacts, Esc releases the mouse, holding the right mouse button
  squints. Input actions: `move_*`, `jump`, `interact`, `squint`. `S` no longer walks
  backward only: WASD is standard.
- A ray from the camera, 2.6 m, on the interactable layer. The hit's label appears under the
  crosshair in the system voice; left click triggers it. `poke(label)` triggers by name for tests.
- Collisions come from geometry: terrain, walls, trunks, furniture. No hand-written blockers.

### World station API (kept names)

`zone(name, centre, radius, on_enter, rect)`, `in_zone(name)`, `zone_now`, `teleport(pos, yaw)`,
`hotspot(node, label, callable)`, `remove_hotspot`, `hotspot_names`, `poke`, `offer`,
`offer_list`, `subtitle`, `_line`/`_lines`, `ambient` lists per zone from JSON, the dev bar with
spawn spots. `light(at, colour, energy, radius, flicker)` replaces the painted `light()`.

### Prop

`Prop` is a `Node3D` with `model_name`, a `placeholder` enum (`box`, `cylinder`, `cone`, `tree`,
`rock`, `plank`, `custom`) and optional size and colour. On `_ready` it loads
`res://assets/models/<model_name>.glb` if present, else builds the placeholder with a collision
shape. Interactable props add themselves to the interactable layer. The dev bar lists every slot
and whether it is a placeholder, so the user sees what is left to model.

Slots in this pass: `tree` (variants `tree_a`…`tree_d`), `rock_a`…`rock_c`, `dead_tree`, `boat`,
`signpost`, `cabin` (shell: walls, roof, porch, door frame), `door`, `door_locked`, `window`,
`stove`, `bed`, `table`, `chair`, `shelf`, `lamp`, `hatch`, `clock`, `photo_wall`, `well`,
`lantern`, `fire` (logs; flame is a light and a particle), `bread`, `sandwich`, `bag`, `gate`,
`castle_far`. Figures (`guide`, `old_man`, `traveler`, `dog`) are slots too; the placeholder is
an unlit dark silhouette, never a face.

### Island layout

Same places, same order, now on terrain about 160 by 200 m: shore → fork → wood → cabin and yard
→ road with the fire → gate. Trees by the hundreds (MultiMesh, target 400 on desktop, 200 on
web) placed by noise with exclusions for the path, the yard and the shore. Paths are flattened
strips with a darker material. The sea is a plane with a small wave shader and the moon's
reflection.

Lights, from JSON per zone so they can be tuned without code:

- shore: the moon only; the boat's lantern, cold.
- fork: two lanterns in the trees, cold blue, flickering; the dog's eyes catch them.
- wood: one green light deep off the path where the dog leads.
- cabin: warm window and lamp; the well behind the cabin, sick green from below; under the hatch,
  green through the boards.
- road: the fire, warm, the only place he feels safe; a cold lantern on the traveler's pack.
- gate: the castle far and unlit, a green line at its base.

### Cabin

A real building. Placeholder shell from planks with a door opening, a gable roof and a porch; a
window that spills warm light out and lets cold moonlight in. Inside: stove, bed, table, two
chairs, shelf, the lamp on the table, the clock on the wall, the photo wall (right wall), the
locked door (back), the hatch (floor, with green light through the boards). The door opens on a
hinge when reached for. Story logic from `island.gd` ports unchanged: the sandwich, the clock's
11:47, the old man who turns unseen, the lamp, the hatch, the locked door, the photo that moves.

### The living world look

The plane and the flashback kitchen are the opposite of the island, as the bible says: clean,
correct, full resolution, full rate, evenly lit. No fog, no moon. Cabin lights and daylight through
the windows; the kitchen warm and bright. Airline blue on every seat, the belt sign and the boarding
pass, as the count thread demands. Placeholders here are the same honest flat shapes as on the
island; figures are unlit silhouettes with no faces.

### Prologue: the plane (playable)

Built on the world station in the living-world look. `prologue.json` holds the lines, the seat
number and the ambient list.

1. **Boarding.** He stands at the aircraft door with the boarding pass in hand (a hotspot,
   `the boarding pass`, that shows the seat number in the system voice). The belt sign is lit. The
   aisle runs ahead: rows of `seat` slots in airline blue, overhead bins, a few seated
   `passenger` silhouettes belted in and looking straight ahead, one `attendant` silhouette at the
   galley who never turns. Ambient lines: the chime, the safety demonstration heard not seen.
2. **Finding the seat.** Every seat is a hotspot. Wrong seats read `not yours` under the crosshair.
   His seat reads its number and `yours`. Sitting anywhere else says one line and does nothing.
3. **Sitting.** `E` (or click) on his seat calls `player.sit(seat)`: walking stops, the camera
   tweens down into the seat, the belt clicks shut, yaw limited to a seated turn (±70°), pitch as
   before. `E` cannot stand him up again; the belt sign is on.
4. **The passenger.** The middle seat beside him holds a passenger asleep with his eyes open. When
   the player looks away for more than a beat and looks back, the seat is empty and the belt is
   fastened. Uses `looking_at()`; it happens once and is never referenced.
5. **The choice.** Two offers: `the window` or `your eyes`. Both close his eyes through
   `SceneRouter.close_eyes()`. The choice is flagged as today (`prologue_choice_window` /
   `prologue_choice_eyes`).
6. **The flashback.** The kitchen, seated at the table, look only. Her back to him at the counter,
   humming (a slow sway; she never turns; no face). The dog under the table. Her plate has food;
   his is empty. A man's jacket on the other chair reads `not your size`. Three things looked at,
   or twelve seconds, and the eyes close again with ash beginning to fall.
7. **Waking.** `blink_to(boat)`. The boat opens seated, belt gone, oars, the moon.

Slots: `plane_cabin` (fuselage, floor, bins, windows, door), `seat`, `passenger`, `attendant`,
`boarding_pass`, `belt_sign`, `kitchen` (walls, counter, window), `kitchen_table`, `kitchen_chair`,
`her`, `dog`, `jacket`, `plate`.

### Seated mode

`player.sit(seat: Node3D, yaw_limit := 70.0)` and `player.stand()` on the player. The boat and the
flashback use it; the island never does. Interactables still work while seated.

### Boat

Seated in a real boat on real water, lantern at the bow, the island as a black mass ahead with one
warm window, the moon grinning over it. Same lines, same bag choice, same aside. Blinks to the
shore.

### Menu

New Game goes to the plane. Continue goes to the last scene, as today.

The shore at night rendered live: the camera drifts along the waterline, the moon grins, the title
in Libre Franklin over the fog. The corrupted state keeps its behaviour (`L` toggles in debug) with
the moon's grin at full and the lantern out.

### Heaven and the gate

Walking through the gate blinks to `scenes/heaven/gate.tscn`, built on the moved paper station:
the same moon, now in crayon, the castle drawing, twelve frames a second, one Guide line, then the
loop ends exactly as it does now (`complete_loop()` + `reset_loop_to(menu)`). This is the proof of
the shift, not Heaven itself.

## Data flow

Unchanged. Walking fires zones; zones fire story functions; story functions read and write
`GameState` and put lines on the subtitle; hotspots are picked by the ray and fire callables by
label. The moon reads `GameState.fuse()` each frame.

## Error handling

- A missing glTF is not an error: the placeholder stands and the slot is listed as unmodelled.
- A glTF that fails to load prints a warning with the slot name and falls back to the placeholder.
- On web, features the renderer lacks are skipped silently through `Look`; nothing else branches
  on platform.
- The mouse grab fails silently in an unfocused canvas, as today; the crosshair stays hidden until
  it succeeds.

## Testing

- `tests/smoke.tscn` grows: instantiates every scene including `heaven/gate.tscn` and the moved
  paper station; boards the plane, pokes a wrong seat then his seat, checks he is seated, makes the
  choice, checks the flashback loads and routes to the boat; walks the island by `teleport`; pokes every hotspot by label; checks the player's
  yaw never changes without input; checks a jump leaves and returns to the ground; checks the
  moon's grin value follows the fuse; `errors=0`.
- `tools/shots.gd` runs windowed (not headless), teleports to each spawn spot, waits for the fog and
  shadows to settle, saves `build/shots/<spot>.png`. This is how the look is judged in-session
  before every push, and how the user will judge it too.
- Web export smoke: export, serve with no-store, load `#shore` in Chrome, confirm the fallback
  environment renders (no volumetric fog, fog and shadows present).

## Docs and bible

- `docs/art-direction.md` rewritten: the island is a real place; Heaven is the scrapbook; the new
  rules list; the model slot workflow for the user's Blender files (name, scale in metres, origin at
  the feet, Y up, glTF binary).
- `site/index.html#look` rewritten to match, short form. `#additions` untouched except the squint
  paragraph (the squint now shows the paper).
- `docs/main.md`, `docs/scenes.md`, `HANDOFF.md` updated. `docs/models.md` new: the slot list and
  the export checklist for Blender.

## Out of scope this pass

Hospital, home, Heaven's floors, sound, the Polaroid, tidy up, the Puppet scene, the third line.
Their order in `HANDOFF.md` stands after this work.
