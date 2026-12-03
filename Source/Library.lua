-- i dont wanna bother removing comments
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local rgb = Color3.fromRGB
local AY, AX, AXY = Enum.AutomaticSize.Y, Enum.AutomaticSize.X, Enum.AutomaticSize.XY
local LEFT, RIGHT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
local BY_ORDER = Enum.SortOrder.LayoutOrder
local FontFamily = "rbxasset://fonts/families/GothamSSm.json"

local Library = {
	Version = "1.0.0",
	Flags = {}, -- flag -> value (this is what gets saved in profiles)
	Options = {}, -- flag -> option object
	Windows = {},
	Icons = {}, -- Library.Icons.Combat = "rbxassetid://123" then Icon = "Combat"
	Radius = 6,

	-- Auto scale: scale = clamp((screenHeight / Reference) ^ Strength, Min, Max), then shrunk further if the
	-- sidebar wouldn't fit the screen. Strength 0.5 = follows the screen (small screen => smaller UI).
	-- Strength 0 = fixed size, negative = inverse. Enabled = false turns it off.
	AutoScale = { Enabled = true, Reference = 900, Strength = 0.5, Min = 0.6, Max = 1.25, Margin = 24 },

	-- Exunys Config-Library. Set Library.ConfigLibrary to a loaded copy to skip the download.
	ConfigLibrary = nil,
	ConfigLibraryURL = "https://raw.githubusercontent.com/Exunys/Config-Library/main/Main.lua",

	Anim = { Time = 0.18, Style = Enum.EasingStyle.Quint, Direction = Enum.EasingDirection.Out },

	-- UIShadow settings (set Enabled = false to turn off)
	Shadow = {
		Enabled = true,
		Color = rgb(0, 0, 0),
		Transparency = 0.55,
		BlurRadius = UDim.new(0, 16),
		Offset = UDim2.fromOffset(0, 4),
		Spread = UDim2.fromOffset(0, 0),
	},

	Theme = {
		Accent = rgb(26, 158, 118),
		Background = rgb(30, 30, 30),
		PanelHeader = rgb(30, 30, 30),
		Header = rgb(24, 24, 24),
		Hover = rgb(40, 40, 40),
		Elevated = rgb(26, 26, 26),
		Text = rgb(176, 176, 176),
		TextDim = rgb(104, 104, 104),
		TextActive = rgb(255, 255, 255),
		ToggleOff = rgb(52, 52, 52),
		Danger = rgb(210, 70, 70),
		OnAccent = rgb(255, 255, 255), -- text/icons drawn on top of the accent color (enabled module rows)
		Logo = rgb(255, 255, 255), -- tint for the window / arraylist logo
	},

	Fonts = {
		Regular = Font.new(FontFamily, Enum.FontWeight.Regular),
		Medium = Font.new(FontFamily, Enum.FontWeight.Medium),
		Bold = Font.new(FontFamily, Enum.FontWeight.Bold),
		Logo = Font.new(FontFamily, Enum.FontWeight.Heavy, Enum.FontStyle.Italic),
	},
}

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

-- Theme presets: Library:SetPreset("Rose") or Category:CreateThemeModule(). Palettes follow well-known published
-- ones (Rosé Pine, Catppuccin Mocha / Latte, Nord, Dracula, Gruvbox-style gold) adapted to this UI's theme colors.
-- Add your own: Library.Presets.MyTheme = { Accent = ..., Background = ..., ... } and append it to Library.PresetOrder.
local WHITE = rgb(255, 255, 255)
local function preset(t)
	t.PanelHeader = t.PanelHeader or t.Background
	t.Danger = t.Danger or rgb(210, 70, 70)
	t.OnAccent = t.OnAccent or WHITE
	return t
end

Library.PresetOrder = { "Dark", "Rose", "Gold", "Baby Blue", "White", "Lavender", "Nord", "Dracula", "Crimson", "Orange" }
Library.Presets = {
	Dark = preset({ -- the default look
		Accent = rgb(26, 158, 118), Background = rgb(30, 30, 30), Header = rgb(24, 24, 24), Hover = rgb(40, 40, 40),
		Elevated = rgb(26, 26, 26), Text = rgb(176, 176, 176), TextDim = rgb(104, 104, 104), TextActive = WHITE,
		ToggleOff = rgb(52, 52, 52), Logo = WHITE,
	}),
	Rose = preset({ -- Rosé Pine
		Accent = rgb(235, 111, 146), Background = rgb(31, 29, 46), Header = rgb(25, 23, 36), Hover = rgb(38, 35, 58),
		Elevated = rgb(27, 25, 40), Text = rgb(144, 140, 170), TextDim = rgb(110, 106, 134), TextActive = rgb(224, 222, 244),
		ToggleOff = rgb(64, 61, 82), Logo = rgb(224, 222, 244),
	}),
	Gold = preset({
		Accent = rgb(228, 170, 62), Background = rgb(32, 29, 24), Header = rgb(25, 23, 19), Hover = rgb(46, 42, 34),
		Elevated = rgb(27, 25, 20), Text = rgb(182, 171, 150), TextDim = rgb(112, 104, 90), TextActive = rgb(250, 241, 222),
		ToggleOff = rgb(60, 55, 45), OnAccent = rgb(32, 26, 12), Logo = rgb(250, 241, 222),
	}),
	["Baby Blue"] = preset({
		Accent = rgb(137, 207, 240), Background = rgb(24, 29, 40), Header = rgb(19, 23, 32), Hover = rgb(37, 44, 59),
		Elevated = rgb(21, 26, 36), Text = rgb(158, 172, 194), TextDim = rgb(95, 108, 130), TextActive = rgb(240, 247, 255),
		ToggleOff = rgb(46, 55, 72), OnAccent = rgb(12, 28, 44), Logo = rgb(240, 247, 255),
	}),
	White = preset({ -- light theme, Catppuccin Latte
		Accent = rgb(30, 102, 245), Background = rgb(239, 241, 245), Header = rgb(220, 224, 232), Hover = rgb(204, 208, 218),
		Elevated = rgb(230, 233, 239), Text = rgb(92, 95, 119), TextDim = rgb(140, 143, 161), TextActive = rgb(40, 42, 60),
		ToggleOff = rgb(188, 192, 204), Danger = rgb(210, 15, 57), Logo = rgb(40, 42, 60),
	}),
	Lavender = preset({ -- Catppuccin Mocha
		Accent = rgb(203, 166, 247), Background = rgb(30, 30, 46), Header = rgb(24, 24, 37), Hover = rgb(49, 50, 68),
		Elevated = rgb(26, 26, 40), Text = rgb(166, 173, 200), TextDim = rgb(108, 112, 134), TextActive = rgb(205, 214, 244),
		ToggleOff = rgb(69, 71, 90), OnAccent = rgb(24, 24, 37), Logo = rgb(205, 214, 244),
	}),
	Nord = preset({
		Accent = rgb(136, 192, 208), Background = rgb(46, 52, 64), Header = rgb(36, 41, 51), Hover = rgb(59, 66, 82),
		Elevated = rgb(41, 46, 57), Text = rgb(172, 181, 196), TextDim = rgb(97, 110, 136), TextActive = rgb(236, 239, 244),
		ToggleOff = rgb(67, 76, 94), OnAccent = rgb(36, 41, 51), Logo = rgb(236, 239, 244),
	}),
	Dracula = preset({
		Accent = rgb(189, 147, 249), Background = rgb(40, 42, 54), Header = rgb(33, 34, 44), Hover = rgb(54, 57, 73),
		Elevated = rgb(35, 36, 47), Text = rgb(180, 184, 205), TextDim = rgb(98, 114, 164), TextActive = rgb(248, 248, 242),
		ToggleOff = rgb(68, 71, 90), OnAccent = rgb(33, 34, 44), Danger = rgb(255, 85, 85), Logo = rgb(248, 248, 242),
	}),
	Crimson = preset({
		Accent = rgb(214, 56, 72), Background = rgb(30, 27, 28), Header = rgb(24, 21, 22), Hover = rgb(43, 38, 39),
		Elevated = rgb(26, 23, 24), Text = rgb(176, 170, 170), TextDim = rgb(108, 100, 102), TextActive = WHITE,
		ToggleOff = rgb(54, 48, 50), Logo = WHITE,
	}),
	Orange = preset({
		Accent = rgb(255, 128, 32), Background = rgb(30, 30, 30), Header = rgb(24, 24, 24), Hover = rgb(40, 40, 40),
		Elevated = rgb(26, 26, 26), Text = rgb(176, 176, 176), TextDim = rgb(104, 104, 104), TextActive = WHITE,
		ToggleOff = rgb(52, 52, 52), Logo = WHITE,
	}),
}

local function Merge(base, extra)
	local out = {}
	for k, v in pairs(base) do out[k] = v end
	if extra then for k, v in pairs(extra) do out[k] = v end end
	return out
end

local function Tween(inst, props, time, style, dir)
	local a = Library.Anim
	local tw = TweenService:Create(inst, TweenInfo.new(time or a.Time, style or a.Style, dir or a.Direction), props)
	tw:Play()
	return tw
end

local function Apply(inst, props, instant, time)
	if instant then
		for k, v in pairs(props) do inst[k] = v end
	else
		Tween(inst, props, time)
	end
end

local function Create(class, props, children)
	local inst = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else inst[k] = v end
	end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	inst.Parent = parent
	return inst
end

local function Frame(props, children)
	return Create("Frame", Merge({ BorderSizePixel = 0, BackgroundColor3 = Library.Theme.Background }, props), children)
end

local function Label(props, children)
	return Create("TextLabel", Merge({
		BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", TextSize = 14,
		FontFace = Library.Fonts.Medium, TextColor3 = Library.Theme.Text, TextXAlignment = LEFT,
	}, props), children)
end

local function Button(props, children)
	return Create("TextButton", Merge({
		BorderSizePixel = 0, AutoButtonColor = false, Text = "", BackgroundTransparency = 1,
		BackgroundColor3 = Library.Theme.Background, FontFace = Library.Fonts.Medium,
		TextColor3 = Library.Theme.Text, TextSize = 14,
	}, props), children)
end

local function Pad(parent, l, t, r, b)
	return Create("UIPadding", {
		Parent = parent, PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
		PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0),
	})
end

-- Corner(parent, radius, topLeft, topRight, bottomLeft, bottomRight)
-- Individual radii use the new UICorner TopLeftRadius / TopRightRadius / BottomLeftRadius / BottomRightRadius.
local function Corner(parent, radius, tl, tr, bl, br)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or Library.Radius)
	if tl or tr or bl or br then
		local ok = pcall(function()
			c.TopLeftRadius = UDim.new(0, tl or 0)
			c.TopRightRadius = UDim.new(0, tr or 0)
			c.BottomLeftRadius = UDim.new(0, bl or 0)
			c.BottomRightRadius = UDim.new(0, br or 0)
		end)
		if not ok then c.CornerRadius = UDim.new(0, math.max(tl or 0, tr or 0, bl or 0, br or 0)) end
	end
	c.Parent = parent
	return c
end

local function Shadow(parent)
	local s = Library.Shadow
	if not s.Enabled then return end
	pcall(function()
		local sh = Instance.new("UIShadow")
		sh.Color = s.Color
		sh.Transparency = s.Transparency
		sh.BlurRadius = s.BlurRadius
		sh.Offset = s.Offset
		sh.Spread = s.Spread
		sh.ShowBehindParent = true
		sh.Parent = parent
	end)
end

local function IsAsset(v)
	if type(v) == "number" then return true end
	return type(v) == "string" and (v:match("^rbxasset") ~= nil or v:match("^%d+$") ~= nil or v:match("^https?://") ~= nil)
end

local function ResolveIcon(icon)
	if not icon then return nil end
	if type(icon) == "string" and Library.Icons[icon] then icon = Library.Icons[icon] end
	if type(icon) == "number" or (type(icon) == "string" and icon:match("^%d+$")) then return "rbxassetid://" .. icon end
	return icon
end

local function NormalizeKey(v)
	if typeof(v) == "EnumItem" then return v end
	if type(v) == "string" and v ~= "None" then
		local ok, key = pcall(function() return Enum.KeyCode[v] end)
		if ok then return key end
	end
	return nil
end

local function GetGuiParent()
	if typeof(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then return res end
	end
	local ok = pcall(function()
		local t = Instance.new("Folder")
		t.Parent = CoreGui
		t:Destroy()
	end)
	if ok and CoreGui then return CoreGui end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- Calls cb(position, started) while the pointer is held down on `area`.
local function Drag(area, cb)
	area.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		cb(input.Position, true)
		local sf = area:FindFirstAncestorWhichIsA("ScrollingFrame")
		if sf then
			sf.ScrollingEnabled = false
			local c
			c = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then sf.ScrollingEnabled = true; c:Disconnect() end
			end)
		end
		local move = UserInputService.InputChanged:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
				cb(i.Position, false)
			end
		end)
		local ended
		ended = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				move:Disconnect()
				ended:Disconnect()
			end
		end)
	end)
