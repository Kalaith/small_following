extends Node2D
## The light over a map: its time of day, cloud shadows, lamplight, chimney smoke
## and whatever drifts in its air, with a soft veil over the whole picture. Only
## looks: nothing here is asked about by the rules. Reduce motion stills it.

const Painted = preload("res://scripts/painted.gd")
const CLOUDS: Shader = preload("res://assets/shaders/clouds.gdshader")
const VEIL: Shader = preload("res://assets/shaders/veil.gdshader")
## Each map's hour. `air` is what drifts: pollen, leaves, petals or fireflies;
## `lamps` is how strongly its lights show against the day.
const MOODS: Dictionary = {
	"bramblewick": {"tint": Color(1.0, 0.985, 0.94), "clouds": 0.13, "lamps": 0.55, "air": "pollen", "count": 34, "beam": Color("ffe3a8"), "beams": 0.09, "vignette": 0.34},
	"bellmarket": {"tint": Color(1.0, 0.965, 0.90), "clouds": 0.12, "lamps": 0.55, "air": "pollen", "count": 26, "beam": Color("ffd08a"), "beams": 0.15, "vignette": 0.36},
	"lantern_fair": {"tint": Color(0.68, 0.64, 0.84), "clouds": 0.10, "lamps": 1.0, "air": "fireflies", "count": 40, "beam": Color("a88cff"), "beams": 0.04, "vignette": 0.50},
	"university": {"tint": Color(1.0, 0.95, 0.88), "clouds": 0.13, "lamps": 0.7, "air": "leaves", "count": 26, "beam": Color("ffc880"), "beams": 0.14, "vignette": 0.38},
	"rosecourt": {"tint": Color(1.0, 0.98, 0.97), "clouds": 0.15, "lamps": 0.6, "air": "petals", "count": 34, "beam": Color("ffe0c0"), "beams": 0.13, "vignette": 0.32},
	"abbey": {"tint": Color(1.0, 0.92, 0.85), "clouds": 0.17, "lamps": 0.85, "air": "pollen", "count": 38, "beam": Color("ffc070"), "beams": 0.20, "vignette": 0.42},
}
const PUFFS: int = 7
const LEAVES: Array[Color] = [Color("c9762f"), Color("dba53f"), Color("a8522c"), Color("8f9a45")]
const PETALS: Array[Color] = [Color("f3b7c6"), Color("e58aa2"), Color("fbe6ea")]

var still: bool = false
var _mood: Dictionary = MOODS.bramblewick
var _time: float = 0.0
var _daylight := CanvasModulate.new()
var _clouds := ColorRect.new()
var _smoke := Node2D.new()
var _lamps := Node2D.new()
var _air := Node2D.new()
var _veil := ColorRect.new()
## Each light: where it is, its reach and its colour.
var _lights: Array[Array] = []
var _chimneys: Array[Vector2] = []


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_daylight)
	var cover := ShaderMaterial.new()
	cover.shader = CLOUDS
	cover.set_shader_parameter("grain", Painted.grain())
	_clouds.material = cover
	_clouds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lamps.material = Painted.additive()
	# Over every prop and person, under the payouts that rise from them (10).
	for layer in [_smoke, _clouds, _lamps, _air]:
		layer.z_index = 5
		add_child(layer)
	_smoke.draw.connect(_draw_smoke)
	_lamps.draw.connect(_draw_lamps)
	_air.draw.connect(_draw_air)
	var canvas := CanvasLayer.new()
	canvas.layer = 1
	add_child(canvas)
	var light := ShaderMaterial.new()
	light.shader = VEIL
	_veil.material = light
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(_veil)


## Sets the hour for `area` and finds every light and chimney on its map.
func dress(area: String, world: Node2D, props: Array[Node]) -> void:
	_mood = MOODS[area]
	_daylight.color = _mood.tint
	Painted.undimmed = Color(1.0 / _mood.tint.r, 1.0 / _mood.tint.g, 1.0 / _mood.tint.b)
	_clouds.size = world.WORLD_SIZE
	_clouds.material.set_shader_parameter("strength", _mood.clouds)
	for key in ["beams", "vignette"]:
		_veil.material.set_shader_parameter(key, _mood[key])
	_veil.material.set_shader_parameter("beam_colour", _mood.beam)
	_air.material = Painted.additive() if _mood.air in ["pollen", "fireflies"] else null
	_lights.clear()
	_chimneys.clear()
	var sources: Array[Node] = props.duplicate()
	sources.append(world)
	for source in sources:
		if source.has_method("lights"):
			for lamp in source.lights():
				_lights.append([source.position + lamp[0], lamp[1], lamp[2]])
		if source.has_method("smoke"):
			for top in source.smoke():
				_chimneys.append(source.position + top)
	_redraw()


