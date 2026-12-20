#
# Copyright (c) 2026-present https://github.com/MAsif786
#

# Checks how the WifiScan node behaves when the mobile (Android/iOS) part of the plugin is
# missing, as on a desktop build: it must report the missing singleton and fail safely. The tests
# run on a Godot editor build, like a project run from the editor, so the missing singleton is
# reported as a warning; exported builds report it as an error.
extends IntegrationTest

const SINGLETON_NAME: String = "WifiScanPlugin"

var _node: WifiScan


func before_each() -> void:
	_node = WifiScan.new()


func after_each() -> void:
	if is_instance_valid(_node):
		_node.free()
	_node = null


func test_native_singleton_is_not_available() -> void:
	assert_false(Engine.has_singleton(SINGLETON_NAME), "no native plugin is expected in headless desktop Godot")


func test_ready_warns_about_missing_singleton() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)


func test_results_are_empty_without_native() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning("singleton not found")
	assert_eq(_node.get_results(), [])
	expect_error("%s plugin not initialized" % SINGLETON_NAME)


func test_checks_fail_safely_without_native() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning("singleton not found")
	assert_false(_node.is_available())
	expect_error("%s plugin not initialized" % SINGLETON_NAME)
	assert_false(_node.has_permission())
	expect_error("%s plugin not initialized" % SINGLETON_NAME)
	assert_false(_node.scan())
	expect_error("%s plugin not initialized" % SINGLETON_NAME)
	assert_false(_node.is_location_enabled())
	expect_error("%s plugin not initialized" % SINGLETON_NAME)
	_node.open_location_settings()
	expect_error("%s plugin not initialized" % SINGLETON_NAME)


func test_application_resumed_retries_singleton_lookup() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning("singleton not found")
	_node.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)


func test_permission_result_signal_is_declared() -> void:
	assert_true(_node.has_signal("permission_result"), "permission_result signal must exist")
	var __args: Array = []
	for __signal in _node.get_signal_list():
		if __signal.name == "permission_result":
			__args = __signal.args
	assert_eq(__args.size(), 1, "permission_result must have one argument")
	if __args.size() == 1:
		assert_eq(__args[0].type, TYPE_BOOL, "permission_result argument must be a bool")
