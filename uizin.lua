-- Zin07Library.lua  (ModuleScript in ReplicatedStorage, name it "Zin07Library")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local rgb, u2, ud = Color3.fromRGB, UDim2.new, UDim.new

local T = { -- Christmas theme
	bg = rgb(14,30,24), side = rgb(96,18,28), panel = rgb(22,45,35),
	accent = rgb(214,40,57), gold = rgb(255,205,90), snow = rgb(244,248,255),
	dim = rgb(160,184,170), off = rgb(70,92,82),
}
local Lib = { Flags = {}, Setters = {}, Defaults = {}, Theme = T }

local function new(class, props, parent)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) new("UICorner", {CornerRadius = ud(0, r or 8)}, o) return o end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function label(parent, text, size, pos, extra)
	local l = new("TextLabel", {BackgroundTransparency = 1, Text = text, Size = size, Position = pos or u2(),
		Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.snow, TextXAlignment = Enum.TextXAlignment.Left}, parent)
	for k, v in pairs(extra or {}) do l[k] = v end
	return l
end
local function button(parent, text, size, pos, color)
	return round(new("TextButton", {Text = text, Size = size, Position = pos or u2(), BackgroundColor3 = color or T.off,
		Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.snow, AutoButtonColor = true}, parent), 6)
end
local function list(parent, pad, horizontal)
	return new("UIListLayout", {Padding = ud(0, pad or 6), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical}, parent)
end
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

---------------- THUNDER INTRO ----------------
local function intro(title, soundId)
	local gui = new("ScreenGui", {Name = "Zin07Intro", IgnoreGuiInset = true, DisplayOrder = 100, ResetOnSpawn = false}, player:WaitForChild("PlayerGui"))
	local dark = new("Frame", {Size = u2(1,0,1,0), BackgroundColor3 = rgb(4,8,18), BackgroundTransparency = 1}, gui)
	tween(dark, 0.4, {BackgroundTransparency = 0.1})
	local flash = new("Frame", {Size = u2(1,0,1,0), BackgroundColor3 = T.snow, BackgroundTransparency = 1, ZIndex = 5}, gui)
	local view = workspace.CurrentCamera.ViewportSize

	local function strike(x, y)
		local px, py = x + math.random(-150,150), -10
		for i = 1, 9 do
			local nx = px + (x - px) / (10 - i) + (i < 9 and math.random(-45,45) or 0)
			local ny = y * i / 9
			local dx, dy = nx - px, ny - py
			local seg = new("Frame", {AnchorPoint = Vector2.new(0.5,0.5), Position = u2(0,(px+nx)/2,0,(py+ny)/2),
				Size = u2(0, math.sqrt(dx*dx+dy*dy)+3, 0, 4), Rotation = math.deg(math.atan2(dy,dx)),
				BackgroundColor3 = T.snow, ZIndex = 3}, gui)
			new("UIStroke", {Color = rgb(120,190,255), Thickness = 3, Transparency = 0.4}, seg)
			tween(seg, 0.35, {BackgroundTransparency = 1})
			tween(seg.UIStroke, 0.35, {Transparency = 1})
			task.delay(0.4, function() seg:Destroy() end)
			px, py = nx, ny
		end
		flash.BackgroundTransparency = 0.45
		tween(flash, 0.3, {BackgroundTransparency = 1})
		if soundId then
			local s = new("Sound", {SoundId = soundId, Volume = 0.7}, gui)
			s:Play()
		end
	end

	task.wait(0.4)
	local w = math.min(90, view.X / (#title + 1))
	local start = view.X/2 - (#title * w)/2
	for i = 1, #title do
		local x = start + (i - 0.5) * w
		local l = label(gui, title:sub(i,i), u2(0,w,0,w*1.3), u2(0,x,0,-120), {AnchorPoint = Vector2.new(0.5,0.5),
			Font = Enum.Font.LuckiestGuy, TextSize = w*1.1, ZIndex = 4, TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = i % 2 == 1 and T.accent or rgb(60,200,110)})
		new("UIStroke", {Color = T.gold, Thickness = 3}, l)
		tween(l, 0.6, {Position = u2(0,x,0.5,0)}, Enum.EasingStyle.Bounce)
		task.delay(0.22, strike, x, view.Y/2)
		task.wait(0.28)
	end
	task.wait(0.5)
	strike(view.X/2, view.Y/2)
	local sub = label(gui, "🎄 Merry Christmas 🎄", u2(1,0,0,30), u2(0,0,0.5,70), {TextSize = 20, TextColor3 = T.gold, TextXAlignment = Enum.TextXAlignment.Center})
	task.wait(1.4)
	for _, o in ipairs(gui:GetDescendants()) do
		if o:IsA("TextLabel") then tween(o, 0.4, {TextTransparency = 1})
		elseif o:IsA("UIStroke") then tween(o, 0.4, {Transparency = 1}) end
	end
	tween(dark, 0.5, {BackgroundTransparency = 1}).Completed:Wait()
	gui:Destroy()
end

---------------- ELEMENTS ----------------
local Section = {}
Section.__index = Section

function Section:_row(h)
	return new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,h or 26)}, self.body)
