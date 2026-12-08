-- Luanti
-- Copyright (C) 2013 sapier
-- SPDX-License-Identifier: LGPL-2.1-or-later


local function prepare_credits(dest, source)
	local string = table.concat(source, "\n") .. "\n"

	string = core.hypertext_escape(string)
	string = string:gsub("%[.-%]", "<gray>%1</gray>")

	table.insert(dest, string)
end

local function get_credits()
	local f = assert(io.open(core.get_mainmenu_path() .. "/credits.json"))
	local json = core.parse_json(f:read("*all"))
	f:close()
	return json
end

local function get_renderer_info()
	local ret = {}

	-- OpenGL version, stripped to just the important part
	local s1 = core.get_active_renderer()
	if s1:sub(1, 7) == "OpenGL " then
		s1 = s1:sub(8)
	end
	local m = s1:match("^[%d.]+")
	if not m then
		m = s1:match("^ES [%d.]+")
	end
	ret[#ret+1] = m or s1
	-- video driver
	ret[#ret+1] = core.get_active_driver():lower()
	-- irrlicht device
	ret[#ret+1] = core.get_active_irrlicht_device():upper()

	return table.concat(ret, " / ")
end

return {
	name = "about",
	caption = fgettext("About"),

	cbf_formspec = function(tabview, name, tabdata)
		local version = core.get_version()
		local version_text = core.formspec_escape(version.project .. " " .. version.string)
		local renderer = core.formspec_escape(get_renderer_info())
		local credits = get_credits()
		local credit_lines = {}
		for _, person in ipairs(credits.core_developers or {}) do
			credit_lines[#credit_lines + 1] = person
		end
		for _, person in ipairs(credits.core_team or {}) do
			credit_lines[#credit_lines + 1] = person
		end
		local credit_text = core.formspec_escape(table.concat(credit_lines, "  •  "))
		local fs = {
			"box[0.2,0.2;14.95,6.6;#1A2941]",
			"box[0.2,0.2;14.95,0.07;#789CF2]",
			"hypertext[0.7,0.55;13.9,0.9;about_title;<style color=#F3F6FF size=24><b>GLITCH</b></style><br/><style color=#AFC0D8 size=13>YOUR GAME PLATFORM</style>]",
			"box[0.7,1.8;6.3,2.0;#202F49]",
			"hypertext[1.05,2.1;5.6,1.4;about_version;<style color=#9DB3E8 size=12>CLIENT VERSION</style><br/><style color=#F3F6FF size=21><b>" .. version_text .. "</b></style><br/><style color=#AFC0D8>Built for discovering and playing worlds</style>]",
			"box[7.25,1.8;7.25,2.0;#202F49]",
			"hypertext[7.6,2.1;6.5,1.4;about_renderer;<style color=#9DB3E8 size=12>GRAPHICS SYSTEM</style><br/><style color=#F3F6FF size=16><b>ACTIVE RENDERER</b></style><br/><style color=#AFC0D8>" .. renderer .. "</style>]",
			"box[0.7,4.05;13.8,2.25;#202F49]",
			"hypertext[1.05,4.35;12.9,1.0;about_credits_heading;<style color=#F3F6FF size=17><b>PROJECT CREDITS</b></style><br/><style color=#AFC0D8 size=12>Glitch is built on the Luanti engine and its open-source community.</style><br/><style color=#C5D2E8 size=11>" .. credit_text .. "</style>]",
			"style[homepage;bgcolor=#789CF2;bordercolor=#AFC0FF;textcolor=#101A2B]",
			"button_url[1.05,5.35;2.7,0.65;homepage;PROJECT WEBSITE;https://github.com/arafatqhassan-glitch/glitch]"
		}
		if PLATFORM == "Android" then
			fs[#fs+1] = "button[4.0,5.35;3.2,0.65;share_debug;" .. fgettext("Share debug log") .. "]"
		else
			fs[#fs+1] = "button[4.0,5.35;3.2,0.65;userdata;" .. fgettext("Open User Data Directory") .. "]"
		end
		return table.concat(fs)
	end,

	cbf_button_handler = function(this, fields, name, tabdata)
		if fields.share_debug then
			local path = core.get_user_path() .. DIR_DELIM .. "debug.txt"
			core.share_file(path)
		end

		if fields.userdata then
			core.open_dir(core.get_user_path())
		end
	end,

	on_change = function(type)
		if type == "ENTER" then
			mm_game_theme.set_engine()
		end
	end,
}
