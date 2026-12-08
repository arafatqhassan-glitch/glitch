-- Glitch local profile registry. No passwords or tokens are stored here.
local M = {}
local path = core.get_user_path() .. DIR_DELIM .. "glitch-profiles.json"
local data = { version = 1, active = nil, profiles = {} }
local function valid(name)
	return type(name) == "string" and #name > 0 and #name <= 32
		and name:match("^[%w_%-]+$") ~= nil
end
local function save()
	local json = core.write_json(data, true)
	return json ~= nil and core.safe_file_write(path, json)
end
local function load()
	local f = io.open(path, "r")
	if not f then return end
	local raw = f:read("*a"); f:close()
	local decoded = core.parse_json(raw)
	if type(decoded) == "table" and decoded.version == 1 and type(decoded.profiles) == "table" then
		data = decoded
	end
end
function M.list()
	local out = {}
	for _, p in ipairs(data.profiles) do out[#out + 1] = { id = p.id, name = p.name } end
	return out
end
function M.get_active()
	for _, p in ipairs(data.profiles) do
		if p.id == data.active then return { id = p.id, name = p.name } end
	end
end
function M.create(name)
	if not valid(name) then return false, "Use 1-32 letters, numbers, underscores or hyphens." end
	for _, p in ipairs(data.profiles) do
		if p.name:lower() == name:lower() then return false, "Profile already exists." end
	end
	local id = tostring(os.time()) .. "-" .. tostring(#data.profiles + 1)
	data.profiles[#data.profiles + 1] = { id = id, name = name }
	data.active = id
	if not save() then return false, "Could not save profile." end
	return true, id
end
function M.select(id)
	for _, p in ipairs(data.profiles) do if p.id == id then data.active = id; return save() end end
	return false
end
function M.rename(id, name)
	if not valid(name) then return false end
	for _, p in ipairs(data.profiles) do if p.id == id then p.name = name; return save() end end
	return false
end
function M.delete(id)
	for i, p in ipairs(data.profiles) do
		if p.id == id then
			table.remove(data.profiles, i)
			if data.active == id then data.active = data.profiles[1] and data.profiles[1].id or nil end
			return save()
		end
	end
	return false
end
load()
return M
