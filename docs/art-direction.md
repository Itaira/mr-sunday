# Art direction: "drawn by someone who has never seen anything"

Proposal, 2026-09-08. Grounded in the bible (`site/index.html`) and in the reference research in
[research/visual-references.md](research/visual-references.md). Everything below is a proposal until
the user signs off on it; the bible's own rules (Hell is domestic, airline blue is the only blue, nothing
jump-scares, big heads and small bodies, one wrong thing each) are treated as fixed.

## The thesis

The bible already contains the visual idea; it only needs to be taken literally.

- The Guide has no eyes. "He's never looked at anything."
- The moon is "the wrong size every time you look, like it's drawn by someone who's never seen one."
- Floor 7 is a child telling his father's story the way his father told it.
- The cabin walls are hundreds of the same photograph pasted over each other.
- "Hell is made of his house."

So: **Hell is a scrapbook assembled by a boy who was never born, out of the only real things he has
(his father's photographs and his father's house) and drawings made from his father's descriptions.**
Everything in Hell is either a photograph of a domestic surface, cut out and taped down, or a drawing of
something the artist has only heard described. Nothing in Hell was ever seen.

That one sentence decides medium, palette, typography, animation and camera, and it produces a look
that no template or generator lands on by default, because the constraint is narrative, not stylistic.

## Medium

**Ground: photographs of the house.** Real photographs, shot by the developer in a real apartment with a
phone and the flash on: linoleum, tablecloth, fridge door, plaster, the underside of a chair, a stove top,
a bathroom mirror's edge, a bag's zip, tape on a wall. Printed, then re-photographed or scanned, so every
texture carries print grain and a slight colour cast. They are used as cut-outs: visible white cut edges,
scissor jitter, a strip of tape here and there, layered over each other exactly as the cabin's photo wall
is described. This is "Hell is made of his house" made literal, and it is the strongest anti-generic move
available: the textures are photographs of one specific home, not tiles.

**Figure: drawn from description.** Characters and props that no photograph can supply (the Guide, the
Fingers, the Waiters, the whales, the boat) are drawn in pencil and crayon on paper and scanned. They
are drawn the way a child draws from being told: the head first and too big, the hands as five lines,
one detail over-specified because it was mentioned ("a hat," "no lower half," "made of pockets"). The
bible's "big heads, small bodies, one wrong thing each" becomes a drawing rule rather than a character
sheet: each figure has exactly one feature drawn with adult precision, and that is the wrong thing.

**The one exception: his hands.** The protagonist's hands are the only photographed human element in the
game. Real hands, clean, at full frame rate, in front of a drawn and cut-out world. "The only clean hands
in the game" is then also the only *real* thing in the game. By floor 6 the player should want them
dirty; the win screens tint the photograph redder each time.

**Faces are never photographed.** The girlfriend's face is burned out of the one photograph. Every other
face is drawn, or absent (the Guide has no face because the artist has never seen one and cannot draw
his own). The mirror's final beat, when it "reflects correctly," is therefore the first and only
photographed human face in the game. The medium rule pays off the ending without a word.

**The living world is the opposite medium.** The prologue plane, the hospital and the walk home are
clean, unlayered, full-resolution and photographic. No cut edges, no grain, no drawing. "This part is
real, the UI promises." The one-frame intrusions (the front door opening onto floor 6's hallway, the
stadium kitchen) are collage cutting into photography. In the corrupted second loop the hospital's clean
frame starts to show tape at the corners.

## Palette

A short, enforced list. Anything outside it is a bug.

| Role | Colour | Where |
|---|---|---|
| Paper | warm off-white, never pure white | drawing ground, cut edges, subtitles background |
| Tallow | candle yellow | Hell's light, floor 1's candles, the night lamp |
| Kitchen | 1970s mustard and linoleum ochre | the house's surfaces, everywhere in Hell |
| Brown paper | bag brown | the bag, floors, the boat |
| Graphite | pencil grey to black | all drawn lines, the Guide's silhouette, the lids |
| Photo-fade | the magenta a colour print fades to | Paradiso, the whales ("pink whales"), the pit's faint light, the living world's warmth |
| **Airline blue** | one exact blue, defined once | only the count thread: the plane, the seat cushions, the boarding pass, the ticker. Never anywhere else. The bible's rule. |
| **Green** | one exact green, defined once | only the plant on floor 5, the Vine, and the true text that "grows through" on floor 7. The bible: "the only green thing in Hell." |
| **Red** | one exact red, defined once | only his hands, and only progressively. Nothing else in the game is red. No blood. |

