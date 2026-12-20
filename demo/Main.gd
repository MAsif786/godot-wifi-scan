#
# Copyright (c) 2026-present https://github.com/MAsif786
#

extends Node

var _active_texture_rect: TextureRect

@onready var wifi_scan_node: WifiScan = $WifiScan
@onready var scan_button: Button = %GetButton
@onready var _label: RichTextLabel = $CanvasLayer/MainContainer/VBoxContainer/RichTextLabel
@onready var _android_texture_rect: TextureRect = %AndroidTextureRect
@onready var _ios_texture_rect: TextureRect = %iOSTextureRect


func _ready() -> void:
	if OS.has_feature("ios"):
		_android_texture_rect.hide()
		_active_texture_rect = _ios_texture_rect
	else:
		_ios_texture_rect.hide()
		_active_texture_rect = _android_texture_rect
	wifi_scan_node.permission_result.connect(_on_permission_result)


func _on_get_button_pressed() -> void:
	if not wifi_scan_node.has_permission():
		_print_to_screen("Asking for the location permission (Android needs it to return scan results)")
		wifi_scan_node.request_permission()
		return
	_scan()


func _on_permission_result(a_granted: bool) -> void:
	if a_granted:
		_scan()
	else:
		_print_to_screen("Permission refused: no results can be returned", true)


func _scan() -> void:
	if not wifi_scan_node.is_location_enabled():
		var __message: String = "The phone's Location switch is off, so Android returns no networks. "
		__message += "Opening Location settings: turn it on, come back and scan again."
		_print_to_screen(__message, true)
		wifi_scan_node.open_location_settings()
		return
	var __started: bool = wifi_scan_node.scan()
	_print_to_screen("scan() started: %s (false means throttled; old results are shown)" % __started)
	await get_tree().create_timer(3.0).timeout
	var __results: Array = wifi_scan_node.get_results()
	_print_to_screen("%d networks (strongest first)" % __results.size())
	for __entry in __results:
		_print_to_screen(str(__entry))


func _print_to_screen(a_message: String, a_is_error: bool = false) -> void:
	if a_is_error:
		_label.push_color(Color.CRIMSON)

	_label.add_text("%s\n\n" % a_message)

	if a_is_error:
		_label.pop()
		printerr("Demo app:: " + a_message)
	else:
		print("Demo app:: " + a_message)

	_label.scroll_to_line(_label.get_line_count() - 1)
