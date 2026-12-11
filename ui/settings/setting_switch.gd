class_name SiderionSettingSwitch
extends Button

var _amount: float = 0.0
var _animation: Tween
var _settings: SiderionSettings
var _font: Font = ThemeDB.fallback_font


func _ready() -> void:
	toggle_mode = true
	flat = true
	_settings = get_node_or_null("/root/SettingsManager") as SiderionSettings
	_amount = 1.0 if button_pressed else 0.0
	toggled.connect(_animate)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func synchronize(value: bool) -> void:
	set_pressed_no_signal(value)
	if _animation != null:
		_animation.kill()
	_amount = 1.0 if value else 0.0
	queue_redraw()


func _animate(value: bool) -> void:
	if _animation != null:
		_animation.kill()
	var target: float = 1.0 if value else 0.0
	if _settings != null and bool(_settings.read(&"reduce_motion")):
		_set_amount(target)
	else:
		_animation = create_tween()
		_animation.tween_method(_set_amount, _amount, target, 0.18).set_trans(Tween.TRANS_QUAD)


func _set_amount(value: float) -> void:
	_amount = value
	queue_redraw()


func _draw() -> void:
	var origin: Vector2 = Vector2(size.x - 47.0, size.y * 0.5)
	var track: Color = Color("#263548").lerp(Color("#225589"), _amount)
	var outline: Color = Color("#718797").lerp(Color("#a3c9f5"), _amount)
	var width: float = 21.0
	draw_line(origin - Vector2(width * 0.5, 0), origin + Vector2(width * 0.5, 0), outline, 24.0, true)
	for side: float in [-1.0, 1.0]:
		var center: Vector2 = origin + Vector2(width * 0.5 * side, 0)
		draw_circle(center, 12.0, outline, true, -1.0, true)
	draw_line(origin - Vector2(width * 0.5, 0), origin + Vector2(width * 0.5, 0), track, 21.0, true)
	for side: float in [-1.0, 1.0]:
		draw_circle(origin + Vector2(width * 0.5 * side, 0), 10.5, track, true, -1.0, true)
	draw_circle(origin + Vector2(lerpf(-10.5, 10.5, _amount), 0), 8.5, Color("#f5f6f5"), true, -1.0, true)
	var caption: String = "Ligado" if button_pressed else "Desligado"
	draw_string(_font, Vector2(0.0, origin.y + 5.0), caption, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 76.0, 13, Color("#dee8f4"))
