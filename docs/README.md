<div align="center">

![](../demo/assets/wifi-scan-android.png)

</div>

<div align="center">
	<a href="https://github.com/MAsif786/godot-wifi-scan"><img src="https://img.shields.io/github/stars/MAsif786/godot-wifi-scan?label=Stars&style=plastic" height="40"/></a>
	<img src="https://img.shields.io/github/v/release/MAsif786/godot-wifi-scan?label=Latest%20Release&style=plastic" height="40"/>
</div>

<br>


# <img src="../addon/src/main/icon.png" width="24"> Godot Wifi Scan Plugin

A Godot plugin that lists the Wi-Fi networks around the device on **Android**, as anonymous records: signal strength, frequency and whether the network is open. It never connects to anything, and **network names never reach the game**.

> **Version 0.1: Android only.** iOS does not let ordinary apps scan for nearby networks, so there is no iOS side.

**Key Features:**
- Nearby networks with signal strength (dBm), channel frequency (MHz) and open or secured
- Anonymous by design: each network is a short hash of its hardware address; names (SSIDs) never leave the Java side
- Handles Android's location permission and its scan throttling
- Nothing is stored or sent anywhere

**How it differs from other plugins:** [Connection State](https://github.com/godot-mobile-plugins/godot-connection-state) reports the connections the device already has (type, active, metered) and needs no location permission. This plugin looks around instead, which is why it needs one. The desktop plugin WifiGD scans on Windows and Linux only.

<br>

## <img src="../addon/src/main/icon.png" width="20"> Table of Contents
- [Installation](#installation)
- [Usage](#usage)
- [Signals](#signals)
- [Methods](#methods)
- [Things to know](#things-to-know)
- [Platform-Specific Notes](#platform-specific-notes)
- [Credits](#credits)
- [Contributing](#contributing)

<br>

<a name="installation"></a>

## <img src="../addon/src/main/icon.png" width="20"> Installation
_Before installing this plugin, make sure to uninstall any previous versions of the same plugin._

Steps:
- download the release archive from [Releases](https://github.com/MAsif786/godot-wifi-scan/releases)
- unzip it
- copy the contents to your Godot project's root directory
- enable the plugin via the `Plugins` tab of `Project->Project Settings...`, in the Godot Editor

The plugin adds these Android permissions to your export: `ACCESS_FINE_LOCATION`, `ACCESS_WIFI_STATE`, `CHANGE_WIFI_STATE`.

<a name="usage"></a>

## <img src="../addon/src/main/icon.png" width="20"> Usage
Add a `WifiScan` node to your main scene or an autoload.

```
@onready var wifi: WifiScan = $WifiScan

func _ready() -> void:
	wifi.permission_result.connect(_on_permission)
	if wifi.has_permission():
		_scan()
	else:
		wifi.request_permission()

func _on_permission(granted: bool) -> void:
	if granted:
		_scan()

func _scan() -> void:
	wifi.scan()
	await get_tree().create_timer(3.0).timeout
	for network in wifi.get_results():
		print(network)   # { "id": "a1b2c3d4", "dbm": -61, "mhz": 2437, "open": false }
```

<a name="signals"></a>

## <img src="../addon/src/main/icon.png" width="20"> Signals
- `permission_result(granted: bool)`: the answer to `request_permission()`

<a name="methods"></a>

## <img src="../addon/src/main/icon.png" width="20"> Methods
- `is_available() -> bool`: the device has a Wi-Fi service
- `has_permission() -> bool`: the location permission is granted
- `is_location_enabled() -> bool`: the phone's main Location switch is on. Android returns no results while it is off
- `open_location_settings()`: opens Android's Location settings screen so the player can turn the switch on
- `request_permission()`: shows Android's location prompt; the answer arrives as `permission_result`
- `scan() -> bool`: asks Android for a fresh scan; `false` when throttled or not allowed
- `get_results() -> Array`: the latest results, strongest first; empty without the permission or the native plugin

| Key | Meaning |
|---|---|
| `id` | 8 hex characters: the start of a SHA-256 hash of the network's hardware address. Stable for a given network, not reversible to a name |
| `dbm` | signal strength in dBm (about -30 very strong, -90 barely there) |
| `mhz` | channel frequency (about 2400 to 2500 for 2.4 GHz, 5000 and up for 5 GHz) |
| `open` | `true` when the network advertises no WPA, WEP or WPA3 security |

<a name="things-to-know"></a>

## <img src="../addon/src/main/icon.png" width="20"> Things to know
- **The phone's Location switch must be on.** With it off, the list is empty even when the permission is granted. Check `is_location_enabled()` and, if it is off, explain why and call `open_location_settings()`.
- **The one-time permission expires when the app closes**, so the prompt comes back each session unless the player picks "While using the app".
- **Android throttles foreground scans** to about four every two minutes. A throttled `scan()` returns `false` and `get_results()` keeps returning the previous results.
- Scanning uses `WifiManager.startScan()`, which Android has deprecated. It works on current devices, but a callback-based scan may replace it later.
- Targets Godot 4.8. Tested with Godot 4.8 on one Samsung phone (Android 15): with the permission and Location switch on, it listed 16 networks, matching Android's own scan list (same count, frequency and signal; ids match the hashed hardware addresses). With the Location switch off, `is_location_enabled()` was false and `open_location_settings()` opened the settings screen. Not yet tested: other phones, `NEARBY_WIFI_DEVICES` (Android 13 and later) as an alternative to the location permission, battery cost over a long run.
- **Privacy:** results identify networks only by a short hash, so they cannot give away a household's network name. Do not add code that logs or stores names.

<a name="platform-specific-notes"></a>

## <img src="../addon/src/main/icon.png" width="20"> Platform-Specific Notes

### Android
- Download the Android export template and enable gradle build from export settings
- **Troubleshooting:**
- Logs: `adb logcat | grep 'godot'` (Linux), `adb.exe logcat | select-string "godot"` (Windows)
- You may find the following resources helpful:
	- https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
	- https://developer.android.com/develop/connectivity/wifi/wifi-scan
	- https://developer.android.com/tools/adb

### iOS
- Not supported: iOS does not let ordinary apps scan for nearby networks.

<br>

<a name="credits"></a>

# <img src="../addon/src/main/icon.png" width="24"> Credits

Developed by [MAsif786](https://github.com/MAsif786)

Built from the [Godot Mobile Plugins](https://github.com/godot-mobile-plugins) plugin template.

<br>

<a name="contributing"></a>

# <img src="../addon/src/main/icon.png" width="24"> Contributing

Contributions are welcome. Please see the [contributing guide](https://github.com/MAsif786/godot-wifi-scan?tab=contributing-ov-file) in the repository for details.