end

local function MakeDraggable(handle, target, win, onStart)
	handle.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		if onStart then onStart() end
		local startPos, origin = input.Position, target.Position
		local move = UserInputService.InputChanged:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
				local d = (i.Position - startPos) / win.Scale
				target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
			end
		end)
		local ended
		ended = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				move:Disconnect()
				ended:Disconnect()
			end
		end)
	end)
end

-- Animated open/close for a clipped frame whose content height is known.
-- Note: UIListLayout.AbsoluteContentSize is in screen pixels (it includes every UIScale above it), but Size offsets
-- are in UI units, so heights must be divided by the total scale. ContentY() does that.
local function ScaleOf(inst)
	local s = 1
	while inst and inst ~= game do
		local u = inst:FindFirstChildOfClass("UIScale")
		if u then s *= u.Scale end
		inst = inst.Parent
	end
	return s
end

local function ContentY(layout)
	return layout.AbsoluteContentSize.Y / math.max(ScaleOf(layout.Parent), 0.01)
end
local function Expander(ext, getHeight, layout)
	local state = { Open = false }
	local function size() return UDim2.new(1, 0, 0, state.Open and getHeight() or 0) end
	function state.Set(open, instant)
		state.Open = open
		if instant then ext.Size = size() else Tween(ext, { Size = size() }, 0.24) end
	end
	if layout then
		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			if state.Open then ext.Size = size() end
		end)
	end
	return state
end

--------------------------------------------------------------------------------
-- Classes
--------------------------------------------------------------------------------

local Window, Panel, Category, Module, Container = {}, {}, {}, {}, {}
Window.__index, Panel.__index, Category.__index, Module.__index, Container.__index = Window, Panel, Category, Module, Container

local Elements = {}

local function Commit(opt, value, silent)
	opt.Value = value
	if opt.Flag then Library.Flags[opt.Flag] = value end
	if not silent and opt.Callback then task.spawn(opt.Callback, value) end
end

local function Register(opt, ctx, cfg)
	local flag = cfg.Flag or (ctx.Prefix and cfg.Name and (ctx.Prefix .. "." .. cfg.Name)) or nil
	opt.Flag = flag
	if flag then
		if Library.Options[flag] then warn("[VapeLib] duplicate flag: " .. flag) end
		Library.Options[flag] = opt
		Library.Flags[flag] = opt.Value
	end
end

local function ElementRow(win, parent, height)
	local row = Button({ Parent = parent, Size = UDim2.new(1, 0, 0, height or 34) })
	win:Themed(row, "BackgroundColor3", "Hover")
	row.MouseEnter:Connect(function() Tween(row, { BackgroundTransparency = 0.55 }, 0.12) end)
	row.MouseLeave:Connect(function() Tween(row, { BackgroundTransparency = 1 }, 0.12) end)
	return row
end

local function NameLabel(parent, text, size)
	return Label({
		Parent = parent, Text = text or "", Position = UDim2.fromOffset(16, 0),
		Size = size or UDim2.new(1, -90, 1, 0), TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
	})
end

------------------------------ Toggle ------------------------------------------

function Elements.Toggle(ctx, parent, cfg)
	local win, T = ctx.Window, Library.Theme
	local opt = { Type = "Toggle", Callback = cfg.Callback, Value = cfg.Default == true }
	local row = ElementRow(win, parent, 34)
	local label = NameLabel(row, cfg.Name)
	local track = Frame({ Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(30, 16) })
	Corner(track, 8)
	local knob = Frame({ Parent = track, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = rgb(255, 255, 255) })
	Corner(knob, 6)

	local function render(instant)
		local on = opt.Value
		Apply(track, { BackgroundColor3 = on and T.Accent or T.ToggleOff }, instant)
		Apply(knob, { Position = UDim2.new(0, on and 16 or 2, 0.5, 0) }, instant)
		Apply(label, { TextColor3 = on and T.TextActive or T.Text }, instant)
	end

	function opt:Set(v, silent) Commit(self, v == true, silent); render(false) end
	function opt:Get() return self.Value end
	function opt:SetVisible(v) row.Visible = v end
	opt.Instance = row

	row.MouseButton1Click:Connect(function() opt:Set(not opt.Value) end)
	win:Bind(render)
	Register(opt, ctx, cfg)
	return opt
end

------------------------------ Slider ------------------------------------------

