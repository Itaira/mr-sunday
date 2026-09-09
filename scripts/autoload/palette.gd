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
const MOSS := Color("1e3a26")         # canopies, the ground under trees
const EARTH := Color("2b2a22")        # the ground, the path
const STONE := Color("4b4f55")        # rocks, the well
const SAND := Color("5c574a")         # the shore
const WOOD := Color("6b4c2e")         # the cabin, the boat, furniture

# --- the paper (Heaven, the UI) ---------------------------------------------
const PAPER := Color("efe6d3")        # drawing ground, cut edges, subtitles
const PAPER_DEEP := Color("e3d7bf")   # a second sheet
const KITCHEN := Color("b8873e")      # 1970s mustard, linoleum ochre, the house
const BROWN_PAPER := Color("8c6a45")  # the bag, the paper sky
const GRAPHITE := Color("3b3631")     # every drawn line, the Guide, the lids
const INK := Color("2a2622")          # text on paper
const INK_SOFT := Color("6a625a")     # secondary text
const PHOTOFADE := Color("d48ba1")    # what a colour print fades to

# --- the count thread, the living world ------------------------------------
const AIRLINE := Color("1f4e9c")      # the seats, the belt sign, the ticket
const GREEN := Color("4f7a3a")        # the plant, the Vine, the true text
const RED := Color("a83232")          # his hands, progressively. reserved. no blood anywhere.

const PAPER_ALL := [PAPER, PAPER_DEEP, TALLOW, KITCHEN, BROWN_PAPER, GRAPHITE, INK, INK_SOFT, PHOTOFADE, AIRLINE, GREEN, RED]
const ALL := PAPER_ALL

static func nearest(c: Color) -> Color:
	## Snap any colour to the nearest paper entry. Heaven's look shader does this per pixel;
	## this is for code that builds colours at runtime.
	var best := PAPER
	var best_d := INF
	for p in PAPER_ALL:
		var d: float = (c.r - p.r) ** 2 + (c.g - p.g) ** 2 + (c.b - p.b) ** 2
		if d < best_d:
			best_d = d
			best = p
	return best
