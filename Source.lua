local ts = game:GetService("TweenService")
local uis = game:GetService("UserInputService")
local txs = game:GetService("TextService")
local plrs = game:GetService("Players")

local lib = {}
lib.Name = "Fleece UIL Reworked"
lib.Version = "alpha"

local base = {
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

lib.Presets = {
	{ Name = "Yellow", Color = Color3.fromRGB(245, 197, 24) },
	{ Name = "Red", Color = Color3.fromRGB(255, 35, 35) },
	{ Name = "Blue", Color = Color3.fromRGB(47, 107, 255) },
}

local function gradientfor(c)
	local black = Color3.new(0, 0, 0)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c:Lerp(black, 0.38)),
		ColorSequenceKeypoint.new(0.14, c:Lerp(black, 0.68)),
		ColorSequenceKeypoint.new(0.34, c:Lerp(black, 0.86)),
		ColorSequenceKeypoint.new(0.6, c:Lerp(black, 0.95)),
		ColorSequenceKeypoint.new(1, black),
	})
end

local e_open = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local e_med = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local e_fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local e_drag = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function mk(class, props)
	local inst = Instance.new(class)
	local par = props.Parent
	for k, v in pairs(props) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	if par then
		inst.Parent = par
	end
	return inst
end

local function tw(inst, info, goal)
	local t = ts:Create(inst, info, goal)
	t:Play()
	return t
end

local function rnd(parent, r)
	return mk("UICorner", { CornerRadius = r or UDim.new(0, 8), Parent = parent })
end