end
local function register(flag, default, apply, callback)
	local function set(v, silent)
		if flag then Lib.Flags[flag] = v end
		apply(v)
		if callback and not silent then task.spawn(callback, v) end
	end
	if flag then Lib.Setters[flag] = set Lib.Defaults[flag] = default end
	set(default, true)
	return set
end

function Section:Toggle(text, default, callback, flag)
	local row = self:_row()
	label(row, text, u2(1,-50,1,0))
	local track = button(row, "", u2(0,36,0,18), u2(1,-36,0.5,-9))
	local knob = round(new("Frame", {Size = u2(0,14,0,14), BackgroundColor3 = T.snow}, track), 7)
	local state = false
	local set = register(flag or text, default or false, function(v)
		state = v
		tween(track, 0.15, {BackgroundColor3 = v and T.accent or T.off})
		tween(knob, 0.15, {Position = u2(0, v and 20 or 2, 0, 2)})
	end, callback)
	track.Activated:Connect(function() set(not state) end)
	return set
end

function Section:Slider(text, min, max, default, suffix, callback, flag, decimals)
	local m = 10 ^ (decimals or 0)
	local row = self:_row(38)
	label(row, text, u2(1,-60,0,18))
	local value = label(row, "", u2(0,60,0,18), u2(1,-60,0,0), {TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.gold})
	local hit = new("TextButton", {Text = "", BackgroundTransparency = 1, Size = u2(1,0,0,18), Position = u2(0,0,0,19)}, row)
	local bar = round(new("Frame", {Size = u2(1,-12,0,4), Position = u2(0,6,0.5,-2), BackgroundColor3 = T.off}, hit), 2)
	local fill = round(new("Frame", {BackgroundColor3 = T.accent}, bar), 2)
	local knob = round(new("Frame", {Size = u2(0,12,0,12), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = T.gold}, bar), 6)
	local set = register(flag or text, default or min, function(v)
		local a = (v - min) / (max - min)
		fill.Size, knob.Position = u2(a,0,1,0), u2(a,0,0.5,0)
		value.Text = v .. (suffix or "")
	end, callback)
	local dragging = false
	local function update(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		set(math.floor((min + (max - min) * a) * m + 0.5) / m)
	end
	hit.InputBegan:Connect(function(i) if isPress(i) then dragging = true update(i.Position.X) end end)
	self.window:_connect(UIS.InputChanged, function(i) if dragging and isMove(i) then update(i.Position.X) end end)
	self.window:_connect(UIS.InputEnded, function(i) if isPress(i) then dragging = false end end)
	return set
end

function Section:Dropdown(text, options, default, callback, flag)
	local holder = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y}, self.body)
	list(holder, 3)
	local row = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,26)}, holder)
	label(row, text, u2(0.5,0,1,0))
	local main = button(row, "", u2(0.5,0,0,22), u2(0.5,0,0,2))
	local menu = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 1}, holder)
	list(menu, 2)
	local set = register(flag or text, default or options[1], function(v) main.Text = v .. "  ▼" end, callback)
	local function refresh(newOptions)
		for _, c in ipairs(menu:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		for i, opt in ipairs(newOptions) do
			local b = button(menu, opt, u2(1,0,0,22), nil, T.bg)
			b.LayoutOrder = i
			b.Activated:Connect(function() set(opt) menu.Visible = false end)
		end
	end
	refresh(options)
	main.Activated:Connect(function() menu.Visible = not menu.Visible end)
	return set, refresh
end

function Section:Button(text, callback)
	local b = button(self.body, text, u2(1,0,0,28), nil, T.accent)
	b.Activated:Connect(function() if callback then task.spawn(callback) end end)
	return b
end

function Section:TextBox(text, placeholder, callback, flag)
	local row = self:_row()
	label(row, text, u2(0.5,0,1,0))
	local box = round(new("TextBox", {Size = u2(0.5,0,0,22), Position = u2(0.5,0,0,2), BackgroundColor3 = T.bg, Text = "",
		PlaceholderText = placeholder or "", ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.snow}, row), 6)
	local set = register(flag or text, "", function(v) box.Text = v end, callback)
	box.FocusLost:Connect(function() set(box.Text) end)
	return set
end

function Section:Keybind(text, default, callback, flag)
	local row = self:_row()
	label(row, text, u2(1,-90,1,0))
	local b = button(row, "", u2(0,80,0,22), u2(1,-80,0,2))
	local key, listening = default, false
	register(flag or text, default.Name, function(v) key = v ~= "None" and Enum.KeyCode[v] or nil b.Text = v end)
	table.insert(self.window.binds, {name = text, get = function() return key end})
	b.Activated:Connect(function() listening = true b.Text = "..." end)
	self.window:_connect(UIS.InputBegan, function(i, processed)
		if listening and i.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			Lib.Setters[flag or text](i.KeyCode == Enum.KeyCode.Escape and "None" or i.KeyCode.Name)
		elseif not processed and i.KeyCode == key and callback then
			task.spawn(callback)
		end
	end)
end

function Section:Color(text, default, callback, flag)
	local holder = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y}, self.body)
	list(holder, 5)
	local row = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,26)}, holder)
	label(row, text, u2(1,-50,1,0))
	local preview = button(row, "", u2(0,36,0,20), u2(1,-36,0,3))
	local panel = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,54), Visible = false, LayoutOrder = 1}, holder)
	local hsv, bars = {0, 0, 1}, {}
	local set = register(flag or text, default or T.snow, function(c)
		if Color3.fromHSV(hsv[1], hsv[2], hsv[3]) ~= c then hsv = {c:ToHSV()} end
		preview.BackgroundColor3 = c
		for i, bar in ipairs(bars) do bar.knob.Position = u2(hsv[i], 0, 0.5, 0) end
		if bars[2] then
			bars[2].grad.Color = ColorSequence.new(T.snow, Color3.fromHSV(hsv[1], 1, 1))
			bars[3].grad.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(hsv[1], hsv[2], 1))
		end
	end, callback)
	local active
	local function update(x)
		local bar = bars[active].frame
		hsv[active] = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 0.999)
		set(Color3.fromHSV(hsv[1], hsv[2], hsv[3]))
	end
	for i = 1, 3 do
		local bar = round(new("TextButton", {Text = "", AutoButtonColor = false, Size = u2(1,-12,0,12),
			Position = u2(0,6,0,(i-1)*20+2), BackgroundColor3 = Color3.new(1,1,1)}, panel), 6)
		local keys = {}
		for k = 0, 6 do keys[k+1] = ColorSequenceKeypoint.new(k/6, Color3.fromHSV(k/6, 1, 1)) end
		local grad = new("UIGradient", {Color = ColorSequence.new(keys)}, bar)
		local knob = new("Frame", {Size = u2(0,4,0,16), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = T.gold}, bar)
		bars[i] = {frame = bar, grad = grad, knob = knob}
		bar.InputBegan:Connect(function(input) if isPress(input) then active = i update(input.Position.X) end end)
	end
	set(Lib.Flags[flag or text], true)
	self.window:_connect(UIS.InputChanged, function(i) if active and isMove(i) then update(i.Position.X) end end)
	self.window:_connect(UIS.InputEnded, function(i) if isPress(i) then active = nil end end)
	preview.Activated:Connect(function() panel.Visible = not panel.Visible end)
	return set
