# Mechanics proposals: eight additions drawn from the references

**Status:** approved by the user 2026-09-08 and written into the bible under "Third draft" (`site/index.html#additions`). The slice carries the squint, the Polaroid, the aside and tidy up; the other four wait for floors or loop 2. This file keeps the longer rationale and costs.

Proposed 2026-09-08 from the research in [research/mechanics-references.md](research/mechanics-references.md).
Each one extends the bible without contradicting "The night." Costs are rough, for a solo developer.

The bible already contains most of the meta-horror the references are famous for: the corrupted menu,
the save dated before install, the narrator that renames you, the crash that isn't, the achievements
that talk, the subtitles that transcribe silence. These proposals fill the gaps: a player-owned verb, a
per-loop artefact, a second sight, and a few cheap tricks the engine makes easy.

## 1. The squint (from Fran Bow's pill)

**Built** on every rendered scene (hold the right mouse button; `WorldStation._process_squint`, `SceneRouter.set_squint`, `GameState.squint()`; `assets/shaders/squint_paper.gdshader` posterizes the island onto paper and graphite with a crayon tint, a glimpse of what the Guide sees; held past 1.6 s resets to the plane). In Heaven the paper station's squint still swaps sheets to linoleum and flats to their squint drawing (the locked door's plate is the placeholder photograph of the bedroom door). Rebuilt 2026-09-09 with the lit island.