Three reserved colours, each tied to one thread (death count, truth, guilt), on a ground of paper,
tallow, kitchen and graphite. Cutscenes and flashbacks drop to paper, graphite and photo-fade only
(Fran Bow's three-colour cutscene rule). The corrupted menu adds nothing to this list; it uses less.

Put the values in one Godot Theme / a `palette.gd` constants file and reference them by name. No
hex codes in scenes.

## Light

Hell has one light source, Satan's face on floor 7, and "every shadow in the game points down, toward
him." In a collage this is trivially cheap and instantly odd: every cut-out casts a paper drop-shadow in
the same direction, down-screen, regardless of any lamp drawn in the scene. One shader parameter. The
player will feel that the light is wrong long before they can say why. On floor 7 the shadows go to
zero length because the light is in the room.

The island's "Firewatch light" is warm tallow from below the horizon plus falling ash; the sky is a
single sheet of brown paper with a moon drawn in crayon, redrawn (a different drawing) on each visit.

## Render pipeline

Borrowed from Inscryption, adapted to 2D: the post-process is authored, so the parts don't have to be.

- Render the game into a SubViewport at 960x540 and upscale with nearest-neighbour to the 1280x720 window (and beyond). The soft grid hides seams between photo cut-outs and drawings.
- One screen-space shader with four jobs: paper grain (a scanned sheet, multiplied, fixed to the screen, never scrolling); posterize only the dark values so shadows fuse into flat graphite; a global drop-shadow direction for every sprite (down-screen); and a palette clamp that snaps any out-of-palette pixel to the nearest palette entry, which makes the reserved colours literally impossible to violate by accident.
- No bloom, no chromatic aberration, no vignette, no screen shake. Those four are the loudest "template" tells and the bible forbids the last one anyway.
- The living world renders through a second, empty pipeline: full resolution, no grain, no shadow rule.

GL Compatibility handles all of this on web without threads.

## Typography: one voice, one hand

- **The Guide:** crayon lettering, lowercase, letter sizes inconsistent, copied from things he has seen printed (the boarding pass, the appointment card, a sandwich wrapper). He writes "sir" correctly because it is on the ticket. In loop 2 his lettering is steadier and more adult. It never becomes a typeface.
- **System and UI:** a plain printed grotesque, the kind on an airline safety card or a hospital form, black on paper. It carries the airline blue only inside the count thread. Menus, subtitles, the bag readout. This is the "safe" voice, which is why the corrupted menu using it hurts.
- **The narrator, floor 7 and the old man:** a typewriter face with a worn ribbon; letters mis-strike occasionally.
- **The second font:** pencil handwriting, the other writer, "the one that stayed on the plane."
- **Her:** never text. She hums. Her handwriting exists exactly once, on the appointment card, and it is the only cursive in the game.
- **Each floor's genre pastiche** gets its own title card, HUD and logo in the idiom it parodies (The Hex's rule), but every one of them is drawn in crayon by the same hand, a child copying box art from memory. The hub stays one author; the floors get to be slick underneath.

