extends RefCounted
## Efectos compartidos entre la UI y el anillo de dedos.

const Data = preload("res://scripts/data.gd")
const OUTLINE = preload("res://scripts/outline.gdshader")

static var _outline_mats := {}   # "mod:metal" -> ShaderMaterial (uno por aspecto, compartido)


## Material con el contorno del color de la calidad ("normal" no lleva) y el dibujo hecho de
## metal (0 = como es, 1 bronce a 5 cósmico); null si no hay nada que cambiar.
static func outline_for(mod_id: String, metal := 0) -> ShaderMaterial:
	if (mod_id == "normal" and metal == 0) or not Data.MODIFIERS.has(mod_id):
		return null
	var key := "%s:%d" % [mod_id, metal]
	if not _outline_mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = OUTLINE
		m.set_shader_parameter("outline_color", Color.TRANSPARENT if mod_id == "normal" else Data.MODIFIERS[mod_id].color)
		m.set_shader_parameter("metal_level", metal)
		_outline_mats[key] = m
	return _outline_mats[key]


## El contorno dorado y además el dibujo hecho de oro: el taco dorado.
static func gold() -> ShaderMaterial:
	if not _outline_mats.has("oro"):
		var m: ShaderMaterial = outline_for("dorado").duplicate()
		m.set_shader_parameter("gold", true)
		_outline_mats["oro"] = m
	return _outline_mats["oro"]
