local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Library = {}

local Theme = {
	Background = Color3.fromRGB(18, 18, 20),
	Panel = Color3.fromRGB(26, 26, 30),
	Surface = Color3.fromRGB(0, 0, 0),
	SurfaceHover = Color3.fromRGB(28, 24, 26),
	Glass = 0.58,
	Accent = Color3.fromRGB(255, 35, 35),
	AccentDim = Color3.fromRGB(90, 20, 20),
	Text = Color3.fromRGB(235, 235, 240),
	SubText = Color3.fromRGB(150, 150, 158),
	Stroke = Color3.fromRGB(64, 62, 68),
	Font = Enum.Font.GothamMedium,
	FontBold = Enum.Font.GothamBold,
	Radius = UDim.new(0, 10),
	SmallRadius = UDim.new(0, 8),
}

Library.Theme = Theme

Library.Themes = {
	{ Name = "Yellow", Color = Color3.fromRGB(245, 197, 24) },
	{ Name = "Red", Color = Color3.fromRGB(255, 35, 35) },
	{ Name = "Blue", Color = Color3.fromRGB(47, 107, 255) },
}

local ACCENT_PROPS = { "BackgroundColor3", "TextColor3", "ImageColor3", "ScrollBarImageColor3", "Color" }

local function gradientFor(base)
	local black = Color3.new(0, 0, 0)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, base:Lerp(black, 0.38)),
		ColorSequenceKeypoint.new(0.14, base:Lerp(black, 0.68)),
		ColorSequenceKeypoint.new(0.34, base:Lerp(black, 0.86)),
		ColorSequenceKeypoint.new(0.6, base:Lerp(black, 0.95)),
		ColorSequenceKeypoint.new(1, black),
	})
end

local EASE_OPEN = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local EASE_MED = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local EASE_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local EASE_DRAG = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function create(class, props)
	local inst = Instance.new(class)
	local parent = props.Parent
	for key, value in pairs(props) do
		if key ~= "Parent" then
			inst[key] = value
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function tween(inst, info, props)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = radius or Theme.SmallRadius, Parent = parent })
end

local function stroke(parent, color, thickness, transparency)
	return create("UIStroke", {
		Color = color or Color3.new(1, 1, 1),
		Thickness = thickness or 1,
		Transparency = transparency or (color and 0 or 0.88),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function fire(callback, ...)
	if type(callback) == "function" then
		task.spawn(callback, ...)
	end
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input) -- wow i actually used my brain for this
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

local function getParent(layer)
	if layer == "Hidden" then
		local ok, result = pcall(function()
			return (gethui and gethui()) or game:GetService("CoreGui")
		end)
		if ok and result then
			return result
		end
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

Library.IconIds = {
	house = 127889862453151,
	crosshair = 114929017287945,
	eye = 139722329189430,
	["eye-off"] = 112375739491233,
	bell = 111725241873349,
	code = 102858857098762,
	["map-pin"] = 125589857044225,
	cog = 134998527925514,
	["circle-user"] = 73363870264217,
	key = 128426502701541,
	lock = 71897067930472,
	globe = 111578783307093,
	["gamepad-2"] = 123513783706820,
	["layout-dashboard"] = 109242208940047,
	flame = 78769660969441,
	heart = 111284155515598,
	hammer = 118024154647073,
	bug = 108064626456459,
	bot = 112973706230253,
	brain = 80449922621372,
	cpu = 115781787166822,
	gauge = 112385371277348,
	activity = 116785635688905,
	monitor = 73331152826648,
	["mouse-pointer"] = 115752319794521,
	link = 73034596791310,
	copy = 87942399647942,
	check = 83827110621355,
	info = 117194610053749,
	crown = 90472614287057,
	gem = 111750318675671,
	award = 89623672395278,
	compass = 117355392623233,
	database = 122884003685338,
	folder = 94236858672537,
	["file-text"] = 77346633411296,
	list = 114094290740453,
	menu = 88105946054940,
	history = 87356875172942,
	hourglass = 97354459771104,
	moon = 77588825794567,
	ghost = 121912141443713,
	layers = 92401939426051,
	bomb = 119539352578001,
	map = 108279805507438,
	["message-circle"] = 103253555420242,
}

Library.IconIds.home = Library.IconIds.house
Library.IconIds.settings = Library.IconIds.cog
Library.IconIds.user = Library.IconIds["circle-user"]
Library.IconIds.player = Library.IconIds["circle-user"]
Library.IconIds.combat = Library.IconIds.crosshair
Library.IconIds.visuals = Library.IconIds.eye

function Library:LoadIconPack()
	if Library.IconPack then
		return Library.IconPack
	end
	local ok, pack = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Nebula-Icon-Library/master/LucideIcons.luau"))()
	end)
	if ok and type(pack) == "table" then
		Library.IconPack = pack
	end
	return Library.IconPack