function Elements.Slider(ctx, parent, cfg)
	local win, T = ctx.Window, Library.Theme
	local min, max = cfg.Min or 0, cfg.Max or 100
	local decimals = cfg.Decimals or 0
	local suffix = cfg.Suffix or ""
	local isRange = cfg.Range == true or type(cfg.Default) == "table"
	local opt = { Type = "Slider", Range = isRange, Callback = cfg.Callback }

	local function snap(v)
		v = math.clamp(v, min, max)
		if cfg.Step and cfg.Step > 0 then v = min + math.floor((v - min) / cfg.Step + 0.5) * cfg.Step end
		local m = 10 ^ decimals
		return math.clamp(math.floor(v * m + 0.5) / m, min, max)
	end

	if isRange then
		local d = type(cfg.Default) == "table" and cfg.Default or {}
		local a, b = snap(d.Min or d[1] or min), snap(d.Max or d[2] or max)
		if a > b then a, b = b, a end
		opt.Value = { Min = a, Max = b }
	else
		opt.Value = snap(type(cfg.Default) == "number" and cfg.Default or min)
	end

	local row = Frame({ Parent = parent, Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 })
	local label = Label({ Parent = row, Position = UDim2.fromOffset(16, 4), Size = UDim2.new(0.5, -16, 0, 20), Text = cfg.Name, TextSize = 13 })
	local valueLabel = Label({ Parent = row, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 4), Size = UDim2.new(0.5, -16, 0, 20), TextXAlignment = RIGHT, TextSize = 13 })
	local bar = Frame({ Parent = row, Position = UDim2.new(0, 16, 0, 32), Size = UDim2.new(1, -32, 0, 4) })
	Corner(bar, 2)
	local fill = Frame({ Parent = bar })
	Corner(fill, 2)

	local function newKnob()
		local k = Frame({ Parent = bar, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(8, 14) })
		Corner(k, 3)
		return k
	end
	local knobA = isRange and newKnob() or nil
	local knobB = newKnob()

	local function alphaOf(v) if max == min then return 0 end return (v - min) / (max - min) end
	local function fmt(v) return string.format("%." .. decimals .. "f", v) .. suffix end

	local function render(instant, t)
		local a1, a2
		if isRange then a1, a2 = alphaOf(opt.Value.Min), alphaOf(opt.Value.Max) else a1, a2 = 0, alphaOf(opt.Value) end
		Apply(bar, { BackgroundColor3 = T.ToggleOff }, instant)
		Apply(fill, { Position = UDim2.fromScale(a1, 0), Size = UDim2.new(a2 - a1, 0, 1, 0), BackgroundColor3 = T.Accent }, instant, t)
		Apply(knobB, { Position = UDim2.new(a2, 0, 0.5, 0), BackgroundColor3 = T.Accent }, instant, t)
		if knobA then Apply(knobA, { Position = UDim2.new(a1, 0, 0.5, 0), BackgroundColor3 = T.Accent }, instant, t) end
		valueLabel.Text = isRange and (fmt(opt.Value.Min) .. "  \u{2194}  " .. fmt(opt.Value.Max)) or fmt(opt.Value)
		Apply(label, { TextColor3 = T.Text }, instant)
		Apply(valueLabel, { TextColor3 = T.TextActive }, instant)
	end

	function opt:Set(v, silent, fast)
		if isRange then
			local a, b = min, max
			if type(v) == "table" then a, b = v.Min or v[1] or min, v.Max or v[2] or max end
			a, b = snap(a), snap(b)
			if a > b then a, b = b, a end
			if a == self.Value.Min and b == self.Value.Max then return end
			Commit(self, { Min = a, Max = b }, true)
			if not silent and self.Callback then task.spawn(self.Callback, a, b) end
		else
			local n = snap(tonumber(v) or min)
			if n == self.Value then return end
			Commit(self, n, true)
			if not silent and self.Callback then task.spawn(self.Callback, n) end
		end
		render(false, fast and 0.07 or nil)
	end
	function opt:Get() return self.Value end
	function opt:SetVisible(v) row.Visible = v end
	opt.Instance = row

	local hit = Button({ Parent = row, Position = UDim2.new(0, 8, 0, 22), Size = UDim2.new(1, -16, 0, 24), ZIndex = 5 })
	local active = "Max"
	Drag(hit, function(pos, started)
		local alpha = math.clamp((pos.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = snap(min + alpha * (max - min))
		if isRange then
			if started then
				if v <= opt.Value.Min then active = "Min"
				elseif v >= opt.Value.Max then active = "Max"
				else active = (v - opt.Value.Min) <= (opt.Value.Max - v) and "Min" or "Max" end
			end
			local new = { Min = opt.Value.Min, Max = opt.Value.Max }
			if active == "Min" then new.Min = math.min(v, new.Max) else new.Max = math.max(v, new.Min) end
			opt:Set(new, false, true)
		else
			opt:Set(v, false, true)
		end
	end)

	win:Bind(render)
	Register(opt, ctx, cfg)
	return opt
end

------------------------------ Dropdown ----------------------------------------

function Elements.Dropdown(ctx, parent, cfg)
	local win, T = ctx.Window, Library.Theme
	local multi = cfg.Multi == true
	local options = cfg.Options or {}
	local opt = { Type = "Dropdown", Multi = multi, Callback = cfg.Callback }
	if multi then
		opt.Value = {}
		if type(cfg.Default) == "table" then for _, v in ipairs(cfg.Default) do table.insert(opt.Value, v) end end
	else
		opt.Value = cfg.Default or options[1] or "None"
	end

	local holder = Frame({ Parent = parent, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = holder, SortOrder = BY_ORDER })
	local head = ElementRow(win, holder, 34)
	head.LayoutOrder = 1
	local label = NameLabel(head, cfg.Name, UDim2.new(1, -140, 1, 0))
	local chev = Label({ Parent = head, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(14, 20), Text = "\u{203A}", TextSize = 18, TextXAlignment = CENTER })
	local valueLabel = Label({ Parent = head, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -32, 0.5, 0), Size = UDim2.fromOffset(100, 20), TextXAlignment = RIGHT, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
	local ext = Frame({ Parent = holder, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true })
	local layout = Create("UIListLayout", { Parent = ext, SortOrder = BY_ORDER })
	local exp = Expander(ext, function() return ContentY(layout) end, layout)

	local items = {}
	local function selected(name)
		if multi then return table.find(opt.Value, name) ~= nil end
		return opt.Value == name
	end

	local function render(instant)
		for name, it in pairs(items) do
			Apply(it.Label, { TextColor3 = selected(name) and T.Accent or T.Text }, instant)
			Apply(it.Button, { BackgroundColor3 = T.Hover }, true)
		end
		if multi then
			local names = {}
			for _, v in ipairs(opt.Value) do table.insert(names, tostring(v)) end
			valueLabel.Text = #names > 0 and table.concat(names, ", ") or "None"
		else
			valueLabel.Text = tostring(opt.Value)
		end
		Apply(valueLabel, { TextColor3 = T.Accent }, instant)
		Apply(label, { TextColor3 = T.Text }, instant)
		Apply(chev, { TextColor3 = T.TextDim }, instant)
	end

	local function setOpen(v)
		exp.Set(v)
		Tween(chev, { Rotation = v and 90 or 0 }, 0.2)
	end

	local function build()
		for _, it in pairs(items) do it.Button:Destroy() end
		items = {}
		for i, name in ipairs(options) do
			local b = Button({ Parent = ext, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 28) })
			local l = Label({ Parent = b, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -42, 1, 0), Text = tostring(name), TextSize = 13 })
			b.MouseEnter:Connect(function() Tween(b, { BackgroundTransparency = 0.55 }, 0.1) end)
			b.MouseLeave:Connect(function() Tween(b, { BackgroundTransparency = 1 }, 0.1) end)
			b.MouseButton1Click:Connect(function()
				if multi then
					local list = table.clone(opt.Value)
					local idx = table.find(list, name)
					if idx then table.remove(list, idx) else table.insert(list, name) end
					opt:Set(list)
				else
					opt:Set(name)
					setOpen(false)
				end
			end)
			items[name] = { Button = b, Label = l }
		end
		render(true)
	end

	function opt:Set(v, silent)
		if multi then
			local list = {}
			if type(v) == "table" then for _, x in ipairs(v) do table.insert(list, x) end end
			Commit(self, list, silent)
		else
			Commit(self, v, silent)
		end
		render(false)
	end
	function opt:Get() return self.Value end
	function opt:Refresh(newOptions)
		options = newOptions or {}
		if not multi and not table.find(options, opt.Value) then opt.Value = options[1] or "None"; if opt.Flag then Library.Flags[opt.Flag] = opt.Value end end
		build()
	end
	function opt:SetVisible(v) holder.Visible = v end
	opt.Instance = holder

	head.MouseButton1Click:Connect(function() setOpen(not exp.Open) end)
	win:Bind(render)
	build()
	Register(opt, ctx, cfg)
	return opt
end

------------------------------ TextBox -----------------------------------------

function Elements.TextBox(ctx, parent, cfg)
	local win, T = ctx.Window, Library.Theme
	local opt = { Type = "TextBox", Callback = cfg.Callback, Value = cfg.Default or "" }
	local width = cfg.BoxWidth or 100
	local row = ElementRow(win, parent, 34)
	local label = NameLabel(row, cfg.Name, UDim2.new(1, -width - 32, 1, 0))
	local box = Create("TextBox", {
		Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(width, 22),
		BorderSizePixel = 0, Text = opt.Value, PlaceholderText = cfg.Placeholder or "", ClearTextOnFocus = false,
		TextSize = 12, FontFace = Library.Fonts.Regular, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Corner(box, 4)
	Pad(box, 6, 0, 6, 0)

	local function render(instant)
		Apply(box, { BackgroundColor3 = T.ToggleOff, TextColor3 = T.TextActive, PlaceholderColor3 = T.TextDim }, instant)
		Apply(label, { TextColor3 = T.Text }, instant)
	end

	function opt:Set(v, silent)
		v = tostring(v or "")
		box.Text = v
		Commit(self, v, silent)
	end
	function opt:Get() return self.Value end
	function opt:SetVisible(v) row.Visible = v end
	opt.Instance = row

	box.FocusLost:Connect(function()
		if cfg.Numeric then
			local n = tonumber(box.Text)
			if n then opt:Set(n) else box.Text = opt.Value end
		else
			opt:Set(box.Text)
		end
	end)
	win:Bind(render)
	Register(opt, ctx, cfg)
	return opt
end

------------------------------ Keybind -----------------------------------------

function Elements.Keybind(ctx, parent, cfg)
	local win, T = ctx.Window, Library.Theme
	local opt = { Type = "Keybind", Callback = cfg.Callback, Changed = cfg.Changed, Value = NormalizeKey(cfg.Default) or "None" }
	local listening = false
	local row = ElementRow(win, parent, 34)
	local label = NameLabel(row, cfg.Name)
	local pill = Create("TextButton", {
		Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.new(0, 0, 0, 22),
		AutomaticSize = AX, BorderSizePixel = 0, AutoButtonColor = false, FontFace = Library.Fonts.Medium, TextSize = 12, Text = "None",
	})
	Corner(pill, 4)
	Pad(pill, 8, 0, 8, 0)

	local function keyText() return typeof(opt.Value) == "EnumItem" and opt.Value.Name or "None" end
	local function render(instant)
		pill.Text = listening and "..." or keyText()
		Apply(pill, { BackgroundColor3 = T.ToggleOff, TextColor3 = listening and T.Accent or T.TextActive }, instant)
		Apply(label, { TextColor3 = T.Text }, instant)
	end

	function opt:Set(v, silent)
		Commit(self, NormalizeKey(v) or "None", true)
		render(false)
		if not silent and self.Changed then task.spawn(self.Changed, self.Value) end
	end
	function opt:Get() return self.Value end
	function opt:SetVisible(v) row.Visible = v end
	opt.Instance = row

	pill.MouseButton1Click:Connect(function()
		listening = true
		render(false)
		win:Listen(function(key)
			listening = false
			if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then opt:Set(nil) else opt:Set(key) end
		end)
	end)

	table.insert(win.Keybinds, {
		Get = function() return typeof(opt.Value) == "EnumItem" and opt.Value or nil end,
		Down = function() if opt.Callback then task.spawn(opt.Callback, true) end end,
		Up = function() if opt.Callback then task.spawn(opt.Callback, false) end end,
	})

	win:Bind(render)
	Register(opt, ctx, cfg)
	return opt
end

------------------------------ ColorPicker -------------------------------------

function Elements.ColorPicker(ctx, parent, cfg)
	local win, T = ctx.Window, Library.Theme
	local opt = { Type = "ColorPicker", Callback = cfg.Callback, Value = cfg.Default or rgb(255, 255, 255) }
	local h, s, v = opt.Value:ToHSV()

	local holder = Frame({ Parent = parent, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = holder, SortOrder = BY_ORDER })
	local head = ElementRow(win, holder, 34)
	head.LayoutOrder = 1
	local label = NameLabel(head, cfg.Name)
	local swatch = Frame({ Parent = head, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(28, 14), BackgroundColor3 = opt.Value })
	Corner(swatch, 4)

	local ext = Frame({ Parent = holder, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true })
	local exp = Expander(ext, function() return 98 end)
	local inner = Frame({ Parent = ext, Size = UDim2.new(1, 0, 0, 98), BackgroundTransparency = 1 })

	local sv = Frame({ Parent = inner, Position = UDim2.fromOffset(16, 6), Size = UDim2.new(1, -62, 0, 82) })
	Corner(sv, 4)
	local white = Frame({ Parent = sv, Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 255, 255) })
	Corner(white, 4)
	Create("UIGradient", { Parent = white, Transparency = NumberSequence.new(0, 1) })
	local black = Frame({ Parent = sv, Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(0, 0, 0) })
	Corner(black, 4)
	Create("UIGradient", { Parent = black, Rotation = 90, Transparency = NumberSequence.new(1, 0) })
	local svCursor = Frame({ Parent = sv, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 })
	Corner(svCursor, 5)
	Create("UIStroke", { Parent = svCursor, Color = rgb(255, 255, 255), Thickness = 1.5 })

	local hue = Frame({ Parent = inner, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 6), Size = UDim2.fromOffset(18, 82), BackgroundColor3 = rgb(255, 255, 255) })
	Corner(hue, 4)
	Create("UIGradient", {
		Parent = hue, Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 0, 0)), ColorSequenceKeypoint.new(0.167, rgb(255, 255, 0)),
			ColorSequenceKeypoint.new(0.333, rgb(0, 255, 0)), ColorSequenceKeypoint.new(0.5, rgb(0, 255, 255)),
			ColorSequenceKeypoint.new(0.667, rgb(0, 0, 255)), ColorSequenceKeypoint.new(0.833, rgb(255, 0, 255)),
			ColorSequenceKeypoint.new(1, rgb(255, 0, 0)),
		}),
	})
	local hueCursor = Frame({ Parent = hue, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), BackgroundColor3 = rgb(255, 255, 255) })
	Corner(hueCursor, 2)

	local function render(instant)
		swatch.BackgroundColor3 = opt.Value
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.new(0.5, 0, h, 0)
		Apply(label, { TextColor3 = T.Text }, instant)
	end

	local function push(silent)
		Commit(opt, Color3.fromHSV(h, s, v), silent)
		render(true)
	end

	function opt:Set(c, silent)
		if typeof(c) ~= "Color3" then return end
		h, s, v = c:ToHSV()
		push(silent)
	end
	function opt:Get() return self.Value end
	function opt:SetVisible(x) holder.Visible = x end
	opt.Instance = holder

	local svHit = Button({ Parent = sv, Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	Drag(svHit, function(pos)
		s = math.clamp((pos.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
		v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
		push()
	end)
	local hueHit = Button({ Parent = hue, Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	Drag(hueHit, function(pos)
		h = math.clamp((pos.Y - hue.AbsolutePosition.Y) / math.max(hue.AbsoluteSize.Y, 1), 0, 1)
		push()
	end)

	head.MouseButton1Click:Connect(function() exp.Set(not exp.Open) end)
	win:Bind(render)
	Register(opt, ctx, cfg)
	return opt
end

------------------------------ Button / Label / Divider ------------------------

function Elements.Button(ctx, parent, cfg)
	local win, T = ctx.Window, Library.Theme
	local opt = { Type = "Button", Callback = cfg.Callback }
	local row = Frame({ Parent = parent, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 })
	local btn = Button({ Parent = row, Position = UDim2.fromOffset(16, 4), Size = UDim2.new(1, -32, 1, -8), BackgroundTransparency = 0, Text = cfg.Name or "Button", TextSize = 13 })
	Corner(btn, 4)
	local hover = false
	local function render(instant)
		Apply(btn, { BackgroundColor3 = hover and T.ToggleOff:Lerp(rgb(255, 255, 255), 0.06) or T.ToggleOff, TextColor3 = T.TextActive }, instant)
	end
	btn.MouseEnter:Connect(function() hover = true; render(false) end)
	btn.MouseLeave:Connect(function() hover = false; render(false) end)
	btn.MouseButton1Click:Connect(function()
		btn.BackgroundColor3 = T.Accent
		render(false)
		if opt.Callback then task.spawn(opt.Callback) end
	end)
	function opt:SetText(t) btn.Text = t end
	function opt:SetVisible(x) row.Visible = x end
	opt.Instance = row
	win:Bind(render)
	return opt
end

function Elements.Label(ctx, parent, cfg)
	local win = ctx.Window
	local opt = { Type = "Label" }
	local l = Label({ Parent = parent, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextSize = 12, Text = cfg.Text or cfg.Name or "" })
	Pad(l, 16, 6, 16, 6)
	win:Themed(l, "TextColor3", "TextDim")
	function opt:Set(t) l.Text = t end
	function opt:SetVisible(x) l.Visible = x end
	opt.Instance = l
	return opt
end

function Elements.Divider(ctx, parent, cfg)
	local win = ctx.Window
	local opt = { Type = "Divider" }
	local l = Label({ Parent = parent, Size = UDim2.new(1, 0, 0, 24), Text = string.upper(cfg.Name or cfg.Text or ""), TextSize = 10, FontFace = Library.Fonts.Bold })
	Pad(l, 16, 4, 16, 0)
	win:Themed(l, "TextColor3", "TextDim")
	function opt:SetVisible(x) l.Visible = x end
	opt.Instance = l
	return opt
end

-- Adds Create<Element> methods to a class (needs self._ctx, self._content)
local function AddElementMethods(class)
	for _, kind in ipairs({ "Toggle", "Slider", "Dropdown", "TextBox", "Keybind", "ColorPicker", "Button", "Label", "Divider" }) do
		class["Create" .. kind] = function(self, cfg)
			if type(cfg) == "string" then cfg = { Name = cfg } end
			local opt = Elements[kind](self._ctx, self._content, cfg or {})
			self._order = (self._order or 0) + 1
			if opt.Instance then opt.Instance.LayoutOrder = self._order end
			if self._added then self:_added(opt) end
			return opt
		end
	end
end
AddElementMethods(Module)
AddElementMethods(Container)

--------------------------------------------------------------------------------
-- Module
--------------------------------------------------------------------------------

function Module:SetEnabled(v, silent)
	if self.SettingsOnly then return end
	v = v == true
	if self.Enabled == v then return end
	self.Enabled, self.Value = v, v
	Library.Flags[self.Flag] = v
	self._render(false)
	if self.Window.ArrayList then self.Window.ArrayList:Update(self) end
	if self.Window.KeybindList then self.Window.KeybindList:Update(self) end
	if not silent and self.Callback then task.spawn(self.Callback, v) end
end
function Module:Set(v, silent) self:SetEnabled(v, silent) end
function Module:Toggle() self:SetEnabled(not self.Enabled) end
function Module:Get() return self.Enabled end

function Module:SetKeybind(key, silent)
	key = NormalizeKey(key)
	self.Bind = key
	local flag = self.Flag .. ".Keybind"
	Library.Flags[flag] = key or "None"
	if Library.Options[flag] then Library.Options[flag].Value = key or "None" end
	self._renderPill(false)
	if self.Window.KeybindList then self.Window.KeybindList:Update(self) end
end

function Module:SetExpanded(v) self._expander.Set(v) end
function Module:SetVisible(v) self.Holder.Visible = v end

function Module:_added()
	if self._hasOptions then return end
	self._hasOptions = true
	self._dots.Visible = true
	self._pill.Position = UDim2.new(1, -38, 0.5, 0)
end

function Category:CreateModule(cfg)
	if type(cfg) == "string" then cfg = { Name = cfg } end
	local win, T = self.Window, Library.Theme
	self._order += 1

	local module = setmetatable({
		Name = cfg.Name, Window = win, Category = self, Type = "Module", Value = false, Enabled = false,
		Callback = cfg.Callback, Mode = cfg.Mode or "Toggle", Flag = cfg.Flag or (self.Name .. "." .. cfg.Name), _order = 0,
	}, Module)
	module._ctx = { Window = win, Prefix = module.Flag }
	module.ArrayName = cfg.ArrayName or cfg.Name
	module.ArrayHidden = cfg.ArrayList == false
	module.KeybindHidden = cfg.KeybindList == false
	module.SettingsOnly = cfg.SettingsOnly == true -- row click opens the options instead of toggling (no keybind)

	local holder = Frame({ Parent = self.Panel.Body, LayoutOrder = self._order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = holder, SortOrder = BY_ORDER })
	module.Holder = holder

	local row = Button({ Parent = holder, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 0 })
	local nameLabel = Label({ Parent = row, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -100, 1, 0), Text = cfg.Name, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd })

	local dots = Button({ Parent = row, Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0), Size = UDim2.fromOffset(28, 40) })
	local dotFrames = {}
	for i = 1, 3 do
		local d = Frame({ Parent = dots, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, (i - 2) * 5), Size = UDim2.fromOffset(3, 3) })
		Corner(d, 2)
		dotFrames[i] = d
	end
	module._dots = dots

	local pill = Create("TextButton", {
		Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 0, 0, 18),
		AutomaticSize = AX, BorderSizePixel = 0, AutoButtonColor = false, FontFace = Library.Fonts.Medium, TextSize = 11, Text = "Bind",
	})
	Corner(pill, 4)
	Pad(pill, 6, 0, 6, 0)
	module._pill = pill
	if module.SettingsOnly then pill.Visible = false end

	local settings = Frame({ Parent = holder, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true })
	win:Themed(settings, "BackgroundColor3", "Elevated")
	local layout = Create("UIListLayout", { Parent = settings, SortOrder = BY_ORDER })
	Pad(settings, 0, 4, 0, 6)
	module._content = settings
	module._expander = Expander(settings, function() return ContentY(layout) + 10 end, layout)

	-- state / visuals
	local hovers, listening = { row = false, dots = false, pill = false }, false
	local function isHover() return hovers.row or hovers.dots or hovers.pill end

	local function renderPill(instant)
		local on = module.Enabled
		local show = isHover() or listening or module.Bind ~= nil
		pill.Text = listening and "..." or (module.Bind and module.Bind.Name or "Bind")
		Apply(pill, {
			BackgroundColor3 = on and T.Accent:Lerp(rgb(0, 0, 0), 0.3) or T.ToggleOff,
			BackgroundTransparency = show and 0 or 1,
			TextTransparency = show and 0 or 1,
			TextColor3 = (module.Bind or listening) and (on and T.OnAccent or T.TextActive) or T.TextDim,
		}, instant, 0.14)
	end
	module._renderPill = renderPill

	local function render(instant)
		local on, hov = module.Enabled, isHover()
		local bg = on and (hov and T.Accent:Lerp(rgb(255, 255, 255), 0.07) or T.Accent) or (hov and T.Hover or T.Background)
		Apply(row, { BackgroundColor3 = bg }, instant, 0.14)
		Apply(nameLabel, { TextColor3 = on and T.OnAccent or (hov and T.TextActive:Lerp(T.Text, 0.35) or T.Text) }, instant, 0.14)
		for _, d in ipairs(dotFrames) do
			Apply(d, { BackgroundColor3 = on and T.OnAccent or T.TextDim }, instant, 0.14)
		end
		renderPill(instant)
	end
	module._render = render

	local function hoverHook(inst, key)
		inst.MouseEnter:Connect(function() hovers[key] = true; render(false) end)
		inst.MouseLeave:Connect(function() hovers[key] = false; render(false) end)
	end
	hoverHook(row, "row"); hoverHook(dots, "dots"); hoverHook(pill, "pill")

	local function toggleSettings()
		if module._hasOptions then module._expander.Set(not module._expander.Open) end
	end
	row.MouseButton1Click:Connect(function()
		if module.SettingsOnly then toggleSettings() else module:Toggle() end
	end)
	row.MouseButton2Click:Connect(toggleSettings)
	dots.MouseButton1Click:Connect(toggleSettings)
	pill.MouseButton1Click:Connect(function()
		listening = true
		renderPill(false)
		win:Listen(function(key)
			listening = false
			if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then module:SetKeybind(nil) else module:SetKeybind(key) end
		end)
	end)

	-- keybind (Toggle or Hold)
	table.insert(win.Keybinds, {
		Get = function() return module.Bind end,
		Down = function() if module.Mode == "Hold" then module:SetEnabled(true) else module:Toggle() end end,
		Up = function() if module.Mode == "Hold" then module:SetEnabled(false) end end,
	})

	win:Bind(render)

	Library.Options[module.Flag] = module
	Library.Flags[module.Flag] = false
	Library.Options[module.Flag .. ".Keybind"] = { Type = "Keybind", Value = "None", Set = function(_, v, silent) module:SetKeybind(v, silent) end }
	Library.Flags[module.Flag .. ".Keybind"] = "None"
	if cfg.Keybind then module:SetKeybind(cfg.Keybind, true) end
	if cfg.Default then task.defer(function() module:SetEnabled(true) end) end

	table.insert(self.Modules, module)
	return module
end

--------------------------------------------------------------------------------
-- Panel (a draggable, collapsible floating list)
--------------------------------------------------------------------------------

function Panel.new(win, cfg)
	local T = Library.Theme
	local self = setmetatable({ Window = win, Name = cfg.Name, Open = false, Collapsed = false, UserMoved = false, _token = 0 }, Panel)

	local container = Frame({
		Parent = win.Root, Visible = false, Size = UDim2.fromOffset(cfg.Width or win.Config.PanelWidth, 0), AutomaticSize = AY,
	})
	win:Themed(container, "BackgroundColor3", "Background")
	Corner(container)
	Shadow(container)
	self.Pop = Create("UIScale", { Parent = container })
	Create("UIListLayout", { Parent = container, SortOrder = BY_ORDER })
	self.Container = container

	local header = Frame({ Parent = container, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 42) })
	win:Themed(header, "BackgroundColor3", "PanelHeader")
	Corner(header, nil, Library.Radius, Library.Radius, 0, 0)
	self.Header = header

	local x = 14
	if cfg.Icon then
		local icon = Create("ImageLabel", {
			Parent = header, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.fromOffset(18, 18), Image = cfg.Icon,
		})
		win:Themed(icon, "ImageColor3", "Text")
		x = 42
	end
	local title = Label({ Parent = header, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 44, 1, 0), Text = cfg.Name, TextSize = 14 })
	win:Themed(title, "TextColor3", "TextActive")

	local chev = Button({ Parent = header, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(30, 30), Text = "\u{203A}", TextSize = 22, Rotation = -90 })
	win:Themed(chev, "TextColor3", "TextDim")
	self.Chevron = chev

	-- Scrolls instead of growing once the content is taller than Window:PanelMaxHeight()
	local body = Create("ScrollingFrame", {
		Parent = container, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageTransparency = 0.2, ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ElasticBehavior = Enum.ElasticBehavior.Never,
		VerticalScrollBarInset = Enum.ScrollBarInset.None, TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png", BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
	})
	win:Themed(body, "ScrollBarImageColor3", "Accent")
	local layout = Create("UIListLayout", { Parent = body, SortOrder = BY_ORDER })
	Frame({ Parent = body, LayoutOrder = 1000000, Size = UDim2.new(1, 0, 0, 6), BackgroundTransparency = 1 })
	self.Body, self.Layout = body, layout

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if not self._animating then self:Resize() end
	end)

	chev.MouseButton1Click:Connect(function() self:SetCollapsed(not self.Collapsed) end)
	MakeDraggable(header, container, win, function()
		self.UserMoved = true
		self.Slot = nil
		container.ZIndex = win:NextZ()
	end)

	return self
