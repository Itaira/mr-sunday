## The plane. He boards, finds his seat, sits, and the belt does itself. The passenger beside him
## is asleep with his eyes open; look away and back and the seat is empty, belted. One choice:
## the window or his eyes. Both close his eyes. The living world: clean, even, correct.
extends WorldStation

const KITCHEN := "res://scenes/prologue/kitchen.tscn"
const ROWS := 12
const FIRST_ROW := 10
const PITCH := 0.85
const FRONT_Z := 12.0

var L: Dictionary = {}
var _seats: Dictionary = {}        # "14A" -> Prop
var _my_seat: Prop
var _seat_marker: Node3D
var _passenger: Prop
var _passenger_gone := false
var _away_t := 0.0
var _wrong := 0
var _sat := false
var card: Label

func _build_world() -> void:
	kind = "living_night"
	load_lines("res://scenes/prologue/prologue.json")
	L = lines
	_cabin()
	_seats_and_people()
	card = Label.new()
	card.name = "Card"
	card.text = L.card
	card.theme_type_variation = &"Typewriter"
	card.add_theme_font_size_override("font_size", 14)
	card.add_theme_color_override("font_color", P.AIRLINE)
	card.position = Vector2(28, 660)
	ui.add_child(card)
	teach("walk", "click to look   ·   WASD walks")
	spawn_spots = {"door": [Vector3(0, 0, FRONT_Z + 1.6), 0.0]}

func _cabin() -> void:
	var cabin := Prop.make("plane_cabin", "none")
	if cabin.is_placeholder:
		var grey := Prop.placeholder_material(Color("d6d3cc"))
		var pale := Prop.placeholder_material(Color("e9e7e2"))
		var carpet := Prop.placeholder_material(P.AIRLINE.darkened(0.55))
		var length := ROWS * PITCH + 6.0
		var zc := FRONT_Z - ROWS * PITCH * 0.5 + 1.0
		Shells.box_on(cabin, Vector3(3.4, 0.1, length), Vector3(0, -0.05, zc), carpet)
		Shells.box_on(cabin, Vector3(3.4, 0.1, length), Vector3(0, 2.15, zc), pale, Vector3.ZERO, false)
		for side in [-1.0, 1.0]:
			Shells.box_on(cabin, Vector3(0.1, 1.1, length), Vector3(side * 1.72, 0.55, zc), grey)
			Shells.box_on(cabin, Vector3(0.1, 0.7, length), Vector3(side * 1.62, 1.45, zc), grey, Vector3(0, 0, side * -12.0))
			Shells.box_on(cabin, Vector3(0.1, 0.5, length), Vector3(side * 1.42, 1.98, zc), pale, Vector3(0, 0, side * -30.0), false)
			Shells.box_on(cabin, Vector3(0.7, 0.34, length - 2.0), Vector3(side * 1.25, 1.75, zc), grey, Vector3.ZERO, false)   # the bins
			for i in ROWS + 2:
				var z := FRONT_Z + 0.5 - i * PITCH
				Shells.box_on(cabin, Vector3(0.02, 0.32, 0.26), Vector3(side * 1.66, 1.35, z), Shells.glow(P.FOG.lightened(0.28), 0.38), Vector3(0, 0, side * -12.0), false)
		# the door and the galley at the front, the bulkhead
		Shells.box_on(cabin, Vector3(3.4, 2.2, 0.1), Vector3(0, 1.1, FRONT_Z + 3.0), grey)
		Shells.box_on(cabin, Vector3(1.0, 2.2, 0.6), Vector3(1.2, 1.1, FRONT_Z + 2.4), grey)
		Shells.box_on(cabin, Vector3(3.4, 2.2, 0.1), Vector3(0, 1.1, FRONT_Z - ROWS * PITCH - 1.5), grey)
	world.add_child(cabin)
	var sign := Prop.make("belt_sign", "box", Vector3(0.3, 0.14, 0.05), Color("2a2a2a"), false)
	Shells.box_on(sign, Vector3(0.26, 0.1, 0.01), Vector3(0, 0.07, 0.03), Shells.glow(P.AIRLINE.lightened(0.12), 0.7), Vector3.ZERO, false)
	sign.position = Vector3(0, 1.95, FRONT_Z + 1.0)
	world.add_child(sign)
	hotspot(sign, "the belt sign", func(): _line(L.belt_sign, 2.8), 3.0)
	var attendant := Prop.make("attendant", "figure", Vector3(0.5, 1.7, 0.5))
	attendant.position = Vector3(-1.0, 0, FRONT_Z + 2.2)
	attendant.rotation_degrees.y = 200.0
	world.add_child(attendant)
	attendant.act("clasp")
	hotspot(attendant, "the attendant", func(): _line(L.attendant, 3.0), 3.0)
	var lamp := light(Vector3(0, 2.0, FRONT_Z - 2.0), Color("fff2dc"), 1.2, 12.0)
	lamp.name = "CabinLight"
	var lamp2 := light(Vector3(0, 2.0, FRONT_Z - 8.0), Color("fff2dc"), 1.2, 12.0)
	lamp2.name = "CabinLight2"

