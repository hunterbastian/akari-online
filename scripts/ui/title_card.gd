extends CanvasLayer

## The title is the jumpship computer booting: green Silkscreen on a scanlined CRT.

const _PIXEL := preload("res://scripts/ui/pixel_text.gd")
const WORD := "AKARI"
const WORD_SUB := "ONLINE"
const PROMPT := "> PRESS ANY KEY"
const BOOT := [
	"JUMPSHIP COMPUTER  REV 1.0",
	"LIFE SUPPORT ......... OK",
	"NAV  MINA ORBIT ...... OK",
]
const STATUS := "SIGNAL  MINA  STABLE"
const GREEN := Color(0.62, 1.0, 0.72)
const _BOOT_START := 0.55
const _CHARS_PER_SEC := 64.0
const _LINE_GAP := 0.12

var _screen: Control
var _tint: ColorRect
var _scan: ColorRect
var _frame: Panel
var _boot: Array[Label] = []
var _word: Label
var _word_halo: Label
var _sub: Label
var _prompt: Label
var _cursor: ColorRect
var _status: Label
var _black: ColorRect
var _clock := 0.0
var _intro := 0.0
var _dismiss := -1.0
var _word_at := 0.0


func _ready() -> void:
	_screen = Control.new()
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)

	_tint = ColorRect.new()
	_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tint_material := ShaderMaterial.new()
	tint_material.shader = _tint_shader()
	_tint.material = tint_material
	_screen.add_child(_tint)

	_frame = Panel.new()
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.03, 0.01, 0.35)
	style.border_color = Color(GREEN.r, GREEN.g, GREEN.b, 0.35)
	style.anti_aliasing = false
	_frame.add_theme_stylebox_override("panel", style)
	_screen.add_child(_frame)

	for line in BOOT:
		var label := _green_label(line)
		label.visible_characters = 0
		label.modulate.a = 0.75
		_boot.append(label)
		_screen.add_child(label)

	_word_halo = _green_label(WORD)
	_word_halo.add_theme_color_override("font_color", Color(GREEN.r, GREEN.g, GREEN.b, 0.0))
	_word_halo.add_theme_color_override("font_outline_color", Color(GREEN.r, GREEN.g, GREEN.b, 0.18))
	_screen.add_child(_word_halo)
	_word = _green_label(WORD)
	_screen.add_child(_word)
	_sub = _green_label(WORD_SUB)
	_screen.add_child(_sub)

	_prompt = _green_label(PROMPT)
	_screen.add_child(_prompt)
	_cursor = ColorRect.new()
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.color = GREEN
	_screen.add_child(_cursor)

	_status = _green_label(STATUS)
	_status.modulate.a = 0.55
	_screen.add_child(_status)

	_scan = ColorRect.new()
	_scan.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var scan_material := ShaderMaterial.new()
	scan_material.shader = _scan_shader()
	_scan.material = scan_material
	_screen.add_child(_scan)

	_black = ColorRect.new()
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.color = Color(0, 0, 0, 1)
	add_child(_black)

	_word_at = boot_done_at() + 0.15
	get_viewport().size_changed.connect(_layout)
	_layout()
	_apply(0.0)


func set_dismiss(amount: float) -> void:
	_dismiss = amount


func boot_done_at() -> float:
	var t := _BOOT_START
	for line in BOOT:
		t += float(line.length()) / _CHARS_PER_SEC + _LINE_GAP
	return t


func _green_label(text: String) -> Label:
	var label := _PIXEL.make_label(text)
	label.add_theme_color_override("font_color", GREEN)
	return label


