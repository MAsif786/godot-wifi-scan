#
# Copyright (c) 2026-present https://github.com/MAsif786
#

@tool
@icon("icon.png")
class_name WifiScan extends Node

## Emitted with the answer after request_permission(). Android only: there is no iOS side.
signal permission_result(granted: bool)

const PLUGIN_SINGLETON_NAME: String = "@pluginName@"

var _plugin_singleton: Object


func _ready() -> void:
	_update_plugin()


func _notification(a_what: int) -> void:
	if a_what == NOTIFICATION_APPLICATION_RESUMED:
		_update_plugin()


func _update_plugin() -> void:
	if _plugin_singleton == null:
		if Engine.has_singleton(PLUGIN_SINGLETON_NAME):
			_plugin_singleton = Engine.get_singleton(PLUGIN_SINGLETON_NAME)
			_connect_signals()
		elif OS.has_feature("editor_runtime"):
			# Run from the Godot editor: the mobile plugin can't be present, so only warn
			GmpLogger.log_warn("%s singleton not found on this platform!" % PLUGIN_SINGLETON_NAME)
		elif not OS.has_feature("editor"):
			GmpLogger.log_error("%s singleton not found on this platform!" % PLUGIN_SINGLETON_NAME)


func _connect_signals() -> void:
	_plugin_singleton.connect("permission_result", _on_permission_result)


## True when the device has a Wi-Fi service.
func is_available() -> bool:
	if _plugin_singleton:
		return _plugin_singleton.is_available()
	GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)
	return false


## True when the location permission, which Android requires to return scan results, is granted.
func has_permission() -> bool:
	if _plugin_singleton:
		return _plugin_singleton.has_permission()
	GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)
	return false


## True when the phone's main Location switch is on. Android returns no scan results while it is off, even with
## the permission granted.
func is_location_enabled() -> bool:
	if _plugin_singleton:
		return _plugin_singleton.is_location_enabled()
	GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)
	return false


## Opens Android's Location settings screen so the player can turn the switch on.
func open_location_settings() -> void:
	if _plugin_singleton:
		_plugin_singleton.open_location_settings()
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)


## Shows Android's location prompt. The answer arrives as the permission_result signal.
func request_permission() -> void:
	if _plugin_singleton:
		_plugin_singleton.request_permission()
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)


## Asks Android for a fresh scan. False when throttled or not allowed (Android allows about 4 per 2 minutes);
## the previous results stay readable.
func scan() -> bool:
	if _plugin_singleton:
		return _plugin_singleton.scan()
	GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)
	return false


## The latest results, strongest first. Each is a Dictionary: id (String), dbm (int), mhz (int), open (bool).
## Empty without the permission, before a scan has finished, or without the native plugin.
func get_results() -> Array:
	var __result: Array = []

	if _plugin_singleton:
		__result = _plugin_singleton.get_results()
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)

	return __result


func _on_permission_result(a_granted: bool) -> void:
	permission_result.emit(a_granted)
