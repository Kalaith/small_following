extends RefCounted
## Shared light and texture for art drawn in code: soft shadows and glows, and
## the shaders that give flat shapes a painted surface. Everything is made once
## and reused.

const GROUND: Shader = preload("res://assets/shaders/ground.gdshader")
const PROP: Shader = preload("res://assets/shaders/prop.gdshader")
const FIGURE: Shader = preload("res://assets/shaders/figure.gdshader")
const GRAIN_SIZE: int = 256
## How far a tree's crown leans in the wind, in pixels; still with Reduce motion.
const TREE_SWAY: float = 4.0

static var _soft: GradientTexture2D
static var _grain: ImageTexture
static var _figure: ShaderMaterial
static var _additive: CanvasItemMaterial
## Every tree in the wind: its material, weakly held, and how far it leans.
static var _swaying: Array[Array] = []
static var still: bool = false
## Undoes the map's hour, for the words and counts that must read at any time of day.
static var undimmed := Color.WHITE


## A white disc fading to nothing at its rim.
static func soft_disc() -> Texture2D:
	if _soft == null:
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
		fade.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0)])
		_soft = GradientTexture2D.new()
		_soft.gradient = fade
		_soft.fill = GradientTexture2D.FILL_RADIAL
		_soft.fill_from = Vector2(0.5, 0.5)
		_soft.fill_to = Vector2(1.0, 0.5)
		_soft.width = 128
		_soft.height = 128
	return _soft


## Seamless noise for grain, cloud cover and washes.
static func grain() -> Texture2D:
	if _grain == null:
		var noise := FastNoiseLite.new()
		noise.seed = 7
		noise.frequency = 0.018
		noise.fractal_octaves = 4
		var image: Image = noise.get_seamless_image(GRAIN_SIZE, GRAIN_SIZE)
		image.generate_mipmaps()
		_grain = ImageTexture.create_from_image(image)
	return _grain


static func shadow(canvas: CanvasItem, at: Vector2, radii: Vector2, tint: Color) -> void:
	var reach: Vector2 = radii * 1.45
	canvas.draw_texture_rect(soft_disc(), Rect2(at - reach, reach * 2.0), false, Color(tint, minf(1.0, tint.a * 2.3)))


static func glow(canvas: CanvasItem, at: Vector2, radius: float, tint: Color) -> void:
	canvas.draw_texture_rect(soft_disc(), Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, tint)


## A rectangle that changes colour from top to bottom.
static func fade_rect(canvas: CanvasItem, area: Rect2, top: Color, bottom: Color) -> void:
	canvas.draw_polygon(PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]), PackedColorArray([top, top, bottom, bottom]))


static func additive() -> CanvasItemMaterial:
	if _additive == null:
		_additive = CanvasItemMaterial.new()
		_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _additive


static func ground() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = GROUND
	material.set_shader_parameter("grain", grain())
	return material


static func figure() -> ShaderMaterial:
	if _figure == null:
		_figure = ShaderMaterial.new()
		_figure.shader = FIGURE
	return _figure


## Lights a prop standing at its position in the world.
static func dress(prop: Node2D) -> void:
	var material := ShaderMaterial.new()
	material.shader = PROP
	material.set_shader_parameter("grain", grain())
	material.set_shader_parameter("feet", prop.position)
	material.set_shader_parameter("tall", maxf(60.0, -(prop.visual_rect() as Rect2).position.y))
	prop.material = material


## Lets a baked picture lean in the wind by `share` of its width.
static func sway(material: ShaderMaterial, share: float) -> void:
	material.set_shader_parameter("sway", 0.0 if still else share)
	_swaying.append([weakref(material), share])


## Reduce motion holds the trees still, those already standing included.
static func set_still(value: bool) -> void:
	still = value
	var standing: Array[Array] = []
	for held in _swaying:
		var material: ShaderMaterial = held[0].get_ref()
		if material != null:
			material.set_shader_parameter("sway", 0.0 if value else held[1])
			standing.append(held)
	_swaying = standing