end

local function resolveIcon(reference)
	if type(reference) == "number" then
		return "rbxassetid://" .. reference
	end
	if type(reference) ~= "string" or reference == "" then
		return nil
	end
	if string.find(reference, "rbxasset", 1, true) then
		return reference
	end
	local key = string.lower(reference)
	local id = Library.IconIds[key] or (Library.IconPack and Library.IconPack[key])
	if id then
		return "rbxassetid://" .. id
	end
	if tonumber(reference) then
		return "rbxassetid://" .. reference
	end
	return nil
end

local function makeSlot(tab)
	local slot = create("Frame", {
		Name = "Slot",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = tab:_next(),
		Parent = tab.Page,
	})
	create("UIPadding", {
		PaddingTop = UDim.new(0, 1),
		PaddingBottom = UDim.new(0, 1),
		PaddingLeft = UDim.new(0, 1),
		PaddingRight = UDim.new(0, 1),
		Parent = slot,
	})
	return slot
end

local function enter(slot, inner, index)
	inner.Position = UDim2.fromOffset(-24, 0)
	task.delay(math.min(index, 8) * 0.035 + 0.05, function()
		if slot.Parent then
			tween(inner, EASE_MED, { Position = UDim2.fromOffset(0, 0) })
		end
	end)
end

local function ripple(window, row, position)
	local scale = window.Scale.Scale
	local rel = (Vector2.new(position.X, position.Y) - row.AbsolutePosition) / scale
	local diameter = math.max(row.AbsoluteSize.X, row.AbsoluteSize.Y) / scale * 2
	local circle = create("Frame", {
		Name = "Ripple",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(rel.X, rel.Y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		Parent = row,
	})
	corner(circle, UDim.new(1, 0))
	local running = tween(circle, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 1,
	})
	running.Completed:Connect(function()
		circle:Destroy()
	end)
end

local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

function Window:_connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(self.Connections, connection)
	return connection
end

function Window:_showTip(button, text)
	self._tipToken = self._tipToken + 1
	local tip = self._tip
	local scale = self.Scale.Scale
	local rel = (button.AbsolutePosition - self.Main.AbsolutePosition) / scale
	local x = rel.X + button.AbsoluteSize.X / scale + 8
	local y = rel.Y + (button.AbsoluteSize.Y / scale - 26) / 2
	self._tipLabel.Text = text
	if not tip.Visible then
		tip.Position = UDim2.fromOffset(x - 6, y)
		tip.Visible = true
	end
	tween(tip, EASE_FAST, { Position = UDim2.fromOffset(x, y), BackgroundTransparency = 0 })
	tween(self._tipStroke, EASE_FAST, { Transparency = 0 })
	tween(self._tipLabel, EASE_FAST, { TextTransparency = 0 })
end

function Window:_hideTip()
	local token = self._tipToken
	local tip = self._tip
	tween(tip, EASE_FAST, { BackgroundTransparency = 1 })
	tween(self._tipStroke, EASE_FAST, { Transparency = 1 })
	tween(self._tipLabel, EASE_FAST, { TextTransparency = 1 })
	task.delay(0.16, function()
		if self._tipToken == token and tip.Parent then
			tip.Visible = false
		end
	end)
end

function Window:SetVisible(state)
	self.Visible = state
	if state then
		self.Main.Visible = true
		tween(self.Main, EASE_OPEN, { GroupTransparency = 0 })
		tween(self.Scale, EASE_OPEN, { Scale = 1 })
	else
		self:_hideTip()
		tween(self.Main, EASE_FAST, { GroupTransparency = 1 })
		tween(self.Scale, EASE_FAST, { Scale = 0.92 })
		task.delay(0.16, function()
			if not self.Visible and not self.Destroyed then
				self.Main.Visible = false
			end
		end)
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:Destroy() -- issok i can jerkoff to another beautiful code tomorrow
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	for _, connection in ipairs(self.Connections) do
		connection:Disconnect()
	end
	tween(self.Main, EASE_FAST, { GroupTransparency = 1 })
	tween(self.Scale, EASE_FAST, { Scale = 0.9 })
	task.delay(0.2, function()
		self.Gui:Destroy()
	end)
