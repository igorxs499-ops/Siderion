class_name SiderionHairColorController
extends RefCounted

signal changed(color: Color)

var color: Color = Color.BLACK
var hue: float = 0.0
var saturation: float = 0.0
var value: float = 0.0


func restore(rgb: Color) -> void:
	hue = rgb.h
	saturation = rgb.s
	value = rgb.v
	color = rgb


func set_hsv(channel: int, amount: float) -> void:
	match channel:
		0: hue = clampf(amount, 0.0, 1.0)
		1: saturation = clampf(amount, 0.0, 1.0)
		2: value = clampf(amount, 0.0, 1.0)
	_emit_color(Color.from_hsv(hue, saturation, value))


func set_channel(channel: int, text: String) -> bool:
	if not text.is_valid_int():
		return false
	var components: Array[int] = [color.r8, color.g8, color.b8]
	components[channel] = clampi(text.to_int(), 0, 255)
	return _set_rgb(Color8(components[0], components[1], components[2]))


func set_hex(text: String) -> bool:
	var hex: String = text.strip_edges().trim_prefix("#")
	if hex.length() != 6 or not Color.html_is_valid(hex):
		return false
	return _set_rgb(Color.html(hex))


func _set_rgb(rgb: Color) -> bool:
	if rgb.s > 0.0:
		hue = rgb.h
	if rgb.v > 0.0:
		saturation = rgb.s
	value = rgb.v
	_emit_color(rgb)
	return true


func _emit_color(rgb: Color) -> void:
	color = Color8(rgb.r8, rgb.g8, rgb.b8, 255)
	changed.emit(color)