func set_still(value: bool) -> void:
	still = value
	Painted.set_still(value)
	for sheet in [_clouds, _veil]:
		sheet.material.set_shader_parameter("speed", 0.0 if value else 1.0)
	_redraw()


func _process(delta: float) -> void:
	if not still:
		_time += delta
	_redraw()


func _redraw() -> void:
	for layer in [_smoke, _lamps, _air]:
		layer.queue_redraw()


## What the camera shows, in the map's own space, with a margin.
func _view() -> Rect2:
	var inverse: Transform2D = get_canvas_transform().affine_inverse()
	return Rect2(inverse * Vector2.ZERO, inverse.basis_xform(get_viewport_rect().size)).grow(60.0)


func _draw_lamps() -> void:
	var view: Rect2 = _view()
	for index in range(_lights.size()):
		var lamp: Array = _lights[index]
		if not view.grow(lamp[1]).has_point(lamp[0]):
			continue
		var flicker: float = 0.92 + 0.08 * sin(_time * 7.0 + index * 2.1) * sin(_time * 3.1 + index)
		var tint: Color = lamp[2]
		Painted.glow(_lamps, lamp[0], lamp[1] * (0.97 + flicker * 0.03), Color(tint, tint.a * flicker * float(_mood.lamps)))


func _draw_smoke() -> void:
	for index in range(_chimneys.size()):
		for puff in range(PUFFS):
			var age: float = fposmod(_time * 0.11 + float(puff) / PUFFS + index * 0.37, 1.0)
			var at: Vector2 = _chimneys[index] + Vector2(age * 46.0 + sin(age * 7.0 + index) * 7.0, -age * 96.0)
			Painted.glow(_smoke, at, 9.0 + age * 24.0, Color(0.93, 0.91, 0.94, 0.34 * sin(age * PI)))


## Everything in the air belongs to the map, not the screen: walking passes it by.
func _draw_air() -> void:
	if still:
		return
	var view: Rect2 = _view()
	for index in range(int(_mood.count)):
		var seed_at := Vector2(fposmod(index * 0.7548777, 1.0), fposmod(index * 0.5698403, 1.0)) * view.size
		var sway := Vector2(sin(_time * 0.7 + index * 1.7) * 26.0, cos(_time * 0.5 + index * 2.3) * 14.0)
		var drift: Vector2 = {"pollen": Vector2(9, -5), "fireflies": Vector2(3, -2), "leaves": Vector2(24, 30), "petals": Vector2(20, 22)}[_mood.air] * _time * (0.7 + (index % 5) * 0.15)
		var at: Vector2 = view.position + (seed_at + sway + drift - view.position).posmodv(view.size)
		match _mood.air:
			"pollen":
				var shine: float = 0.35 + 0.35 * sin(_time * 1.3 + index * 2.0)
				Painted.glow(_air, at, 5.0 + index % 4 * 1.6, Color(1.0, 0.93, 0.65, shine))
			"fireflies":
				var shine: float = pow(maxf(0.0, sin(_time * 1.5 + index * 1.9)), 2.0)
				Painted.glow(_air, at, 17.0, Color(0.8, 1.0, 0.4, 0.45 * shine))
				Painted.glow(_air, at, 5.0, Color(1.0, 1.0, 0.7, shine))
			_:
				var tints: Array[Color] = LEAVES if _mood.air == "leaves" else PETALS
				var turn: float = _time * (0.8 + index % 3 * 0.4) + index
				var along := Vector2.from_angle(turn) * (6.4 if _mood.air == "leaves" else 5.0)
				var across: Vector2 = along.orthogonal() * (0.16 + 0.4 * absf(sin(turn * 1.7)))
				_air.draw_colored_polygon(PackedVector2Array([at - along, at + across - along * 0.2, at + along, at - across - along * 0.2]), Color(tints[index % tints.size()], 0.9))