end

function Panel:_TargetHeight()
	if self.Collapsed then return 0 end
	return math.min(ContentY(self.Layout), self.Window:PanelMaxHeight())
end

function Panel:Resize()
	self.Body.Size = UDim2.new(1, 0, 0, self:_TargetHeight())
end

function Panel:SetCollapsed(c)
	self.Collapsed = c
	self._animating = true
	self._token += 1
	local token = self._token
	local tw = Tween(self.Body, { Size = UDim2.new(1, 0, 0, self:_TargetHeight()) }, 0.26)
	Tween(self.Chevron, { Rotation = c and 90 or -90 }, 0.26)
	tw.Completed:Connect(function()
		if token == self._token then
			self._animating = false
			self:Resize()
		end
	end)
end

function Panel:SetOpen(open)
	if self.Open == open then return end
	self.Open = open
	if open then
		self.Container.Visible = true
		self.Container.ZIndex = self.Window:NextZ()
		self.Pop.Scale = 0.92
		Tween(self.Pop, { Scale = 1 }, 0.24)
	else
		self.Container.Visible = false
	end
end

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

local DEFAULTS = {
	Name = "Vape",
	Logo = { Text = "VAPE", Tag = "V4" },
	Position = UDim2.fromOffset(60, 70),
	SidebarWidth = 220,
	PanelWidth = 220,
	PanelGap = 14,
	PanelMaxItems = 8, -- panels scroll once they hold more than this many rows
	ToggleKey = Enum.KeyCode.RightShift,
	ExclusivePanels = false, -- false = multiple panels open at once, true = opening one closes the others
	Scale = 1, -- your own multiplier, on top of the auto scale
	AutoScale = true, -- set false for this window to ignore Library.AutoScale
	Blur = true, -- background blur while the UI is open (falls back to a dark overlay)
	DimTransparency = 0.55, -- transparency of the fallback overlay
	ArrayList = {}, -- see CreateArrayList; ArrayList = false disables it
	KeybindList = {}, -- see CreateKeybindList; KeybindList = false disables it
	Footer = true, -- true | false | { Left = "text", Right = "text" }
	DisplayOrder = 999999999, -- above everything, incl. the core blur
	Parent = nil,
}

function Window:Bind(fn) self.Binds[fn] = true; fn(true); return fn end
function Window:Unbind(fn) self.Binds[fn] = nil end
function Window:Refresh() for fn in pairs(self.Binds) do fn(false) end end
function Window:Themed(inst, prop, key)
	self:Bind(function(instant) Apply(inst, { [prop] = Library.Theme[key] }, instant) end)
end
function Window:NextZ() self._z += 1; return self._z end
function Window:_NextOrder() self._order += 1; return self._order end
function Window:Listen(cb) self._listen = cb end
function Window:_Connect(signal, fn) table.insert(self.Connections, signal:Connect(fn)) end

function Window:_BuildLogo(holder, logo, key)
	for _, c in ipairs(holder:GetChildren()) do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
	end
	self._logoBinds = self._logoBinds or {}
	if self._logoBinds[key] then self:Unbind(self._logoBinds[key]); self._logoBinds[key] = nil end
	if not logo then return end

	if typeof(logo) == "Instance" then logo.Parent = holder; return end
	if type(logo) == "string" or type(logo) == "number" then
		logo = IsAsset(logo) and { Image = logo } or { Text = logo }
	end

	local T = Library.Theme
	local tag, text, image
	if logo.Image then
		image = Create("ImageLabel", {
			Parent = holder, BackgroundTransparency = 1, Image = ResolveIcon(logo.Image), ScaleType = Enum.ScaleType.Fit,
			Size = logo.Size or UDim2.fromOffset(90, 26), ImageColor3 = logo.Color or T.Logo,
		})
	else
		text = Label({
			Parent = holder, Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AXY, Text = logo.Text or self.Config.Name,
			FontFace = logo.Font or Library.Fonts.Logo, TextSize = logo.TextSize or 22, TextColor3 = logo.Color or T.Logo,
		})
	end
	local stroke, tl
	if logo.Tag then
		tag = Frame({ Parent = holder, Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AXY, BackgroundTransparency = 1 })
		Corner(tag, 3)
		Pad(tag, 4, 1, 4, 1)
		stroke = Create("UIStroke", { Parent = tag, Thickness = 1, Color = T.Accent })
		tl = Label({ Parent = tag, Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AXY, Text = logo.Tag, TextSize = 10, FontFace = Library.Fonts.Bold, TextColor3 = T.Accent })
	end
	-- logo + tag follow the theme (set logo.Color / logo.TagColor / logo.AutoTint = false to opt out)
	self._logoBinds[key] = self:Bind(function(instant)
		local c = logo.Color or Library.Theme.Logo
		if text then Apply(text, { TextColor3 = c }, instant) end
		if image and logo.AutoTint ~= false then Apply(image, { ImageColor3 = c }, instant) end
		if stroke then
			Apply(stroke, { Color = logo.TagColor or Library.Theme.Accent }, instant)
			Apply(tl, { TextColor3 = logo.TagColor or Library.Theme.Accent }, instant)
		end
	end)
end

function Window:SetLogo(logo)
	self.LogoSpec = logo
	self:_BuildLogo(self.LogoHolder, logo, "header")
	local al = self.ArrayList
	if al and al.LogoHolder then
		local spec = al.Config.Logo
		if spec == true then spec = logo elseif spec == false then spec = nil end
		if typeof(spec) == "Instance" then spec = spec:Clone() end
		self:_BuildLogo(al.LogoHolder, spec, "array")
	end
end

function Window:SetFooter(left, right)
	self.FooterLeft.Text = left or ""
	self.FooterRight.Text = right or ""
end