Godot: one `Theme` resource, fonts under `assets/fonts/`, never per-Label overrides (the handoff's rule).
Until the typewriter TTF exists, the placeholder stays the engine default and is flagged as such.

## Animation

Two tiers, and the difference is meaning (Little Misfortune's rule).

- **The drawn world moves like stop-motion:** cut-out puppets at 12 frames per second with replacement parts (two mouths, three hands), a breathing idle and a blink, nothing tweened. The Guide's hat sits one frame behind his head. Doors open in three drawings.
- **The real things move at full rate:** his hands, the whales, the water. Whatever is alive is smooth. That is the whole tell, and the player will read it within minutes.
- The eyelid transition (SceneRouter) is two sheets of black paper coming in from top and bottom, with cut edges, not a fade.
- Corruption in loop 2 is a style change, never a glitch overlay: photographs are swapped for more burned copies, tape yellows, drawings get more confident, one sprite from floor 3 appears on floor 5. The bible's "seams visibly stitched, with something like gut" is a drawn stitch over the photo joins.

## Camera and scope

The open question in the bible is how much of the island is 3D. Recommendation: **none, for the vertical
slice.** Use first-person fixed plates: the boat looking at the Guide's back, the fork, the cabin door, the
old man across the floor, the road fire. Each plate is one collage with hotspots and a small parallax
lean (the mouse moves the layers a few pixels). This gives "first-person" and "Firewatch light" at the
cost of a painting per station, keeps the dog in true peripheral vision (drawn at the plate's edge,
fading as the cursor approaches, exactly as the handoff specifies), and matches Inscryption's cabin,
which is fixed stations and no free camera. If 3D is ever wanted, it should be the hospital, because the
hospital is the part that is supposed to look real.

Floors keep their genres (cooking sim, deckbuilder, dating sim, beat-'em-up, platformer, chase, text
adventure) but all of them are built from the same collage kit and shot through the same pipeline. One
input scheme for all of them.

## What each slice scene looks like

- **Menu:** paper, the title in the system grotesque, the eyes at top-right drawn in pencil and only opened as a photograph of eyes when the boat arrives. Corrupted: the paper is a photograph of paper, taped.
- **Prologue:** the only screen flooded with airline blue. Clean photography. The passenger's open eyes are the only drawn thing in the frame.
- **Boat:** brown-paper water, photographed hair on the oars, the Guide as a black cut-out with a crayon hat, the moon a child's circle. The bag is a photograph of a real bag. The water reflects the drawn things and not the real hands.
- **Fork and road:** two plates each. The dog is a pencil sketch at the edge, half a skull drawn with adult precision (its one wrong thing).
- **Cabin:** the photo wall is the actual technique of the whole game, shown in the open. The old man is drawn; the night lamp is a photograph, the first thing you are allowed to take. The clock at 11:47 is a drawing of a clock with the hands drawn correctly and nothing else right.
- **Floor 3:** dating-sim portraits in crayon on photo backgrounds of a real café table; every window shows a photograph of the same taped-down couple. The pit is the darkest posterize in the game. The mirror is a real mirror photographed, and it reflects a drawing.
- **Hospital and home:** clean, photographic, calm. The dog at the bedroom door is the one drawn element in a real hallway.

## The anti-template checklist

Run every new asset and screen against this. Any "yes" to the left column is a fix.

| Looks generated | Looks made |
|---|---|
| Smooth gradient or volumetric glow | A photographed surface or a flat paper fill |
| Detail evenly distributed | One over-drawn wrong thing, the rest blank |
| Tiled or repeating texture | A cut-out that ends, with a visible edge |
| Symmetrical, complete face | A face absent, burned, or drawn from description |
| Colour outside the palette table | Paper, tallow, kitchen, graphite, photo-fade, or one of the three reserved threads |
| Shadow from a drawn lamp | Shadow down-screen, toward floor 7 |
| Glitch overlay, scanlines, chromatic aberration | A worse photograph, yellower tape, a more confident drawing |
| Generic horror serif or "distressed" display font | One of the five voices above |
| Screen shake, sting, lunge | The camera holds. The thing was already there. |

## Production plan

1. **Shoot the house** (one evening): about sixty phone photographs of domestic surfaces and objects, flash on, plus the bag, a lamp, a plate, a clock, a mirror edge, tape. Print a contact sheet, cut a few by hand, re-photograph them. This establishes the grain and the cut-edge look before any pixel is placed.
2. **Draw the cast** (paper first, then scan): the Guide, the old man, the dog, the traveler, one Waiter, the boat, the moon (three versions). Pencil and crayon. Accept the first honest drawings; adult polish is the enemy here.
3. **Build the kit in Godot:** the SubViewport, the four-job shader, the palette constants, the Theme, a `CutOut` scene (Sprite2D with edge mask, tape decal slot, shadow) and a `Puppet` scene (12 fps replacement-part animation).
4. **Assemble the boat plate** end to end with the real dialogue, then the cabin. Judge the look on those two before drawing anything else.
5. **Keep both "wrong" versions of key plates** (loop 1 and loop 2) as separate drawings, per Fran Bow, rather than filtering.

## Open decisions for the user

- Whose house is photographed. The proposal assumes the developer's own; any real kitchen works, but it should be one kitchen throughout.
- Whether the Guide's lettering is hand-drawn per line (best, slow) or a hand-lettered font built from ~80 glyphs drawn once (good, fast).
- The exact three reserved values (airline blue, green, red). They should be chosen from photographs, not picked on a wheel: the blue from a real boarding pass, the green from a real leaf, the red from a real hand.
