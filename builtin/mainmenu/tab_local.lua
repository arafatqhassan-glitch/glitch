-- Luanti
-- Copyright (C) 2014 sapier
-- SPDX-License-Identifier: LGPL-2.1-or-later


local current_game, singleplayer_refresh_gamebar
local valid_disabled_settings = {
	["enable_damage"]=true,
	["creative_mode"]=true,
	["enable_server"]=true,
}

-- Name and port stored to persist when updating the formspec
local current_name = core.settings:get("name")
local current_port = core.settings:get("port")

-- Currently chosen game in gamebar for theming and filtering
function current_game()
	local gameid = core.settings:get("menu_last_game")
	local game = gameid and pkgmgr.find_by_gameid(gameid)
	-- Fall back to first game installed if one exists.
	if not game and #pkgmgr.games > 0 then

		-- If devtest is the first game in the list and there is another
		-- game available, pick the other game instead.
		local picked_game
		if pkgmgr.games[1].id == "devtest" and #pkgmgr.games > 1 then
			picked_game = 2
		else
			picked_game = 1
		end

		game = pkgmgr.games[picked_game]
		gameid = game.id
		core.settings:set("menu_last_game", gameid)
	end

	return game
end

-- Apply menu changes from given game
function apply_game(game)
	core.settings:set("menu_last_game", game.id)
	menudata.worldlist:set_filtercriteria(game.id)

	mm_game_theme.set_game(game)

	local index = filterlist.get_current_index(menudata.worldlist,
		tonumber(core.settings:get("mainmenu_last_selected_world")))
	if not index or index < 1 then
		local selected = core.get_textlist_index("sp_worlds")
		if selected ~= nil and selected < #menudata.worldlist:get_list() then
			index = selected
		else
			index = #menudata.worldlist:get_list()
		end
	end
	menu_worldmt_legacy(index)
end

function singleplayer_refresh_gamebar()

	local old_bar = ui.find_by_name("game_button_bar")
	if old_bar ~= nil then
		old_bar:delete()
	end

	-- Hide gamebar if no games are installed
	if #pkgmgr.games == 0 then
		return false
	end

	local function game_buttonbar_button_handler(fields)
		for _, game in ipairs(pkgmgr.games) do
			if fields["game_btnbar_" .. game.id] then
				apply_game(game)
				return true
			end
		end
	end

	local TOUCH_GUI = core.settings:get_bool("touch_gui")

	local gamebar_pos_y = MAIN_TAB_H
		+ TABHEADER_H -- tabheader included in formspec size
		+ (TOUCH_GUI and GAMEBAR_OFFSET_TOUCH or GAMEBAR_OFFSET_DESKTOP)

	local btnbar = buttonbar_create(
			"game_button_bar",
			{x = 0, y = gamebar_pos_y},
			{x = MAIN_TAB_W, y = GAMEBAR_H},
			"#000000",
			game_buttonbar_button_handler)

	for _, game in ipairs(pkgmgr.games) do
		local btn_name = "game_btnbar_" .. game.id

		local image = nil
		local text = nil
		local tooltip = core.formspec_escape(game.title)

		if (game.menuicon_path or "") ~= "" then
			image = core.formspec_escape(game.menuicon_path)
		else
			local part1 = game.id:sub(1,5)
			local part2 = game.id:sub(6,10)
			local part3 = game.id:sub(11)

			text = part1 .. "\n" .. part2
			if part3 ~= "" then
				text = text .. "\n" .. part3
			end
		end
		btnbar:add_button(btn_name, text, image, tooltip)
	end

	local plus_image = core.formspec_escape(defaulttexturedir .. "plus.png")
	btnbar:add_button("game_open_cdb", "", plus_image, fgettext("Install games from ContentDB"))
	return true
end