function Window:SetAccent(color) Library:SetTheme({ Accent = color }) end
function Window:SetToggleKey(key) self.ToggleKey = key end

function Window:SetScale(s)
	self.BaseScale = s
	self:_UpdateScale()
end

-- Tallest a panel may get (in UI units) before it scrolls: PanelMaxItems rows, but never taller than the screen.
function Window:PanelMaxHeight()
	local a = Library.AutoScale
	local limit = (self.Config.PanelMaxItems or 8) * 40 + 6
	local screen = self.Gui.AbsoluteSize.Y / math.max(self.Scale, 0.01)
	return math.max(120, math.min(limit, screen - 42 - (a.Margin or 24) * 2))
end

function Window:_UpdateScale()
	local s = self.BaseScale or 1
	local a = Library.AutoScale
	local h = self.Gui.AbsoluteSize.Y
	if h < 2 then
		local cam = workspace.CurrentCamera
		h = cam and cam.ViewportSize.Y or a.Reference
	end
	if self.Config.AutoScale ~= false and a.Enabled then
		s *= math.clamp((h / a.Reference) ^ a.Strength, a.Min, a.Max)
		-- never let the sidebar be taller than the screen
		local fit = (h - (a.Margin or 24) * 2) / math.max(self._sidebarHeight or 400, 1)
		s = math.min(s, math.max(fit, 0.35))
	end
	self.Scale = s
	self.RootScale.Scale = s
	self.Root.Size = UDim2.fromScale(1 / s, 1 / s)
	if self.ArrayScale then self.ArrayScale.Scale = s end
	if self.KeybindScale then self.KeybindScale.Scale = s end
	for _, p in ipairs(self.Panels) do p:Resize() end
end

-- Mirrors: SetRobloxGuiFocused((visible or connection error) and Blur.Enabled)
-- Falls back to a black transparent overlay when the call isn't allowed (e.g. Studio).
function Window:UpdateBlur()
	local okErr, errType = pcall(function() return GuiService:GetErrorType() end)
	local errorState = okErr and errType ~= Enum.ConnectionError.OK
	local want = (self.Visible or errorState) and self.Blur.Enabled
	local ok = pcall(function() RunService:SetRobloxGuiFocused(want) end)
	local dim = self.Dim
	if (not ok) and self.Visible and self.Blur.Enabled then
		if not dim.Visible then
			dim.BackgroundTransparency = 1
			dim.Visible = true
			Tween(dim, { BackgroundTransparency = self.Config.DimTransparency }, 0.25)
		end
	else
		dim.Visible = false
	end
end

function Window:SetVisible(v)
	if self.Visible == v then return end
	self.Visible = v
	local pops = { self.Sidebar.Pop }
	for _, p in ipairs(self.Panels) do if p.Open then table.insert(pops, p.Pop) end end
	if v then
		self.Root.Visible = true
		for _, pop in ipairs(pops) do pop.Scale = 0.94; Tween(pop, { Scale = 1 }, 0.22) end
	else
		self.Root.Visible = false
	end
	self:UpdateBlur()
end
function Window:Toggle() self:SetVisible(not self.Visible) end

function Window:_PlacePanel(panel)
	if panel.UserMoved then return end
	local sb = self.Sidebar.Container
	local s = self.Scale
	local rootPos = self.Root.AbsolutePosition
	local slot = 0
	if not self.Config.ExclusivePanels then
		local used = {}
		for _, p in ipairs(self.Panels) do
			if p ~= panel and p.Open and p.Slot then used[p.Slot] = true end
		end
		while used[slot] do slot += 1 end
	end
	panel.Slot = slot
	local x = (sb.AbsolutePosition.X - rootPos.X) / s + self.Config.SidebarWidth + self.Config.PanelGap
		+ slot * (self.Config.PanelWidth + self.Config.PanelGap)
	local y = (sb.AbsolutePosition.Y - rootPos.Y) / s
	panel.Container.Position = UDim2.fromOffset(x, y)
end

function Window:SetPanelOpen(panel, open)
	if open and self.Config.ExclusivePanels then
		for _, p in ipairs(self.Panels) do
			if p ~= panel and p.Open then self:SetPanelOpen(p, false) end
		end
	end
	if open then self:_PlacePanel(panel) end
	panel:SetOpen(open)
	if panel.OnToggle then panel.OnToggle(open) end
end

function Window:_AddSidebarRow(cfg)
	local T = Library.Theme
	local row = {}
	self._sidebarHeight += 40
	self:_UpdateScale()
	local btn = Button({ Parent = self.SidebarList, LayoutOrder = self:_NextOrder(), Size = UDim2.new(1, 0, 0, 40) })
	local x = 16
	local icon
	if cfg.Icon then
		icon = Create("ImageLabel", {
			Parent = btn, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0),
			Size = UDim2.fromOffset(18, 18), Image = cfg.Icon,
		})
		x = 46
	end
	local name = Label({ Parent = btn, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 30, 1, 0), Text = cfg.Name, TextSize = 14 })
	local chev = Label({ Parent = btn, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(14, 20), Text = "\u{203A}", TextSize = 20, TextXAlignment = CENTER })

	local pill, pillLabel
	if cfg.Pill then
		pill = Frame({ Parent = btn, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -34, 0.5, 0), Size = UDim2.new(0, 0, 0, 22), AutomaticSize = AX })
		Corner(pill, 4)
		Pad(pill, 8, 0, 8, 0)
		pillLabel = Label({ Parent = pill, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, Text = cfg.Pill, TextSize = 12 })
	end

	local active, hover = false, false
	local function render(instant)
		local c = active and T.Accent or (hover and T.TextActive or T.Text)
		Apply(name, { TextColor3 = c }, instant, 0.14)
		if icon then Apply(icon, { ImageColor3 = c }, instant, 0.14) end
		Apply(chev, { TextColor3 = active and T.Accent or T.TextDim }, instant, 0.14)
		Apply(btn, { BackgroundColor3 = T.Hover, BackgroundTransparency = active and 0 or (hover and 0.5 or 1) }, instant, 0.14)
		if pill then
			Apply(pill, { BackgroundColor3 = T.ToggleOff }, instant)
			Apply(pillLabel, { TextColor3 = T.Text }, instant)
		end
	end
	btn.MouseEnter:Connect(function() hover = true; render(false) end)
	btn.MouseLeave:Connect(function() hover = false; render(false) end)
	btn.MouseButton1Click:Connect(function() if cfg.OnClick then cfg.OnClick() end end)
	self:Bind(render)

	row.Button = btn
	function row.SetActive(v) active = v; render(false) end
	function row.SetPill(t) if pillLabel then pillLabel.Text = t end end
	return row
end

function Window:AddDivider(text)
	self._sidebarHeight += 24
	self:_UpdateScale()
	local f = Frame({ Parent = self.SidebarList, LayoutOrder = self:_NextOrder(), Size = UDim2.new(1, 0, 0, 24) })
	self:Themed(f, "BackgroundColor3", "Header")
	local l = Label({ Parent = f, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), Text = string.upper(text or ""), TextSize = 10, FontFace = Library.Fonts.Bold })
	self:Themed(l, "TextColor3", "TextDim")
	return f
end

function Window:CreateCategory(cfg)
	if type(cfg) == "string" then cfg = { Name = cfg } end
	local cat = setmetatable({ Name = cfg.Name, Window = self, Modules = {}, _order = 0 }, Category)
	cat.Icon = ResolveIcon(cfg.Icon)
	cat.Panel = Panel.new(self, { Name = cfg.Name, Icon = cat.Icon, Width = cfg.Width })
	table.insert(self.Panels, cat.Panel)
	cat.Row = self:_AddSidebarRow({
		Name = cfg.Name, Icon = cat.Icon,
		OnClick = function() self:SetPanelOpen(cat.Panel, not cat.Panel.Open) end,
	})
	cat.Panel.OnToggle = function(open) cat.Row.SetActive(open) end
	return cat
end

--------------------------------------------------------------------------------
-- Profiles (uses Exunys Config-Library)
--------------------------------------------------------------------------------

function Library:GetConfigLibrary()
	if self.ConfigLibrary then return self.ConfigLibrary end
	local ok, res = pcall(function() return loadstring(game:HttpGet(self.ConfigLibraryURL))() end)
	if ok and type(res) == "table" then self.ConfigLibrary = res end
	return self.ConfigLibrary
end

function Library:Snapshot()
	local data = {}
	for k, v in pairs(self.Flags) do data[k] = v end
	return data
end

function Library:ApplyFlags(data)
	local rest, mods = {}, {}
	for flag, value in pairs(data) do
		local o = self.Options[flag]
		if o then table.insert(o.Type == "Module" and mods or rest, { o, value }) end
	end
	for _, list in ipairs({ rest, mods }) do
		for _, p in ipairs(list) do pcall(p[1].Set, p[1], p[2], false) end
	end
end

local function FsSupported()
	return typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfolder) == "function"
		and typeof(makefolder) == "function" and typeof(listfiles) == "function" and typeof(isfile) == "function"
		and typeof(delfile) == "function"
end

function Window:CreateProfiles(cfg)
	cfg = cfg or {}
	local win, T = self, Library.Theme
	local profiles = {
		Folder = cfg.Folder or (self.Config.Name .. "/Profiles"),
		Extension = cfg.Extension or ".json",
		Current = cfg.Default or "default",
		Window = self,
	}
	local notify = cfg.Notify ~= false
	local function say(text, color)
		if notify then Library:Notify({ Title = "Profiles", Text = text, Color = color }) end
	end

	local function ensureFolder()
		local path = ""
		for part in string.gmatch(profiles.Folder, "[^/\\]+") do
			path = path == "" and part or (path .. "/" .. part)
			if not isfolder(path) then makefolder(path) end
		end
	end
	local function pathOf(name) return profiles.Folder .. "/" .. name .. profiles.Extension end
	local function clean(name) return (tostring(name or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")) end

	local panel = Panel.new(self, { Name = cfg.Name or "Profiles", Icon = ResolveIcon(cfg.Icon), Width = cfg.Width })
	table.insert(self.Panels, panel)
	local listFrame = Frame({ Parent = panel.Body, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = listFrame, SortOrder = BY_ORDER })
	local controls = Frame({ Parent = panel.Body, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY })
	self:Themed(controls, "BackgroundColor3", "Elevated")
	Create("UIListLayout", { Parent = controls, SortOrder = BY_ORDER })
	Pad(controls, 0, 4, 0, 4)

	local sideRow = self:_AddSidebarRow({
		Name = cfg.Name or "Profiles", Icon = ResolveIcon(cfg.Icon), Pill = profiles.Current,
		OnClick = function() self:SetPanelOpen(panel, not panel.Open) end,
	})
	panel.OnToggle = function(open) sideRow.SetActive(open) end

	local rows = {}
	local refresh

	function profiles:List()
		local out = {}
		if not FsSupported() then return out end
		pcall(ensureFolder)
		local ok, files = pcall(listfiles, self.Folder)
		if ok then
			local pat = "([^/\\]+)" .. (self.Extension:gsub("%p", "%%%0")) .. "$"
			for _, f in ipairs(files) do
				local n = f:match(pat)
				if n then table.insert(out, n) end
			end
		end
		table.sort(out)
		return out
	end

	function profiles:SetCurrent(name)
		self.Current = name
		sideRow.SetPill(name)
		refresh()
	end

	function profiles:Save(name)
		name = clean(name)
		if name == "" then say("Enter a profile name", T.Danger); return false end
		local lib = Library:GetConfigLibrary()
		if not FsSupported() or not lib then say("Config library / file functions unavailable", T.Danger); return false end
		local ok, err = pcall(function()
			ensureFolder()
			lib:SaveConfig(pathOf(name), Library:Snapshot())
		end)
		if not ok then warn("[VapeLib] save failed: " .. tostring(err)); say("Failed to save '" .. name .. "'", T.Danger); return false end
		self:SetCurrent(name)
		say("Saved '" .. name .. "'")
		return true
	end

	function profiles:Load(name, quiet)
		local lib = Library:GetConfigLibrary()
		if not FsSupported() or not lib then say("Config library / file functions unavailable", T.Danger); return false end
		local ok, data = pcall(function() return lib:LoadConfig(pathOf(name)) end)
		if not ok or type(data) ~= "table" then
			if not quiet then say("Couldn't load '" .. name .. "'", T.Danger) end
			return false
		end
		Library:ApplyFlags(data)
		self:SetCurrent(name)
		if not quiet then say("Loaded '" .. name .. "'") end
		return true
	end

	function profiles:Delete(name)
		if not FsSupported() then return false end
		local ok = pcall(delfile, pathOf(name))
		if ok then say("Deleted '" .. name .. "'") end
		refresh()
		return ok
	end

	refresh = function()
		for _, r in pairs(rows) do r:Destroy() end
		rows = {}
		local list = profiles:List()
		if #list == 0 then
			local l = Label({ Parent = listFrame, Size = UDim2.new(1, 0, 0, 34), Text = "No profiles yet", TextSize = 12, TextColor3 = T.TextDim })
			Pad(l, 18, 0, 0, 0)
			table.insert(rows, l)
		end
		for i, name in ipairs(list) do
			local isCurrent = name == profiles.Current
			local b = Button({ Parent = listFrame, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.Hover })
			Label({ Parent = b, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -60, 1, 0), Text = name, TextSize = 14, TextColor3 = isCurrent and T.Accent or T.Text })
			local del = Button({ Parent = b, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(28, 28), Text = "\u{00D7}", TextSize = 18, TextColor3 = T.TextDim })
			b.MouseEnter:Connect(function() Tween(b, { BackgroundTransparency = 0.5 }, 0.1) end)
			b.MouseLeave:Connect(function() Tween(b, { BackgroundTransparency = 1 }, 0.1) end)
			del.MouseEnter:Connect(function() Tween(del, { TextColor3 = T.Danger }, 0.1) end)
			del.MouseLeave:Connect(function() Tween(del, { TextColor3 = T.TextDim }, 0.1) end)
			b.MouseButton1Click:Connect(function() profiles:Load(name) end)
			del.MouseButton1Click:Connect(function() profiles:Delete(name) end)
			table.insert(rows, b)
		end
	end

	local holder = setmetatable({ _ctx = { Window = self }, _content = controls, _order = 0 }, Container)
	local nameBox = holder:CreateTextBox({ Name = "Name", Placeholder = "new profile", BoxWidth = 110 })
	holder:CreateButton({ Name = "Create profile", Callback = function()
		if profiles:Save(nameBox.Value) then nameBox:Set("") end
	end })
	holder:CreateButton({ Name = "Save current", Callback = function() profiles:Save(profiles.Current) end })

	self:Bind(function(instant) if not instant then refresh() end end) -- recolor rows on theme changes
	self.Profiles = profiles
	task.defer(function()
		refresh()
		if cfg.AutoLoad ~= false and FsSupported() and table.find(profiles:List(), profiles.Current) then
			profiles:Load(profiles.Current, true)
		end
	end)
	return profiles
end

--------------------------------------------------------------------------------
-- Library level API
--------------------------------------------------------------------------------

function Library:SetPreset(name)
	local p = self.Presets[name]
	if not p then return false end
	local theme = {}
	for k, v in pairs(self.Presets.Dark) do theme[k] = v end
	for k, v in pairs(p) do theme[k] = v end
	self.CurrentPreset = name
	self:SetTheme(theme)
	local o = self.Options["Theme.Preset"] -- keep the dropdown in sync when called from code
	if o and o.Value ~= name then o:Set(name, true) end
	return true
end

-- A settings-only module with a preset dropdown that recolors the whole UI. Saved in profiles (flag Theme.Preset).
--   Category:CreateThemeModule({ Name = "Theme", Default = "Dark" })
function Category:CreateThemeModule(cfg)
	cfg = cfg or {}
	local module = self:CreateModule({ Name = cfg.Name or "Theme", SettingsOnly = true, ArrayList = false, KeybindList = false })
	module:CreateDropdown({
		Name = "Preset", Flag = "Theme.Preset", Options = Library.PresetOrder, Default = cfg.Default or "Dark",
		Callback = function(v) Library:SetPreset(v) end,
	})
	return module
end

function Library:SetTheme(tbl)
	for k, v in pairs(tbl) do self.Theme[k] = v end
	for _, w in ipairs(self.Windows) do w:Refresh() end
end

function Library:_NotifyHolder()
	if self._notifyHolder and self._notifyHolder.Parent then return self._notifyHolder end
	local gui = Create("ScreenGui", { Name = "VapeLibNotifications", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000000000 })
	pcall(function() gui.OnTopOfCoreBlur = true end)
	if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
	gui.Parent = GetGuiParent()
	local holder = Frame({ Parent = gui, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 260, 1, -32), BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = holder, SortOrder = BY_ORDER, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom })
	self._notifyHolder = holder
	return holder