func _seats_and_people() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 14
	var mine: String = L.seat
	var taken := ["14B", "11C", "12A", "13D", "16B", "17A", "18D", "19C", "21B"]
	for r in ROWS:
		var row := FIRST_ROW + r
		var z := FRONT_Z - r * PITCH
		for letter in ["A", "B", "C", "D"]:
			var x: float = {"A": -1.2, "B": -0.7, "C": 0.7, "D": 1.2}[letter]
			var id := "%d%s" % [row, letter]
			var seat := Prop.make("seat", "none")
			if seat.is_placeholder:
				var blue := Prop.placeholder_material(P.AIRLINE)
				var dark := Prop.placeholder_material(P.AIRLINE.darkened(0.35))
				Shells.box_on(seat, Vector3(0.48, 0.42, 0.5), Vector3(0, 0.21, 0), dark)
				Shells.box_on(seat, Vector3(0.48, 0.08, 0.5), Vector3(0, 0.46, 0), blue, Vector3.ZERO, false)
				Shells.box_on(seat, Vector3(0.48, 0.7, 0.1), Vector3(0, 0.8, 0.22), blue, Vector3(-6, 0, 0))
				Shells.box_on(seat, Vector3(0.48, 0.16, 0.08), Vector3(0, 1.1, 0.24), dark, Vector3.ZERO, false)   # the headrest
			seat.position = Vector3(x, 0, z)
			seat.rotation_degrees.y = 180.0   # seats face the nose; he walks in from it
			seat.name = "Seat" + id
			world.add_child(seat)
			_seats[id] = seat
			if id == mine:
				_my_seat = seat
				_seat_marker = Node3D.new()
				_seat_marker.position = Vector3(0, 0.46, 0)
				seat.add_child(_seat_marker)
				hotspot(seat, "%s · yours" % id, _sit, 2.2)
			else:
				hotspot(seat, "%s · not yours" % id, _wrong_seat, 2.0)
			if id in taken:
				var who := Prop.make("passenger", "none", Vector3.ONE, Color.WHITE, false)
				Shells.figure_seated(who)
				who.position = Vector3(0, 0.46, 0.08)
				if who.actor:
					who.rotation_degrees.y = 180.0   # models face +Z; the seat faces -Z
					who.act("sit", true)             # asleep with his eyes open: not a breath
				seat.add_child(who)
				if id == "14B":
					_passenger = who
					hotspot(who, "the passenger", func(): _line(L.passenger, 3.0), 2.0)

func _opening() -> void:
	take_spawn()
	teleport(spawn_spots.door[0], spawn_spots.door[1])
	await wait(0.8)
	var list: Array = L.boarding.duplicate()
	if GameState.is_corrupted():
		list.append(L.boarding_loop2)
	_lines(list, 2.4)

func _wrong_seat() -> void:
	if _sat:
		return
	_line(L.wrong_seat_again if _wrong > 0 else L.wrong_seat, 2.0)
	_wrong += 1

func _sit() -> void:
	if _sat:
		return
	_sat = true
	remove_hotspot("%s · yours" % L.seat)
	await player.sit(_seat_marker, 70.0)
	say(L.belt)
	hint.text = "the mouse turns your head"
	await wait(2.6)
	say("")
	await wait(3.4)
	if done:
		return
	say(L.prompt)
	offer(L.choices.window, L.choices.eyes)

func _process(delta: float) -> void:
	super(delta)
	if done or _passenger == null or _passenger_gone or not player.seated:
		return
	# look away and back, and the seat beside you is empty
	var ang := looking_at(_passenger.global_position + Vector3(0, 0.8, 0))
	if ang > 45.0:
		_away_t += delta
	elif ang < 22.0 and _away_t > 1.2:
		_passenger_gone = true
		_passenger.visible = false
		remove_hotspot("the passenger")
		if subtitle.text == "":
			_line(L.empty, 3.0)

func _choose(index: int) -> void:
	if done:
		return
	done = true
	GameState.set_flag("prologue_choice_" + ("window" if index == 0 else "eyes"))
	close_choices()
	say(L.close)
	await wait(1.1)
	SceneRouter.blink_to(KITCHEN, 1.0)
