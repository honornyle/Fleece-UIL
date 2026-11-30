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

function win:Destroy() -- issok i can jerk off to another beautiful code tomorrow 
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

function win:_dots()
	if not self._swatches then
		return
	end
	for i, s in ipairs(self._swatches) do
		tw(s.dot, e_fast, { BackgroundTransparency = i == self.ThemeIndex and 0.35 or 1 })
	end
end

function win:SetAccent(color, label)
	local th = self.Theme
	local old = th.Accent
	th.Accent = color
	th.AccentDim = color:Lerp(Color3.new(0, 0, 0), 0.65)
	self:_paint()
	if self._gradval then
		self._gradval:Destroy()
	end
	local val = mk("Color3Value", { Value = old })
	self._gradval = val
	val.Changed:Connect(function(c)
		self.Gradient.Color = gradientfor(c)
	end)
	local t = tw(val, e_open, { Value = color })
	t.Completed:Connect(function()
		if self._gradval == val then
			self._gradval = nil
		end
		val:Destroy()
	end)
	fire(self.OnThemeChanged, label, color)
end

function win:GetAccent()
	return self.Theme.Accent
end

function win:SetTheme(which)
	local idx
	for i, t in ipairs(self.Themes) do
		if i == which or t.Name == which then
			idx = i
		end
	end
	if not idx then
		return
	end
	self.ThemeIndex = idx
	self:SetAccent(self.Themes[idx].Color, self.Themes[idx].Name)
	self:_dots()
end

function win:_resize()
	local goal = self.Maximized and UDim2.new(1, -40, 1, -40) or self._size
	if self.Minimized and not self.Maximized then
		goal = UDim2.new(goal.X.Scale, goal.X.Offset, 0, 40)
	end
	tw(self.Main, e_med, { Size = goal })
end

function win:_body(v)
	self.Sidebar.Visible = v
	self.SidebarBottom.Visible = v
	self.Content.Visible = v
end

function win:SetMaximized(state)
	if self.Maximized == state then
		return
	end
	self.Maximized = state
	if state then
		self.Minimized = false
		self:_body(true)
		self._restorepos = self.Main.Position
		tw(self.Main, e_med, { Position = UDim2.fromScale(0.5, 0.5) })
	else
		tw(self.Main, e_med, { Position = self._restorepos })
	end
	self:_resize()
end

function win:SetMinimized(state)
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
				self:_body(false)
			end
		end)
	else
		self:_body(true)
	end
	self:_resize()
end