end

-- Library:Notify({ Title = "..", Text = "..", Duration = 4, Color = Color3 })
function Library:Notify(cfg)
	if type(cfg) == "string" then cfg = { Text = cfg } end
	local T = self.Theme
	local holder = self:_NotifyHolder()
	local wrapper = Frame({ Parent = holder, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	local toast = Frame({ Parent = wrapper, Position = UDim2.new(1, 40, 0, 0), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundColor3 = T.Background })
	Corner(toast)
	Shadow(toast)
	local content = Frame({ Parent = toast, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = content, SortOrder = BY_ORDER, Padding = UDim.new(0, 2) })
	Pad(content, 16, 10, 12, 10)
	local bar = Frame({ Parent = toast, Size = UDim2.fromOffset(3, 30), BackgroundColor3 = cfg.Color or T.Accent })
	Corner(bar, nil, Library.Radius, 0, Library.Radius, 0)
	content:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() bar.Size = UDim2.fromOffset(3, content.AbsoluteSize.Y) end)
	if cfg.Title then
		Label({ Parent = content, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16), Text = cfg.Title, TextSize = 13, FontFace = Library.Fonts.Bold, TextColor3 = T.TextActive })
	end
	Label({ Parent = content, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, Text = cfg.Text or "", TextSize = 12, TextWrapped = true })

	Tween(toast, { Position = UDim2.new(0, 0, 0, 0) }, 0.35)
	task.delay(cfg.Duration or 4, function()
		Tween(toast, { Position = UDim2.new(1, 40, 0, 0) }, 0.3).Completed:Wait()
		wrapper:Destroy()
	end)
end

function Library:Unload()
	for _, w in ipairs(table.clone(self.Windows)) do w:Destroy() end
	if self._notifyHolder then self._notifyHolder.Parent:Destroy(); self._notifyHolder = nil end
end

function Window:Destroy()
	pcall(function() RunService:SetRobloxGuiFocused(false) end)
	for _, c in ipairs(self.Connections) do c:Disconnect() end
	self.Gui:Destroy()
	local i = table.find(Library.Windows, self)
	if i then table.remove(Library.Windows, i) end
end

-- Overlay animations (shared by the arraylist and the keybind list)
local GROW = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out) -- small -> full size, slight overshoot
local SLIDE = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SHRINK = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local function play(inst, info, props)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

-- TextBounds is reported in screen pixels (it includes every UIScale above the label), so convert it to UI units
-- before using it as a Size offset. Otherwise backgrounds come out too small when the UI is scaled below 100%.
local function UnitWidth(label)
	return label.TextBounds.X / math.max(ScaleOf(label), 0.01)
end

-- Arraylist overlay (always visible, even when the GUI is hidden). Everything here can be changed live:
--   Library window cfg:  ArrayList = { Enabled, Position, Offset = Vector2, TextSize, Transparency, ShowLogo, Bar, Sort,
--                        ColorMode = "Accent" | "Rainbow" | "Gradient" | "Custom", Color, Color2, Speed, Saturation }
--   Position: "TopLeft" | "TopRight" | "BottomLeft" | "BottomRight"   Sort: "Length" | "Reverse" | "Alphabetical"
--   Shorthands: ArrayList = { Rainbow = true } or { Color = Color3 }
--   Runtime: Window.ArrayList:Set("ColorMode", "Rainbow"), :Set("OffsetX", 40), :Set("Opacity", 60) ...
--   Per module: ArrayName = "text shown", ArrayList = false to hide that module.
-- Modules grow in (small -> full) when enabled and shrink out when disabled.
local function CreateArrayList(win, userCfg)
	local u = type(userCfg) == "table" and userCfg or {}
	local cfg = Merge({
		Enabled = true, Position = "TopLeft", Offset = Vector2.new(14, 14), TextSize = 16, Transparency = 0.45,
		Logo = true, ShowLogo = true, BarWidth = 3, Bar = true, Sort = "Length", ColorMode = "Accent",
		Color = Library.Theme.Accent, Color2 = rgb(70, 130, 255), Speed = 0.4, Saturation = 0.75,
	}, u)
	if userCfg == false then cfg.Enabled = false end
	if u.Rainbow then cfg.ColorMode = "Rainbow" elseif u.Color and not u.ColorMode then cfg.ColorMode = "Custom" end
	if cfg.Logo == false then cfg.ShowLogo = false end

	local list = { Config = cfg, Entries = {}, Order = {}, _dirty = true }

	local root = Frame({
		Parent = win.Gui, ZIndex = 2, BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AXY,
	})
	win.ArrayScale = Create("UIScale", { Parent = root })
	local layout = Create("UIListLayout", { Parent = root, SortOrder = BY_ORDER })
	list.Root = root

	local logoHolder = Frame({ Parent = root, LayoutOrder = -100000000, Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AXY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = logoHolder, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = BY_ORDER, Padding = UDim.new(0, 6) })
	Pad(logoHolder, 0, 0, 0, 4)
	list.LogoHolder = logoHolder

	local function isRight() return cfg.Position == "TopRight" or cfg.Position == "BottomRight" end

	local function orderOf(entry)
		local name = entry.Label.Text
		if cfg.Sort == "Alphabetical" then
			local l = string.lower(name)
			return (string.byte(l, 1) or 0) * 65536 + (string.byte(l, 2) or 0) * 256 + (string.byte(l, 3) or 0)
		elseif cfg.Sort == "Reverse" then
			return math.floor(UnitWidth(entry.Label))
		end
		return -math.floor(UnitWidth(entry.Label))
	end

	local function style(e)
		local right = isRight()
		local bw = cfg.Bar and cfg.BarWidth or 0
		local h = cfg.TextSize + 8
		local w = math.ceil(UnitWidth(e.Label) * 1.06) + 13 + bw -- 6% safety: TextBounds is pixel-rounded at small scales
		e.H, e.W = h, w
		e.Label.TextSize = cfg.TextSize
		e.Pad.PaddingLeft = UDim.new(0, right and 6 or (bw + 6))
		e.Pad.PaddingRight = UDim.new(0, right and (bw + 6) or 6)
		e.Bar.Visible = cfg.Bar
		e.Bar.Size = UDim2.new(0, cfg.BarWidth, 1, 0)
		e.Bar.Position = right and UDim2.new(1, -cfg.BarWidth, 0, 0) or UDim2.new(0, 0, 0, 0)
		e.Body.AnchorPoint = Vector2.new(right and 1 or 0, 0.5)
		e.Body.Position = UDim2.new(right and 1 or 0, 0, 0.5, 0)
		e.Body.Size = UDim2.new(1, 0, 0, h)
		e.Row.Size = UDim2.new(0, w, 0, math.floor(h * e.Grow.Value + 0.5))
		if e.Settled then e.Body.BackgroundTransparency = cfg.Transparency end
		e.Row.LayoutOrder = orderOf(e)
	end

	local function recolor()
		if list._dirty then
			table.clear(list.Order)
			for _, e in pairs(list.Entries) do table.insert(list.Order, e) end
			table.sort(list.Order, function(a, b) return a.Row.LayoutOrder < b.Row.LayoutOrder end)
			list._dirty = false
		end
		local mode, t = cfg.ColorMode, os.clock()
		for i, e in ipairs(list.Order) do
			local c
			if mode == "Rainbow" then
				c = Color3.fromHSV((t * cfg.Speed + i * 0.045) % 1, cfg.Saturation, 1)
			elseif mode == "Gradient" then
				c = cfg.Color:Lerp(cfg.Color2, (math.sin(t * cfg.Speed * 3 - i * 0.45) + 1) / 2)
			elseif mode == "Custom" then
				c = cfg.Color
			else
				c = Library.Theme.Accent
			end
			e.Label.TextColor3 = c
			e.Bar.BackgroundColor3 = c
		end
	end

	local function add(module)
		local row = Frame({ Parent = root, BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 0) })
		local grow = Create("NumberValue", { Parent = row, Value = 0 })
		local body = Frame({ Parent = row, BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 1 })
		local scale = Create("UIScale", { Parent = body, Scale = 0.2 })
		local label = Label({
			Parent = body, Size = UDim2.fromScale(1, 1), Text = module.ArrayName or module.Name, TextSize = cfg.TextSize,
			TextTransparency = 1, TextStrokeColor3 = rgb(0, 0, 0), TextStrokeTransparency = 1,
		})
		local pad = Pad(label, 6, 0, 6, 0)
		local bar = Frame({ Parent = body, BackgroundTransparency = 1 })
		local e = { Row = row, Body = body, Label = label, Pad = pad, Bar = bar, Scale = scale, Grow = grow, Alive = true, Settled = false }
		label:GetPropertyChangedSignal("TextBounds"):Connect(function()
			if e.Alive then style(e); list._dirty = true end
		end)
		grow.Changed:Connect(function() if e.Alive then style(e) end end)
		list.Entries[module] = e
		style(e)
		list._dirty = true
		recolor()
		-- grow in: small -> full size
		play(scale, GROW, { Scale = 1 })
		play(body, SLIDE, { BackgroundTransparency = cfg.Transparency })
		play(bar, SLIDE, { BackgroundTransparency = 0 })
		play(label, SLIDE, { TextTransparency = 0, TextStrokeTransparency = 0.8 })
		play(grow, SLIDE, { Value = 1 }).Completed:Connect(function()
			if e.Alive then e.Settled = true; style(e) end
		end)
	end

	local function remove(e)
		e.Alive, e.Settled = false, false
		play(e.Scale, SHRINK, { Scale = 0.2 })
		play(e.Body, SHRINK, { BackgroundTransparency = 1 })
		play(e.Bar, SHRINK, { BackgroundTransparency = 1 })
		play(e.Label, SHRINK, { TextTransparency = 1, TextStrokeTransparency = 1 })
		-- keep collapsing the row while the layout closes the gap
		local conn
		conn = e.Grow.Changed:Connect(function(v)
			e.Row.Size = UDim2.new(0, e.W, 0, math.floor(e.H * v + 0.5))
		end)
		play(e.Grow, SLIDE, { Value = 0 }).Completed:Connect(function()
			conn:Disconnect()
			e.Row:Destroy()
		end)
	end

	function list:Apply()
		local right = isRight()
		local bottom = cfg.Position == "BottomLeft" or cfg.Position == "BottomRight"
		local ox, oy = cfg.Offset.X, cfg.Offset.Y
		root.Visible = cfg.Enabled
		root.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
		root.Position = UDim2.new(right and 1 or 0, right and -ox or ox, bottom and 1 or 0, bottom and -oy or oy)
		layout.HorizontalAlignment = right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left
		logoHolder.Visible = cfg.ShowLogo
		for _, e in pairs(self.Entries) do style(e) end
		self._dirty = true
		recolor()
	end

	-- list:Set(key, value): Enabled, ShowLogo, Bar, Position, Sort, OffsetX, OffsetY, TextSize,
	-- Opacity (0-100), ColorMode, Color, Color2, Speed, Saturation (0-1)
	function list:Set(key, value)
		if key == "OffsetX" then cfg.Offset = Vector2.new(value, cfg.Offset.Y)
		elseif key == "OffsetY" then cfg.Offset = Vector2.new(cfg.Offset.X, value)
		elseif key == "Opacity" then cfg.Transparency = 1 - value / 100
		else cfg[key] = value end
		self:Apply()
	end
	function list:SetVisible(v) self:Set("Enabled", v) end

	function list:Update(module)
		local entry = self.Entries[module]
		if module.Enabled and not module.ArrayHidden then
			if not entry then add(module) end
		elseif entry then
			self.Entries[module] = nil
			self._dirty = true
			remove(entry)
		end
	end

	win:Bind(function() recolor() end) -- theme changes
	win:_Connect(RunService.Heartbeat, function()
		if root.Visible and (cfg.ColorMode == "Rainbow" or cfg.ColorMode == "Gradient") then recolor() end
	end)

	list:Apply()
	return list
