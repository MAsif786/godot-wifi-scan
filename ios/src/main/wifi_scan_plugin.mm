//
// © 2026-present https://github.com/MAsif786
//

// iOS stub only: iOS does not let ordinary apps scan for nearby Wi-Fi networks, so this plugin is Android only (see docs/README.md).

#import "wifi_scan_plugin.h"

#import "wifi_scan_plugin-Swift.h"

#import "wifi_scan_logger.h"

const String TEMPLATE_READY_SIGNAL = "template_ready";
// TODO: Define all signals

WifiScanPlugin *WifiScanPlugin::instance = NULL;

void WifiScanPlugin::_bind_methods() {
	ClassDB::bind_method(D_METHOD("get_results"), &WifiScanPlugin::get_results);
	// TODO: Register all methods

	ADD_SIGNAL(MethodInfo(TEMPLATE_READY_SIGNAL, PropertyInfo(Variant::DICTIONARY, "a_dict")));
	// TODO: Register all signals
}

Array WifiScanPlugin::get_results() {
	os_log_debug(wifi_scan_log, "::get_results()");

	Array godot_array = Array();

	return godot_array;
}

WifiScanPlugin::WifiScanPlugin() {
	os_log_debug(wifi_scan_log, "Plugin singleton constructor");

	ERR_FAIL_COND(instance != NULL);

	instance = this;
}

WifiScanPlugin::~WifiScanPlugin() {
	os_log_debug(wifi_scan_log, "Plugin singleton destructor");

	if (instance == this) {
		instance = nullptr;
	}
}
