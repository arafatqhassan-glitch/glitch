-- Per-server profile name mapping. Never persists passwords, hashes or tokens.
-- Unrelated Luanti servers still authenticate players using their own server accounts.
local M = {}
local path = core.get_user_path() .. DIR_DELIM .. "glitch-profile-server-names.json"
local mappings = {}
local function key(address, port)
	return tostring(address or ""):lower() .. ":" .. tostring(port or 30000)
end
local function load()
	local f = io.open(path, "r")
	if not f then return end
	local raw = f:read("*a"); f:close()
	local decoded = core.parse_json(raw)
	if type(decoded) == "table" then mappings = decoded end
end
local function save()
	local json = core.write_json(mappings, true)
	return json ~= nil and core.safe_file_write(path, json)
end
function M.get_username(profile_id, address, port)
	local p = glitch_profiles and glitch_profiles.get_active()
	if not p or p.id ~= profile_id then return nil end
	return mappings[profile_id] and mappings[profile_id][key(address, port)] or p.name
end
function M.set_username(profile_id, address, port, username)
	if type(profile_id) ~= "string" or type(username) ~= "string"
			or #username > 32 or not username:match("^[%w_%-]+$") then return false end
	mappings[profile_id] = mappings[profile_id] or {}
	mappings[profile_id][key(address, port)] = username
	return save()
end
function M.clear_username(profile_id, address, port)
	if mappings[profile_id] then
		mappings[profile_id][key(address, port)] = nil
		if not next(mappings[profile_id]) then mappings[profile_id] = nil end
	end
	return save()
end
function M.password_storage_policy()
	return "Passwords are entered in the server login prompt and are not stored by Glitch."
end
load()
return M
