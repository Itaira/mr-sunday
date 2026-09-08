## Palette — the only colours in Hell. Reference these by name; never type a hex in a scene.
## Values are provisional until sampled from photographs (a boarding pass, a leaf, a hand).
## See docs/art-direction.md and site/index.html#look.
extends Node

const PAPER := Color("efe6d3")        # drawing ground, cut edges, subtitles
const PAPER_DEEP := Color("e3d7bf")   # a second sheet, the taped photograph of paper
const TALLOW := Color("d9a441")       # Hell's light, candles, the night lamp
const KITCHEN := Color("b8873e")      # 1970s mustard, linoleum ochre, the house
const BROWN_PAPER := Color("8c6a45")  # the bag, floors, the boat, the sky
const GRAPHITE := Color("3b3631")     # every drawn line, the Guide, the lids
const INK := Color("2a2622")          # text on paper
const INK_SOFT := Color("6a625a")     # secondary text
const PHOTOFADE := Color("d48ba1")    # what a colour print fades to: Paradiso, the whales
# --- reserved: one thread each ---------------------------------------------
const AIRLINE := Color("1f4e9c")      # the count only. the only blue.
const GREEN := Color("4f7a3a")        # the plant, the Vine, the true text. the only green.
const RED := Color("a83232")          # his hands, progressively. no blood anywhere.

const ALL := [PAPER, PAPER_DEEP, TALLOW, KITCHEN, BROWN_PAPER, GRAPHITE, INK, INK_SOFT, PHOTOFADE, AIRLINE, GREEN, RED]

static func nearest(c: Color) -> Color:
	## Snap any colour to the nearest palette entry. The screen shader does this per pixel;
	## this is for code that builds colours at runtime.
	var best := PAPER
	var best_d := INF
	for p in ALL:
		var d: float = (c.r - p.r) ** 2 + (c.g - p.g) ** 2 + (c.b - p.b) ** 2
		if d < best_d:
			best_d = d
			best = p
	return best