end

-- Keybind list: a small box showing every module that has a keybind and the key it is bound to.
-- Enabled modules are highlighted. Rows grow in / shrink out, and so does the box.
--   Window cfg: KeybindList = { Enabled, Position, Offset = Vector2, Title, OnlyEnabled, MinWidth, RowHeight }
--   Runtime: Window.KeybindList:SetVisible(false), :Set("Position", "BottomLeft"), :Set("OnlyEnabled", true)
--   Per module: KeybindList = false to keep a module out of the list.
local function KeyName(k)
	if typeof(k) ~= "EnumItem" then return "?" end
	local n = k.Name
	n = (n:gsub("^Left(%u)", "L%1"))
	n = (n:gsub("^Right(%u)", "R%1"))
	n = (n:gsub("Control", "Ctrl"))
	return n
end

local function CreateKeybindList(win, userCfg)
	local u = type(userCfg) == "table" and userCfg or {}
	local cfg = Merge({
		Enabled = true, Position = "TopRight", Offset = Vector2.new(14, 14), Title = "Keybinds",
		OnlyEnabled = false, MinWidth = 128, RowHeight = 22,
	}, u)
	if userCfg == false then cfg.Enabled = false end

	local list = { Config = cfg, Entries = {}, _known = {}, _token = 0 }
	local T = Library.Theme

	local root = Frame({ Parent = win.Gui, ZIndex = 2, BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AXY })
	win.KeybindScale = Create("UIScale", { Parent = root })
	list.Root = root

	local box = Frame({ Parent = root, Size = UDim2.new(0, cfg.MinWidth, 0, 0), AutomaticSize = AY, Visible = false })
	win:Themed(box, "BackgroundColor3", "Background")
	Corner(box)
	Shadow(box)
	local pop = Create("UIScale", { Parent = box, Scale = 1 })
	Create("UIListLayout", { Parent = box, SortOrder = BY_ORDER })

	local header = Frame({ Parent = box, LayoutOrder = -1, Size = UDim2.new(1, 0, 0, 22) })
	win:Themed(header, "BackgroundColor3", "Header")
	Corner(header, nil, Library.Radius, Library.Radius, 0, 0)
	local title = Label({ Parent = header, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = string.upper(cfg.Title), TextSize = 10, FontFace = Library.Fonts.Bold })
	win:Themed(title, "TextColor3", "TextDim")

	local rows = Frame({ Parent = box, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = rows, SortOrder = BY_ORDER })
	Pad(rows, 0, 2, 0, 3)
	list.Box = box

	-- Drag the keybind list by its header (only while the main GUI is open). It snaps to the screen edges/center
	-- (with a small margin) and to the arraylist, and shows guide lines while snapped.
	local SNAP, MARGIN = 10, 14
	local gX = Frame({ Parent = win.Gui, ZIndex = 50, Visible = false, Size = UDim2.new(0, 1, 1, 0), BackgroundTransparency = 0.35 })
	local gY = Frame({ Parent = win.Gui, ZIndex = 50, Visible = false, Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.35 })
	win:Themed(gX, "BackgroundColor3", "Accent")
	win:Themed(gY, "BackgroundColor3", "Accent")

	local function snap(pos, size)
		local gs = win.Gui.AbsoluteSize
		local tx = { MARGIN, gs.X / 2, gs.X - MARGIN }
		local ty = { MARGIN, gs.Y / 2, gs.Y - MARGIN }
		local al = win.ArrayList and win.ArrayList.Root
		if al and al.Visible and al.AbsoluteSize.X > 0 then
			table.insert(tx, al.AbsolutePosition.X)
			table.insert(tx, al.AbsolutePosition.X + al.AbsoluteSize.X)
			table.insert(ty, al.AbsolutePosition.Y)
			table.insert(ty, al.AbsolutePosition.Y + al.AbsoluteSize.Y)
		end
		local function best(start, len, targets)
			local feats = { start, start + len / 2, start + len } -- near edge, center, far edge
			local bestD, shift, hit = SNAP + 1, 0, nil
			for _, f in ipairs(feats) do
				for _, t in ipairs(targets) do
					local d = math.abs(t - f)
					if d < bestD then bestD, shift, hit = d, t - f, t end
				end
			end
			return start + shift, hit
		end
		local x, gx = best(pos.X, size.X, tx)
		local y, gy = best(pos.Y, size.Y, ty)
		return Vector2.new(x, y), gx, gy
	end

	-- After a drag: store the position as the nearest corner + offset, so it matches the Position / Offset settings
	function list:_Commit()
		local gs = win.Gui.AbsoluteSize
		local pos, size = root.AbsolutePosition, root.AbsoluteSize
		local right = pos.X + size.X / 2 > gs.X / 2
		local bottom = pos.Y + size.Y / 2 > gs.Y / 2
		local ox = right and (gs.X - (pos.X + size.X)) or pos.X
		local oy = bottom and (gs.Y - (pos.Y + size.Y)) or pos.Y
		ox, oy = math.max(0, math.floor(ox + 0.5)), math.max(0, math.floor(oy + 0.5))
		cfg.Position = (bottom and "Bottom" or "Top") .. (right and "Right" or "Left")
		cfg.Offset = Vector2.new(ox, oy)
		self:Apply()
		local o = Library.Options -- keep the settings controls in sync (silently)
		if o["KeybindList.Position"] then o["KeybindList.Position"]:Set(cfg.Position, true) end
		if o["KeybindList.OffsetX"] then o["KeybindList.OffsetX"]:Set(ox, true) end
		if o["KeybindList.OffsetY"] then o["KeybindList.OffsetY"]:Set(oy, true) end
	end

	header.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		if not win.Visible then return end
		local startInput, startAbs, startPos, size = input.Position, root.AbsolutePosition, root.Position, root.AbsoluteSize
		local move = UserInputService.InputChanged:Connect(function(i)
			if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
			local gs = win.Gui.AbsoluteSize
			local want = startAbs + Vector2.new(i.Position.X - startInput.X, i.Position.Y - startInput.Y)
			want = Vector2.new(math.clamp(want.X, 0, math.max(gs.X - size.X, 0)), math.clamp(want.Y, 0, math.max(gs.Y - size.Y, 0)))
			local snapped, gx, gy = snap(want, size)
			local d = snapped - startAbs
			root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			gX.Visible = gx ~= nil
			if gx then gX.Position = UDim2.fromOffset(gx, 0) end
			gY.Visible = gy ~= nil
			if gy then gY.Position = UDim2.fromOffset(0, gy) end
		end)
		local ended
		ended = input.Changed:Connect(function()
			if input.UserInputState ~= Enum.UserInputState.End then return end
			move:Disconnect()
			ended:Disconnect()
			gX.Visible, gY.Visible = false, false
			list:_Commit()
		end)
	end)

	local function relayout()
		local w = cfg.MinWidth
		for _, e in pairs(list.Entries) do w = math.max(w, e.Need or 0) end
		box.Size = UDim2.new(0, w, 0, 0)
	end

	local function count()
		local n = 0
		for _ in pairs(list.Entries) do n += 1 end
		return n
	end

	local function refreshBox()
		local show = cfg.Enabled and count() > 0
		list._token += 1
		local token = list._token
		if show then
			if not box.Visible then
				box.Visible = true
				pop.Scale = 0.6
			end
			play(pop, GROW, { Scale = 1 })
		elseif box.Visible then
			play(pop, SHRINK, { Scale = 0.6 }).Completed:Connect(function()
				if token == list._token then box.Visible = false end
			end)
		end
	end

	local function paint(e, instant)
		local on = e.Module.Enabled
		Apply(e.Name, { TextColor3 = on and T.Accent or T.Text }, instant)
		Apply(e.Pill, { BackgroundColor3 = on and T.Accent:Lerp(rgb(0, 0, 0), 0.3) or T.ToggleOff }, instant)
		Apply(e.Key, { TextColor3 = on and T.OnAccent or T.TextActive }, instant)
	end

	local function alpha(name)
		local l = string.lower(name)
		return (string.byte(l, 1) or 0) * 65536 + (string.byte(l, 2) or 0) * 256 + (string.byte(l, 3) or 0)
	end

	local function add(module)
		local h = cfg.RowHeight
		local row = Frame({ Parent = rows, LayoutOrder = alpha(module.Name), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) })
		local grow = Create("NumberValue", { Parent = row, Value = 0 })
		local body = Frame({ Parent = row, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1 })
		local scale = Create("UIScale", { Parent = body, Scale = 0.2 })
		local name = Label({ Parent = body, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = module.Name, TextSize = 12, TextTransparency = 1 })
		local pill = Frame({ Parent = body, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0, 0, 0, 16), AutomaticSize = AX, BackgroundTransparency = 1 })
		Corner(pill, 4)
		Pad(pill, 6, 0, 6, 0)
		local key = Label({ Parent = pill, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, Text = KeyName(module.Bind), TextSize = 10, TextXAlignment = CENTER, TextTransparency = 1 })
		local e = { Module = module, Row = row, Body = body, Name = name, Pill = pill, Key = key, Scale = scale, Grow = grow, Alive = true, H = h }
		local function calc()
			e.Need = math.ceil(UnitWidth(name) * 1.06) + math.ceil(UnitWidth(key) * 1.06) + 49
			relayout()
		end
		name:GetPropertyChangedSignal("TextBounds"):Connect(calc)
		key:GetPropertyChangedSignal("TextBounds"):Connect(calc)
		grow.Changed:Connect(function(v) if e.Alive then row.Size = UDim2.new(1, 0, 0, math.floor(h * v + 0.5)) end end)
		list.Entries[module] = e
		paint(e, true)
		calc()
		play(scale, GROW, { Scale = 1 })
		play(grow, SLIDE, { Value = 1 })
		play(name, SLIDE, { TextTransparency = 0 })
		play(pill, SLIDE, { BackgroundTransparency = 0 })
		play(key, SLIDE, { TextTransparency = 0 })
	end

	local function remove(e)
		e.Alive = false
		play(e.Scale, SHRINK, { Scale = 0.2 })
		play(e.Name, SHRINK, { TextTransparency = 1 })
		play(e.Pill, SHRINK, { BackgroundTransparency = 1 })
		play(e.Key, SHRINK, { TextTransparency = 1 })
		local conn
		conn = e.Grow.Changed:Connect(function(v) e.Row.Size = UDim2.new(1, 0, 0, math.floor(e.H * v + 0.5)) end)
		play(e.Grow, SLIDE, { Value = 0 }).Completed:Connect(function()
			conn:Disconnect()
			e.Row:Destroy()
			relayout()
		end)
	end

	function list:Update(module)
		self._known[module] = true
		local e = self.Entries[module]
		local want = module.Bind ~= nil and not module.KeybindHidden and (not cfg.OnlyEnabled or module.Enabled)
		if want then
			if not e then
				add(module)
			else
				e.Key.Text = KeyName(module.Bind)
				paint(e, false)
			end
		elseif e then
			self.Entries[module] = nil
			remove(e)
		end
		relayout()
		refreshBox()
	end

	function list:Apply()
		local right = cfg.Position == "TopRight" or cfg.Position == "BottomRight"
		local bottom = cfg.Position == "BottomLeft" or cfg.Position == "BottomRight"
		local ox, oy = cfg.Offset.X, cfg.Offset.Y
		root.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
		root.Position = UDim2.new(right and 1 or 0, right and -ox or ox, bottom and 1 or 0, bottom and -oy or oy)
		refreshBox()
	end

	-- list:Set(key, value): Enabled, OnlyEnabled, Position, OffsetX, OffsetY
	function list:Set(key, value)
		if key == "OffsetX" then cfg.Offset = Vector2.new(value, cfg.Offset.Y)
		elseif key == "OffsetY" then cfg.Offset = Vector2.new(cfg.Offset.X, value)
		else cfg[key] = value end
		if key == "OnlyEnabled" then
			for m in pairs(self._known) do self:Update(m) end
		end
		self:Apply()
	end
	function list:SetVisible(v) self:Set("Enabled", v) end

	win:Bind(function(instant)
		for _, e in pairs(list.Entries) do paint(e, instant) end
	end)

	list:Apply()
	return list
