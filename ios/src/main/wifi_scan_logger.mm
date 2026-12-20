//
// © 2026-present https://github.com/MAsif786
//

#import "wifi_scan_logger.h"

// Define and initialize the shared os_log_t instance
os_log_t wifi_scan_log;

__attribute__((constructor)) // Automatically runs at program startup
static void initialize_wifi_scan_log(void) {
	wifi_scan_log = os_log_create("org.godotengine.plugin.wifi_scan", "WifiScanPlugin");
}
