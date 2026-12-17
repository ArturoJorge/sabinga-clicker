extends RefCounted
## Efectos compartidos entre la UI y el anillo de dedos.

const Data = preload("res://scripts/data.gd")
const OUTLINE = preload("res://scripts/outline.gdshader")

static var _outline_mats := {}   # mod_id -> ShaderMaterial (uno por color, compartido)


## Material de contorno del color de la calidad; null para "normal" (sin contorno).
static func outline_for(mod_id: String) -> ShaderMaterial:
	if mod_id == "normal" or not Data.MODIFIERS.has(mod_id):
		return null
	if not _outline_mats.has(mod_id):
		var m := ShaderMaterial.new()
		m.shader = OUTLINE
		m.set_shader_parameter("outline_color", Data.MODIFIERS[mod_id].color)
		_outline_mats[mod_id] = m
	return _outline_mats[mod_id]


## El contorno dorado y además el dibujo hecho de oro: el taco dorado.
static func gold() -> ShaderMaterial:
	if not _outline_mats.has("oro"):
		var m: ShaderMaterial = outline_for("dorado").duplicate()
		m.set_shader_parameter("gold", true)
		_outline_mats["oro"] = m
	return _outline_mats["oro"]
