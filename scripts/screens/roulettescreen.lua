local G = _G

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
local FONT_TITLE = rawget(G, "HEADERFONT") or rawget(G, "DEFAULTFONT") or "opensans"
local FONT_BODY = rawget(G, "DEFAULTFONT") or rawget(G, "HEADERFONT") or "opensans"

local RouletteScreen = Class(Screen, function(self)
	Screen._ctor(self, "ItemRouletteScreen")

	self.tasks = {}
	self.pool = BuildPool()

	-- Как в Scavenger: один shuffle на открытие экрана, первые 8 слотов фиксируются.
	for i = #self.pool, 2, -1 do
		local j = math.random(i)
		self.pool[i], self.pool[j] = self.pool[j], self.pool[i]
	end

	self.slots = {}
	for i = 1, 8 do
		self.slots[i] = self.pool[i] or { name = "twigs", image = "twigs.tex" }
	end

	self.spinning = false
	self.current = 1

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

	self.title = self.root:AddChild(Text(FONT_TITLE, 42, "Item Roulette", GOLD))
	self.title:SetPosition(0, 245)

	self.hint = self.root:AddChild(Text(FONT_BODY, 22,
		"8 предметов из " .. tostring(#self.pool) .. "  |  SPIN или R", WHITE))
	self.hint:SetPosition(0, 210)

	-- Подсветка активного сегмента (добавлена до иконок, чтобы быть позади)
	self.highlight = self.root:AddChild(Image("images/global.xml", "square.tex"))
	self.highlight:SetSize(92, 92)
	self.highlight:SetTint(1, 0.75, 0.2, 0.5)

	self.arrow = self.root:AddChild(Text(FONT_TITLE, 44, "V", GOLD))
	self.arrow:SetPosition(0, 176)

	self.icons = {}
	for i = 1, 8 do
		local theta = math.pi / 2 + (i - 1) * (2 * math.pi / 8)
		local x, y = math.cos(theta) * 120, math.sin(theta) * 120

		local icon = self.root:AddChild(Image("images/global.xml", "square.tex"))
		icon:SetSize(64, 64)
		icon:SetPosition(x, y)
		icon:SetClickable(false)

		local tex = self.slots[i].image
		local atlas = ResolveAtlas(tex)
		if atlas then
			icon:SetTexture(atlas, tex)
		else
			-- Иконки нет — показываем нейтральную заглушку, а не белый квадрат
			icon:SetTint(0.35, 0.35, 0.35, 1)
		end

		table.insert(self.icons, { icon = icon, x = x, y = y })
	end

	self.result = self.root:AddChild(Text(FONT_TITLE, 34, "-", WHITE))
	self.result:SetPosition(0, -8)

	self.spinbtn = self.root:AddChild(TEMPLATES.StandardButton(
		function() self:StartSpin() end, "SPIN", { 180, 56 }))
	self.spinbtn:SetPosition(0, -205)

	self.closebtn = self.root:AddChild(TEMPLATES.StandardButton(
		function() self:OnClose() end, "CLOSE", { 140, 44 }))
	self.closebtn:SetPosition(0, -265)

	self:SetHighlight(1)
end)

function RouletteScreen:SetHighlight(index)
	local slot = self.icons[index]
	if not slot then return end
	self.current = index
	self.highlight:SetPosition(slot.x, slot.y)
end

function RouletteScreen:Schedule(fn, delay)
	local task
	task = self.inst:DoTaskInTime(delay, function()
		self.tasks[task] = nil
		fn()
	end)
	self.tasks[task] = true
end

function RouletteScreen:StartSpin()
	if self.spinning then return end

	self.spinning = true
	self.spinbtn:Disable()
	self.result:SetString("...")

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
			self.result:SetString("RESULT: " .. tostring(self.slots[index].name))
			return
		end

		local p = step / steps
		self:Schedule(Tick, 0.03 + p * p * 0.30)
	end

	self:Schedule(Tick, 0.05)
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
