//
// © 2026-present https://github.com/MAsif786
//

#import <Foundation/Foundation.h>

#import "wifi_scan_logger.h"
#import "wifi_scan_plugin.h"
#import "wifi_scan_plugin_bootstrap.h"

#import "core/config/engine.h"

// Hooking the iOS application delegate (Godot 4.8+):
// Plugins that need UIApplicationDelegate / UIWindowSceneDelegate callbacks register a
// service object with the engine's delegate. On Godot 4.8 the header and class were
// renamed; include "drivers/apple_embedded/godot_app_delegate_apple_embedded.h" and
// call [GDTAppDelegate addService:myService] (4.7 used "godot_app_delegate.h" and
// GDTApplicationDelegate). Register the service from the init function below.

WifiScanPlugin *wifi_scan_plugin;

void wifi_scan_plugin_init() {
	os_log_debug(wifi_scan_log, "WifiScanPlugin: Initializing plugin at timestamp: %f",
			[[NSDate date] timeIntervalSince1970]);

	wifi_scan_plugin = memnew(WifiScanPlugin);
	Engine::get_singleton()->add_singleton(Engine::Singleton("WifiScanPlugin", wifi_scan_plugin));
	os_log_debug(wifi_scan_log, "WifiScanPlugin: Singleton registered");
}

void wifi_scan_plugin_deinit() {
	os_log_debug(wifi_scan_log, "WifiScanPlugin: Deinitializing plugin");
	wifi_scan_log = NULL; // Prevent accidental reuse

	if (wifi_scan_plugin) {
		memdelete(wifi_scan_plugin);
		wifi_scan_plugin = nullptr;
	}
}
