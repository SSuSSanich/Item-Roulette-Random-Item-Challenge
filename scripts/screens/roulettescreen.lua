local G = _G
local rawget = rawget or G.rawget
local type = type or G.type
local pairs = pairs or G.pairs
local ipairs = ipairs or G.ipairs
local tostring = tostring or G.tostring
local string = string or G.string
local math = math or G.math
local table = table or G.table
local unpack = unpack or G.unpack or (table and table.unpack)
local Class = Class or G.Class

local Screen = G.require("widgets/screen")
local Widget = G.require("widgets/widget")
local Image = G.require("widgets/image")
local Text = G.require("widgets/text")
local TEMPLATES = G.require("widgets/redux/templates")
local RouletteItems = G.require("roulette_items")
local BuildPool = RouletteItems.BuildPool
local ResolveAtlas = RouletteItems.ResolveAtlas

local GOLD = { 1, 0.82, 0.28, 1 }
local WHITE = { 1, 1, 1, 1 }
local DIM = { 0.85, 0.85, 0.85, 1 }
local FONT_TITLE = rawget(G, "HEADERFONT") or rawget(G, "DEFAULTFONT") or "opensans"
local FONT_BODY = rawget(G, "DEFAULTFONT") or rawget(G, "HEADERFONT") or "opensans"
local FONT_UI = rawget(G, "UIFONT") or FONT_BODY

local function PrettyName(name)
	local s = tostring(name or "")
	local names = rawget(G, "STRINGS") and G.STRINGS.NAMES
	if names then
		local v = rawget(names, string.upper(s))
		if type(v) == "string" and v ~= "" then return v end
	end
	s = s:gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" or s:lower() == "item" then
		return "Unknown Item"
	end
	s = s:gsub("_", " ")
	s = s:gsub("(%S)(%S*)", function(a, b)
		return string.upper(a) .. string.lower(b)
	end)
	return s
end