local function get_disabled_settings(game)
	if not game then
		return {}
	end

	local gameconfig = Settings(game.path .. "/game.conf")
	local disabled_settings = {}
	if gameconfig then
		local disabled_settings_str = (gameconfig:get("disabled_settings") or ""):split()
		for _, value in pairs(disabled_settings_str) do
			local state = false
			value = value:trim()
			if string.sub(value, 1, 1) == "!" then
				state = true
				value = string.sub(value, 2)
			end
			if valid_disabled_settings[value] then
				disabled_settings[value] = state
			else
				core.log("error", "Invalid disabled setting in game.conf: "..tostring(value))
			end
		end
	end
	return disabled_settings
end

local function get_formspec(tabview, name, tabdata)
	if #pkgmgr.games == 0 then
		local W, H = tabview.width - 3.15, tabview.height
		return table.concat({
			"box[0.25,0.25;", W - 0.5, ",", H - 0.5, ";#17243B]",
			"box[0.25,0.25;", W - 0.5, ",0.07;#789CF2]",
			"hypertext[0.85,0.75;", W - 1.7, ",1.25;glitch_welcome;<style color=#F3F6FF size=26><b>WELCOME TO GLITCH</b></style><br/><style color=#AFC0DF size=15>One place for your worlds, servers and community content.</style>]",
			"box[0.85,2.25;6.1,3.55;#202F49]",
			"hypertext[1.2,2.65;5.4,1.5;glitch_empty;<style color=#E9F0FF size=19><b>YOUR LIBRARY IS EMPTY</b></style><br/><style color=#AFC0D8>Install a game from Content to create your first world.</style>]",
			"style[game_open_cdb;bgcolor=#789CF2;bordercolor=#AFC0FF;textcolor=#101A2B]",
			"button[1.2,4.65;5.4,0.85;game_open_cdb;EXPLORE GAMES]",
			"box[7.25,2.25;", W - 8.1, ",3.55;#1B2B43]",
			"hypertext[7.65,2.65;", W - 8.9, ",2.6;glitch_feature;<style color=#91A9D8 size=14><b>YOUR NEXT ADVENTURE</b></style><br/><style color=#F3F6FF size=19>Discover new worlds</style><br/><style color=#AFC0D8>Browse community games, join multiplayer servers, and build your own collection.</style>]"
		})
	end

	local index = core.get_textlist_index("sp_worlds") or
		filterlist.get_current_index(menudata.worldlist,
			tonumber(core.settings:get("mainmenu_last_selected_world"))) or 0
	local list = menudata.worldlist:get_list()
	local world = list and list[math.min(index, #list)]
	local game = world and pkgmgr.find_by_gameid(world.gameid) or current_game()
	local disabled = get_disabled_settings(game)
	local creative, damage, host = "", "", ""
	local y = 0.35
	local step = 0.62
	if world and disabled.creative_mode == nil then
		creative = "checkbox[0.45," .. y .. ";cb_creative_mode;Creative Mode;" ..
			dump(core.settings:get_bool("creative_mode")) .. "]"
		y = y + step
	end
	if world and disabled.enable_damage == nil then
		damage = "checkbox[0.45," .. y .. ";cb_enable_damage;Enable Damage;" ..
			dump(core.settings:get_bool("enable_damage")) .. "]"
		y = y + step
	end
	if world and disabled.enable_server == nil then
		host = "checkbox[0.45," .. y .. ";cb_server;Host Server;" ..
			dump(core.settings:get_bool("enable_server")) .. "]"
		y = y + step
	end

	local fs = {
		"box[0.25,0.25;4.25,6.55;#1A2941]",
		"box[0.25,0.25;4.25,0.06;#789CF2]",
		"label[0.55,0.55;PLAY SETTINGS]",
		creative, damage, host,
		"label[0.55,2.75;PLAYER]",
		"field[0.45,3.0;3.8,0.75;te_playername;Name;" ..
			core.formspec_escape(current_name) .. "]",
		"pwdfield[0.45,5.15;3.8,0.75;te_passwd;Password]",
		"label[0.55,4.0;WORLD OPTIONS]",
		"label[0.55,4.45;" .. (world and core.formspec_escape(world.name) or "Select a world to continue") .. "]",
		"box[4.75,0.25;10.0,6.55;#1A2941]",
		"box[4.75,0.25;10.0,0.06;#789CF2]",
		"hypertext[5.15,0.45;9.2,0.8;world_heading;<style color=#F3F6FF size=19><b>YOUR WORLDS</b></style><br/><style color=#AFC0D8>Choose where to play</style>]",
		"textlist[5.15,1.45;9.2,3.85;sp_worlds;" .. menu_render_worldlist() .. ";" .. index .. "]",
		"style[world_create;bgcolor=#293B5B;bordercolor=#789CF2;textcolor=#F3F6FF]",
		"style[world_delete;bgcolor=#202F49;bordercolor=#435A7A;textcolor=#E8EEFA]",
		"style[world_configure;bgcolor=#202F49;bordercolor=#435A7A;textcolor=#E8EEFA]",
		"style[play;bgcolor=#789CF2;bordercolor=#AFC0FF;textcolor=#101A2B]",
		"button[5.15,5.65;2.0,0.72;world_create;NEW WORLD]",
		"button[7.25,5.65;2.0,0.72;world_delete;DELETE]",
		"button[9.35,5.65;2.3,0.72;world_configure;SELECT MODS]",
		"button[11.75,5.55;2.65,0.9;play;PLAY NOW]"
	}
	if core.settings:get_bool("enable_server") and disabled.enable_server == nil then
		table.insert(fs, "field[0.45,5.85;3.8,0.75;te_serverport;Server Port;" ..
			core.formspec_escape(current_port) .. "]")
		table.insert(fs, "checkbox[0.45,6.55;cb_server_announce;Announce Server;" ..
			dump(core.settings:get_bool("server_announce")) .. "]")
		fs[#fs+1] = "button[11.75,5.55;2.65,0.9;play;HOST GAME]"
	end
	return table.concat(fs)
end

local function main_button_handler(this, fields, name, tabdata)

	assert(name == "local")

	if fields.game_open_cdb then
		local maintab = ui.find_by_name("maintab")
		local dlg = create_contentdb_dlg("game")
		dlg:set_parent(maintab)
		maintab:hide()
		dlg:show()
		return true
	end

	if this.dlg_create_world_closed_at == nil then
		this.dlg_create_world_closed_at = 0
	end

	local world_doubleclick = false

	if fields["te_playername"] then
		current_name = fields["te_playername"]
	end

	if fields["te_serverport"] then
		current_port = fields["te_serverport"]
	end

	if fields["sp_worlds"] ~= nil then
		local event = core.explode_textlist_event(fields["sp_worlds"])
		local selected = core.get_textlist_index("sp_worlds")

		menu_worldmt_legacy(selected)

		if event.type == "DCL" then
			world_doubleclick = true
		end

		if event.type == "CHG" and selected ~= nil then
			core.settings:set("mainmenu_last_selected_world",
				menudata.worldlist:get_raw_index(selected))
			return true
		end
	end

	if menu_handle_key_up_down(fields,"sp_worlds","mainmenu_last_selected_world") then
		return true
	end

	if fields["cb_creative_mode"] then
		core.settings:set("creative_mode", fields["cb_creative_mode"])
		local selected = core.get_textlist_index("sp_worlds")
		menu_worldmt(selected, "creative_mode", fields["cb_creative_mode"])

		return true
	end

	if fields["cb_enable_damage"] then
		core.settings:set("enable_damage", fields["cb_enable_damage"])
		local selected = core.get_textlist_index("sp_worlds")
		menu_worldmt(selected, "enable_damage", fields["cb_enable_damage"])

		return true
	end

	if fields["cb_server"] then
		core.settings:set("enable_server", fields["cb_server"])

		return true
	end

	if fields["cb_server_announce"] then
		core.settings:set("server_announce", fields["cb_server_announce"])
		local selected = core.get_textlist_index("srv_worlds")
		menu_worldmt(selected, "server_announce", fields["cb_server_announce"])

		return true
	end

	if fields["play"] ~= nil or world_doubleclick or fields["key_enter"] then
		local enter_key_duration = core.get_us_time() - this.dlg_create_world_closed_at
		if world_doubleclick and enter_key_duration <= 200000 then -- 200 ms
			this.dlg_create_world_closed_at = 0
			return true
		end

		local selected = core.get_textlist_index("sp_worlds")
		gamedata.selected_world = menudata.worldlist:get_raw_index(selected)

		if selected == nil or gamedata.selected_world == 0 then
			return true
		end

		-- Update last game
		local world = menudata.worldlist:get_raw_element(gamedata.selected_world)
		local game_obj
		if world then
			game_obj = pkgmgr.find_by_gameid(world.gameid)
			core.settings:set("menu_last_game", game_obj.id)
		end

		local disabled_settings = get_disabled_settings(game_obj)
		for k, _ in pairs(valid_disabled_settings) do
			local v = disabled_settings[k]
			if v ~= nil then
				if k == "enable_server" and v == true then
					error("Setting 'enable_server' cannot be force-enabled! The game.conf needs to be fixed.")
				end
				core.settings:set_bool(k, disabled_settings[k])
			end
		end

		if core.settings:get_bool("enable_server") then
			gamedata.mode       = "host"
			gamedata.playername = fields["te_playername"]
			gamedata.password   = fields["te_passwd"]
			gamedata.port       = fields["te_serverport"]
			gamedata.address    = ""

			core.settings:set("port",gamedata.port)
			if fields["te_serveraddr"] ~= nil then
				core.settings:set("bind_address",fields["te_serveraddr"])
			end
		else
			gamedata.mode = "singleplayer"
		end

		core.start()
		return true
	end

	if fields["world_create"] ~= nil then
		this.dlg_create_world_closed_at = 0
		local create_world_dlg = create_create_world_dlg()
		create_world_dlg:set_parent(this)
		this:hide()
		create_world_dlg:show()
		return true
	end

	if fields["world_delete"] ~= nil then
		local selected = core.get_textlist_index("sp_worlds")
		if selected ~= nil and
			selected <= menudata.worldlist:size() then
			local world = menudata.worldlist:get_list()[selected]
			if world ~= nil and
				world.name ~= nil and
				world.name ~= "" then
				local index = menudata.worldlist:get_raw_index(selected)
				local delete_world_dlg = create_delete_world_dlg(world.name,index)
				delete_world_dlg:set_parent(this)
				this:hide()
				delete_world_dlg:show()
			end
		end

		return true
	end

	if fields["world_configure"] ~= nil then
		local selected = core.get_textlist_index("sp_worlds")
		if selected ~= nil then
			local configdialog =
				create_configure_world_dlg(
						menudata.worldlist:get_raw_index(selected))

			if (configdialog ~= nil) then
				configdialog:set_parent(this)
				this:hide()
				configdialog:show()
			end
		end

		return true
	end
end

local function on_change(type)
	if type == "ENTER" then
		local game = current_game()
		if game then
			apply_game(game)
		else
			mm_game_theme.set_engine()
		end

		if singleplayer_refresh_gamebar() then
			ui.find_by_name("game_button_bar"):show()
		end
	elseif type == "LEAVE" then
		menudata.worldlist:set_filtercriteria(nil)
		local gamebar = ui.find_by_name("game_button_bar")
		if gamebar then
			gamebar:hide()
		end
	end
end

--------------------------------------------------------------------------------
return {
	name = "local",
	caption = fgettext("Start Game"),
	cbf_formspec = get_formspec,
	cbf_button_handler = main_button_handler,
	on_change = on_change
}