end

function Section:MultiDropdown(text, options, default, callback, flag)
	local holder = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y}, self.body)
	list(holder, 3)
	local row = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,26)}, holder)
	label(row, text, u2(0.5,0,1,0))
	local main = button(row, "", u2(0.5,0,0,22), u2(0.5,0,0,2))
	local menu = new("Frame", {BackgroundTransparency = 1, Size = u2(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 1}, holder)
	list(menu, 2)
	local items, current = {}, {}
	local set = register(flag or text, default or {}, function(v)
		current = table.clone(v)
		main.Text = #v .. " selected  ▼"
		for opt, b in pairs(items) do b.BackgroundColor3 = table.find(v, opt) and T.accent or T.bg end
	end, callback)
	for i, opt in ipairs(options) do
		local b = button(menu, opt, u2(1,0,0,22), nil, table.find(current, opt) and T.accent or T.bg)
		b.LayoutOrder, items[opt] = i, b
		b.Activated:Connect(function()
			local v = table.clone(current)
			local at = table.find(v, opt)
			if at then table.remove(v, at) else table.insert(v, opt) end
			set(v)
		end)
	end
	main.Activated:Connect(function() menu.Visible = not menu.Visible end)
	return set
end

function Section:Label(text)
	return label(self.body, text, u2(1,0,0,18), nil, {TextColor3 = T.dim, TextWrapped = true})
end
function Section:Separator()
	new("Frame", {Size = u2(1,0,0,1), BackgroundColor3 = T.gold, BackgroundTransparency = 0.7}, self.body)
end

---------------- WINDOW ----------------
local Window = {}
Window.__index = Window

function Window:_connect(signal, fn)
	table.insert(self.connections, signal:Connect(fn))
end
function Window:Destroy()
	for _, c in ipairs(self.connections) do c:Disconnect() end
	self.gui:Destroy()
end

function Window:Category(text)
	self.order += 1
	label(self.sidebar, text, u2(1,0,0,22), nil, {TextColor3 = T.gold, TextSize = 11, LayoutOrder = self.order})
end

function Window:Tab(text, icon)
	self.order += 1
	local tab = {window = self, subs = {}}
	local nav = button(self.sidebar, "  " .. (icon or "❄") .. "  " .. text, u2(1,0,0,30), nil, T.accent)
	nav.LayoutOrder, nav.TextXAlignment, nav.BackgroundTransparency = self.order, Enum.TextXAlignment.Left, 1
	local frame = new("Frame", {Size = u2(1,-170,1,0), Position = u2(0,170,0,0), BackgroundTransparency = 1, Visible = false}, self.main)
	local top = new("Frame", {Size = u2(1,-20,0,30), Position = u2(0,10,0,14), BackgroundTransparency = 1}, frame)
	list(top, 8, true)

	local function select()
		for _, t in ipairs(self.tabs) do t.frame.Visible = false t.nav.BackgroundTransparency = 1 end
		frame.Visible = true
		nav.BackgroundTransparency = 0.2
	end
	tab.frame, tab.nav = frame, nav
	table.insert(self.tabs, tab)
	nav.Activated:Connect(select)
	if #self.tabs == 1 then select() end

	function tab:SubTab(name)
		local b = button(top, name, u2(0,100,1,0))
		local page = new("ScrollingFrame", {Size = u2(1,-20,1,-64), Position = u2(0,10,0,54), BackgroundTransparency = 1,
			CanvasSize = u2(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, Visible = false}, frame)
		local cols = {}
		for i = 1, 2 do
			cols[i] = new("Frame", {Size = u2(0.5,-7,0,0), Position = u2((i-1)*0.5, (i-1)*4, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, page)
			list(cols[i], 10)
		end
		local sub = {page = page, button = b}
		table.insert(tab.subs, sub)
		local function show()
			for _, s in ipairs(tab.subs) do s.page.Visible = false s.button.BackgroundColor3 = T.off end
			page.Visible = true
			b.BackgroundColor3 = T.accent
		end
		b.Activated:Connect(show)
		if #tab.subs == 1 then show() end

		function sub:Section(title, column)
			local box = round(new("Frame", {Size = u2(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = T.panel, BackgroundTransparency = 0.1}, cols[column or 1]), 10)
			new("UIPadding", {PaddingTop = ud(0,8), PaddingBottom = ud(0,10), PaddingLeft = ud(0,10), PaddingRight = ud(0,10)}, box)
			list(box, 6)
			label(box, title, u2(1,0,0,18), nil, {Font = Enum.Font.GothamBold, TextColor3 = T.gold})
			table.insert(tab.window.sections, box)
			return setmetatable({body = box, window = tab.window}, Section)
		end
		return sub
	end
	return tab
end

function Window:Notify(text)
	local n = round(new("TextLabel", {Size = u2(0,240,0,40), Position = u2(1,10,1,-60), BackgroundColor3 = T.side,
		Text = "🎁 " .. text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.snow, TextWrapped = true}, self.gui), 8)
	new("UIStroke", {Color = T.gold}, n)
	tween(n, 0.3, {Position = u2(1,-250,1,-60)})
	task.delay(2.5, function()
		tween(n, 0.3, {Position = u2(1,10,1,-60)}).Completed:Wait()
		n:Destroy()
	end)
end

function Lib:CreateWindow(opt)
	opt = opt or {}
	if opt.Intro ~= false then intro(opt.Title or "Zin07", opt.ThunderSound) end
	local self_ = setmetatable({connections = {}, tabs = {}, order = 0, sections = {}, binds = {}}, Window)
	local gui = new("ScreenGui", {Name = "Zin07Menu", ResetOnSpawn = false, DisplayOrder = 50}, player:WaitForChild("PlayerGui"))
	local main = round(new("Frame", {Size = u2(0,700,0,460), Position = u2(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5),
		BackgroundColor3 = T.bg, ClipsDescendants = true}, gui), 12)
	new("UIStroke", {Color = T.gold, Thickness = 2}, main)
	local view = workspace.CurrentCamera.ViewportSize
	local fit = math.min(1, view.X / 720, view.Y / 520)
	local scale = new("UIScale", {Scale = fit * 0.7}, main)
	tween(scale, 0.35, {Scale = fit}, Enum.EasingStyle.Back)

	local side = new("Frame", {Size = u2(0,170,1,0), BackgroundColor3 = T.side}, main)
	round(side, 12)
	label(side, "Zin07", u2(1,-20,0,34), u2(0,14,0,14), {Font = Enum.Font.LuckiestGuy, TextSize = 30})
	label(side, opt.Subtitle or "Beauty VIP Pro", u2(1,-20,0,16), u2(0,14,0,46), {TextColor3 = T.gold, TextSize = 11})
	local sidebar = new("ScrollingFrame", {Size = u2(1,-20,1,-124), Position = u2(0,10,0,72), BackgroundTransparency = 1,
		CanvasSize = u2(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0}, side)
	list(sidebar, 4)
	label(side, "🎅 " .. player.DisplayName .. "\nVIP member", u2(1,-20,0,36), u2(0,12,1,-46), {TextSize = 12})
	self_.gui, self_.main, self_.sidebar = gui, main, sidebar

	local search = round(new("TextBox", {Size = u2(0,150,0,30), Position = u2(1,-160,0,14), BackgroundColor3 = T.panel,
		Text = "", PlaceholderText = "🔍 Search", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.snow, ClearTextOnFocus = false}, main), 6)
	search:GetPropertyChangedSignal("Text"):Connect(function()
		local q = search.Text:lower()
		for _, box in ipairs(self_.sections) do
			for _, c in ipairs(box:GetChildren()) do
				if c:IsA("Frame") or c:IsA("TextButton") then
					local t = c:IsA("TextButton") and c or c:FindFirstChildWhichIsA("TextLabel", true)
					if t then c.Visible = q == "" or t.Text:lower():find(q, 1, true) ~= nil end
				end
			end
		end
	end)
	function self_:SetScale(percent) scale.Scale = fit * percent / 100 end

	-- string lights
	local lights = {}
	local bulbColors = {T.accent, rgb(60,200,110), T.gold, rgb(100,190,255)}
	for i = 1, 30 do
		lights[i] = round(new("Frame", {Size = u2(0,7,0,9), Position = u2(0, i*23 - 12, 0, 1), ZIndex = 10,
			BackgroundColor3 = bulbColors[i % 4 + 1]}, main), 4)
	end
	-- falling snow
	local flakes = {}
	for i = 1, 35 do
		local f = label(main, "•", u2(0,10,0,10), nil, {TextSize = math.random(10,22), TextTransparency = 0.45, ZIndex = 9})
		flakes[i] = {f = f, x = math.random(), y = math.random(), v = math.random(5,14)/100}
	end
	local clock = 0
	self_:_connect(RunService.Heartbeat, function(dt)
		clock += dt
		for _, s in ipairs(flakes) do
			s.y = (s.y + s.v * dt) % 1
			s.f.Position = u2(s.x + math.sin(clock + s.x*10) * 0.01, 0, s.y, 0)
		end
		for i, l in ipairs(lights) do
			l.BackgroundTransparency = (math.floor(clock*2) + i) % 2 == 0 and 0 or 0.6
		end
	end)

	-- drag (sidebar)
	local dragStart, startPos
	side.InputBegan:Connect(function(i) if isPress(i) then dragStart, startPos = i.Position, main.Position end end)
	self_:_connect(UIS.InputChanged, function(i)
		if dragStart and isMove(i) then
			local d = i.Position - dragStart
			main.Position = u2(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	self_:_connect(UIS.InputEnded, function(i) if isPress(i) then dragStart = nil end end)

	-- open/close: RightShift or the tree button (mobile)
	local open = button(gui, "🎄", u2(0,44,0,44), u2(0,12,0.4,0), T.side)
	open.TextSize = 24
	open.Activated:Connect(function() main.Visible = not main.Visible end)
	self_:_connect(UIS.InputBegan, function(i, processed)
		if not processed and i.KeyCode == (opt.ToggleKey or Enum.KeyCode.RightShift) then main.Visible = not main.Visible end
	end)
	return self_
end

---------------- HUD ----------------
local function hud(window, pos)
	local l = round(new("TextLabel", {Position = pos, AutomaticSize = Enum.AutomaticSize.XY, BackgroundColor3 = T.side,
		Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.snow, TextXAlignment = Enum.TextXAlignment.Left, Visible = false}, window.gui), 6)
	new("UIPadding", {PaddingTop = ud(0,6), PaddingBottom = ud(0,6), PaddingLeft = ud(0,10), PaddingRight = ud(0,10)}, l)
	return l
end
function Window:Watermark(on)
	if not self.mark then
		self.mark = hud(self, u2(0,12,0,60))
		self:_connect(RunService.Heartbeat, function(dt)
			self.mark.Text = string.format("🎄 Zin07 | %d FPS | %d ms", math.floor(1/dt), math.floor(player:GetNetworkPing()*1000))
		end)
	end
	self.mark.Visible = on
end
function Window:KeybindList(on)
	if not self.keys then
		self.keys = hud(self, u2(0,12,0,100))
		self:_connect(RunService.Heartbeat, function()
			local lines = {"Keybinds"}
			for _, b in ipairs(self.binds) do
				local k = b.get()
				if k then table.insert(lines, b.name .. " [" .. k.Name .. "]") end
			end
			self.keys.Text = table.concat(lines, "\n")
		end)
	end
	self.keys.Visible = on
end

---------------- PROFILES (kept for this session) ----------------
local profiles = {}
function Lib:SaveProfile(name)
	local copy = {}
	for k, v in pairs(self.Flags) do
		if k:sub(1,1) ~= "_" then copy[k] = type(v) == "table" and table.clone(v) or v end
	end
	profiles[name] = copy
end
function Lib:DeleteProfile(name) profiles[name] = nil end
function Lib:GetProfiles()
	local names = {}
	for name in pairs(profiles) do table.insert(names, name) end
	table.sort(names)
	return names
end
function Lib:Reset()
	for flag, v in pairs(self.Defaults) do
		if flag:sub(1,1) ~= "_" then self.Setters[flag](v) end
	end
end
function Lib:LoadProfile(name)
	if not profiles[name] then return false end
	for flag, v in pairs(profiles[name]) do
		if self.Setters[flag] then self.Setters[flag](v) end
	end
	return true
end

return Lib
