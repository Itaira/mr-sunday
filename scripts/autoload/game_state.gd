## GameState — everything that survives a scene change, and some things
## that survive a loop. Saved to user://sunday.save as JSON.
##
## Two kinds of state:
##   run state  — bag, hunger, flags. Cleared when he closes his eyes (reset_run).
##   loop state — loops completed, launches, marks, player_name, ledger.
##                Survives resets. This is what corrupts the menu.
extends Node

const SAVE_PATH := "user://sunday.save"
const SAVE_VERSION := 1

signal hunger_changed(value: float)
signal bag_changed(bag: Array)
signal marked(total: int)

# --- loop state -------------------------------------------------------------
var loops_completed: int = 0     # how many times he has seen "see you next time"
var launches: int = 0            # how many times the game has been opened. the thud gets louder.
var marks: int = 0               # bindings: things he accepted in Hell. permanent.
var player_name: String = ""     # whatever they typed. the narrator uses "Corvin" anyway.
var ledger: Dictionary = {}      # reward id -> unix time first earned (the Bottler's ledger)
## What the loop remembers about him. Survives reset_run() on purpose: the Guide's photograph, the
## count of what he tidied, the lies. Loop state, not run state — "the kitchen is exactly as tidy
## as the player made Hell" only works if closing his eyes does not wipe it.
var chronicle: Dictionary = {}

# --- run state --------------------------------------------------------------
var bag: Array = []              # item ids. "bag" itself is an item — the first thing he took.
var hunger: float = 0.0          # 0.0 calm .. 1.0 the old man. never shown as a number.
var flags: Dictionary = {}       # anything scene-to-scene: "cabin_visited", "guide_asked_bag_1", ...
var mirror_looks: int = 0        # each look costs years. see SceneRouter.age()

func _ready() -> void:
	load_game()
	launches += 1
	save_game()

# --- queries ----------------------------------------------------------------
func is_corrupted() -> bool:
	return loops_completed >= 1

func has_flag(flag: String) -> bool:
	return flags.get(flag, false)

func has_item(id: String) -> bool:
	return id in bag

func fuse() -> int:
	## 0..3. how many tiers of dialogue have closed. polite goes first.
	return clampi(int(floor(hunger * 4.0)), 0, 3)

# --- mutations --------------------------------------------------------------
func set_flag(flag: String, value: Variant = true) -> void:
	## a fact, or a count: the value can be anything JSON keeps
	flags[flag] = value
	save_game()

func take(id: String) -> void:
	## Rule 1. Taking is not the same as accepting — see accept().
	if id in bag:
		return
	bag.append(id)
	bag_changed.emit(bag)
	save_game()

func accept(id: String) -> void:
	## Accepting an OFFER binds him. Permanent. The Guide notices.
	take(id)
	marks += 1
	hunger = 0.0
	marked.emit(marks)
	hunger_changed.emit(hunger)
	save_game()

func refuse() -> void:
	## Refusing shortens the fuse.
	hunger = minf(hunger + 0.12, 1.0)
	hunger_changed.emit(hunger)
	save_game()

func squint() -> void:
	## Looking closer is the only mechanic that costs. A little, each time.
	hunger = minf(hunger + 0.04, 1.0)
	hunger_changed.emit(hunger)
	save_game()

func tally(key: String, by := 1) -> int:
	## The Guide counts silently. Survives the loop.
	var n := int(chronicle.get(key, 0)) + by
	chronicle[key] = n
	save_game()
	return n

func record(key: String, value) -> void:
	## Set (not increment) something the loop must remember. Survives reset_run().
	chronicle[key] = value
	save_game()

func counted(key: String) -> int:
	return int(chronicle.get(key, 0))

func earn(reward_id: String) -> void:
	## Rewards are never handed over. They turn up later. This just logs
	## that the world owes him one; the receiving scene checks the ledger.
	if not ledger.has(reward_id):
		ledger[reward_id] = Time.get_unix_time_from_system()
	save_game()

func look_in_mirror() -> void:
	mirror_looks += 1
	save_game()

func complete_loop() -> void:
	take_photograph()
	loops_completed += 1
	reset_run()

func take_photograph() -> void:
	## Every time he closes his eyes to end a loop, the Guide takes a photograph. He has no eyes, so
	## it is a photograph of whatever he was TOLD: what was in the bag, how hungry he was, the last
	## lie. It is pasted on the cabin wall next loop, over the older ones.
	## Never shown to the player as data — `island.gd` draws it.
	var photos: Array = chronicle.get("photos", [])
	photos.append({
		"loop": loops_completed,
		"items": bag.duplicate(),
		"fuse": fuse(),
		"marks": marks,
		"lies": int(chronicle.get("lies", 0)),
		"tidied": int(chronicle.get("tidied", 0)),
	})
	# he only keeps so many. the oldest are underneath, and the deepest are the most burned.
	if photos.size() > 12:
		photos = photos.slice(photos.size() - 12)
	chronicle["photos"] = photos
	save_game()

func photographs() -> Array:
	return chronicle.get("photos", [])

func reset_run() -> void:
	## Closing his eyes. Dying does not call this.
	bag.clear()
	hunger = 0.0
	flags.clear()
	mirror_looks = 0
	save_game()

# --- persistence ------------------------------------------------------------
func save_game() -> void:
	var data := {
		"v": SAVE_VERSION,
		"loops_completed": loops_completed,
		"launches": launches,
		"marks": marks,
		"player_name": player_name,
		"ledger": ledger,
		"chronicle": chronicle,
		"bag": bag,
		"hunger": hunger,
		"flags": flags,
		"mirror_looks": mirror_looks,
		# the save is dated years before the game was installed.
		"saved_at": Time.get_unix_time_from_system() - 11 * 365 * 24 * 3600,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	loops_completed = int(parsed.get("loops_completed", 0))
	launches = int(parsed.get("launches", 0))
	marks = int(parsed.get("marks", 0))
	player_name = str(parsed.get("player_name", ""))
	ledger = parsed.get("ledger", {})
	chronicle = parsed.get("chronicle", {})
	bag = parsed.get("bag", [])
	hunger = float(parsed.get("hunger", 0.0))
	flags = parsed.get("flags", {})
	mirror_looks = int(parsed.get("mirror_looks", 0))

func wipe() -> void:
	## Dev only. There is no in-game way to forget.
	loops_completed = 0
	launches = 0
	marks = 0
	player_name = ""
	ledger = {}
	chronicle = {}
	reset_run()
