extends SubViewport
## Draws a piece of still art once, at twice its size, and keeps the picture. A
## map's floor is thousands of strokes: showing it from a texture costs one, and
## shrinking it back smooths every edge.
##
## The art is drawn by a twin of the node that shows it: same script, same place,
## `sketching` set. Its `_draw` paints; the shown node's draws this texture.

const Painted = preload("res://scripts/painted.gd")
const SHOWN: Shader = preload("res://assets/shaders/baked.gdshader")
const DETAIL: float = 2.0
## No graphics card need take a texture larger than this.
const LARGEST: float = 4096.0

var area := Rect2()


## Bakes `shown`, whose art fills `bounds` in its own space. `keep` names the
## properties its twin needs. `lean` is how many pixels its top sways, `sharpness`
## how many times its size it is drawn at.
static func of(shown: Node2D, bounds: Rect2, keep: Array[String] = [], lean: float = 0.0, sharpness: float = DETAIL) -> SubViewport:
	var twin: Node2D = shown.get_script().new()
	twin.sketching = true
	twin.position = shown.position
	for property in keep:
		twin.set(property, shown.get(property))
	var page: SubViewport = load("res://scripts/sketch.gd").new()
	page.area = bounds
	var detail: float = minf(sharpness, LARGEST / maxf(bounds.size.x, bounds.size.y))
	page.size = Vector2i((bounds.size * detail).ceil())
	page.transparent_bg = true
	page.disable_3d = true
	page.process_mode = Node.PROCESS_MODE_DISABLED
	page.render_target_update_mode = SubViewport.UPDATE_ONCE
	page.add_child(twin)
	shown.add_child(page)
	# Only a viewport already in the tree has a canvas to move.
	page.canvas_transform = Transform2D(0.0, Vector2(detail, detail), 0.0, -(shown.position + bounds.position) * detail)
	var material := ShaderMaterial.new()
	material.shader = SHOWN
	material.set_shader_parameter("phase", shown.position.x * 0.013)
	shown.material = material
	if lean > 0.0:
		Painted.sway(material, lean / bounds.size.x)
	return page


func show_on(canvas: CanvasItem) -> void:
	canvas.draw_texture_rect(get_texture(), area, false)