end

function Window:SelectTab(tab)
	if self.ActiveTab == tab then
		return
	end
	local previous = self.ActiveTab
	self.ActiveTab = tab
	if previous then
		previous.Holder.Visible = false
		previous._restyle()
	end
	tab.Holder.Position = UDim2.fromOffset(0, 8)
	tab.Holder.Visible = true
	tween(tab.Holder, EASE_FAST, { Position = UDim2.fromOffset(0, 0) })
	local index = 0
	for _, child in ipairs(tab.Page:GetChildren()) do
		if child.Name == "Slot" then
			index = index + 1
			local inner = child:FindFirstChildWhichIsA("Frame")
			if inner then
				enter(child, inner, index)
			end
		end
	end
	tab._restyle()
end

function Window:_recolor(old, new)
	for _, item in ipairs(self._pending) do
		item.tween:Cancel()
		item.inst[item.prop] = item.target
	end
	self._pending = {}
	for _, inst in ipairs(self.Gui:GetDescendants()) do
		if not inst:GetAttribute("Fixed") then
			for _, prop in ipairs(ACCENT_PROPS) do
				local ok, current = pcall(function()
					return inst[prop]
				end)
				if ok and current == old then
					local running = tween(inst, EASE_MED, { [prop] = new })
					local item = { tween = running, inst = inst, prop = prop, target = new }
					table.insert(self._pending, item)
					running.Completed:Connect(function()
						local index = table.find(self._pending, item)
						if index then
							table.remove(self._pending, index)
						end
					end)
				end
			end
		end
	end
end

function Window:_refreshSwatches()
	if not self._swatches then
		return
	end
	for index, item in ipairs(self._swatches) do
		tween(item.dot, EASE_FAST, { BackgroundTransparency = index == self.ThemeIndex and 0.35 or 1 })
	end
end

function Window:SetTheme(which)
	local index
	for i, theme in ipairs(self.Themes) do
		if i == which or theme.Name == which then
			index = i
		end
	end
	if not index or index == self.ThemeIndex then
		return
	end
	local old = Theme.Accent
	local new = self.Themes[index].Color
	self.ThemeIndex = index
	Theme.Accent = new
	Theme.AccentDim = new:Lerp(Color3.new(0, 0, 0), 0.65)
	self:_recolor(old, new)
	for _, tab in ipairs(self.Tabs) do
		tab._restyle()
	end
	local value = create("Color3Value", { Value = old })
	value.Changed:Connect(function(color)
		self.Gradient.Color = gradientFor(color)
	end)
	local running = tween(value, EASE_OPEN, { Value = new })
	running.Completed:Connect(function()
		value:Destroy()
	end)
	self:_refreshSwatches()
	fire(self.OnThemeChanged, self.Themes[index].Name, new)
end

function Window:_resize()
	local target = self.Maximized and UDim2.new(1, -40, 1, -40) or self._size
	if self.Minimized and not self.Maximized then
		target = UDim2.new(target.X.Scale, target.X.Offset, 0, 40)
	end
	tween(self.Main, EASE_MED, { Size = target })
end

function Window:_setBody(visible)
	self.Sidebar.Visible = visible
	self.SidebarBottom.Visible = visible
	self.Content.Visible = visible
end

function Window:SetMaximized(state)
	if self.Maximized == state then
		return
	end
	self.Maximized = state
	if state then
		self.Minimized = false
		self:_setBody(true)
		self._restorePosition = self.Main.Position
		tween(self.Main, EASE_MED, { Position = UDim2.fromScale(0.5, 0.5) })
	else
		tween(self.Main, EASE_MED, { Position = self._restorePosition })
	end
	self:_resize()
end

function Window:SetMinimized(state)
	if self.Minimized == state then
		return
	end
	if self.Maximized then
		self:SetMaximized(false)
	end
	self.Minimized = state
	if state then
		task.delay(0.25, function()
			if self.Minimized and not self.Destroyed then
				self:_setBody(false)
			end
		end)
	else
		self:_setBody(true)
	end
	self:_resize()
end

-- also i just realized copilot has been doing my commit names omfg
-- SUCH VIBECODING RETARDS WILL NOT COMPETE AGAINST KING NYLE RAHHHHHHHH