local RouletteScreen = Class(Screen, function(self)
	Screen._ctor(self, "ItemRouletteScreen")

	self.tasks = {}
	self.pool = BuildPool()
	self.slots = {}
	for i = 1, 8 do
		self.slots[i] = { name = "twigs", image = "twigs.tex" }
	end

	self.spinning = false
	self.current = 1
	self.revealed = false

	-- Затемнение фона
	self.black = self:AddChild(Image("images/global.xml", "square.tex"))
	self.black:SetVRegPoint(G.ANCHOR_MIDDLE)
	self.black:SetHRegPoint(G.ANCHOR_MIDDLE)
	self.black:SetVAnchor(G.ANCHOR_MIDDLE)
	self.black:SetHAnchor(G.ANCHOR_MIDDLE)
	self.black:SetScaleMode(G.SCALEMODE_FILLSCREEN)
	self.black:SetTint(0, 0, 0, 0.72)

	self.root = self:AddChild(Widget("ROOT"))
	self.root:SetVAnchor(G.ANCHOR_MIDDLE)
	self.root:SetHAnchor(G.ANCHOR_MIDDLE)
	self.root:SetScaleMode(G.SCALEMODE_PROPORTIONAL)

	local title_atlas = (rawget(G, "softresolvefilepath") and G.softresolvefilepath("images/ui/title_plaque.xml")) and "images/ui/title_plaque.xml" or "images/global.xml"
	local title_tex = title_atlas == "images/ui/title_plaque.xml" and "title_plaque.tex" or "square.tex"
	self.title_bg = self.root:AddChild(Image(title_atlas, title_tex))
	self.title_bg:SetPosition(0, 246)
	if title_atlas == "images/global.xml" then
		self.title_bg:SetSize(420, 74)
		self.title_bg:SetTint(0.08, 0.08, 0.08, 0.72)
	else
		self.title_bg:SetSize(520, 130)
	end

		self.title = self.root:AddChild(Text(FONT_TITLE, 44, "Item Roulette", GOLD))
		self.title:SetPosition(0, 244)

	self.hint = self.root:AddChild(Text(FONT_BODY, 18,
		"8 items from " .. tostring(#self.pool) .. "  •  SPIN or R", DIM))
	self.hint:SetHAlign(G.ANCHOR_LEFT)
	self.hint:SetVAlign(G.ANCHOR_BOTTOM)
	self.hint:SetPosition(-430, -300)

	-- Подсветка активного сегмента (позади иконок)
	self.highlight = self.root:AddChild(Image("images/global.xml", "square.tex"))
	self.highlight:SetSize(92, 92)
	self.highlight:SetTint(1, 0.75, 0.2, 0.45)

	self.arrow = self.root:AddChild(Text(FONT_TITLE, 40, "▼", GOLD))
	self.arrow:SetPosition(0, 178)

	self.icons = {}
	for i = 1, 8 do
		local theta = math.pi / 2 + (i - 1) * (2 * math.pi / 8)
		local x, y = math.cos(theta) * 120, math.sin(theta) * 120

		local icon = self.root:AddChild(Image("images/global.xml", "square.tex"))
		icon:SetSize(64, 64)
		icon:SetPosition(x, y)
		icon:SetClickable(false)

		icon:SetTexture("images/global.xml", "square.tex")
		icon:SetTint(0.18, 0.18, 0.18, 0.85)
		icon:SetScale(0.9)

		table.insert(self.icons, { icon = icon, x = x, y = y })
	end

	-- Результат: карточка в центре, появляется с pop-анимацией
	self.result_root = self.root:AddChild(Widget("RESULT"))
	self.result_root:SetPosition(0, -10)
	self.result_root:Hide()

	local frame_atlas = (rawget(G, "softresolvefilepath") and G.softresolvefilepath("images/ui/result_frame.xml")) and "images/ui/result_frame.xml" or "images/global.xml"
	local frame_tex = frame_atlas == "images/ui/result_frame.xml" and "result_frame.tex" or "square.tex"
	local glow_atlas = (rawget(G, "softresolvefilepath") and G.softresolvefilepath("images/ui/result_glow.xml")) and "images/ui/result_glow.xml" or "images/global.xml"
	local glow_tex = glow_atlas == "images/ui/result_glow.xml" and "result_glow.tex" or "square.tex"

	self.result_glow = self.result_root:AddChild(Image(glow_atlas, glow_tex))
	self.result_glow:SetSize(190, 190)
	if glow_atlas == "images/global.xml" then
		self.result_glow:SetTint(1, 0.82, 0.25, 0.18)
	end

	self.result_bg = self.result_root:AddChild(Image("images/global.xml", "square.tex"))
	self.result_bg:SetSize(118, 118)
	self.result_bg:SetTint(0.08, 0.08, 0.08, 0.78)

	self.result_frame = self.result_root:AddChild(Image(frame_atlas, frame_tex))
	self.result_frame:SetSize(170, 170)
	if frame_atlas == "images/global.xml" then
		self.result_frame:SetTint(1, 0.82, 0.28, 0.18)
	end

	self.result_icon = self.result_root:AddChild(Image("images/global.xml", "square.tex"))
	self.result_icon:SetSize(96, 96)
	self.result_icon:SetClickable(false)

	local name_atlas = (rawget(G, "softresolvefilepath") and G.softresolvefilepath("images/ui/title_plaque.xml")) and "images/ui/title_plaque.xml" or "images/global.xml"
	local name_tex = name_atlas == "images/ui/title_plaque.xml" and "title_plaque.tex" or "square.tex"
	self.result_name_bg = self.result_root:AddChild(Image(name_atlas, name_tex))
		self.result_name_bg:SetPosition(0, -96)
	self.result_name_bg._uses_plaque = (name_atlas == "images/ui/title_plaque.xml")
	if not self.result_name_bg._uses_plaque then
		self.result_name_bg:SetSize(260, 44)
		self.result_name_bg:SetTint(0.08, 0.08, 0.08, 0.82)
	else
		self.result_name_bg:SetSize(320, 72)
	end
	self.result_name_bg:Hide()

		self.result_name = self.result_root:AddChild(Text(FONT_TITLE, 26, "", WHITE))
		self.result_name:SetPosition(0, -94)
	self.result_name:Hide()

	self.spinbtn = self.root:AddChild(TEMPLATES.StandardButton(
		function() self:StartSpin() end, "SPIN", { 190, 58 }))
	self.spinbtn:SetPosition(0, -210)
	self.spinbtn:SetTextSize(34)

	self.closebtn = self.root:AddChild(TEMPLATES.StandardButton(
		function() self:OnClose() end, "Close", { 130, 44 }))
	self.closebtn:SetPosition(0, -272)

	self:SetHighlight(1)
end)

function RouletteScreen:SetHighlight(index)
	local slot = self.icons[index]
	if not slot then return end
	self.current = index
	self.highlight:SetPosition(slot.x, slot.y)
end

function RouletteScreen:SetSlotIcon(index, item, dim)
	local slot = self.icons[index]
	if not slot or not item then return end
	local tex = item.image
	local atlas = ResolveAtlas(tex)
	if atlas then
		slot.icon:SetTexture(atlas, tex)
		slot.icon:SetTint(1, 1, 1, dim and 0.45 or 1)
	else
		slot.icon:SetTexture("images/global.xml", "square.tex")
		slot.icon:SetTint(0.35, 0.35, 0.35, 1)
	end
end

function RouletteScreen:ClearSlots()
	for i, slot in ipairs(self.icons) do
		slot.icon:SetTexture("images/global.xml", "square.tex")
		slot.icon:SetTint(0.18, 0.18, 0.18, 0.85)
		slot.icon:SetScale(0.9)
	end
end

function RouletteScreen:PickSlots()
	local copy = {}
	for i, item in ipairs(self.pool) do copy[i] = item end
	for i = #copy, 2, -1 do
		local j = math.random(i)
		copy[i], copy[j] = copy[j], copy[i]
	end
	local picked = {}
	for i = 1, 8 do
		picked[i] = copy[i] or { name = "twigs", image = "twigs.tex" }
	end
	return picked
end

function RouletteScreen:RandomPoolItem()
	if #self.pool == 0 then return { name = "twigs", image = "twigs.tex" } end
	return self.pool[math.random(#self.pool)]
end

function RouletteScreen:RevealSlot(index, final_item, done)
	local slot = self.icons[index]
	if not slot then if done then done() end return end
	local flashes = 4
	local flash_delay = 0.06
	for f = 1, flashes do
		self:Schedule(function()
			if not self.inst:IsValid() then return end
			self:SetSlotIcon(index, self:RandomPoolItem(), true)
			slot.icon:SetScale(0.95)
		end, (f - 1) * flash_delay)
	end
	self:Schedule(function()
		if not self.inst:IsValid() then return end
		self.slots[index] = final_item
		self:SetSlotIcon(index, final_item, false)
		slot.icon:SetScale(1.18)
		G.TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
		self:Schedule(function()
			if not self.inst:IsValid() then return end
			slot.icon:SetScale(1.0)
			if done then done() end
		end, 0.06)
	end, flashes * flash_delay)
end

function RouletteScreen:DealSlots(done)
	local picked = self:PickSlots()
	local i = 0
	local function Next()
		if not self.inst:IsValid() then return end
		i = i + 1
		if i > 8 then
			self.revealed = true
			if done then done() end
			return
		end
		self:RevealSlot(i, picked[i], function()
			self:Schedule(Next, 0.03)
		end)
	end
	Next()
end

function RouletteScreen:Schedule(fn, delay)
	local task
	task = self.inst:DoTaskInTime(delay, function()
		self.tasks[task] = nil
		fn()
	end)
	self.tasks[task] = true
end

function RouletteScreen:ShowResult(slot)
	local tex = slot.image
	local atlas = ResolveAtlas(tex)
	if atlas then
		self.result_icon:SetTexture(atlas, tex)
		self.result_icon:SetTint(1, 1, 1, 1)
	else
		self.result_icon:SetTexture("images/global.xml", "square.tex")
		self.result_icon:SetTint(0.35, 0.35, 0.35, 1)
	end

	local label = PrettyName(slot.name)
	self.result_name:SetString(label)
	self.result_name:SetColour(unpack(WHITE))
	local w = self.result_name:GetRegionSize()
		local bg_w = math.max(260, math.min(460, (w or 120) + 120))
	if self.result_name_bg._uses_plaque then
		self.result_name_bg:SetSize(bg_w + 40, 76)
	else
		self.result_name_bg:SetSize(bg_w, 46)
	end
	self.result_name_bg:Show()
	self.result_name:Show()

	self.result_root:Show()
	self.result_root:SetScale(0.15)

	-- Pop-in: быстро из центра, небольшой перелёт, затем в нормальный размер
	local steps = {
		{ s = 0.35, d = 0.00 },
		{ s = 0.75, d = 0.03 },
		{ s = 1.15, d = 0.03 },
		{ s = 1.00, d = 0.04 },
	}
	local t = 0
	for _, st in ipairs(steps) do
		t = t + st.d
		local scale = st.s
		self:Schedule(function()
			if not self.inst:IsValid() then return end
			self.result_root:SetScale(scale)
		end, t)
	end
end

function RouletteScreen:HideResult()
	self.result_root:Hide()
	self.result_root:SetScale(1)
	if self.result_name_bg then self.result_name_bg:Hide() end
	self.result_name:Hide()
end

function RouletteScreen:StartSpin()
	if self.spinning then return end

	self.spinning = true
	self.spinbtn:Disable()
	self:HideResult()
	self:ClearSlots()
	self.revealed = false

	local function StartWheel()
		if not self.inst:IsValid() then return end
		-- Победитель и число шагов рандомятся заранее; старт считаем так,
		-- чтобы после steps шагов подсветка гарантировано остановилась на target.
		local target = math.random(8)
		local steps = 32 + math.random(0, 7)
		local index = ((target - steps - 1) % 8) + 1
		local step = 0

		local function Tick()
			if not self.inst:IsValid() then return end

			step = step + 1
			index = (index % 8) + 1
			self:SetHighlight(index)

			if step % 2 == 0 then
				G.TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
			end

			if step >= steps then
				self.spinning = false
				self.spinbtn:Enable()
				self:ShowResult(self.slots[index])
				G.TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/research_available")
				return
			end

			local p = step / steps
			self:Schedule(Tick, 0.03 + p * p * 0.30)
		end

		self:Schedule(Tick, 0.05)
	end

	self:DealSlots(function()
		self:Schedule(StartWheel, 0.18)
	end)
end

function RouletteScreen:OnControl(control, down)
	if RouletteScreen._base.OnControl(self, control, down) then return true end
	if down and (control == G.CONTROL_PAUSE or control == G.CONTROL_CANCEL) then
		self:OnClose()
		return true
	end
end

function RouletteScreen:OnClose()
	for task, _ in pairs(self.tasks) do
		if task then task:Cancel() end
	end
	self.tasks = {}
	G.TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/click_move")
	G.TheFrontEnd:PopScreen()
end

return RouletteScreen
