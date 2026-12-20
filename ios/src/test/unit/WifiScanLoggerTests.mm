//
// © 2026-present https://github.com/MAsif786
//

#import <XCTest/XCTest.h>
#import <os/log.h>

#import "wifi_scan_logger.h"

// MARK: - Logger Tests

@interface WifiScanLoggerTests : XCTestCase
@end

@implementation WifiScanLoggerTests

/// The __attribute__((constructor)) in wifi_scan_logger.mm runs before
/// any test code, so by the time this suite executes the global is already set.

- (void)test_pluginTemplateLog_isNotNil {
	XCTAssertNotEqual(
			wifi_scan_log, (os_log_t)NULL, @"wifi_scan_log must be initialized before any test runs");
}

- (void)test_pluginTemplateLog_isValidOSLogObject {
	// os_log objects respond to _os_log_impl; the safest observable check is
	// that the pointer is non-null and that a debug-level write does not crash.
	XCTAssertNoThrow(os_log_debug(wifi_scan_log, "WifiScanLoggerTests: sanity write"),
			@"Writing a debug message to wifi_scan_log must not throw or crash");
}

- (void)test_pluginTemplateLog_acceptsFormatArguments {
	XCTAssertNoThrow(
			{
				os_log_debug(wifi_scan_log, "WifiScanLoggerTests: int=%d float=%f string=%{public}s", 42,
						3.14, "hello");
			},
			@"Formatted os_log writes with multiple argument types must not crash");
}

- (void)test_pluginTemplateLog_acceptsInfoLevel {
	XCTAssertNoThrow(os_log_info(wifi_scan_log, "WifiScanLoggerTests: info-level write"),
			@"Info-level writes must not crash");
}

- (void)test_pluginTemplateLog_acceptsErrorLevel {
	XCTAssertNoThrow(os_log_error(wifi_scan_log, "WifiScanLoggerTests: error-level write"),
			@"Error-level writes must not crash");
}

@end