func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var unit := _PIXEL.pixel_size(view.y)
	var small := unit * 3 / 2
	var big := unit * 9
	var mid := unit * 4

	var frame_pos := Vector2(round(view.x * 0.078), round(view.y * 0.22))
	var frame_size := Vector2(round(view.x * 0.52), round(view.y * 0.6))
	_frame.position = frame_pos
	_frame.size = frame_size
	var border := maxi(1, int(round(view.y / 540.0)))
	var style := _frame.get_theme_stylebox("panel") as StyleBoxFlat
	style.set_border_width_all(border)
	_screen.pivot_offset = view * 0.5

	var x := frame_pos.x + unit * 2
	var y := frame_pos.y + unit * 2
	for label in _boot:
		label.add_theme_font_size_override("font_size", small)
		label.position = Vector2(x, y)
		label.size = Vector2(frame_size.x, small + 4)
		y += small + unit / 2
	y += unit * 2

	for label in [_word_halo, _word]:
		label.add_theme_font_size_override("font_size", big)
		label.position = Vector2(x - unit / 2, y)
		label.size = Vector2(frame_size.x, big + 8)
	_word_halo.add_theme_constant_override("outline_size", unit)
	y += big + unit / 2
	_sub.add_theme_font_size_override("font_size", mid)
	_sub.position = Vector2(x, y)
	_sub.size = Vector2(frame_size.x, mid + 8)
	var sub_font := FontVariation.new()
	sub_font.base_font = _PIXEL.font()
	sub_font.spacing_glyph = unit * 2
	_sub.add_theme_font_override("font", sub_font)
	y += mid + unit * 3

	var prompt_px := unit * 2
	_prompt.add_theme_font_size_override("font_size", prompt_px)
	_prompt.position = Vector2(x, y)
	_prompt.size = Vector2(frame_size.x, prompt_px + 4)
	var prompt_w := _PIXEL.font().get_string_size(PROMPT, HORIZONTAL_ALIGNMENT_LEFT, -1, prompt_px).x
	_cursor.position = Vector2(x + prompt_w + unit, y + unit / 4)
	_cursor.size = Vector2(unit, prompt_px)
	frame_size.y = y + prompt_px + unit * 3 - frame_pos.y
	_frame.size = frame_size

	_status.add_theme_font_size_override("font_size", small)
	var status_w := _PIXEL.font().get_string_size(STATUS, HORIZONTAL_ALIGNMENT_LEFT, -1, small).x
	_status.position = Vector2(view.x - frame_pos.x - status_w, view.y - unit * 5)
	_status.size = Vector2(status_w + 8, small + 4)


func _process(delta: float) -> void:
	_clock += delta
	_apply(_clock)


func _apply(t: float) -> void:
	_intro = clampf(t / 1.2, 0.0, 1.0)
	var line_at := _BOOT_START
	for label in _boot:
		var count := float(label.text.length())
		label.visible_characters = int(clampf((t - line_at) * _CHARS_PER_SEC, 0.0, count))
		line_at += count / _CHARS_PER_SEC + _LINE_GAP

	var word_alpha := _flicker_in(t - _word_at)
	_word.modulate.a = word_alpha
	_word_halo.modulate.a = word_alpha
	_sub.modulate.a = _flicker_in(t - _word_at - 0.2)
	var prompt_on := _flicker_in(t - _word_at - 0.55)
	_prompt.modulate.a = prompt_on
	_cursor.modulate.a = prompt_on if fmod(t, 1.0) < 0.55 else 0.0
	_status.modulate.a = 0.55 * _flicker_in(t - _word_at - 0.8)

	var veil := 0.0
	var collapse := 0.0
	if _dismiss >= 0.0:
		collapse = _smooth(clampf(_dismiss / 0.45, 0.0, 1.0))
		veil = sin(clampf(_dismiss, 0.0, 1.0) * PI) * 0.42
	_screen.scale = Vector2(1.0 + collapse * 0.08, maxf(1.0 - collapse, 0.004))
	_screen.modulate.a = 1.0 - _smooth(clampf((_dismiss - 0.3) / 0.25, 0.0, 1.0)) if _dismiss >= 0.0 else 1.0
	_black.color = Color(0, 0, 0, maxf(1.0 - _smooth(_intro), veil))


func _flicker_in(t: float) -> float:
	if t <= 0.0:
		return 0.0
	if t >= 0.24:
		return 1.0
	return 0.35 + 0.65 * float(int(t * 40.0) % 2)


func _smooth(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _tint_shader() -> Shader:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\nvoid fragment() {\n\tfloat dist = distance(UV, vec2(0.32, 0.5));\n\tfloat dark = mix(0.3, 0.62, smoothstep(0.15, 0.9, dist));\n\tCOLOR = vec4(0.0, 0.035, 0.01, dark);\n}\n"
	return shader


func _scan_shader() -> Shader:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\nvoid fragment() {\n\tfloat row = mod(floor(FRAGCOORD.y * 0.5), 2.0);\n\tfloat roll = smoothstep(0.0, 0.04, abs(fract(UV.y - TIME * 0.07) - 0.5));\n\tCOLOR = vec4(0.0, 0.0, 0.0, row * 0.26 + (1.0 - roll) * 0.05);\n}\n"
	return shader
