local G = GLOBAL
local rawget = rawget or G.rawget
local type = type or G.type

Assets = {
	Asset("ATLAS", "images/ui/result_frame.xml"),
	Asset("IMAGE", "images/ui/result_frame.tex"),
	Asset("ATLAS", "images/ui/result_glow.xml"),
	Asset("IMAGE", "images/ui/result_glow.tex"),
	Asset("ATLAS", "images/ui/title_plaque.xml"),
	Asset("IMAGE", "images/ui/title_plaque.tex"),
}

local function OpenRoulette()
	if G.TheNet and G.TheNet:IsDedicated() then return end

	local active = G.TheFrontEnd:GetActiveScreen()
	if active and active.name == "ItemRouletteScreen" then return end

	local RouletteScreen = G.require("screens/roulettescreen")
	G.TheFrontEnd:PushScreen(RouletteScreen())
end

-- Кнопка в главном меню (актуальный путь именно redux)
AddClassPostConstruct("screens/redux/multiplayermainscreen", function(self)
	if not self.menu then return end
	self.menu:AddItem("Item Roulette", OpenRoulette)
end)

-- Кнопка в HUD, чтобы крутить прямо в игре
AddClassPostConstruct("screens/playerhud", function(self)
	local pcall_fn = rawget(G, "pcall") or rawget(_G, "pcall")
	if type(pcall_fn) ~= "function" then return end

	local ok, TEMPLATES = pcall_fn(G.require, "widgets/redux/templates")
	if not ok or not TEMPLATES or not TEMPLATES.StandardButton then return end

	local btn = TEMPLATES.StandardButton(OpenRoulette, "Roulette", { 110, 42 })
	btn:SetVAnchor(G.ANCHOR_BOTTOM)
	btn:SetHAnchor(G.ANCHOR_LEFT)
	btn:SetPosition(110, 90, 0)
	btn:SetScale(0.9)
	self.roulette_button = self:AddChild(btn)
end)

-- Горячая клавиша R: открыть / закрыть колесо
G.TheInput:AddKeyDownHandler(G.KEY_R, function()
	local active = G.TheFrontEnd:GetActiveScreen()
	if not active or not active.name then return end

	if active.name == "ItemRouletteScreen" then
		active:OnClose()
	elseif active.name:find("HUD") or active.name == "MultiplayerMainScreen" then
		OpenRoulette()
	end
end)