**What.** Hold a key and his eyes half-close: the SceneRouter lids come in to the halfway line, and
through the slit the scene is a second drawing, the room as it actually is. The boat's water shows the
kitchen floor. The cabin's locked door is the bedroom door. Floor 1's dining room is the kitchen table
with two plates. Some hotspots exist only in the squint.
**Why it works.** The player has to perform his refusal to look in order to see; the game's central verb
(closing his eyes) gets a half-step that costs something instead of resetting everything.
**Rules.** Each squint advances the hunger fuse a little (the bible: looking closer is the only mechanic
that costs). It cannot be held longer than a breath; the lids close fully if held too long, and that
is a real reset.
**Cost.** One second plate per key scene (Fran Bow's price: it is drawn, never filtered). Reuse the
existing lid tween. Medium.
**Extends.** "How it plays" and "The interface is not safe."

## 2. The Polaroid of every loop (from Inscryption's death card)

**Built 2026-09-10.** `GameState.take_photograph()` fires from `complete_loop()` and appends a small
dictionary — items, fuse, marks, lies, tidied — to `chronicle["photos"]`, which survives
`reset_run()`. `island.gd:_paste_polaroids()` hangs one `Flat` per photograph on the cabin wall over
the wall of her, newest proudest, oldest deepest; `drawings/polaroid.gd` draws the facts as **marks,
never numbers** (an oblong per thing in the bag, a tooth per fuse tier, a scratch per lie) and burns
the edges deeper the further down the stack it is. Only this loop's is a hotspot. He keeps twelve.
`tests/smoke.gd` walks the whole loop: closing his eyes takes the photograph, the run is wiped and
the photograph is not, and next loop it is on the wall.

**What.** Every time he closes his eyes to end a loop, the Guide takes a photograph. He has no eyes, so
the photograph is of whatever he was told: it shows the bag's contents, the fuse level, the last lie.
The photo is pasted on the cabin wall the next loop, over the older ones. After several loops the cabin
photo wall described in the bible is literally the player's own run history, oldest at the bottom,
edges more burned the deeper you peel.
**Why it works.** Failure becomes an artefact you meet again; loops accumulate instead of resetting,
and the art direction's photo-collage medium gains a mechanical reason to exist.
**Rules.** Stored in `GameState.ledger`-style loop state as a small dictionary per loop (items, marks,
lies to the Guide, floors reached). Rendered as a drawn "photo" with those facts as details. Never
shown to the player as data.
**Cost.** Low. A few drawn variants and a wall scene that stacks them.
**Extends.** "The island" (cabin walls) and "Losing his mind" (the photo is never in the same place).

## 3. Tidy up (from Little Misfortune's glitter)

**Built 2026-09-09, cabin first.** `tidy` on F (`player.tidy_pressed`); `WorldStation.tidy(node,
label)` registers a domestic thing, `_on_tidy()` pastes a `Flat` of `drawings/tidied.gd` over it and
calls `GameState.tally("tidied")`. The count lives in the new `chronicle`, which **survives
`reset_run()`** — the payoff ("the kitchen is exactly as tidy as the player made Hell") only works
if closing his eyes does not wipe it. The stove, the bed and the shelf are tidyable. `tests/smoke.gd`
asserts the defining property: bag, hunger and marks are unchanged by tidying, so it changes the
image and never the outcome.

**Still to draw:** one overlay per object, per the cost note below. `drawings/tidied.gd` is a single
honest placeholder standing in for all of them and says so on its face. The kitchen is deliberately
*not* tidyable: it is a seated dream where he can only look.

**What.** A free verb, usable on almost anything domestic: fold it, wipe it, put it away. The cut-out
gets a child's drawing of itself clean pasted over it, with a small paper sound. It changes the image,
never the outcome. The Guide counts silently.
**Why it works.** It externalises denial as a verb the player enjoys using, and then indicts it: what he
did that night after the bedroom was tidy up, pack a bag, burn the photo (floor 7, Deceit). The
"coping" verb is the crime's aftermath.
**Payoff.** In the walk home, the kitchen is exactly as tidy as the player made Hell. A fully tidied run
gets one extra line from the nurse and a bib folded more neatly. In loop 2 the Fingers bet on how much
he tidies.
**Cost.** One overlay drawing per tidy-able object (twenty or so across the slice), a counter in run
state. Low.
**Extends.** "Hunger is temptation" (a fourth verb, hooked to a rule) and "Directing the moment."

## 4. The first wrong line goes to you (from Little Misfortune's narrator)

**Built** on the boat (`say_aside`, the `aside` line in `boat.json`).

**What.** On the boat, after "She said you'd take it," the subtitle reads a line the man does not hear,
addressed to the player in second person: "You'll want to remember that, not him." The man's dialogue
options respond to "Sorry — I say things." Once per floor the subtitles carry one such aside.
**Why it works.** The player is complicit before doing anything, and the bible's rule that subtitles
transcribe things nobody said acquires a listener.
**Rules.** Never voiced. Subtitles only. Never acknowledged by the man. In loop 2 the asides stop, and
their absence is noticed.
**Cost.** Writing only. Trivial.
**Extends.** "The interface is not safe."

## 5. The eyepatch man's help is presented as bugs (from The Hex)

**What.** Every silent help in the floor tables (a platform that moves early, a door already broken, a
card never drawn) is staged to look like an engine mistake: a one-frame pop, a collision that shouldn't
hold, a hand-drawn "fix" taped over a texture. Floor pause menus gain an "Known issues" line listing
them in the system grotesque, and the list is wrong by one.
**Why it works.** Jank reads as proof of a maker; the player thinks the game is broken, then learns the
breaks are someone's kindness, then learns whose.
**Cost.** Presentation only, on top of helps the bible already specifies. Low.
**Extends.** The floor tables' "eyepatch" rows and "Achievements that talk."

## 6. The guestbook (from The Hex's in-fiction reviews)

**What.** A guestbook on the cabin table. After each floor a new entry appears reviewing the floor in a
different hand: a Waiter's, the Regular's, the Merchant's prices, the nurse's repeated sentence. The
entries grade the player's run without saying so. The last entry, at home, is in his handwriting and is
the Sloth wall's sentence.
**Why it works.** Externalises time and judgment without exposition, in the medium the art direction
already uses (handwriting on paper).
**Cost.** Writing plus a handful of handwriting samples. Low.
**Extends.** "Lines in the pocket" and "Losing his mind."

## 7. He knows the machine, once (from Inscryption's real-world reads)

**What.** Godot can read the OS username, the system locale, the system time and, on the web build, the
browser language. In loop 2 the Guide uses the OS username once, in the middle of a sentence, and then
says "Sorry — I say things." The corrupted options list's Language line shows the browser's locale
spelled wrong. The save file gains a sibling, `sunday.save.bak`, dated eleven years earlier with eleven
years of playtime.
**Why it works.** Breaks a contract the player didn't know they signed, exactly once, so it never becomes
a gimmick. The bible already reads the system clock; this is the same rule extended.
**Rules.** Never send anything anywhere. Never read files outside `user://`. The `.bak` is written by the
game itself and is empty of anything real.
**Cost.** A few lines. Trivial.
**Extends.** "The interface is not safe."

## 8. A minute as the Guide (from Fran Bow's cat and the medium thesis)

**What.** In loop 2, when the Guide saves him on the angel, the player controls the Guide for about a
minute. The Guide has no eyes, so the screen is black paper with subtitles and sound only: the angel's
song, the man's breathing, the man's voice asking what's happening. The player steers by sound. It is
the only time the man is heard from outside.
**Why it works.** Breaks identification, shows the protagonist from the other side of the loop, and makes
the art direction's thesis (Hell is drawn by someone who has never seen anything) into a playable
minute. It also seeds floor 7, which he narrates because he cannot see it.
**Cost.** One audio scene, no art. Low.
**Extends.** "The second loop: the rebellion."

## Not proposed, and why

- A third nested frame (Inscryption's Let's Play / ARG). The bible already nests the hospital as a frame; a third would dilute the domestic thesis.
- Real file deletion or reads outside the save directory. Not worth the trust cost.
- Slapstick. The bible's tone is patient; one dry gag per floor at most, never adjacent to a death.
- Chapter-break minigames in other art styles. The floors are already that.
