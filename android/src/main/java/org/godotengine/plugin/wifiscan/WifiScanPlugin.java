//
// © 2026-present https://github.com/MAsif786
//

package org.godotengine.plugin.wifiscan;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.wifi.ScanResult;
import android.location.LocationManager;
import android.net.wifi.WifiManager;
import android.os.Build;
import android.provider.Settings;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import org.godotengine.godot.Dictionary;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;


/**
 * Lists nearby Wi-Fi networks WITHOUT connecting to anything and WITHOUT handing network names to the game.
 *
 * <p>Each network becomes an anonymous record: a short hash of its hardware address, its signal strength (dBm), its
 * channel frequency (MHz) and whether it is open. Network names (SSIDs) never leave this class, because a name such as
 * "Smith_Family_5G" identifies a household. Android needs the location permission to return scan results, and throttles
 * foreground scans to about four every two minutes (a throttled scan returns the previous results).
 *
 * <p>Android only. iOS offers no equivalent for ordinary apps.
 */
public class WifiScanPlugin extends GodotPlugin {
	public static final String CLASS_NAME = WifiScanPlugin.class.getSimpleName();
	static final String PERMISSION_RESULT_SIGNAL = "permission_result";
	static final int PERMISSION_REQUEST_CODE = 4712;
	static final int ID_BYTES = 4;

	private WifiManager wifi;

	public WifiScanPlugin(Godot godot) {
		super(godot);
	}

	@Override
	public String getPluginName() {
		return CLASS_NAME;
	}

	@Override
	public Set<SignalInfo> getPluginSignals() {
		Set<SignalInfo> signals = new HashSet<>();
		signals.add(new SignalInfo(PERMISSION_RESULT_SIGNAL, Boolean.class));
		return signals;
	}

	private boolean ensureWifi() {
		if (wifi != null) {
			return true;
		}
		Activity activity = getActivity();
		if (activity == null) {
			return false;
		}
		wifi = (WifiManager) activity.getApplicationContext().getSystemService(Context.WIFI_SERVICE);
		return wifi != null;
	}

	/** True when this device has a Wi-Fi service at all. */
	@UsedByGodot
	public boolean is_available() {
		return ensureWifi();
	}

	@UsedByGodot
	public boolean has_permission() {
		Activity activity = getActivity();
		if (activity == null) {
			return false;
		}
		int state = activity.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION);
		return state == PackageManager.PERMISSION_GRANTED;
	}

	/**
	 * True when the phone's main Location switch is on. Android returns no scan results while it is off, even with the
	 * permission granted.
	 */
	@UsedByGodot
	public boolean is_location_enabled() {
		Activity activity = getActivity();
		if (activity == null) {
			return false;
		}
		LocationManager manager = (LocationManager) activity.getSystemService(Context.LOCATION_SERVICE);
		if (manager == null) {
			return false;
		}
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
			return manager.isLocationEnabled();
		}
		return manager.isProviderEnabled(LocationManager.GPS_PROVIDER)
				|| manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER);
	}

	/** Opens Android's Location settings screen so the player can turn the switch on. No permission is needed. */
	@UsedByGodot
	public void open_location_settings() {
		Activity activity = getActivity();
		if (activity != null) {
			activity.startActivity(new Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS));
		}
	}

	/** Shows Android's location prompt. The answer arrives as the permission_result signal. */
	@UsedByGodot
	public void request_permission() {
		Activity activity = getActivity();
		if (activity == null) {
			emitSignal(PERMISSION_RESULT_SIGNAL, false);
			return;
		}
		if (has_permission()) {
			emitSignal(PERMISSION_RESULT_SIGNAL, true);
			return;
		}
		activity.requestPermissions(
				new String[] { Manifest.permission.ACCESS_FINE_LOCATION }, PERMISSION_REQUEST_CODE);
	}

	@Override
	public void onMainRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
		super.onMainRequestPermissionsResult(requestCode, permissions, grantResults);
		if (requestCode == PERMISSION_REQUEST_CODE) {
			boolean granted = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;
			emitSignal(PERMISSION_RESULT_SIGNAL, granted);
		}
	}

	/** Asks Android for a fresh scan. False when throttled or not allowed; the previous results stay readable. */
	@UsedByGodot
	@SuppressWarnings("deprecation")
	public boolean scan() {
		return ensureWifi() && has_permission() && wifi.startScan();
	}

	/**
	 * The latest results, strongest first, each a dictionary with: id (String, 8 hex characters), dbm (int), mhz (int),
	 * open (boolean). Empty without the permission or before any scan has finished.
	 */
	@UsedByGodot
	public Object[] get_results() {
		List<Dictionary> records = new ArrayList<>();
		if (ensureWifi() && has_permission()) {
			List<ScanResult> results = new ArrayList<>(wifi.getScanResults());
			results.sort((a, b) -> b.level - a.level);
			for (ScanResult r : results) {
				Dictionary record = new Dictionary();
				record.put("id", shortId(r.BSSID));
				record.put("dbm", r.level);
				record.put("mhz", r.frequency);
				record.put("open", isOpen(r.capabilities));
				records.add(record);
			}
		}
		return records.toArray();
	}

	/** The first bytes of the SHA-256 of the hardware address, as hex: stable per network, not reversible. */
	static String shortId(String address) {
		try {
			byte[] digest = MessageDigest.getInstance("SHA-256")
					.digest((address == null ? "" : address).getBytes(StandardCharsets.UTF_8));
			StringBuilder out = new StringBuilder();
			for (int i = 0; i < ID_BYTES; i++) {
				out.append(String.format("%02x", digest[i]));
			}
			return out.toString();
		} catch (Exception e) {
			return "00000000";
		}
	}

	/** A network is open when its capabilities mention no WPA, WEP or SAE (WPA3). */
	static boolean isOpen(String capabilities) {
		return capabilities == null
				|| !(capabilities.contains("WPA") || capabilities.contains("WEP") || capabilities.contains("SAE"));
	}
}
