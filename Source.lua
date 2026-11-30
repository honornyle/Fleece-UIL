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

function Window:Notify(config)
	config = config or {}
	local duration = config.Duration or 4
	local title = config.Title or "notice"
	local content = config.Content or ""
	local textHeight = 0
	if content ~= "" then
		textHeight = TextService:GetTextSize(content, 12, Theme.Font, Vector2.new(232, 1000)).Y
	end
	local height = 14 + 16 + (content ~= "" and (4 + textHeight) or 0) + 16

	self._notifyCount = self._notifyCount + 1

	local active = {}
	for _, child in ipairs(self._notifyContainer:GetChildren()) do
		if child:IsA("Frame") then
			table.insert(active, child)
		end
	end
	table.sort(active, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	while #active >= 4 do
		table.remove(active, 1):Destroy()
	end

	local holder = create("Frame", {
		Name = "NotificationHolder",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = self._notifyCount,
		Parent = self._notifyContainer,
	})

	local card = create("CanvasGroup", {
		Name = "Notification",
		Size = UDim2.new(1, 0, 0, height),
		Position = UDim2.new(0, 300, 0, 0),
		BackgroundColor3 = Theme.Panel,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Parent = holder,
	})
	corner(card, Theme.SmallRadius)
	stroke(card)

	create("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 16),
		BackgroundTransparency = 1,
		Font = Theme.FontBold,
		Text = title,
		TextColor3 = Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	if content ~= "" then
		create("TextLabel", {
			Name = "Content",
			Position = UDim2.fromOffset(14, 30),
			Size = UDim2.new(1, -28, 0, textHeight),
			BackgroundTransparency = 1,
			Font = Theme.Font,
			Text = content,
			TextColor3 = Theme.SubText,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = card,
		})
	end

	local bar = create("Frame", {
		Name = "Progress",
		Position = UDim2.new(0, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		Parent = card,
	})

	tween(holder, EASE_MED, { Size = UDim2.new(1, 0, 0, height) })
	tween(card, EASE_MED, { Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0 })
	tween(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })

	task.spawn(function()
		task.wait(duration)
		if self.Destroyed then
			return
		end
		tween(card, EASE_MED, { Position = UDim2.new(0, 300, 0, 0), GroupTransparency = 1 })
		task.wait(0.25)
		tween(holder, EASE_MED, { Size = UDim2.new(1, 0, 0, 0) })
		task.wait(0.3)
		holder:Destroy()
	end)
end

function Window:CreateTab(config)
	config = config or {}
	local window = self
	local name = config.Name or "tab"

	local tab = setmetatable({}, Tab)
	tab.Window = window
	tab.Name = name
	tab.Hovered = false
	tab._order = 1

	local slot = create("Frame", {
		Name = name,
		Size = UDim2.fromOffset(38, 36),
		BackgroundTransparency = 1,
		LayoutOrder = #window.Tabs + 1,
		Parent = config.Bottom and window.SidebarBottom or window.Sidebar,
	})
	local pop = create("UIScale", { Scale = 0, Parent = slot })
	task.delay(0.12 + #window.Tabs * 0.06, function()
		tween(pop, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	end)

	local button = create("TextButton", {
		Name = "Button",
		Size = UDim2.fromOffset(38, 36),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = slot,
	})
	corner(button, Theme.SmallRadius)

	local image = resolveIcon(config.Icon)
	local icon
	local iconProp
	if image then
		icon = create("ImageLabel", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			Image = image,
			ImageColor3 = config.Tint == false and Color3.new(1, 1, 1) or Theme.SubText,
			Parent = button,
		})
		iconProp = config.Tint ~= false and "ImageColor3" or nil
	else
		icon = create("TextLabel", {
			Name = "Icon",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Theme.FontBold,
			Text = string.upper(string.sub(name, 1, 1)),
			TextColor3 = Theme.SubText,
			TextSize = 15,
			Parent = button,
		})
		iconProp = "TextColor3"
	end

	local holder = create("Frame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		Parent = window.Content,
	})
	local page = create("ScrollingFrame", {
		Name = "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = holder,
	})
	create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		Parent = page,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = page,
	})
	create("TextLabel", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Font = Theme.FontBold,
		Text = name,
		TextColor3 = Theme.Text,
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 0,
		Parent = page,
	})

	tab.Button = button
	tab.Icon = icon
	tab.Page = page
	tab.Holder = holder

	local function paint(color)
		if iconProp then
			tween(icon, EASE_FAST, { [iconProp] = color })
		end
	end

	local function restyle()
		local active = window.ActiveTab == tab
		tween(button, EASE_FAST, {
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = active and 0.8 or (tab.Hovered and 0.92 or 1),
		})
		paint(active and Theme.Accent or (tab.Hovered and Theme.Text or Theme.SubText))
	end
	tab._restyle = restyle

	button.MouseEnter:Connect(function()
		tab.Hovered = true
		window:_showTip(button, name)
		restyle()
	end)
	button.MouseLeave:Connect(function()
		tab.Hovered = false
		window:_hideTip()
		restyle()
	end)
	button.MouseButton1Click:Connect(function()
		window:SelectTab(tab)
		window:_showTip(button, name)
		if not UserInputService.MouseEnabled then
			local token = window._tipToken
			task.delay(1.2, function()
				if window._tipToken == token then
					window:_hideTip()
				end
			end)
		end
	end)

	table.insert(window.Tabs, tab)
	if #window.Tabs == 1 then
		window:SelectTab(tab)
	end

	return tab