function win:Notify(config)
	config = config or {}
	local th = self.Theme
	local dur = config.Duration or 4
	local title = config.Title or "Notice"
	local body = config.Content or ""
	local bh = 0
	if body ~= "" then
		bh = txs:GetTextSize(body, 12, th.Font, Vector2.new(232, 1000)).Y
	end
	local height = 14 + 16 + (body ~= "" and (4 + bh) or 0) + 16

	self._notifycount = self._notifycount + 1

	local alive = {}
	for _, c in ipairs(self._notifybox:GetChildren()) do
		if c:IsA("Frame") then
			table.insert(alive, c)
		end
	end
	table.sort(alive, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	while #alive >= 4 do
		table.remove(alive, 1):Destroy()
	end

	local holder = mk("Frame", {
		Name = "NotificationHolder",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = self._notifycount,
		Parent = self._notifybox,
	})

	local card = mk("CanvasGroup", {
		Name = "Notification",
		Size = UDim2.new(1, 0, 0, height),
		Position = UDim2.new(0, 300, 0, 0),
		BackgroundColor3 = th.Panel,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Parent = holder,
	})
	rnd(card, th.SmallRadius)
	line(card)

	mk("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 16),
		BackgroundTransparency = 1,
		Font = th.FontBold,
		Text = title,
		TextColor3 = th.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	if body ~= "" then
		mk("TextLabel", {
			Name = "Content",
			Position = UDim2.fromOffset(14, 30),
			Size = UDim2.new(1, -28, 0, bh),
			BackgroundTransparency = 1,
			Font = th.Font,
			Text = body,
			TextColor3 = th.SubText,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = card,
		})
	end

	local bar = mk("Frame", {
		Name = "Progress",
		Position = UDim2.new(0, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = th.Accent,
		BorderSizePixel = 0,
		Parent = card,
	})
	local watcher = function()
		tw(bar, e_fast, { BackgroundColor3 = th.Accent })
	end
	self:_watch(watcher)

	tw(holder, e_med, { Size = UDim2.new(1, 0, 0, height) })
	tw(card, e_med, { Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0 })
	tw(bar, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })

	task.spawn(function()
		task.wait(dur)
		self:_unwatch(watcher)
		if self.Destroyed then
			return
		end
		tw(card, e_med, { Position = UDim2.new(0, 300, 0, 0), GroupTransparency = 1 })
		task.wait(0.25)
		tw(holder, e_med, { Size = UDim2.new(1, 0, 0, 0) })
		task.wait(0.3)
		holder:Destroy()
	end)
end

function win:CreateTab(config)
	config = config or {}
	local w = self
	local th = self.Theme
	local name = config.Name or "Tab"

	local tab = setmetatable({}, pane)
	tab.Window = w
	tab.Name = name
	tab.Hovered = false
	tab._order = 0

	local slot = mk("Frame", {
		Name = name,
		Size = UDim2.fromOffset(38, 36),
		BackgroundTransparency = 1,
		LayoutOrder = #w.Tabs + 1,
		Parent = config.Bottom and w.SidebarBottom or w.Sidebar,
	})
	local pop = mk("UIScale", { Scale = 0, Parent = slot })
	task.delay(0.12 + #w.Tabs * 0.06, function()
		tw(pop, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	end)

	local button = mk("TextButton", {
		Name = "Button",
		Size = UDim2.fromOffset(38, 36),
		BackgroundColor3 = th.Accent,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = slot,
	})
	rnd(button, th.SmallRadius)

	local img = pickicon(config.Icon)
	local icon, iconprop
	if img then
		icon = mk("ImageLabel", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			Image = img,
			ImageColor3 = config.Tint == false and Color3.new(1, 1, 1) or th.SubText,
			Parent = button,
		})
		iconprop = config.Tint ~= false and "ImageColor3" or nil
	else
		icon = mk("TextLabel", {
			Name = "Icon",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = th.FontBold,
			Text = string.upper(string.sub(name, 1, 1)),
			TextColor3 = th.SubText,
			TextSize = 15,
			Parent = button,
		})
		iconprop = "TextColor3"
	end

	local holder = mk("Frame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = w.Content,
	})
	local page = mk("ScrollingFrame", {
		Name = "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = th.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = holder,
	})
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		Parent = page,
	})
	mk("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = page,
	})
	mk("TextLabel", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Font = th.FontBold,
		Text = config.Header or name,
		TextColor3 = th.Text,
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 0,
		Parent = page,
	})

	tab.Button = button
	tab.Icon = icon
	tab.Page = page
	tab.Scroller = page
	tab.Holder = holder

	local function restyle()
		local on = w.ActiveTab == tab
		tw(button, e_fast, {
			BackgroundColor3 = th.Accent,
			BackgroundTransparency = on and 0.8 or (tab.Hovered and 0.92 or 1),
		})
		if iconprop then
			tw(icon, e_fast, { [iconprop] = on and th.Accent or (tab.Hovered and th.Text or th.SubText) })
		end
		page.ScrollBarImageColor3 = th.Accent
	end
	tab._restyle = restyle
	w:_watch(restyle)

	button.MouseEnter:Connect(function()
		tab.Hovered = true
		w:_showtip(button, name)
		restyle()
	end)
	button.MouseLeave:Connect(function()
		tab.Hovered = false
		w:_hidetip()
		restyle()
	end)
	button.MouseButton1Click:Connect(function()
		w:SelectTab(tab)
		w:_showtip(button, name)
		if not uis.MouseEnabled then
			local token = w._tiptoken
			task.delay(1.2, function()
				if w._tiptoken == token then
					w:_hidetip()
				end
			end)
		end
	end)

	table.insert(w.Tabs, tab)
	if #w.Tabs == 1 then
		w:SelectTab(tab)
	end

	return tab
end

function pane:Select()
	self.Window:SelectTab(self)
end

function pane:CreateSection(name)
	local w = self.Window
	local th = w.Theme
	local slot = newslot(self)
	local holder = mk("Frame", {
		Name = "Section",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = slot,
	})
	local mark = mk("Frame", {
		Size = UDim2.fromOffset(3, 12),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = th.Accent,
		BorderSizePixel = 0,
		Parent = holder,
	})
	rnd(mark, UDim.new(1, 0))
	local label = mk("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -10, 1, 0),
		BackgroundTransparency = 1,
		Font = th.FontBold,
		Text = string.upper(name or "Section"),
		TextColor3 = th.SubText,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = holder,
	})
	local obj = finish(self, slot, holder, function()
		tw(mark, e_fast, { BackgroundColor3 = th.Accent })
	end)
	function obj:Set(text)
		label.Text = string.upper(text)
	end
	return obj
end

function pane:CreateLabel(config)
	if type(config) == "string" then
		config = { Text = config }
	end
	config = config or {}
	local th = self.Window.Theme
	local slot = newslot(self)
	local row = mk("Frame", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = th.Surface,
		BackgroundTransparency = th.Glass,
		BorderSizePixel = 0,
		Parent = slot,
	})
	enter(slot, row, self._order)
	rnd(row, th.SmallRadius)
	line(row)
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		Parent = row,
	})
	local label = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = th.Font,
		Text = config.Text or "",
		TextColor3 = th.SubText,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local obj = finish(self, slot, row)
	function obj:Set(text)
		label.Text = text
	end
	return obj
end

