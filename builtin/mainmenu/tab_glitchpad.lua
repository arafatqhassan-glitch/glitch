-- Glitchpad controller menu
-- SPDX-License-Identifier: LGPL-2.1-or-later

local selected_transport = "wifi"

local function get_formspec()
	local wifi_selected = selected_transport == "wifi"
	local bluetooth_selected = selected_transport == "bluetooth"
	local fs = {
		"box[0.25,0.25;14.9,6.6;#202830]",
		"style_type[label;font_size=*1.2]",
		"label[0.7,0.65;", fgettext("Glitchpad"), "]",
		"label[0.7,1.35;", fgettext("Choose how this device will connect to the other Glitch client."), "]",
		"style[glitchpad_wifi;border=true]",
		"style[glitchpad_bluetooth;border=true]",
		"button[0.7,2.0;4.2,1.0;glitchpad_wifi;", fgettext("Wi-Fi"), "]",
		"button[5.1,2.0;4.2,1.0;glitchpad_bluetooth;", fgettext("Bluetooth"), "]",
		"label[0.7,3.35;", fgettext("Selected connection:"), " ",
			wifi_selected and fgettext("Wi-Fi") or fgettext("Bluetooth"), "]",
		"box[0.7,3.85;13.9,1.0;#303b46]",
		"label[1.0,4.15;", fgettext("Status: Not connected"), "]",
		"label[0.7,5.2;", fgettext("Device discovery, pairing and live input streaming are not available yet."), "]",
		"label[0.7,5.65;", fgettext("No connection will be attempted until the matching platform backend is installed."), "]",
	}
	if wifi_selected then
		fs[#fs + 1] = "label[0.7,6.25;" .. fgettext("Wi-Fi mode selected") .. "]"
	else
		fs[#fs + 1] = "label[0.7,6.25;" .. fgettext("Bluetooth mode selected") .. "]"
	end
	return table.concat(fs)
end

return {
	name = "glitchpad",
	caption = fgettext("Glitchpad"),
	cbf_formspec = function(tabview, name, tabdata)
		return get_formspec()
	end,
	cbf_button_handler = function(this, fields, name, tabdata)
		if fields.glitchpad_wifi then
			selected_transport = "wifi"
			return true
		end
		if fields.glitchpad_bluetooth then
			selected_transport = "bluetooth"
			return true
		end
		return false
	end,
	on_change = function(type)
		if type == "ENTER" then
			mm_game_theme.set_engine()
		end
	end,
}
