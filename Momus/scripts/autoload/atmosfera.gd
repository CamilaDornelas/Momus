extends CanvasLayer
## ATMOSFERA (autoload "Atmosfera")
## Vinheta (cantos escuros), granulado de filme e poeira flutuando por cima do jogo.
## Atmosfera.set_enabled(false) desliga tudo.

const SHADER := """
shader_type canvas_item;
uniform float strength = 0.6;
uniform float grain = 0.05;
float rand(vec2 co) { return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = UV - vec2(0.5);
	uv.x *= 1.15;
	float v = smoothstep(0.38, 0.85, length(uv)) * strength;
	float n = rand(floor(UV * vec2(640.0, 360.0)) + floor(TIME * 18.0) * 7.0);
	float ga = grain * abs(n - 0.5) * 2.0;
	vec3 dark = vec3(0.03, 0.005, 0.015);
	vec3 g = vec3(step(0.5, n));
	float a = clamp(v + ga, 0.0, 1.0);
	vec3 col = (dark * v + g * ga) / max(a, 0.001);
	COLOR = vec4(col, a);
}
"""

var _rect: ColorRect
var _dust: CPUParticles2D


func _ready() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS

	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SHADER
	mat.shader = sh
	_rect.material = mat
	add_child(_rect)

	_dust = CPUParticles2D.new()
	_dust.position = Vector2(320, 180)
	_dust.amount = 45
	_dust.lifetime = 9.0
	_dust.preprocess = 9.0
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.emission_rect_extents = Vector2(330, 190)
	_dust.direction = Vector2(1, -0.3)
	_dust.spread = 180.0
	_dust.gravity = Vector2(0, 1.5)
	_dust.initial_velocity_min = 2.0
	_dust.initial_velocity_max = 6.0
	_dust.scale_amount_min = 1.0
	_dust.scale_amount_max = 2.0
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.9, 0.75, 0.0))
	grad.set_color(1, Color(1, 0.9, 0.75, 0.0))
	grad.add_point(0.3, Color(1, 0.9, 0.75, 0.35))
	grad.add_point(0.7, Color(1, 0.9, 0.75, 0.3))
	_dust.color_ramp = grad
	add_child(_dust)


func set_enabled(value: bool) -> void:
	visible = value


func set_dust(value: bool) -> void:
	_dust.visible = value