function pane:CreateButton(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local has = config.Description ~= nil and config.Description ~= ""
	local row, slot = newrow(self, has and 46 or 38)

	local chiptext = config.ButtonText
	if chiptext == nil then
		chiptext = "Run"
	end
	if chiptext == false then
		chiptext = nil
	end
	local cw = chiptext and (txs:GetTextSize(chiptext, 12, th.FontBold, Vector2.new(200, 20)).X + 24) or 0
	local title = addlabels(th, row, config.Name or "Button", config.Description, cw > 0 and cw + 12 or 0)

	local chip
	if cw > 0 then
		chip = mk("TextLabel", {
			Name = "Chip",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(cw, 24),
			BackgroundColor3 = th.Accent,
			BorderSizePixel = 0,
			Font = th.FontBold,
			Text = chiptext,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 12,
			Parent = row,
		})
		rnd(chip, UDim.new(0, 6))
	end

	local bar = mk("Frame", {
		Size = UDim2.fromOffset(3, 16),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = th.Accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = row,
	})
	rnd(bar, UDim.new(1, 0))

	local hit = mk("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	hit.MouseEnter:Connect(function()
		tw(row, e_fast, { BackgroundColor3 = th.SurfaceHover })
		tw(bar, e_fast, { BackgroundTransparency = 0 })
	end)
	hit.MouseLeave:Connect(function()
		tw(row, e_fast, { BackgroundColor3 = th.Surface })
		tw(bar, e_fast, { BackgroundTransparency = 1 })
	end)
	hit.MouseButton1Click:Connect(function()
		flash(th, row)
		fire(config.Callback)
	end)

	local obj = finish(self, slot, row, function()
		tw(bar, e_fast, { BackgroundColor3 = th.Accent })
		if chip then
			tw(chip, e_fast, { BackgroundColor3 = th.Accent })
		end
	end)
	function obj:SetName(text)
		title.Text = text
	end
	return obj
end

function pane:CreateToggle(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local state = config.Default == true
	local has = config.Description ~= nil and config.Description ~= ""
	local row, slot = newrow(self, has and 46 or 38)
	local title = addlabels(th, row, config.Name or "Toggle", config.Description, 52)

	local onpos = UDim2.new(1, -15, 0.5, 0)
	local offpos = UDim2.new(0, 3, 0.5, 0)

	local pill = mk("Frame", {
		Size = UDim2.fromOffset(36, 18),
		Position = UDim2.new(1, -12, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = state and th.Accent or th.Stroke,
		BorderSizePixel = 0,
		Parent = row,
	})
	rnd(pill, UDim.new(1, 0))

	local knob = mk("Frame", {
		Size = UDim2.fromOffset(12, 12),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = state and onpos or offpos,
		BackgroundColor3 = th.Text,
		BorderSizePixel = 0,
		Parent = pill,
	})
	rnd(knob, UDim.new(1, 0))

	local hit = mk("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	hoverfx(th, row, hit)

	local obj = finish(self, slot, row, function()
		tw(pill, e_med, { BackgroundColor3 = state and th.Accent or th.Stroke })
	end)

	local function apply(v, silent)
		state = v
		tw(pill, e_fast, { BackgroundColor3 = state and th.Accent or th.Stroke })
		tw(knob, e_med, { Position = state and onpos or offpos })
		if not silent then
			fire(config.Callback, state)
		end
	end

	function obj:Set(v, silent)
		apply(v == true, silent)
	end
	function obj:Get()
		return state
	end
	function obj:SetName(text)
		title.Text = text
	end

	hit.MouseButton1Click:Connect(function()
		flash(th, row)
		apply(not state)
	end)

	return obj
end

function pane:CreateSlider(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local scroller = self.Scroller
	local min = config.Min or 0
	local max = config.Max or 100
	local step = config.Increment or 1
	local suffix = config.Suffix or ""
	local value = math.clamp(config.Default or min, min, max)

	local decimals = 0
	local st = tostring(step)
	local dot = string.find(st, "%.")
	if dot then
		decimals = #st - dot
	end

	local function fmt(v)
		return string.format("%." .. decimals .. "f", v) .. suffix
	end

	local row, slot = newrow(self, 52)

	local title = mk("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -110, 0, 16),
		BackgroundTransparency = 1,
		Font = th.Font,
		Text = config.Name or "Slider",
		TextColor3 = th.Text,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})

	local vlabel = mk("TextLabel", {
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(90, 16),
		BackgroundTransparency = 1,
		Font = th.FontBold,
		Text = fmt(value),
		TextColor3 = th.SubText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})

	local track = mk("Frame", {
		Name = "Track",
		Position = UDim2.new(0, 12, 0, 34),
		Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = th.Stroke,
		BorderSizePixel = 0,
		Parent = row,
	})
	rnd(track, UDim.new(1, 0))

	local r0 = (max - min) == 0 and 0 or (value - min) / (max - min)

	local fill = mk("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(r0, 1),
		BackgroundColor3 = th.Accent,
		BorderSizePixel = 0,
		Parent = track,
	})
	rnd(fill, UDim.new(1, 0))

	local knob = mk("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(r0, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = th.Text,
		BorderSizePixel = 0,
		Parent = track,
	})
	rnd(knob, UDim.new(1, 0))

	local hit = mk("TextButton", {
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})

	local obj = finish(self, slot, row, function()
		tw(fill, e_fast, { BackgroundColor3 = th.Accent })
	end)

	local function render(v, smooth)
		local r = (max - min) == 0 and 0 or (v - min) / (max - min)
		vlabel.Text = fmt(v)
		if smooth then
			tw(fill, e_drag, { Size = UDim2.fromScale(r, 1) })
			tw(knob, e_drag, { Position = UDim2.fromScale(r, 0.5) })
		else
			fill.Size = UDim2.fromScale(r, 1)
			knob.Position = UDim2.fromScale(r, 0.5)
		end
	end

	local function setv(v, silent, smooth)
		v = math.floor((v - min) / step + 0.5) * step + min
		v = math.clamp(v, min, max)
		v = tonumber(string.format("%." .. decimals .. "f", v))
		if v == value then
			return
		end
		value = v
		render(value, smooth)
		if not silent then
			fire(config.Callback, value)
		end
	end

	function obj:Set(v, silent)
		setv(v, silent, true)
	end
	function obj:Get()
		return value
	end
	function obj:SetName(text)
		title.Text = text
	end

	local function fromInput(input)
		local r = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		setv(min + (max - min) * r, false, false)
	end

	hit.InputBegan:Connect(function(input)
		if ispress(input) then
			w._activedrag = fromInput
			if scroller then
				scroller.ScrollingEnabled = false
			end
			tw(knob, e_fast, { Size = UDim2.fromOffset(16, 16) })
			fromInput(input)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if w._activedrag == fromInput then
						w._activedrag = nil
					end
					if scroller then
						scroller.ScrollingEnabled = true
					end
					tw(knob, e_fast, { Size = UDim2.fromOffset(12, 12) })
				end
			end)
		end
	end)

	hoverfx(th, row, hit)

	return obj
end

function pane:CreateDropdown(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local opts = config.Options or {}
	local picked = config.Default
	local isopen = false
	local btns = {}

	local row, slot = newrow(self, 38)
	addlabels(th, row, config.Name or "Dropdown", nil, 150)

	local cur = mk("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -34, 0, 0),
		Size = UDim2.fromOffset(120, 38),
		BackgroundTransparency = 1,
		Font = th.Font,
		Text = picked ~= nil and tostring(picked) or "Select",
		TextColor3 = th.SubText,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})

	local sign = mk("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -20, 0, 19),
		Size = UDim2.fromOffset(16, 38),
		BackgroundTransparency = 1,
		Font = th.FontBold,
		Text = "+",
		TextColor3 = th.Accent,
		TextSize = 16,
		Parent = row,
	})

	local list = mk("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = th.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = row,
	})
	mk("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		Parent = list,
	})
	mk("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = list,
	})

	local head = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	hoverfx(th, row, head)

	local function lh()
		local n = math.min(#opts, 5)
		if n == 0 then
			return 0
		end
		return n * 26 + (n - 1) * 4
	end

	local function resize()
		local h = lh()
		tw(row, e_med, { Size = UDim2.new(1, 0, 0, isopen and (42 + h + 8) or 38) })
		tw(list, e_med, { Size = UDim2.new(1, 0, 0, isopen and h or 0) })
	end

	local function paint()
		tw(sign, e_fast, { TextColor3 = th.Accent })
		list.ScrollBarImageColor3 = th.Accent
		for opt, b in pairs(btns) do
			local on = opt == picked
			tw(b, e_fast, {
				BackgroundColor3 = th.Accent,
				BackgroundTransparency = on and 0.85 or 1,
				TextColor3 = on and th.Accent or th.SubText,
			})
		end
	end

	local function pick(opt, silent)
		picked = opt
		cur.Text = opt ~= nil and tostring(opt) or "Select"
		paint()
		if not silent then
			fire(config.Callback, opt)
		end
	end

	local function setopen(v)
		isopen = v
		sign.Text = v and "-" or "+"
		resize()
	end

	local function build()
		for _, b in pairs(btns) do
			b:Destroy()
		end
		btns = {}
		for i, opt in ipairs(opts) do
			local on = opt == picked
			local b = mk("TextButton", {
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundColor3 = th.Accent,
				BackgroundTransparency = on and 0.85 or 1,
				AutoButtonColor = false,
				Font = th.Font,
				Text = tostring(opt),
				TextColor3 = on and th.Accent or th.SubText,
				TextSize = 12,
				LayoutOrder = i,
				Parent = list,
			})
			rnd(b, UDim.new(0, 6))
			b.MouseEnter:Connect(function()
				if opt ~= picked then
					tw(b, e_fast, { BackgroundTransparency = 0.92, TextColor3 = th.Text })
				end
			end)
			b.MouseLeave:Connect(function()
				if opt ~= picked then
					tw(b, e_fast, { BackgroundTransparency = 1, TextColor3 = th.SubText })
				end
			end)
			b.MouseButton1Click:Connect(function()
				pick(opt)
				setopen(false)
			end)
			btns[opt] = b
		end
	end

	build()

	head.MouseButton1Click:Connect(function()
		setopen(not isopen)
	end)

	local obj = finish(self, slot, row, paint)

	function obj:Set(opt, silent)
		pick(opt, silent)
	end
	function obj:Get()
		return picked
	end
	function obj:Refresh(newopts)
		opts = newopts or {}
		build()
		if isopen then
			resize()
		end
	end

	return obj
end

function pane:CreateKeybind(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local key = config.Default
	local listening = false

	local row, slot = newrow(self, 38)
	addlabels(th, row, config.Name or "Keybind", nil, 90)

	local box = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(86, 24),
		BackgroundColor3 = th.Background,
		AutoButtonColor = false,
		Font = th.FontBold,
		Text = key and key.Name or "None",
		TextColor3 = th.Text,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	rnd(box, UDim.new(0, 6))
	local bstroke = line(box)

	hoverfx(th, row)

	local function restyle()
		tw(box, e_fast, { TextColor3 = listening and th.Accent or th.Text })
		tw(bstroke, e_fast, {
			Color = listening and th.Accent or Color3.new(1, 1, 1),
			Transparency = listening and 0 or 0.88,
		})
	end

	box.MouseButton1Click:Connect(function()
		listening = true
		box.Text = "..."
		restyle()
	end)

	w:_connect(uis.InputBegan, function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				if input.KeyCode == Enum.KeyCode.Escape then
					key = nil
				else
					key = input.KeyCode
				end
				box.Text = key and key.Name or "None"
				restyle()
				fire(config.OnChange, key)
			end
			return
		end
		if not processed and key and input.KeyCode == key then
			fire(config.Callback, key)
		end
	end)

	local obj = finish(self, slot, row, restyle)

	function obj:Set(newkey)
		key = newkey
		box.Text = key and key.Name or "None"
	end
	function obj:Get()
		return key
	end

	return obj
end

function pane:CreateInput(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local focused = false
	local row, slot = newrow(self, 38)
	addlabels(th, row, config.Name or "Input", nil, 150)

	local box = mk("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(130, 24),
		BackgroundColor3 = th.Background,
		ClearTextOnFocus = false,
		Font = th.Font,
		PlaceholderText = config.Placeholder or "Type here",
		PlaceholderColor3 = th.SubText,
		Text = config.Default or "",
		TextColor3 = th.Text,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	rnd(box, UDim.new(0, 6))
	local bstroke = line(box)
	mk("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		Parent = box,
	})

	local function restyle()
		tw(bstroke, e_fast, {
			Color = focused and th.Accent or Color3.new(1, 1, 1),
			Transparency = focused and 0 or 0.88,
		})
	end

	box.Focused:Connect(function()
		focused = true
		restyle()
	end)
	box.FocusLost:Connect(function(enter_)
		focused = false
		restyle()
		fire(config.Callback, box.Text, enter_)
	end)

	hoverfx(th, row)

	local obj = finish(self, slot, row, restyle)

	function obj:Set(text)
		box.Text = text
	end
	function obj:Get()
		return box.Text
	end

	return obj
end

function pane:CreateProfile(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local slot = newslot(self)
	local holder = mk("Frame", {
		Name = "Profile",
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		Parent = slot,
	})
	enter(slot, holder, self._order)

	local avatar = cardframe(th, holder, 64)
	avatar.Size = UDim2.fromOffset(64, 64)
	local face = mk("Frame", {
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		BackgroundColor3 = Color3.fromRGB(42, 42, 48),
		BorderSizePixel = 0,
		Parent = avatar,
	})
	rnd(face, UDim.new(0, 8))
	local pic = mk("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Parent = face,
	})
	rnd(pic, UDim.new(0, 8))

	local function setpic(v)
		local res = pickicon(v)
		if res then
			pic.Image = res
			pic.ImageColor3 = Color3.new(1, 1, 1)
			pic.Size = UDim2.fromScale(1, 1)
		else
			pic.Image = pickicon("user") or ""
			pic.ImageColor3 = th.SubText
			pic.Size = UDim2.fromOffset(30, 30)
		end
	end
	setpic(config.Image)

	local info = cardframe(th, holder, 64)
	info.Position = UDim2.fromOffset(72, 0)
	info.Size = UDim2.new(1, -72, 0, 64)
	local t1 = txt(th, info, config.Title or "", UDim2.fromOffset(14, 11), UDim2.new(1, -28, 0, 20), 16, true)
	local t2 = txt(th, info, config.Text or "", UDim2.fromOffset(14, 34), UDim2.new(1, -28, 0, 16), 12, false, th.SubText)

	local obj = finish(self, slot, holder, function()
		if pic.Image == (pickicon("user") or "") then
			tw(pic, e_fast, { ImageColor3 = th.SubText })
		end
	end)
	function obj:SetImage(v)
		setpic(v)
	end
	function obj:SetTitle(text)
		t1.Text = text
	end
	function obj:SetText(text)
		t2.Text = text
	end
	return obj
end

function pane:CreateCard(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local height = config.Height or 64
	local slot = newslot(self)
	local card = cardframe(th, slot, height)
	card.ClipsDescendants = false
	enter(slot, card, self._order)

	local glow, glowfixed
	if config.Glow then
		glowfixed = typeof(config.Glow) == "Color3"
		glow = mk("Frame", {
			Name = "Glow",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = glowfixed and config.Glow or th.Accent,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = card,
		})
		rnd(glow, UDim.new(0, 10))
		mk("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(0.7, 0.92),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = glow,
		})
	end

	local has = config.Text ~= nil and config.Text ~= ""
	local t1 = txt(th, card, config.Title or "", UDim2.fromOffset(14, has and 9 or 0), UDim2.new(1, -28, 0, has and 20 or height), 15, true)
	local t2 = txt(th, card, config.Text or "", UDim2.fromOffset(14, 30), UDim2.new(1, -28, 0, math.max(height - 34, 14)), 11, false, th.SubText)
	t2.TextWrapped = true
	t2.TextTruncate = Enum.TextTruncate.None
	t2.TextYAlignment = Enum.TextYAlignment.Top

	if config.Callback then
		local hit = mk("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			Parent = card,
		})
		hit.MouseEnter:Connect(function()
			tw(card, e_fast, { BackgroundTransparency = th.Glass - 0.08 })
		end)
		hit.MouseLeave:Connect(function()
			tw(card, e_fast, { BackgroundTransparency = th.Glass })
		end)
		hit.MouseButton1Click:Connect(function()
			fire(config.Callback)
		end)
	end

	local obj = finish(self, slot, card, function()
		if glow and not glowfixed then
			tw(glow, e_fast, { BackgroundColor3 = th.Accent })
		end
	end)
	function obj:SetTitle(text)
		t1.Text = text
	end
	function obj:SetText(text)
		t2.Text = text
	end
	return obj
end

function pane:CreateInfoGrid(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local items = config.Items or {}
	local cols = math.max(config.Columns or 2, 1)
	local rows = math.ceil(#items / cols)
	local gh = rows * 36 + math.max(rows - 1, 0) * 6
	local slot = newslot(self)
	local card = cardframe(th, slot, 50 + gh + 8)
	enter(slot, card, self._order)

	txt(th, card, config.Title or "", UDim2.fromOffset(12, 9), UDim2.new(1, -24, 0, 18), 14, true)
	txt(th, card, config.Text or "", UDim2.fromOffset(12, 28), UDim2.new(1, -24, 0, 14), 10, false, th.SubText)

	local grid = mk("Frame", {
		Position = UDim2.fromOffset(12, 50),
		Size = UDim2.new(1, -24, 0, gh),
		BackgroundTransparency = 1,
		Parent = card,
	})
	mk("UIGridLayout", {
		CellSize = UDim2.new(1 / cols, -(6 * (cols - 1)) / cols, 0, 36),
		CellPadding = UDim2.fromOffset(6, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})

	local cells = {}
	for i, item in ipairs(items) do
		local clickable = type(item.Callback) == "function"
		local cell = mk(clickable and "TextButton" or "Frame", {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.93,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = grid,
		})
		if clickable then
			cell.Text = ""
			cell.AutoButtonColor = false
		end
		rnd(cell, UDim.new(0, 6))
		local a = txt(th, cell, item.Name or "", UDim2.fromOffset(10, 5), UDim2.new(1, -20, 0, 14), 12, true)
		local b = txt(th, cell, item.Text or "", UDim2.fromOffset(10, 20), UDim2.new(1, -20, 0, 12), 10, false, th.SubText)
		if clickable then
			cell.MouseEnter:Connect(function()
				tw(cell, e_fast, { BackgroundTransparency = 0.86 })
			end)
			cell.MouseLeave:Connect(function()
				tw(cell, e_fast, { BackgroundTransparency = 0.93 })
			end)
			cell.MouseButton1Click:Connect(function()
				fire(item.Callback)
			end)
		end
		cells[item.Name or i] = { Instance = cell, Title = a, Label = b }
	end

	local obj = finish(self, slot, card)
	obj.Items = cells
	function obj:Set(name, text)
		local c = cells[name]
		if c then
			c.Label.Text = text
		end
	end
	return obj
end

function pane:CreateStats(config)
	config = config or {}
	local w = self.Window
	local th = w.Theme
	local items = config.Items or {}
	local n = config.Samples or 24
	local count = math.max(#items, 1)
	local slot = newslot(self)
	local card = cardframe(th, slot, 144)
	enter(slot, card, self._order)

	txt(th, card, config.Title or "", UDim2.fromOffset(12, 9), UDim2.new(1, -24, 0, 18), 14, true)
	txt(th, card, config.Text or "", UDim2.fromOffset(12, 28), UDim2.new(1, -24, 0, 14), 10, false, th.SubText)

	local grid = mk("Frame", {
		Position = UDim2.fromOffset(12, 50),
		Size = UDim2.new(1, -24, 0, 82),
		BackgroundTransparency = 1,
		Parent = card,
	})
	mk("UIGridLayout", {
		CellSize = UDim2.new(1 / count, -6 * (count - 1) / count, 0, 82),
		CellPadding = UDim2.fromOffset(6, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})

	local tiles = {}
	for i, item in ipairs(items) do
		local tile = mk("Frame", {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.93,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = grid,
		})
		rnd(tile, UDim.new(0, 6))
		txt(th, tile, item.Name or "", UDim2.fromOffset(10, 6), UDim2.new(1, -20, 0, 12), 10, false, th.SubText)
		local val = txt(th, tile, "--", UDim2.fromOffset(10, 18), UDim2.new(1, -20, 0, 20), 16, true)
		local lane = mk("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 10, 1, -8),
			Size = UDim2.new(1, -20, 0, 22),
			BackgroundTransparency = 1,
			Parent = tile,
		})
		mk("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 1),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = lane,
		})
		local t = { value = val, bars = {}, history = {}, floor = item.Floor or 100 }
		for j = 1, n do
			t.history[j] = 0
			t.bars[j] = mk("Frame", {
				Size = UDim2.new(1 / n, -1, 0, 2),
				BackgroundColor3 = th.Accent,
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				LayoutOrder = j,
				Parent = lane,
			})
		end
		tiles[item.Name or i] = t
	end

	local obj = finish(self, slot, card, function()
		for _, t in pairs(tiles) do
			for _, b in ipairs(t.bars) do
				tw(b, e_fast, { BackgroundColor3 = th.Accent })
			end
		end
	end)

	function obj:Push(name, value, shown)
		local t = tiles[name]
		if not t then
			return
		end
		t.value.Text = shown or tostring(value or "--")
		table.remove(t.history, 1)
		table.insert(t.history, value or 0)
		local peak = t.floor
		for _, v in ipairs(t.history) do
			if v > peak then
				peak = v
			end
		end
		for j, b in ipairs(t.bars) do
			b.Size = UDim2.new(1 / n, -1, 0, math.max(2, math.floor(t.history[j] / peak * 22)))
		end
	end

	return obj
end

function pane:CreateColumns(count)
	count = math.max(count or 2, 2)
	local slot = newslot(self)
	local holder = mk("Frame", {
		Name = "Columns",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = slot,
	})
	enter(slot, holder, self._order)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = holder,
	})
	local made = {}
	for i = 1, count do
		local f = mk("Frame", {
			Name = "Column",
			Size = UDim2.new(1 / count, -(6 * (count - 1)) / count, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Parent = holder,
		})
		mk("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = f,
		})
		made[i] = setmetatable({ Window = self.Window, Page = f, Scroller = self.Scroller, _order = 0 }, pane)
	end
	return table.unpack(made)
end

function lib:CreateWindow(config)
	config = config or {}
	local self = setmetatable({}, win)
	self.Tabs = {}
	self.ActiveTab = nil
	self.Connections = {}
	self.Visible = false
	self.Maximized = false
	self.Minimized = false
	self.Destroyed = false
	self.OnThemeChanged = config.OnThemeChanged
	self._tiptoken = 0
	self._watchers = {}
	self._notifycount = 0

	local th = {}
	for k, v in pairs(base) do
		th[k] = v
	end
	self.Theme = th

	local title = config.Title or "Fleece UIL"
	self.Title = title
	local iconid = config.Icon or "rbxassetid://82106984365746"
	local size = config.Size or UDim2.fromOffset(780, 330)
	self._size = size
	self.ToggleKey = config.ToggleKey
	if self.ToggleKey == nil then
		self.ToggleKey = Enum.KeyCode.RightShift
	end

	local themes = {}
	for i, t in ipairs(config.Themes or lib.Presets) do
		if i > 3 then
			break
		end
		themes[i] = { Name = t.Name or ("Theme " .. i), Color = t.Color }
	end
	if #themes == 0 then
		themes[1] = lib.Presets[2]
	end
	local start = 1
	local want = config.DefaultTheme or "Red"
	for i, t in ipairs(themes) do
		if i == want or t.Name == want then
			start = i
		end
	end
	self.Themes = themes
	self.ThemeIndex = start
	th.Accent = themes[start].Color
	th.AccentDim = th.Accent:Lerp(Color3.new(0, 0, 0), 0.65)

	local host = gethost(config.Layer)
	for _, c in ipairs({ plrs.LocalPlayer:WaitForChild("PlayerGui"), host }) do
		local old = c:FindFirstChild("FleeceUIL")
		if old then
			old:Destroy()
		end
	end

	local gui = mk("ScreenGui", {
		Name = "FleeceUIL",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
		Parent = host,
	})
	self.Gui = gui

	local main = mk("CanvasGroup", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Parent = gui,
	})
	rnd(main, th.Radius)
	line(main)
	local scale = mk("UIScale", { Scale = 0.88, Parent = main })
	self.Main = main
	self.Scale = scale

	local backdrop = mk("Frame", {
		Name = "Backdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = main,
	})
	self.Gradient = mk("UIGradient", {
		Color = gradientfor(th.Accent),
		Rotation = 45,
		Parent = backdrop,
	})

	local bar = mk("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = th.Surface,
		BackgroundTransparency = th.Glass,
		BorderSizePixel = 0,
		Parent = main,
	})
	mk("Frame", {
		Name = "Divider",
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = th.Stroke,
		BorderSizePixel = 0,
		Parent = bar,
	})
	mk("ImageLabel", {
		Name = "Icon",
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.new(0, 12, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Image = iconid,
		Parent = bar,
	})
	self._titlelabel = mk("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(44, 0),
		Size = UDim2.new(1, -230, 1, 0),
		BackgroundTransparency = 1,
		Font = th.FontBold,
		Text = title,
		TextColor3 = th.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = bar,
	})

	local controls = mk("Frame", {
		Name = "Controls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = bar,
	})
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = controls,
	})

	if #themes > 1 then
		local count = #themes
		local group = mk("Frame", {
			Name = "Themes",
			Size = UDim2.fromOffset(count * 12 + (count - 1) * 8 + 10, 26),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = controls,
		})
		self._swatches = {}
		for i, t in ipairs(themes) do
			local on = i == self.ThemeIndex
			local sw = mk("TextButton", {
				Name = t.Name,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, (i - 1) * 20 + 6, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = t.Color,
				AutoButtonColor = false,
				Text = "",
				Parent = group,
			})
			rnd(sw, UDim.new(1, 0))
			line(sw, t.Color:Lerp(Color3.new(0, 0, 0), 0.4), 1)
			local dot = mk("Frame", {
				Name = "Dot",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = on and 0.35 or 1,
				BorderSizePixel = 0,
				Parent = sw,
			})
			rnd(dot, UDim.new(1, 0))
			sw.MouseEnter:Connect(function()
				if self.ThemeIndex ~= i then
					tw(dot, e_fast, { BackgroundTransparency = 0.6 })
				end
			end)
			sw.MouseLeave:Connect(function()
				if self.ThemeIndex ~= i then
					tw(dot, e_fast, { BackgroundTransparency = 1 })
				end
			end)
			sw.MouseButton1Click:Connect(function()
				local p = tw(sw, e_fast, { Size = UDim2.fromOffset(9, 9) })
				p.Completed:Connect(function()
					tw(sw, e_med, { Size = UDim2.fromOffset(12, 12) })
				end)
				self:SetTheme(i)
			end)
			self._swatches[i] = { button = sw, dot = dot }
		end
	end

	local function ctl(order, kind)
		local b = mk("TextButton", {
			Name = kind,
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = order,
			Parent = controls,
		})
		rnd(b, th.SmallRadius)
		local parts = {}
		local function stick(w_, rot)
			local p = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(w_, 2),
				Rotation = rot,
				BackgroundColor3 = th.SubText,
				BorderSizePixel = 0,
				Parent = b,
			})
			rnd(p, UDim.new(1, 0))
			table.insert(parts, { p, "BackgroundColor3" })
		end
		if kind == "Minimize" then
			stick(10, 0)
		elseif kind == "Close" then
			stick(12, 45)
			stick(12, -45)
		else
			local sq = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(10, 10),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Parent = b,
			})
			rnd(sq, UDim.new(0, 2))
			table.insert(parts, { line(sq, th.SubText, 1.5), "Color" })
		end
		b.MouseEnter:Connect(function()
			tw(b, e_fast, {
				BackgroundColor3 = kind == "Close" and th.Accent or Color3.new(1, 1, 1),
				BackgroundTransparency = kind == "Close" and 0.65 or 0.88,
			})
			for _, g in ipairs(parts) do
				tw(g[1], e_fast, { [g[2]] = th.Text })
			end
		end)
		b.MouseLeave:Connect(function()
			tw(b, e_fast, { BackgroundTransparency = 1 })
			for _, g in ipairs(parts) do
				tw(g[1], e_fast, { [g[2]] = th.SubText })
			end
		end)
		return b
	end

	ctl(2, "Minimize").MouseButton1Click:Connect(function()
		self:SetMinimized(not self.Minimized)
	end)
	ctl(3, "Maximize").MouseButton1Click:Connect(function()
		self:SetMaximized(not self.Maximized)
	end)
	ctl(4, "Close").MouseButton1Click:Connect(function()
		self:Destroy()
	end)

	local sidebar = mk("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(0, 52, 1, -40),
		BackgroundColor3 = th.Surface,
		BackgroundTransparency = th.Glass,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = main,
	})
	mk("UIPadding", { PaddingTop = UDim.new(0, 12), Parent = sidebar })
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = sidebar,
	})
	mk("Frame", {
		Name = "Divider",
		Position = UDim2.new(0, 51, 0, 40),
		Size = UDim2.new(0, 1, 1, -40),
		BackgroundColor3 = th.Stroke,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = main,
	})
	self.Sidebar = sidebar

	self.SidebarBottom = mk("Frame", {
		Name = "SidebarBottom",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -12),
		Size = UDim2.new(0, 52, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = main,
	})
	mk("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.SidebarBottom,
	})

	self.Content = mk("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(52, 40),
		Size = UDim2.new(1, -52, 1, -40),
		BackgroundTransparency = 1,
		Parent = main,
	})

	local tip = mk("Frame", {
		Name = "Tooltip",
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = th.Panel,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 20,
		Parent = main,
	})
	rnd(tip, UDim.new(0, 6))
	local tipstroke = line(tip, Color3.fromRGB(70, 70, 78))
	tipstroke.Transparency = 1
	mk("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		Parent = tip,
	})
	local tiplabel = mk("TextLabel", {
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = th.FontBold,
		Text = "",
		TextColor3 = th.Text,
		TextSize = 12,
		TextTransparency = 1,
		ZIndex = 21,
		Parent = tip,
	})
	self._tip = tip
	self._tipstroke = tipstroke
	self._tiplabel = tiplabel

	self._notifybox = mk("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 260, 1, -32),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	mk("UIListLayout", {
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self._notifybox,
	})

	local dragging = false
	local dstart, spos

	bar.InputBegan:Connect(function(input)
		if ispress(input) then
			dragging = true
			dstart = input.Position
			spos = main.Position
			if self.Visible and not self.Maximized then
				tw(scale, e_fast, { Scale = 1.012 })
			end
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if self.Visible then
						tw(scale, e_fast, { Scale = 1 })
					end
				end
			end)
		end
	end)

	self:_connect(uis.InputChanged, function(input)
		if not ismove(input) then
			return
		end
		if dragging then
			local d = input.Position - dstart
			main.Position = UDim2.new(spos.X.Scale, spos.X.Offset + d.X, spos.Y.Scale, spos.Y.Offset + d.Y)
		end
		if self._activedrag then
			self._activedrag(input)
		end
	end)

	self:_connect(uis.InputBegan, function(input, processed)
		if not processed and self.ToggleKey and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end)

	self:SetVisible(true)

	return self
end

return lib

-- SUCH VIBECODING FAGTARDS WILL NOT COMPETE AGAINST KING NYLE RAHHHHHHHH
