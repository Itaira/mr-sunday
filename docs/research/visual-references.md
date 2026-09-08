# Visual references: Fran Bow, Little Misfortune, Inscryption, The Hex

Research compiled 2026-09-08 for the Mr Sunday art direction. Full descriptions, production facts and
"steal this" pointers per game. The synthesis into Mr Sunday's own look is in
[art-direction.md](../art-direction.md); the mechanics and concepts are in
[mechanics-references.md](mechanics-references.md).

Both studios are two-to-six-person teams whose games look handmade for the same reason: one person's
hand touched every screen, and a small number of authored rules (a reserved colour, a filter, a font per
voice) unify cheap parts. That is the lesson, more than any single technique.

---

## Killmonday Games (Natalia and Isak Martinsson, Sweden)

Founded late 2012. Natalia (Chilean-born, self-taught): story, characters, art, animation. Isak:
programming, music. Natalia's influences: Tim Burton, Dalí, Mark Ryden, Marion Peck, Rembrandt —
"the tendency to paint in a cartoonish way but with a feel of reality." Her credo, from an interview:
**"If it becomes generic, it's a failure."** Fran Bow was first conceived as a Coraline-style stop-motion
film, which explains the look.

### Fran Bow (2015)

**Visual style.** Fully digital but painted, not vector. "Everything in Fran Bow is hand drawn, trying to
make it look like a painting" — Photoshop and some GIMP on a cheap Bamboo Wacom. No clean ink line; edges
are soft, painterly, slightly smudged, with brush texture visible in walls, floors, foliage. Natalia paints
every incidental detail by hand ("I even draw the little details on the wallpapers of the rooms… every leaf
and flower"). Nothing is tiled, nothing repeats, and that is the single biggest reason it reads as handmade.

Palette: the asylum is desaturated institutional greens, ochres, greys and dirty whites. Fran's black
hair, white face and red bow are the only high-contrast accents, so the eye always finds her. The
ultra-reality repaints the same scenes in near-monochrome black and dark brown with saturated blood red;
red is reserved for the pill, the bow and blood. Later chapters deliberately break the palette: the
forest and Ithersta are bright storybook greens and yellows, the chapter-4 house is warm Victorian
browns, chapter 5 is cold, rusty and mechanical. Reviewers describe "wondering how twisted a new place
will look."

Lighting is painted in, not dynamic: soft vignettes, lamps as warm blooms, no real-time shadows.
Backgrounds are single large paintings (fixed screens, side-on, room-by-room point-and-click).
Characters are separate flat layers with darker, slightly cleaner edges so they sit in front of the
painterly backdrop. Character rules: large heads, huge round eyes with tiny pupils, spindly limbs, long
thin necks, tiny mouths. Adults and monsters are stretched and lumpen; children are compact. Cutscenes
drop to strict black-white-red "to achieve a very simple and clear view of the happenings." The opening
is monochrome 2D still frames.

**The duality mechanic.** A red pill (Duotine) button in a screen corner swaps the whole scene to
"ultra-reality": the same composition re-painted with blood, hanging figures, shadow creatures, and
objects, doors and messages that only exist there. It is a genuine second painting per screen, not a
filter, which is why it works and why it was expensive. Some puzzles require it; later chapters restrict
or remove the pill, so duality is a chapter-level rhythm rather than a constant toggle.

**UI and typography.** Inventory is an in-fiction purse icon that opens a strip of painted item icons with
three painted buttons (Use, Examine, Combine). Dialogue is text-only, no voice: a dark box with the
speaker's painted portrait and short lines; choices are usually binary. The font is a slightly rough
hand-lettered sans; on the 2023 console port reviewers noticed "a subtle graininess to the dialogue font
and basic UI" — the UI was bitmap-painted, not vector. The cursor is hand-drawn. The whole game, cursor
included, is locked to 30 FPS. Three arcade-style mini-games between chapters intentionally use different
art styles.

**Animation.** Anime Studio (now Moho): bone-rigged cut-out puppets with a few hand-drawn replacement parts
(mouths, eyes, hands), exported as frames into GameMaker at 30 FPS. Movement is sparse: a walk cycle, a
couple of idles (breathing, blinking), one or two bespoke actions per scene. Water and effects were
hand-animated frame by frame. The stiffness of puppet animation over painted backgrounds gives the
stop-motion feel; nothing tweens smoothly, and that is a feature.

**Sound.** Isak composed 45 tracks (Cubase, MIDI keyboard, a Zoom H4n for field sounds): "synths and a mix
of classical with whimsical." Detuned music-box and piano over soft pads, waltz and lullaby rhythms, with
distortion and low drones for the ultra-reality. Its job is to keep the tone childlike while the image goes
wrong.

**Production.** Two people, about 3.5 years, $52k total (a $28k Indiegogo plus savings), living on
$1,200/month. GameMaker Studio (so Isak could learn to program); art in Photoshop/GIMP; animation in Anime
Studio; assets initially constrained to a 50 MB Android build ("Having limits… really pushes the creative
problem solving"). Rebuilt in Unity in 2023 for consoles. It feels handmade because one person painted
every pixel of every screen twice.

**Steal this.**
- Paint one "wrong" duplicate of every key screen instead of a shader filter. The duality lands because the second version has new drawn content, not a colour grade.
- Reserve one colour. Fran Bow reserves red; Mr Sunday's "airline blue is the only blue" is the same rule. Enforce it in the palette file.
- Hand-paint incidental texture (wallpaper, floor grain, dust) rather than tiling. Repetition is what reads as generated.
- Drop cutscenes to a three-colour system (black, white, one accent) so story beats feel like a different medium.
- Cheap rigged-puppet animation at a locked low frame rate plus a couple of idles reads as stop-motion, not as low budget.
- Paint the UI as objects in the world (a purse, a pill) with a rough hand-lettered font. Never vector-crisp UI over painterly art.
- Let each chapter break the palette. Sameness across a whole game is a generic-AI tell.

### Little Misfortune (2019)

**Visual style.** Still hand-painted 2D by Natalia (with a second artist, Jessica), but cleaner, flatter
and more illustrative than Fran Bow: colour-blocked shapes with soft painted texture inside them, little
to no outline, a storybook finish. Reviewers: "a creepy children's story that shouldn't have been
published." Palette is muted autumnal and winter: mustard, dusty orange, olive, plum and brown-grey for the
world; snow-blue greys for the town; and one saturated pink/magenta reserved for Misfortune's dress, her
glitter and the menu highlights. Skies are painted showpieces. Lighting is painted in with strong
atmospheric depth.

Camera: 2.5D side-scroller with multi-layer parallax so it "doesn't feel flat"; no room-by-room screen
swap. Characters: big round head, wide grin, dot eyes, stubby limbs; adults are tall, hunched, mask-like
(the mother literally wears a mask). Threats are drawn cute too, which is the point.

**Cuteness against horror.** Mr. Voice is an omniscient narrator from the first second, "dark and fatherly,
with just a touch of menace," pitched like a sinister BBC children's-TV narrator. He sets missions,
comments on choices, addresses the player when Misfortune is off screen, and turns out to be the
antagonist. Misfortune (voiced by Natalia) talks back to him constantly; the double act is the interface.
The Glitter button (a dedicated key, usable any time) throws pink glitter on corpses, dead animals, the
mother's bottles: sparkles, a tinkling sound, and the object gets overlaid with a child's-drawing version
of itself (a happy face, a crown). Glittering 16 specific objects unlocks the alternate ending. The
mechanic is the thesis: cuteness is a coping skill, and it doesn't fix anything. The tonal whiplash was
also its most criticised trait (Metacritic 57), worth remembering.

**UI and typography.** Almost no HUD. An eye icon appears above interactables only when you are close and
facing them. Choices freeze the world and show two hand-lettered options, with Mr. Voice's warning up
front: "there are no good or bad choices, only consequences." Misfortune's subtitles are a rounded
hand-drawn typeface; Mr. Voice's are a different weight, so the two voices read differently on screen.
Menus are painted paper with pink sparkle highlights. No inventory at all, a deliberate reaction to Fran
Bow's inventory puzzles.

**Animation.** Two tiers. In-game: Unity-rigged cut-outs with many small personality idles (hair bounce,
skipping, tripping, glitter-throw). Cutscenes: fully produced by the animation house LillaSyster, fluid
frame-by-frame 2D. The contrast between slightly stiff gameplay puppets and fluid cutscenes marks the
dream/reality boundary.

**Sound.** Isak, 40 tracks: music-box waltzes and hopeful-sad piano for the walk, a pop song when the
boombox goes on, snare-and-bass pulses for dread. Environmental sound is foregrounded so the glitter
tinkle sits against ugly ambience.

**Production.** Concept January 2017; script grew from 8 to ~240 pages; 26 weekly YouTube dev updates;
released September 2019. Unity. Team grew to six; cutscenes and voice outsourced. Scope deliberately cut to
a 2.5-hour cinematic story. It feels handmade because the voice is the author's own voice and the world is
one continuous painted diorama.

**Steal this.**
- Give the narrator a personality and let the protagonist argue with him; the dialogue is the UI. For a text-forward build this is the cheapest possible presentation layer.
- One saturated accent on a muted autumn/winter palette; put that accent on the menu highlight too, so UI and world share one rule.
- A "coping" verb usable anywhere that changes the image without changing the outcome.
- Overlay child-drawing sketches on horrific objects: cheap, instantly handmade.
- Diegetic affordances (an eye that only appears when facing the thing) instead of a HUD.
- Two animation tiers: stiff puppets for play, fluid frame-by-frame for the few dream beats. The difference becomes meaning.
- Freeze the world on choices and present them as two hand-lettered cards. No timers.
- Record placeholder voice with your own voice; if it's good, keep it.

---

## Daniel Mullins Games (Vancouver)

Solo core developer in Unity and Photoshop; Jonah Senzel on music and SFX for both games. Process, in
his words, is "very haphazard": he builds playable sections with final assets rather than greybox
prototypes, then does "fairly large edits to the rough draft," and "a lot of the foreshadowing and tying
together happens in edits."

### Inscryption (2021)

**Act 1, Leshy's cabin (first-person 3D).** Low-poly, "completely unfaithful retro-3D" meant "to sell the
fiction of a haunted cartridge," citing Myst, Dragon Lore and The 7th Guest. Two technical tricks carry
the look: the whole frame is rendered at half resolution (a 960x540 canvas), which hides the seams between
mismatched assets and gives a soft pixel grid; and a custom shader by Tomasz Stobierski posterizes only
the dark colours to a fixed palette by luminance threshold while leaving bright colours continuous ("the
darker colors posterize… but the lighter colors don't"). Shadows fuse into flat inky blacks while the lit
cards stay legible. Mullins compares it to Celeste: chunky pixels with higher-resolution effects (bloom)
on top. Palette: near-black, warm candle amber, desaturated wood browns, one pale sage-green ink for card
frames, and one saturated red for blood and sacrifice. Textures are grainy, photographic-ish wood and
paper. Cards are 2D: black scratchy ink portraits on parchment, no rules text, name plus a sigil icon.

**Act 2 (top-down pixel RPG).** A Pokémon-TCG-on-Game-Boy-Color demake: very low-res, four-tone palettes
that shift by region, thick black outlines, no lighting model. Mullins drew this pixel art himself, so it
is the only act with no store assets.

**Act 3 (Botopia, 3D).** Same seated-at-table framing but a steel-and-neon factory; electric blue/cyan on
dark grey with orange accents. Reviewers found it less immersive than the cabin.

**FMV.** Camcorder footage deliberately dated to ~2009 gear so the low fidelity hides the cheapness.

**The cabin, specifically.** You never see your body. You sit at a table in a pool of candlelight;
everything else is black. Particles float in the air before a pair of eyes opens in the darkness beyond
the light, staring at the camera. Leshy is lit only by his eyes (the eyes came first; Mullins built the
character backwards from "who's behind those eyes?"). His face appears only when a boss mask is worn, lit
from below by the candle. Standing up moves the camera in fixed cuts to four or five "stations" (safe,
cuckoo clock, painting wall, altar, table); there is never a free camera, and you never see Leshy from a
station. Every object is a mechanic: candles are lives; the safe code is in the rulebook only after you've
died once; the clock set to 11:00 releases the caged wolf; the painting shows a board layout to recreate;
carvings release a dagger that replaces the pliers (used to pull your own teeth and eye for scale weight).
The dread is procedural, never a startle: a low bass voice, a held camera, cards that start talking in
first person, "familiar, intuitive design turned against the player."

**UI and typography.** Card and Leshy dialogue use Heavyweight Regular; each Scrybe has his own typeface
(Daggersquare, Portmanteau, Garbageschrift). Dialogue prints letter by letter with a per-character voice
blip, capitals only. The cursor is a pixelated pointing hand. Hovering lifts a card "as if the invisible
finger of the player has pulled it slightly out." Sigils replace rules text with metaphor (a skunk's
ability is stink lines). Meta: the title screen offers only Continue; New Game is greyed out because you
are inheriting someone else's save; later the New Game button turns up as a physical object in the cabin.
Kaycee's Mod is presented as a fan mod bolted onto the menu. The game "deletes" itself in the finale.

**Animation.** Cards deal with a paper flutter, wobble with a spring when placed, tilt with the cursor;
sacrificed cards are struck through with a knife. Leshy's hands are the only part of him you touch.
Creatures animate only when something is wrong. Almost everything else is still; the stillness is the
style.

**Sound.** Senzel. Act 1 is guitars, folk music and traditional tunings, "cozy with a rustic note" against
"the creepiness of something being outside while you're inside," low drones, organic percussion; card
thuds and shuffles foregrounded. Act 2 minimal chip-tune. Act 3 cold electronic. The music never stings;
the horror sits in the room tone.

**Production.** Born as a 48-hour Ludum Dare 43 entry (Dec 2018), released Oct 2021. Contractors only
where they unblocked speed: audio, masks and totems and character models (Toco Games, "the biggest reason
why the game looks good"), Act 3 environments, the shader, a fixed colour palette defined by Grapplebug
and "used right up to the end." 3D props were largely free or purchased; the half-res plus
posterize-darks pipeline "enabled public domain 3D art to be used convincingly alongside commissioned
pieces." It reads as handmade because the filter and the palette are authored even when the props
aren't, and the few hero assets (masks, totems, cards) get all the light.

**Steal this.**
1. Author the post-process, not the props: half-res render plus posterize-the-darks will unify anything under it. In Godot: a SubViewport at 960x540 and one screen-space shader.
2. Pick one saturated colour and starve everything else.
3. Seated first-person with fixed-cut stations. No free look; the room is a set of framed shots. The old man across the table is eyes only until a mask goes on.
4. Make every object in the cabin a mechanic. Domestic objects are scarier when they are load-bearing.
5. Icon-only props, one font per voice. Give each Hell floor its own typeface.
6. Menu as fiction: grey out New Game; make the menu object exist inside the world. Mr Sunday's self-corrupting menu is a direct descendant.
7. Cheap FMV works if you date it.
8. Let the sound do the horror: warmth inside, drone outside, no stings.

### The Hex (2018)

**The Six Pint Inn (hub).** 2D hand-painted Photoshop backgrounds; reviewers call it "a real hand-drawn
Jim'll Paint It vibe… a little crude, and the animation is janky, but that's arguably part of the charm."
Rain-grey windows lit by lightning, tobacco browns, olive greens, a candlelit bar; characters have big
heads, thick outlines and three-frame idles. Nothing is smooth, and it is deliberately not clean vector.

**The six flashbacks**, each a fake game by the fictional developer Lionel Snill, in the style of its
in-fiction era:
- Super Weasel Kid (platformer): bright primary-coloured 16-bit pastiche; the sequels add "attitude," then washed-out colours, crash bugs and a melting-face glitch. Decay shown through costume and saturation alone.
- Combat Arena X (2D fighter): big sprites, health bars, "FIGHT!" callouts, news tickers obscured by drifting clouds; a tiny pie-baking minigame inside.
- Secrets of Legendaria (JRPG): SNES side-view battles with blue-box menus, a top-down overworld, a glitch boss whose track is titled ERR_#IRVING#_PROTOCOL.
- Waste World (turn-based tactics): isometric post-apocalyptic Western in rust and dust; turns into a parade of fake user mods with fake modder credits.
- Vicious Galaxy II (top-down shooter): dark metal corridors, neon muzzle flash, later swaps into first person.
- Walk (walking sim): low-poly first-person, near-monochrome, that reverts to the grungy minimalism of Pony Island: the author's own voice breaking through the pastiches.

**UI and typography.** Every fake game gets its own fake title screen, logo, HUD and font in the idiom it
parodies. Around them The Hex layers patch notes, user reviews, Twitch chats and news headlines as
diegetic UI. OST track names are corrupted filenames (SWK_Prok_Version_2_Final#4). Control scheme is
unified (WASD plus click) across all genres, which reads as a deliberate constraint. The endgame reaches
out to the real desktop, and the true secret ending was hidden in a separate real Steam game.

**Animation.** Few frames, hard cuts, deliberate jank in the hub; each flashback mimics its era.
Corruption is animated as a style change: washed-out colours, melting faces, sprites persisting into the
wrong game.

**Sound.** Senzel; the OST is six mini-albums, one per fake game, each written as that fake game's
composer would, then glitched when the game glitches.

**Production.** Solo, Unity plus Photoshop, ~2.5 years. Unity chosen because "2D assets sit on a flat plane
in a 3D scene," so genres could share one project; dialogue, point-and-click and save systems were shared,
but each chapter needed unique code. It feels handmade because one hand drew every pastiche; the parodies
are crude in the same way, so the "ugly" becomes an authorial signature.

**Steal this, and the honest resemblance.** Mr Sunday's structure (a hub with one character per floor,
each floor a different genre, a menu that corrupts, an author figure behind it all) is very close to The
Hex; a reviewer will notice. Own it by inverting the tone (The Hex is comic satire of games; Mr Sunday is
domestic dread) rather than by hiding it.
1. Every floor gets its own fake title screen, HUD, font and composer. Build the pastiche to the surface.
2. Corrupt through style, not glitch overlays.
3. One input scheme across all genres.
4. Diegetic paratext as UI. For Mr Sunday: airline safety cards, hospital forms, a Sunday TV-listings page.
5. Keep the hub deliberately crude and consistent; let the floors be slick. The hub's jank is the author's real handwriting.
6. Corrupt the file names too (OST titles, save slots, settings labels).
7. Build with final-ish assets and edit hard.
8. One shared dialogue/point-and-click/save layer across every genre scene.

---

## Sources

Killmonday: history https://killmondaygames.com/about/history/ · Fran Bow post-mortem
https://killmondaygames.com/fran-bow-and-the-mortem-post/ · Fran Bow diary
https://killmondaygames.com/the-diary-of-fran-bow-1/ · console port
https://killmondaygames.com/fran-bow-on-consoles/ · team growth
https://killmondaygames.com/killmonday-games-growing-up/ · LM anniversary
https://killmondaygames.com/happy-first-anniversary-little-misfortune/ · Horror-Fix interview
https://horror-fix.com/interview-isak-martinsson-and-natalia-figueroa-creators-of-fran-bow/ · The Great
Journey interview https://www.thegreatjourney.se/post/i-would-not-advise-anyone-to-create-a-game-the-way-we-did
· TechRaptor https://techraptor.net/gaming/interview/natalia-figueroa-talks-fran-bow · Wikipedia
https://en.wikipedia.org/wiki/Fran_Bow and https://en.wikipedia.org/wiki/Little_Misfortune · reviews:
https://vulgarknight.com/fran-bow-review/ , https://jayisgames.com/review/fran-bow.php ,
https://www.vgchartz.com/article/457323/fran-bow-xone/ , https://adventuregamers.com/article/little-misfortune ,
https://indie-hive.com/little-misfortune/ , https://witchsreviewcorner.com/2019/10/20/little-misfortune-review/
· cutscenes https://www.studio-konkret.se/en/projects/little-misfortune-cut-scenes · OSTs
https://isakmartinsson.bandcamp.com/

Mullins: GDC post-mortem https://gdcvault.com/play/1027609/Independent-Games-Summit-Sacrifices-Were ·
Game Developer https://www.gamedeveloper.com/design/how-game-jam-sacrifices-became-inscryption and
https://www.gamedeveloper.com/business/developing-the-unique-multi-genre-murder-mystery-i-the-hex-i- ·
Thumbsticks (960x540, posterize shader) https://www.thumbsticks.com/magic-myst-pokemon-inspire-inscryption/
· Game Rant https://gamerant.com/inscryption-interview-developer-daniel-mullins-3d-retro-horror-games/ ·
credits thread https://twitter.com/DMullinsGames/status/1451601436207300610 · DiGRA paper
https://dl.digra.org/index.php/dl/article/download/2474/2467/2503 · audio interview
https://www.designroom.site/inscryption-audio-interview/ · fonts
https://inscryption.fandom.com/f/p/4400000000000044135 · Act 1 palette
https://lospec.com/palette-list/inscryption-act-1-cards-portraits · cabin secrets
https://www.thegamer.com/inscryption-act-one-all-secrets-hidden-details-guide/ · The Hex press kit
https://www.the-hex.com/press-kit · reviews https://www.indiegamewebsite.com/2018/10/16/the-hex-review/ ,
https://natalie.tf/2019/12/18/the-hex-review/ · Kotaku secret ending
https://kotaku.com/players-of-the-hex-discover-its-secret-ending-in-anothe-1830667467 · OST
https://jonahsenzel.bandcamp.com/album/the-hex-complete-soundtrack-all-osts

Caveats: exact Killmonday typefaces and the Unity rigging tool for Little Misfortune are not documented
anywhere reachable. Per-section looks of The Hex's fake games are partly direct observation rather than
cited claims.
