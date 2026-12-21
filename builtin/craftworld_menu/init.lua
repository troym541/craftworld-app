-- Craft World app main menu (cw-app-beta-1124, hub ptask 5099, project 97).
-- Loaded by the engine through the main_menu_script setting, which the Craft World build of Luanti 5.18.0 points at
-- builtin/craftworld_menu/init.lua by default (scripts/craftworld/app/patches). It replaces the whole Luanti main menu:
-- no singleplayer, no public server list, no content store. One screen: player name, password, Play, Sign up,
-- Forgot password, About. Play logs in to the ONE world named in world.json (written at build time by
-- scripts/craftworld/app/cw_app_config.py from the world kit, scripts/craftworld/worlds/<id>/world_facts.json):
-- nothing about any world is written in this file. Sign-up and password reset happen on our web pages, never here
-- (login only: a wrong name gives a clear error instead of making a new account).
-- The password is never saved, logged or shown. Only the player name is remembered (the engine's own "name" setting).

local menu_dir = (core.settings:get("main_menu_script") or ""):match("^(.*)[/\\][^/\\]*$") or "."
local DS = DIR_DELIM or "/"
local esc = core.formspec_escape

local function read_json(path)
	local f = io.open(path, "r")
	if not f then
		return nil
	end
	local s = f:read("*a")
	f:close()
	return core.parse_json(s)
end

local W = read_json(menu_dir .. DS .. "world.json") or {}
-- Defense in depth for generated world.json. Match cw_app_config.py's narrow
-- HTTPS DNS/simple-path contract; no queries, fragments, credentials or escapes.
local function optional_url(url)
	if type(url) ~= "string" then return nil end
	local host, path = url:match("^https://([A-Za-z0-9%.%-]+)(.*)$")
	if not host or #host > 253 or (path ~= "" and not path:match("^/[A-Za-z0-9/%.%_~%-]*$")) then
		return nil
	end
	if host:sub(1, 1) == "." or host:sub(-1) == "." or host:find("..", 1, true) then return nil end
	for label in host:gmatch("[^.]+") do
		if #label > 63 or not label:match("^[A-Za-z0-9]") or not label:match("[A-Za-z0-9]$") then
			return nil
		end
	end
	return url
end

-- Capture fixed destinations once, never anything from button/input fields.
local privacy_url = optional_url(W.privacy_url)
local deletion_url = optional_url(W.deletion_url)
local ver = core.get_version()
local app_name = W.app_name or ver.project
local status = ""
local view = "main"

local function img(name)
	return esc(menu_dir .. DS .. name)
end

local function portrait()
	local info = core.get_window_info and core.get_window_info()
	return info and info.size and info.size.y > info.size.x
end

local look_effects = {"enable_waving_plants", "enable_waving_water", "enable_water_reflections"}

-- tall screens (phones held upright): one column, big tap targets
local function main_formspec_portrait()
	local name = core.settings:get("name") or ""
	return table.concat({
		"formspec_version[6]",
		"size[8,17.0]",
		"padding[0.02,0.02]",
		"bgcolor[#0b2a4ae6;true]",
		"style[play;bgcolor=#2f9e44;font_size=*1.4;font=bold]",
		"image[2.5,0.3;3,3;", img("icon.png"), "]",
		"hypertext[0.3,3.4;7.4,2.4;title;<global halign=center color=#ffffff>",
		"<style size=24><b>", esc(W.game or app_name), "</b></style>\n",
		"<style size=18 color=#cfe8ff>", esc(W.world or ""), "</style>]",
		"label[0.4,6.15;Player name]",
		"field[0.4,6.45;7.2,1.1;name;;", esc(name), "]",
		"label[0.4,7.9;Password]",
		"pwdfield[0.4,8.2;7.2,1.1;password;]",
		"field_close_on_enter[name;false]",
		"field_close_on_enter[password;false]",
		"set_focus[", name == "" and "name" or "password", ";true]",
		"button[0.4,9.7;7.2,1.3;play;Play]",
		"button[0.4,11.3;7.2,1.1;signup;Sign up]",
		"button[0.4,12.6;7.2,1.1;forgot;Forgot password]",
		"button[0.4,13.9;3,1.0;about;About]",
		"button[3.8,13.9;3.8,1.0;settings;Settings]",
		"textarea[0.4,15.05;7.2,1.6;;;", esc(status), "]",
	})
end

local function main_formspec()
	if portrait() then
		return main_formspec_portrait()
	end
	local name = core.settings:get("name") or ""
	local fs = {
		"formspec_version[6]",
		"size[12,10.4]",
		"padding[0.02,0.02]",
		"bgcolor[#0b2a4ae6;true]",
		"style_type[label;font_size=*1.1]",
		"style[play;bgcolor=#2f9e44;font_size=*1.4;font=bold]",
		"image[0.5,0.4;2.6,2.6;", img("icon.png"), "]",
		"style_type[hypertext;font_size=*1]",
		"hypertext[3.4,0.45;8.2,2.6;title;<global valign=middle color=#ffffff>",
		"<style size=30><b>", esc(W.game or app_name), "</b></style>\n",
		"<style size=19 color=#cfe8ff>", esc(W.world or ""), "</style>]",
		"label[0.6,3.55;Player name]",
		"field[0.6,3.85;10.8,0.9;name;;", esc(name), "]",
		"label[0.6,5.15;Password]",
		"pwdfield[0.6,5.45;10.8,0.9;password;]",
		"field_close_on_enter[name;false]",
		"field_close_on_enter[password;false]",
		"set_focus[", name == "" and "name" or "password", ";true]",
		"button[0.6,6.75;10.8,1.1;play;Play]",
		"button[0.6,8.15;5.25,0.9;signup;Sign up]",
		"button[6.15,8.15;5.25,0.9;forgot;Forgot password]",
		"button[0.6,9.3;2.4,0.8;about;About]",
		"button[3.3,9.3;2.4,0.8;settings;Settings]",
		"label[6,9.7;", esc(status), "]",
	}
	return table.concat(fs)
end

local function message_formspec(title, text, buttons)
	local fs = {
		"formspec_version[6]",
		"size[12,7.4]",
		"bgcolor[#0b2a4ae6;true]",
		"hypertext[0.6,0.5;10.8,0.8;t;<global color=#ffffff><style size=22><b>", esc(title), "</b></style>]",
		"box[0.6,1.4;10.8,4.4;#00000080]",
		"textarea[0.7,1.5;10.6,4.2;;;", esc(text), "]",
	}
	for _, b in ipairs(buttons) do
		fs[#fs + 1] = ("button[%s,6.1;%s,0.9;%s;%s]"):format(b[1], b[2], b[3], esc(b[4]))
	end
	return table.concat(fs)
end

local function look_settings()
	local enabled = true
	for _, key in ipairs(look_effects) do enabled = enabled and core.settings:get_bool(key, false) end
	return table.concat({
		"formspec_version[6]size[8,7.4]bgcolor[#0b2a4ae6;true]",
		"label[0.6,0.8;Settings]",
		"textarea[0.6,1.5;6.8,2.8;;;Enhanced look adds moving grass and water, plus reflections ",
		"on supported graphics hardware. Leave it off if the game feels slow.]",
		"checkbox[0.6,4.8;enhanced_look;Enhanced look;", tostring(enabled), "]",
		"button[0.6,6.1;6.8,0.9;back;Back]",
	})
end

local function about_text()
	local lines = {
		(W.game or app_name) .. " is made by " .. (W.publisher or "") .. ".",
		"",
		app_name .. " " .. ver.string .. " is built on the Luanti game engine " .. (W.engine_version or "") ..
			", free software under the GNU Lesser General Public License, version 2.1 or later (LGPL-2.1+).",
		"The engine's license notice and credits ship with this app (LICENSE.txt, COPYING.LESSER).",
		"Source code of this build: " .. ((W.source_url ~= nil and W.source_url ~= "") and W.source_url
			or "published with each release"),
		"",
		"This app is not made or endorsed by the Luanti project.",
	}
	return table.concat(lines, "\n")
end

local function update()
	if gamedata and gamedata.reconnect_requested then
		core.update_formspec(message_formspec("The game asked you to reconnect",
			gamedata.errormessage or "", {{0.6, 5.2, "reconnect", "Reconnect"}, {6.2, 5.2, "back", "Back"}}))
	elseif gamedata and gamedata.errormessage then
		core.update_formspec(message_formspec("Could not play just now", gamedata.errormessage,
			{{3.4, 5.2, "back", "OK"}}))
	elseif view == "about" then
		local buttons = {{3.4, 5.2, "back", "Back"}}
		if privacy_url or deletion_url then
			buttons = {{8, 3.4, "back", "Back"}}
			if privacy_url then buttons[#buttons + 1] = {0.6, 3.4, "privacy", "Privacy policy"} end
			if deletion_url then buttons[#buttons + 1] = {4.3, 3.4, "deletion", "Request deletion"} end
		end
		core.update_formspec(message_formspec("About", about_text(), buttons))
	elseif view == "settings" then
		core.update_formspec(look_settings())
	else
		core.update_formspec(main_formspec())
	end
end

local function play(fields)
	local name = (fields.name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local pw = fields.password or ""
	if name == "" then
		status = "Type your player name."
		return update()
	end
	if pw == "" then
		status = "Type your password."
		return update()
	end
	if not W.server or not W.port then
		status = "This build has no world address (world.json missing)."
		return update()
	end
	core.settings:set("name", name)
	gamedata.mode = "join"
	gamedata.playername = name
	gamedata.password = pw
	gamedata.address = W.server
	gamedata.port = tostring(W.port)
	gamedata.selected_world = 0
	gamedata.allow_login_or_register = "login"
	status = ""
	core.start()
end

local function open(url, what)
	if url and url ~= "" then
		core.open_url(url)
		status = what .. " opens in your web browser."
	else
		status = what .. " is not set in this build."
	end
	update()
end

local function set_enhanced(enabled)
	for _, key in ipairs(look_effects) do core.settings:set_bool(key, enabled) end
	local post_before = "craftworld_look_post_processing_before"
	if enabled and core.settings:get(post_before) == nil then
		core.settings:set_bool(post_before, core.settings:get_bool("enable_post_processing", false))
		core.settings:set_bool("enable_post_processing", true)
	elseif not enabled and core.settings:get(post_before) ~= nil then
		core.settings:set_bool("enable_post_processing", core.settings:get_bool(post_before))
		core.settings:remove(post_before)
	end
end

-- Enhanced look starts ON in our computer apps (Troy 12/14: "when they download our custom app, it already has the
-- settings optimized for enhanced visual"; cw-look-1218). Phones start lighter, the Settings switch one tap away.
-- Done once per install: a player who already set any of the three effects (to_table = their own settings, not the
-- engine defaults) keeps that choice, and a later switch-off sticks.
local enhanced_default = "craftworld_enhanced_default_done"
if PLATFORM ~= "Android" and core.settings:get(enhanced_default) == nil then
	local own = core.settings.to_table and core.settings:to_table() or {}
	local untouched = true
	for _, key in ipairs(look_effects) do untouched = untouched and own[key] == nil end
	if untouched then set_enhanced(true) end
	core.settings:set_bool(enhanced_default, true)
end

core.button_handler = function(fields)
	if view == "settings" and (fields.enhanced_look == "true" or fields.enhanced_look == "false") then
		set_enhanced(fields.enhanced_look == "true")
		return update()
	end
	if fields.reconnect then
		gamedata.reconnect_requested = false
		gamedata.errormessage = nil
		gamedata.do_reconnect = true
		core.start()
		return
	end
	if fields.back then
		gamedata.errormessage = nil
		gamedata.reconnect_requested = false
		view = "main"
		return update()
	end
	if fields.play or (fields.key_enter and (fields.key_enter_field == "password" or fields.key_enter_field == "name")) then
		return play(fields)
	end
	if fields.signup then
		return open(W.signup_url, "Sign up")
	end
	if fields.forgot then
		return open(W.reset_url, "Forgot password")
	end
	if fields.privacy and privacy_url then
		return open(privacy_url, "Privacy policy")
	end
	if fields.deletion and deletion_url then
		-- Browser request route only; this menu does not delete accounts or data.
		return open(deletion_url, "Account deletion request")
	end
	if fields.about then
		view = "about"
		return update()
	end
	if fields.settings then
		view = "settings"
		return update()
	end
	if fields.try_quit and not fields.key_enter then
		core.event_handler("MenuQuit")
	end
end

core.event_handler = function(event)
	if event == "MenuQuit" then
		if view ~= "main" or (gamedata and gamedata.errormessage) then
			gamedata.errormessage = nil
			view = "main"
			return update()
		end
		core.close()
	end
end

core.set_clouds(false)
core.set_background("background", menu_dir .. DS .. "background.png")
core.set_topleft_text(app_name .. " " .. ver.string .. " - built on Luanti (LGPL-2.1+)")
core.log("action", "[craftworld_menu] loaded, world " .. tostring(W.world_id))
update()
