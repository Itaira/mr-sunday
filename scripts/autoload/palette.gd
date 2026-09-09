## Palette — every colour in the game, by name. Never type a hex in a scene.
## The island is a night: NIGHT/FOG/MOON for the sky and the dark, COLD and SICK for the lights
## that should not be there, TALLOW for the ones that mean someone is home. The paper set is
## Heaven's and the UI's. RED is reserved: his hands, progressively. Nothing else is reserved now.
extends Node

# --- the night ---------------------------------------------------------------
const NIGHT := Color("0b0f1c")        # sky zenith, the deepest shadow
const FOG := Color("1c2a44")          # the fog, the horizon
const MOON := Color("e8e2c4")         # the moon's face; the moonlight is this, cooled
const COLD := Color("5aa0ff")         # the blue lantern light
const SICK := Color("56d47a")         # the green light: the well, under the hatch
const TALLOW := Color("d9a441")       # warm light: the window, the lamp, the fire
const BARK := Color("3a2b20")         # trunks
const MOSS := Color("13221c")         # canopies, the ground under trees
const EARTH := Color("1f1e1a")        # the ground, the path
const STONE := Color("4b4f55")        # rocks, the well
const SAND := Color("4a473d")         # the shore
const WOOD := Color("6b4c2e")         # the cabin, the boat, furniture

# --- the paper (Heaven, the UI) ---------------------------------------------
const PAPER := Color("efe6d3")        # drawing ground, cut edges, subtitles
const PAPER_DEEP := Color("e3d7bf")   # a second sheet
# the neutral ladder between INK_SOFT and PAPER. without these the snap jumps a whole
# half-step of value and lands on PHOTOFADE, which is why lit surfaces in Heaven went pink.
const PAPER_SHADE := Color("b9ae99")  # paper in half-light
const PAPER_MID := Color("9a9080")    # paper in shadow
const PAPER_DARK := Color("7a7263")   # the darkest paper still reads as paper
const KITCHEN := Color("b8873e")      # 1970s mustard, linoleum ochre, the house
const BROWN_PAPER := Color("8c6a45")  # the bag, the paper sky
const GRAPHITE := Color("3b3631")     # every drawn line, the Guide, the lids
const INK := Color("2a2622")          # text on paper
const INK_SOFT := Color("6a625a")     # secondary text
const PHOTOFADE := Color("d48ba1")    # what a colour print fades to

# --- the house: what the living world is actually made of --------------------
# The kitchen was built from four hardcoded near-whites, so a 1970s room lit by one bulb came
# out as a white box with the mustard only on the floor. These are the surfaces, by name.
const BONE := Color("d2c8b0")         # plaster walls and ceiling
const CLOTH := Color("c9bda2")        # the tablecloth, the counter top
const LINO := Color("9a7336")         # the kitchen floor: KITCHEN one step down
const ENAMEL := Color("6f6a62")       # the stove, the fridge — appliances are dark, not white

# --- the count thread, the living world ------------------------------------
const AIRLINE := Color("1f4e9c")      # the seats, the belt sign, the ticket
const GREEN := Color("4f7a3a")        # the plant, the Vine, the true text
const RED := Color("a83232")          # his hands, progressively. reserved. no blood anywhere.

# --- the sets ----------------------------------------------------------------
## Every colour, by world. ALL is for audits and for `nearest()` on an arbitrary colour;
## it is NOT what Heaven snaps to.
const NIGHT_ALL := [NIGHT, FOG, MOON, COLD, SICK, TALLOW, BARK, MOSS, EARTH, STONE, SAND, WOOD]
const LIVING_ALL := [AIRLINE, GREEN, RED, TALLOW, KITCHEN, PAPER, PAPER_DEEP, GRAPHITE, INK, INK_SOFT]
const PAPER_ALL := [PAPER, PAPER_DEEP, PAPER_SHADE, PAPER_MID, PAPER_DARK, TALLOW, KITCHEN, BROWN_PAPER, GRAPHITE, INK, INK_SOFT, PHOTOFADE, AIRLINE, GREEN, RED]
const ALL := NIGHT_ALL + PAPER_ALL

## What Heaven's look shader may snap a pixel to: the paper ladder plus the reserved story
## colours. PHOTOFADE is deliberately absent — it is a colour to *draw* a faded photo with,
## never a target to snap arbitrary geometry onto. It sat alone near luma 0.65 and caught every
## lit mid-grey, which is what turned the gate's trunks pink.
const SNAP_SET := [INK, GRAPHITE, INK_SOFT, PAPER_DARK, PAPER_MID, PAPER_SHADE, PAPER_DEEP, PAPER, TALLOW, KITCHEN, BROWN_PAPER, AIRLINE, GREEN, RED]

static func nearest(c: Color) -> Color:
	## Snap any colour to the nearest entry Heaven is allowed to paint with. The look shader
	## does this per pixel from SNAP_SET; this is for code that builds colours at runtime.
	var best := PAPER
	var best_d := INF
	for p in SNAP_SET:
		var d: float = (c.r - p.r) ** 2 + (c.g - p.g) ** 2 + (c.b - p.b) ** 2
		if d < best_d:
			best_d = d
			best = p
	return best
