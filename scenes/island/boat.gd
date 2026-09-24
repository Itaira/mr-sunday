## The boat. Night, water, oars. A robed man is rowing and calling him sir.
## Seated on the thwart, the island a black mass ahead with one warm window, the moon over it.
## The bag choice that isn't one: the boat doesn't land until he takes it.
extends WorldStation

const ISLAND := "res://scenes/island/island.tscn"

var _refusals := 0
var _bag: Prop
var _boat: Prop
var _seat: Node3D
var _turned := false
var _guide: Prop

func _build_world() -> void:
	kind = "island"
	load_lines("res://scenes/island/boat.json")
	world.add_child(Water.make(900.0, -0.35))
	world.add_child(Moon.make(Vector3(-0.45, 0.28, -0.85), 420.0, 170.0))
	_boat = Prop.make("boat", "none")
	Shells.boat(_boat)
	_boat.position = Vector3(0, -0.2, 0)
	world.add_child(_boat)
	_seat = Node3D.new()
	_seat.name = "Seat"
	_seat.position = Vector3(0, 0.5, -0.6)
	_boat.add_child(_seat)
	var guide := Prop.make("guide", "none", Vector3.ONE, Color.WHITE, false)
	Shells.figure_seated(guide)
	guide.position = Vector3(0, 0.5, 0.9)
	guide.rotation_degrees.y = 0.0     # he faces the stern, and the water. not you. (+Z is his front)
	_boat.add_child(guide)
	if guide.actor:
		guide.actor.seat_height = 0.38   # the thwart is 0.38 above the boards
	_guide = guide
	hotspot(guide, "the man rowing", func(): _line("He doesn't look up. The oars go in, and come out.", 3.0), 3.0)
	_bag = Prop.make("bag", "box", Vector3(0.5, 0.36, 0.3), P.BROWN_PAPER.darkened(0.3), false)
	_bag.position = Vector3(0.42, 0.12, -1.3)
	_bag.rotation_degrees.y = 20.0
	_boat.add_child(_bag)
	hotspot(_bag, "the bag", func(): if not done and not choices.visible: offer(lines.choices.take, lines.choices.leave), 3.0)
	light(Vector3(0, 1.1, -2.1), P.COLD, 2.2, 8.0, 0.25).name = "Lantern"
	# the island ahead: a black shore with a wood on it, and one window lit up the hill
	var t := Terrain.make(Rect2(-80, -200, 160, 150), 7, [], [], -52.0)
	t.position.z = 0.0
	world.add_child(t)
	world.add_child(Forest.make(t, 160 if Look.is_web else 300, [], [], 5, Rect2(-60, -170, 120, 110), 2.2))
	light(Vector3(12.0, 2.4, -84.0), P.TALLOW, 6.0, 14.0, 0.08).name = "TheWindow"
	var far_cabin := Prop.make("cabin_far", "box", Vector3(5, 3, 5), P.WOOD.darkened(0.6), false)
	far_cabin.position = Vector3(13.0, t.height_at(13.0, -86.0), -86.0)
	world.add_child(far_cabin)
	teach("look", "click to look")

func _opening() -> void:
	await player.sit(_seat, 75.0, 0.05)
	player.look(player.yaw, -16.0)
	await wait(1.4)
	for s in lines.opening:
		say(s)
		await wait(1.6)
	say("")
	await wait(0.4)
	guide_line.say(lines.forgot)
	await wait(1.2)
	offer(lines.choices.take, lines.choices.leave)

func _process(delta: float) -> void:
	super(delta)
	# the boat rocks, and he rocks with it
	var t := _t
	if _boat:
		_boat.rotation_degrees.z = sin(t * 0.9) * 1.4
		_boat.position.y = -0.2 + sin(t * 0.7) * 0.05
	# the oars go in, and come out: the stroke and the oars share one clock (Actor.row)
	if Step.world_ticked:
		Actor.row(_boat, _guide, Step.world_t)
	if player.seated:
		player.head.rotation_degrees.z = sin(t * 0.9) * 1.4
		player.head.position.y = player.seated_eye_height + sin(t * 0.7) * 0.05

func _on_squint(on: bool) -> void:
	say(lines.squint if on else "")

func _choose(index: int) -> void:
	if index == 0:
		_take()
	else:
		_leave()

func _leave() -> void:
	close_choices()
	GameState.refuse()
	var idx := mini(_refusals, lines.leave.size() - 1)
	var l: Dictionary = lines.leave[idx]
	_refusals += 1
	guide_line.clear()
	if l.who == "guide":
		guide_line.say(l.text)
	else:
		say(l.text)
	await wait(1.8)
	say("")
	offer(lines.choices.take, lines.choices.leave)

func _take() -> void:
	if done:
		return
	done = true
	close_choices()
	guide_line.clear()
	GameState.take("bag")
	if GameState.is_corrupted():
		GameState.take("mirror")
	remove_hotspot("the bag")
	say(lines.took_loop2 if GameState.is_corrupted() else lines.took)
	await wait(2.4)
	say("")
	guide_line.say(lines.she_said)
	await wait(1.4)
	say_aside(lines.aside)
	await wait(2.6)
	guide_line.say(lines.sorry)
	await wait(1.8)
	guide_line.clear()
	say_aside("")
	say(lines.turn)
	# the boat turns toward the shore, and he turns with it
	var tw := create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE).set_parallel(true)
	tw.tween_property(_boat, "rotation_degrees:y", 14.0, 3.2)
	tw.tween_property(player, "yaw", player.yaw + 14.0, 3.2)
	tw.tween_property(player, "seat_yaw", player.seat_yaw + 14.0, 3.2)
	await wait(3.0)
	SceneRouter.blink_to(ISLAND, 0.8)