end

-- Adds a sidebar row + panel with live controls for the arraylist and the interface (scale / blur).
-- Settings are saved in profiles like every other option (flags ArrayList.* and UI.*).
function Window:CreateSettings(cfg)
	cfg = cfg or {}
	local al = self.ArrayList
	local ac = al.Config
	local kl = self.KeybindList
	local kc = kl.Config
	local name = cfg.Name or "Settings"

	local panel = Panel.new(self, { Name = name, Icon = ResolveIcon(cfg.Icon), Width = cfg.Width })
	table.insert(self.Panels, panel)
	local content = Frame({ Parent = panel.Body, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY })
	self:Themed(content, "BackgroundColor3", "Elevated")
	Create("UIListLayout", { Parent = content, SortOrder = BY_ORDER })
	Pad(content, 0, 2, 0, 4)

	local row = self:_AddSidebarRow({
		Name = name, Icon = ResolveIcon(cfg.Icon),
		OnClick = function() self:SetPanelOpen(panel, not panel.Open) end,
	})
	panel.OnToggle = function(open) row.SetActive(open) end

	local ui = setmetatable({ _ctx = { Window = self }, _content = content, _order = 0 }, Container)

	local colorA, colorB, speed, sat
	local function updateVis(mode)
		if colorA then colorA:SetVisible(mode == "Custom" or mode == "Gradient") end
		if colorB then colorB:SetVisible(mode == "Gradient") end
		if speed then speed:SetVisible(mode == "Rainbow" or mode == "Gradient") end
		if sat then sat:SetVisible(mode == "Rainbow") end
	end

	ui:CreateDivider({ Name = "Arraylist" })
	ui:CreateToggle({ Name = "Enabled", Flag = "ArrayList.Enabled", Default = ac.Enabled, Callback = function(v) al:Set("Enabled", v) end })
	ui:CreateToggle({ Name = "Show logo", Flag = "ArrayList.Logo", Default = ac.ShowLogo, Callback = function(v) al:Set("ShowLogo", v) end })
	ui:CreateToggle({ Name = "Side bar", Flag = "ArrayList.Bar", Default = ac.Bar, Callback = function(v) al:Set("Bar", v) end })
	ui:CreateDropdown({ Name = "Position", Flag = "ArrayList.Position", Options = { "TopLeft", "TopRight", "BottomLeft", "BottomRight" }, Default = ac.Position, Callback = function(v) al:Set("Position", v) end })
	ui:CreateDropdown({ Name = "Sort", Flag = "ArrayList.Sort", Options = { "Length", "Reverse", "Alphabetical" }, Default = ac.Sort, Callback = function(v) al:Set("Sort", v) end })
	ui:CreateSlider({ Name = "Offset X", Flag = "ArrayList.OffsetX", Min = 0, Max = 600, Default = ac.Offset.X, Callback = function(v) al:Set("OffsetX", v) end })
	ui:CreateSlider({ Name = "Offset Y", Flag = "ArrayList.OffsetY", Min = 0, Max = 600, Default = ac.Offset.Y, Callback = function(v) al:Set("OffsetY", v) end })
	ui:CreateSlider({ Name = "Text size", Flag = "ArrayList.TextSize", Min = 10, Max = 28, Default = ac.TextSize, Callback = function(v) al:Set("TextSize", v) end })
	ui:CreateSlider({ Name = "Background", Flag = "ArrayList.Background", Min = 0, Max = 100, Default = math.floor((1 - ac.Transparency) * 100 + 0.5), Suffix = "%", Callback = function(v) al:Set("Opacity", v) end })
	ui:CreateDropdown({
		Name = "Color mode", Flag = "ArrayList.ColorMode", Options = { "Accent", "Rainbow", "Gradient", "Custom" }, Default = ac.ColorMode,
		Callback = function(v) al:Set("ColorMode", v); updateVis(v) end,
	})
	colorA = ui:CreateColorPicker({ Name = "Color", Flag = "ArrayList.Color", Default = ac.Color, Callback = function(c) al:Set("Color", c) end })
	colorB = ui:CreateColorPicker({ Name = "Color 2", Flag = "ArrayList.Color2", Default = ac.Color2, Callback = function(c) al:Set("Color2", c) end })
	speed = ui:CreateSlider({ Name = "Speed", Flag = "ArrayList.Speed", Min = 0.1, Max = 2, Default = ac.Speed, Decimals = 1, Callback = function(v) al:Set("Speed", v) end })
	sat = ui:CreateSlider({ Name = "Saturation", Flag = "ArrayList.Saturation", Min = 20, Max = 100, Default = math.floor(ac.Saturation * 100 + 0.5), Suffix = "%", Callback = function(v) al:Set("Saturation", v / 100) end })
	updateVis(ac.ColorMode)

	ui:CreateDivider({ Name = "Keybind list" })
	ui:CreateToggle({ Name = "Show", Flag = "KeybindList.Enabled", Default = kc.Enabled, Callback = function(v) kl:Set("Enabled", v) end })
	ui:CreateToggle({ Name = "Only enabled", Flag = "KeybindList.OnlyEnabled", Default = kc.OnlyEnabled, Callback = function(v) kl:Set("OnlyEnabled", v) end })
	ui:CreateDropdown({ Name = "Position", Flag = "KeybindList.Position", Options = { "TopLeft", "TopRight", "BottomLeft", "BottomRight" }, Default = kc.Position, Callback = function(v) kl:Set("Position", v) end })
	ui:CreateSlider({ Name = "Offset X", Flag = "KeybindList.OffsetX", Min = 0, Max = 2000, Default = kc.Offset.X, Callback = function(v) kl:Set("OffsetX", v) end })
	ui:CreateSlider({ Name = "Offset Y", Flag = "KeybindList.OffsetY", Min = 0, Max = 2000, Default = kc.Offset.Y, Callback = function(v) kl:Set("OffsetY", v) end })

	ui:CreateDivider({ Name = "Interface" })
	ui:CreateToggle({ Name = "Auto scale", Flag = "UI.AutoScale", Default = self.Config.AutoScale ~= false, Callback = function(v) self.Config.AutoScale = v; self:_UpdateScale() end })
	ui:CreateSlider({ Name = "UI scale", Flag = "UI.Scale", Min = 0.5, Max = 1.5, Step = 0.05, Decimals = 2, Default = self.BaseScale or 1, Callback = function(v) self:SetScale(v) end })
	ui:CreateToggle({ Name = "Blur", Flag = "UI.Blur", Default = self.Blur.Enabled, Callback = function(v) self.Blur.Enabled = v; self:UpdateBlur() end })
	
	return { Panel = panel, Container = ui, ArrayList = al }
end

function Library:CreateWindow(cfg)
	cfg = Merge(DEFAULTS, cfg)
	local T = self.Theme
	local win = setmetatable({
		Config = cfg, Binds = {}, Connections = {}, Panels = {}, Keybinds = {}, Visible = true,
		ToggleKey = cfg.ToggleKey, Scale = 1, _z = 10, _order = 0, _sidebarHeight = 80,
	}, Window)

	local gui = Create("ScreenGui", { Name = cfg.Name .. "Lib", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = cfg.DisplayOrder })
	if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
	gui.Parent = cfg.Parent or GetGuiParent()
	pcall(function() gui.OnTopOfCoreBlur = true end) -- keep the UI sharp when the core blur is on
	win.Gui = gui

	win.Root = Frame({ Parent = gui, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	win.RootScale = Create("UIScale", { Parent = win.Root })

	-- Sidebar ---------------------------------------------------------------
	local sb = Frame({ Parent = win.Root, Position = cfg.Position, Size = UDim2.fromOffset(cfg.SidebarWidth, 0), AutomaticSize = AY })
	win:Themed(sb, "BackgroundColor3", "Background")
	Corner(sb)
	Shadow(sb)
	local pop = Create("UIScale", { Parent = sb })
	Create("UIListLayout", { Parent = sb, SortOrder = BY_ORDER })
	win.Sidebar = { Container = sb, Pop = pop }

	local header = Frame({ Parent = sb, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 46) })
	win:Themed(header, "BackgroundColor3", "Header")
	Corner(header, nil, Library.Radius, Library.Radius, 0, 0)
	win.Header = header
	win.LogoHolder = Frame({ Parent = header, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = win.LogoHolder, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = BY_ORDER, Padding = UDim.new(0, 6) })
	Pad(win.LogoHolder, 14, 0, 14, 0)

	win.SidebarList = Frame({ Parent = sb, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, BackgroundTransparency = 1 })
	Create("UIListLayout", { Parent = win.SidebarList, SortOrder = BY_ORDER })

	local footer = Frame({ Parent = sb, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 34), Visible = cfg.Footer ~= false })
	win:Themed(footer, "BackgroundColor3", "Header")
	Corner(footer, nil, 0, 0, Library.Radius, Library.Radius)
	win.Footer = footer
	win.FooterLeft = Label({ Parent = footer, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0.6, -16, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
	win.FooterRight = Label({ Parent = footer, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 0), Size = UDim2.new(0.4, -16, 1, 0), TextSize = 12, TextXAlignment = RIGHT })
	win:Themed(win.FooterLeft, "TextColor3", "TextDim")
	win:Themed(win.FooterRight, "TextColor3", "TextDim")
	local f = type(cfg.Footer) == "table" and cfg.Footer or {}
	local lp = Players.LocalPlayer
	win:SetFooter(f.Left or (lp and lp.DisplayName) or "", f.Right or ("v" .. Library.Version))

	MakeDraggable(header, sb, win, function() sb.ZIndex = win:NextZ() end)

	-- Blur / fallback overlay, arraylist, scale
	win.Blur = { Enabled = cfg.Blur ~= false }
	win.Root.ZIndex = 3
	win.Dim = Frame({
		Parent = gui, ZIndex = 1, Position = UDim2.new(0, 0, 0, -80), Size = UDim2.new(1, 0, 1, 80),
		BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 1, Visible = false,
	})
	win.ArrayList = CreateArrayList(win, cfg.ArrayList)
	win.KeybindList = CreateKeybindList(win, cfg.KeybindList)
	win:SetLogo(cfg.Logo)
	win:SetScale(cfg.Scale)
	win:_Connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function() win:_UpdateScale() end)
	win:UpdateBlur()
	win:_Connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if win._listen then
			local cb = win._listen
			win._listen = nil
			cb(input.KeyCode)
			return
		end
		if processed then return end
		if input.KeyCode == win.ToggleKey then win:Toggle(); return end
		for _, k in ipairs(win.Keybinds) do
			local key = k.Get()
			if key and key == input.KeyCode then k.Down() end
		end
	end)
	win:_Connect(UserInputService.InputEnded, function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		for _, k in ipairs(win.Keybinds) do
			local key = k.Get()
			if key and key == input.KeyCode then k.Up() end
		end
	end)

	table.insert(self.Windows, win)
	return win
end

return Library