end

function Tab:_next()
	self._order = self._order + 1
	return self._order
end

local function makeRow(tab, height)
	local slot = makeSlot(tab)
	local row = create("Frame", {
		Name = "Row",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Theme.Surface,
		BackgroundTransparency = Theme.Glass,
		BorderSizePixel = 0,
		Parent = slot,
	})
	corner(row, Theme.SmallRadius)
	stroke(row)
	enter(slot, row, tab._order)
	return row
end

local function addLabels(row, name, description, rightInset)
	local hasDescription = description ~= nil and description ~= ""
	local title = create("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(12, hasDescription and 7 or 0),
		Size = UDim2.new(1, -(24 + rightInset), 0, hasDescription and 16 or row.Size.Y.Offset),
		BackgroundTransparency = 1,
		Font = Theme.Font,
		Text = name,
		TextColor3 = Theme.Text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local desc
	if hasDescription then
		desc = create("TextLabel", {
			Name = "Description",
			Position = UDim2.fromOffset(12, 24),
			Size = UDim2.new(1, -(24 + rightInset), 0, 14),
			BackgroundTransparency = 1,
			Font = Theme.Font,
			Text = description,
			TextColor3 = Theme.SubText,
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
	end
	return title, desc
end

local function hover(row, target)
	target = target or row
	target.MouseEnter:Connect(function()
		tween(row, EASE_FAST, { BackgroundColor3 = Theme.SurfaceHover })
	end)
	target.MouseLeave:Connect(function()
		tween(row, EASE_FAST, { BackgroundColor3 = Theme.Surface })
	end)
end

function Tab:CreateSection(name)
	local holder = create("Frame", {
		Name = "Section",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = self:_next(),
		Parent = self.Page,
	})
	local barMark = create("Frame", {
		Size = UDim2.fromOffset(3, 12),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		Parent = holder,
	})
	corner(barMark, UDim.new(1, 0))
	local label = create("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -10, 1, 0),
		BackgroundTransparency = 1,
		Font = Theme.FontBold,
		Text = string.upper(name or "section"),
		TextColor3 = Theme.SubText,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = holder,
	})
	local object = { Instance = holder }
	function object:Set(text)
		label.Text = string.upper(text)
	end
	return object
end

function Tab:CreateLabel(config)
	if type(config) == "string" then
		config = { Text = config }
	end
	config = config or {}
	local slot = makeSlot(self)
	local row = create("Frame", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Surface,
		BackgroundTransparency = Theme.Glass,
		BorderSizePixel = 0,
		Parent = slot,
	})
	enter(slot, row, self._order)
	corner(row, Theme.SmallRadius)
	stroke(row)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = row,
	})
	local label = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = Theme.Font,
		Text = config.Text or "",
		TextColor3 = Theme.SubText,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local object = { Instance = row }
	function object:Set(text)
		label.Text = text
	end
	return object
end

-- SUCH VIBECODING FAGTARDS WILL NOT COMPETE AGAINST KING NYLE RAHHHHHHHH
