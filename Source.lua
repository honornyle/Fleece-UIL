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

local function isMove(input)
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
	axe = 95479937653376,
	map = 108279805507438,
	["message-circle"] = 103253555420242,
}
-- oh god