local function line(parent, color, thick, trans)
	return mk("UIStroke", {
		Color = color or Color3.new(1, 1, 1),
		Thickness = thick or 1,
		Transparency = trans or (color and 0 or 0.88),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function fire(cb, ...)
	if type(cb) == "function" then
		task.spawn(cb, ...)
	end
end

local function ispress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function ismove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function gethost(layer)
	if layer == "Hidden" then
		local ok, res = pcall(function()
			return (gethui and gethui()) or game:GetService("CoreGui")
		end)
		if ok and res then
			return res
		end
	end
	return plrs.LocalPlayer:WaitForChild("PlayerGui")
end

lib.IconIds = {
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

lib.IconIds.home = lib.IconIds.house
lib.IconIds.settings = lib.IconIds.cog
lib.IconIds.user = lib.IconIds["circle-user"]
lib.IconIds.player = lib.IconIds["circle-user"]
lib.IconIds.combat = lib.IconIds.crosshair
lib.IconIds.visuals = lib.IconIds.eye

function lib:LoadIconPack()
	if lib.IconPack then
		return lib.IconPack
	end
	local ok, pack = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Nebula-Icon-Library/master/LucideIcons.luau"))()
	end)
	if ok and type(pack) == "table" then
		lib.IconPack = pack
	end
	return lib.IconPack
end

local function pickicon(ref)
	if type(ref) == "number" then
		return "rbxassetid://" .. ref
	end
	if type(ref) ~= "string" or ref == "" then
		return nil
	end
	if string.find(ref, "rbx", 1, true) or string.find(ref, "http", 1, true) then
		return ref
	end
	local key = string.lower(ref)
	local id = lib.IconIds[key] or (lib.IconPack and lib.IconPack[key])
	if id then
		return "rbxassetid://" .. id
	end
	if tonumber(ref) then
		return "rbxassetid://" .. ref
	end
	return nil
end

local win = {}
win.__index = win

local pane = {}
pane.__index = pane

local function newslot(p)
	p._order = p._order + 1
	return mk("Frame", {
		Name = "Slot",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = p._order,
		Parent = p.Page,
	})
end

local function enter(slot, inner, idx)
	inner.Position = UDim2.fromOffset(-24, 0)
	task.delay(math.min(idx, 8) * 0.035 + 0.05, function()
		if slot.Parent and inner.Parent then
			tw(inner, e_med, { Position = UDim2.fromOffset(0, 0) })
		end
	end)
end

local function newrow(p, height)
	local th = p.Window.Theme
	local slot = newslot(p)
	local row = mk("Frame", {
		Name = "Row",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = th.Surface,
		BackgroundTransparency = th.Glass,
		BorderSizePixel = 0,
		Parent = slot,
	})
	rnd(row, th.SmallRadius)
	line(row)
	enter(slot, row, p._order)
	return row, slot
end

local function finish(p, slot, row, refresh)
	local w = p.Window
	local obj = { Instance = row, Slot = slot }
	if refresh then
		w:_watch(refresh)
	end
	function obj:SetVisible(v)
		slot.Visible = v
	end
	function obj:Destroy()
		if refresh then
			w:_unwatch(refresh)
		end
		slot:Destroy()
	end
	return obj
end

local function addlabels(th, row, name, desc, inset)
	local has = desc ~= nil and desc ~= ""
	local title = mk("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(12, has and 7 or 0),
		Size = UDim2.new(1, -(24 + inset), 0, has and 16 or row.Size.Y.Offset),
		BackgroundTransparency = 1,
		Font = th.Font,
		Text = name,
		TextColor3 = th.Text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local sub
	if has then
		sub = mk("TextLabel", {
			Name = "Description",
			Position = UDim2.fromOffset(12, 24),
			Size = UDim2.new(1, -(24 + inset), 0, 14),
			BackgroundTransparency = 1,
			Font = th.Font,
			Text = desc,
			TextColor3 = th.SubText,
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
	end
	return title, sub
end

local function hoverfx(th, row, target)
	target = target or row
	target.MouseEnter:Connect(function()
		tw(row, e_fast, { BackgroundColor3 = th.SurfaceHover })
	end)
	target.MouseLeave:Connect(function()
		tw(row, e_fast, { BackgroundColor3 = th.Surface })
	end)
end

local function flash(th, row)
	local f = mk("Frame", {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = th.Accent,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		Parent = row,
	})
	rnd(f, th.SmallRadius)
	local t = tw(f, e_med, { BackgroundTransparency = 1 })
	t.Completed:Connect(function()
		f:Destroy()
	end)
end

local function txt(th, parent, text, pos, size, tsz, bold, color)
	return mk("TextLabel", {
		Position = pos,
		Size = size,
		BackgroundTransparency = 1,
		Font = bold and th.FontBold or th.Font,
		Text = text,
		TextColor3 = color or th.Text,
		TextSize = tsz,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

local function cardframe(th, parent, height)
	local c = mk("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = th.Surface,
		BackgroundTransparency = th.Glass,
		BorderSizePixel = 0,
		Parent = parent,
	})
	rnd(c, UDim.new(0, 10))
	line(c)
	return c
end

function win:_connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self.Connections, c)
	return c
end

function win:_watch(fn)
	table.insert(self._watchers, fn)
	return fn
end

function win:_unwatch(fn)
	local i = table.find(self._watchers, fn)
	if i then
		table.remove(self._watchers, i)
	end
end

function win:_paint()
	for _, fn in ipairs(self._watchers) do
		local ok, err = pcall(fn)
		if not ok then
			warn("[fleece uil] repaint failed: " .. tostring(err))
		end
	end
end

function win:_showtip(button, text)
	self._tiptoken = self._tiptoken + 1
	local tip = self._tip
	local sc = self.Scale.Scale
	local rel = (button.AbsolutePosition - self.Main.AbsolutePosition) / sc
	local x = rel.X + button.AbsoluteSize.X / sc + 8
	local y = rel.Y + (button.AbsoluteSize.Y / sc - 26) / 2
	self._tiplabel.Text = text
	if not tip.Visible then
		tip.Position = UDim2.fromOffset(x - 6, y)
		tip.Visible = true
	end
	tw(tip, e_fast, { Position = UDim2.fromOffset(x, y), BackgroundTransparency = 0 })
	tw(self._tipstroke, e_fast, { Transparency = 0 })
	tw(self._tiplabel, e_fast, { TextTransparency = 0 })
end

function win:_hidetip()
	local token = self._tiptoken
	local tip = self._tip
	tw(tip, e_fast, { BackgroundTransparency = 1 })
	tw(self._tipstroke, e_fast, { Transparency = 1 })
	tw(self._tiplabel, e_fast, { TextTransparency = 1 })
	task.delay(0.16, function()
		if self._tiptoken == token and tip.Parent then
			tip.Visible = false
		end
	end)
end

function win:SetVisible(state)
	self.Visible = state
	if state then
		self.Main.Visible = true
		tw(self.Main, e_open, { GroupTransparency = 0 })
		tw(self.Scale, e_open, { Scale = 1 })
	else
		self:_hidetip()
		tw(self.Main, e_fast, { GroupTransparency = 1 })
		tw(self.Scale, e_fast, { Scale = 0.92 })
		task.delay(0.16, function()
			if not self.Visible and not self.Destroyed then
				self.Main.Visible = false
			end
		end)
	end
end

function win:Toggle()
	self:SetVisible(not self.Visible)
end

function win:SetToggleKey(key)
	self.ToggleKey = key
end

function win:SetTitle(text)
	self.Title = text
	self._titlelabel.Text = text
end

function win:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	for _, c in ipairs(self.Connections) do
		c:Disconnect()
	end
	self._watchers = {}
	tw(self.Main, e_fast, { GroupTransparency = 1 })
	tw(self.Scale, e_fast, { Scale = 0.9 })
	task.delay(0.2, function()
		self.Gui:Destroy()
	end)
end

function win:SelectTab(tab)
	if type(tab) == "string" then
		for _, t in ipairs(self.Tabs) do
			if t.Name == tab then
				tab = t
				break
			end
		end
	end
	if type(tab) ~= "table" or self.ActiveTab == tab then
		return
	end
	local prev = self.ActiveTab
	self.ActiveTab = tab
	if prev then
		prev.Holder.Visible = false
		prev._restyle()
	end
	tab.Holder.Position = UDim2.fromOffset(0, 8)
	tab.Holder.Visible = true
	tw(tab.Holder, e_fast, { Position = UDim2.fromOffset(0, 0) })
	local n = 0
	for _, child in ipairs(tab.Page:GetChildren()) do
		if child.Name == "Slot" then
			n = n + 1
			local inner = child:FindFirstChildWhichIsA("GuiObject")
			if inner then
				enter(child, inner, n)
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
