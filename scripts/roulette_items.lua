local G = _G
local rawget = rawget or G.rawget
local type = type or G.type
local pairs = pairs or G.pairs
local ipairs = ipairs or G.ipairs
local tostring = tostring or G.tostring
local table = table or G.table
local string = string or G.string
local pcall = pcall or G.pcall

local BLOCKLIST = {
	blueprint = true,
	carnival_prizeticket = true,
	item = true,
}

-- armor_ruins_tusk и т.п. — это скины из PREFAB_SKINS. Они зарегистрированы
-- обычными prefab-ами с инвентарными иконками, поэтому без явного фильтра
-- попадают в общий пул вместе с настоящими предметами.
local SKINS = {}
local prefabskins = rawget(G, "PREFAB_SKINS")
if type(prefabskins) == "table" then
	for _, names in pairs(prefabskins) do
		if type(names) == "table" then
			for _, skin in pairs(names) do
				if type(skin) == "string" then SKINS[skin] = true end
			end
		end
	end
end

local GetInventoryItemAtlas = rawget(G, "GetInventoryItemAtlas")
local GetInventoryItemAtlas_Internal = rawget(G, "GetInventoryItemAtlas_Internal")
local pcall_fn = rawget(G, "pcall") or rawget(_G, "pcall") or pcall

local function Blocked(name)
	if BLOCKLIST[name] then return true end
	if SKINS[name] then return true end
	if name:find("_placer") or name:find("_fx") or name:find("fx_")
		or name:find("blueprint") or name:find("_ghost") then
		return true
	end
	return false
end

-- imagename уже содержит ".tex". second arg = no_fallback,
-- иначе GetInventoryItemAtlas всегда вернёт inventoryimages4.xml.
-- Internal проверяет только 4 стандартных атласа; скины отсекаются выше через SKINS
local function ResolveAtlas(imagename)
	if type(imagename) ~= "string" then return nil end
	if GetInventoryItemAtlas_Internal then
		local ok, atlas = pcall_fn(GetInventoryItemAtlas_Internal, imagename, true)
		return ok and atlas or nil
	end
	if not GetInventoryItemAtlas then return nil end
	local ok, atlas = pcall_fn(GetInventoryItemAtlas, imagename, true)
	return ok and atlas or nil
end

local function HasIcon(imagename)
	return ResolveAtlas(imagename) ~= nil
end

local function BuildPool()
	local pool, seen = {}, {}
	local recipes = rawget(G, "AllRecipes") or {}

	-- Рецепты: используем recipe.image, а не имя рецепта — у части рецептов иконка отличается
	for name, recipe in pairs(recipes) do
		if type(name) == "string" and not seen[name] and not Blocked(name) then
			local image = type(recipe) == "table" and recipe.image or nil
			if type(image) ~= "string" then image = name .. ".tex" end
			if HasIcon(image) then
				seen[name] = true
				table.insert(pool, { name = name, image = image })
			end
		end
	end

	-- Остальные префабы из API, но только с реальной инвентарной иконкой
	for name, _ in pairs(rawget(G, "Prefabs") or {}) do
		if type(name) == "string" and not seen[name] and not Blocked(name) then
			local image = name .. ".tex"
			if HasIcon(image) then
				seen[name] = true
				table.insert(pool, { name = name, image = image })
			end
		end
	end

	table.sort(pool, function(a, b) return a.name < b.name end)

	-- Запасной пул из предметов, чьи иконки точно есть в inventoryimages1-3
	if #pool == 0 then
		for _, name in ipairs({
			"twigs", "flint", "cutgrass", "log", "rocks", "goldnugget", "berries", "spear",
		}) do
			table.insert(pool, { name = name, image = name .. ".tex" })
		end
	end

	return pool
end

return {
	BuildPool = BuildPool,
	ResolveAtlas = ResolveAtlas,
}
