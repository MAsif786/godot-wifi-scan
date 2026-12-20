//
// © 2026-present https://github.com/MAsif786
//

package org.godotengine.plugin.wifiscan;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

public class WifiScanPluginTest {

	@Test
	public void id_is_eight_hex_characters_and_stable() {
		String id = WifiScanPlugin.shortId("aa:bb:cc:dd:ee:ff");
		assertEquals(8, id.length());
		assertTrue(id.matches("[0-9a-f]{8}"));
		assertEquals(id, WifiScanPlugin.shortId("aa:bb:cc:dd:ee:ff"));
	}

	@Test
	public void different_addresses_give_different_ids() {
		assertNotEquals(WifiScanPlugin.shortId("aa:bb:cc:dd:ee:ff"), WifiScanPlugin.shortId("aa:bb:cc:dd:ee:00"));
	}

	@Test
	public void id_does_not_contain_the_address() {
		assertFalse(WifiScanPlugin.shortId("aa:bb:cc:dd:ee:ff").contains("aabbcc"));
	}

	@Test
	public void missing_address_still_gives_an_id() {
		assertEquals(8, WifiScanPlugin.shortId(null).length());
	}

	@Test
	public void open_network_has_no_security_capabilities() {
		assertTrue(WifiScanPlugin.isOpen(null));
		assertTrue(WifiScanPlugin.isOpen("[ESS]"));
		assertTrue(WifiScanPlugin.isOpen(""));
	}

	@Test
	public void secured_networks_are_not_open() {
		assertFalse(WifiScanPlugin.isOpen("[WPA2-PSK-CCMP][ESS]"));
		assertFalse(WifiScanPlugin.isOpen("[WEP][ESS]"));
		assertFalse(WifiScanPlugin.isOpen("[RSN-SAE-CCMP][ESS]"));
	}
}
