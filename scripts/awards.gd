extends "res://scripts/minigame.gd"
## Sabinga Awards de El Papu: tres nominados entre tus productores; el que elegís
## produce x3 por un rato.

var _row: HBoxContainer
var _nominees: Array = []   # se mantienen hasta premiar: cerrar y abrir no los cambia


func _ready() -> void:
	build("Sabinga Awards", GOLD)
	label("Y el Sabinga Award es para… (produce x%d por %d s)" % [int(Data.AWARD_MULT), int(Data.POWERUPS.premio.seconds)], 16, MUTED)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 14)
	box.add_child(_row)
	button("Volver", close)
	Game.reborn.connect(func(_n: int) -> void: _nominees = [])


func open() -> void:
	if _nominees.is_empty():
		_nominees = Game.pick_nominees()
	for c in _row.get_children():
		c.queue_free()
	for id in _nominees:
		var g := Data.gen(id)
		var sps := 0.0
		var click := 0.0
		for grp in Game.groups_of(id).values():
			sps += grp.sps
			click += grp.click
		var b := Button.new()
		b.icon = load(g.icon)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.text = "%s\n%s" % [g.name, Data.fmt(sps) + "/s" if sps >= click else Data.fmt(click) + " por click"]
		b.custom_minimum_size = Vector2(190, 200)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(_award.bind(id))
		_row.add_child(b)
	show()


func _award(id: String) -> void:
	_nominees = []
	Game.give_award(id)
	Sfx.play("quality")
	hide()
