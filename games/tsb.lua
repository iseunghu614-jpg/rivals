--!nonstrict
print("[egen] tsb solix")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera
-- egen Solix-style UI + glass anim
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local M = {}
M._wins = {}

local function tween(o, t, props, style)
	style = style or Enum.EasingStyle.Quint
	pcall(function()
		TweenService:Create(o, TweenInfo.new(t, style, Enum.EasingDirection.Out), props):Play()
	end)
end

local function parentGui(gui)
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 99990
	local ok = false
	pcall(function() if gethui then gui.Parent = gethui() ok = gui.Parent ~= nil end end)
	if not ok then pcall(function() gui.Parent = game:GetService("CoreGui") ok = gui.Parent ~= nil end) end
	if not ok then gui.Parent = PG end
end

function M.CreateWindow(opts)
	opts = opts or {}
	local title = opts.Title or "egen hub"
	local accent = opts.Accent or Color3.fromRGB(74, 158, 255)

	local gui = Instance.new("ScreenGui")
	gui.Name = "EgenSolixUI"
	parentGui(gui)

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.fromOffset(0, 0)
	root.Position = UDim2.new(0.5, 0, 0.5, 0)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ClipsDescendants = true
	root.Parent = gui
	Instance.new("UICorner", root).CornerRadius = UDim.new(0, 12)
	local stroke = Instance.new("UIStroke", root)
	stroke.Color = accent
	stroke.Thickness = 1.2
	stroke.Transparency = 1

	-- open anim
	tween(root, 0.45, { Size = UDim2.fromOffset(640, 440), BackgroundTransparency = 0.06 })
	tween(stroke, 0.45, { Transparency = 0.4 })

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 42)
	top.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	top.BackgroundTransparency = 0.12
	top.BorderSizePixel = 0
	top.Parent = root
	Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)

	local titleL = Instance.new("TextLabel")
	titleL.BackgroundTransparency = 1
	titleL.Position = UDim2.fromOffset(16, 0)
	titleL.Size = UDim2.new(1, -120, 1, 0)
	titleL.Font = Enum.Font.GothamBold
	titleL.TextSize = 15
	titleL.TextXAlignment = Enum.TextXAlignment.Left
	titleL.TextColor3 = Color3.fromRGB(235, 240, 255)
	titleL.Text = title
	titleL.Parent = top

	local function mkBtn(txt, xOff, bg)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(28, 28)
		b.Position = UDim2.new(1, xOff, 0.5, -14)
		b.BackgroundColor3 = bg
		b.Text = txt
		b.TextColor3 = Color3.fromRGB(230, 230, 240)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 14
		b.AutoButtonColor = true
		b.Parent = top
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		return b
	end

	local minBtn = mkBtn("-", -68, Color3.fromRGB(40, 44, 56))
	local closeBtn = mkBtn("X", -34, Color3.fromRGB(50, 36, 40))

	local side = Instance.new("Frame")
	side.Size = UDim2.new(0, 132, 1, -52)
	side.Position = UDim2.fromOffset(10, 48)
	side.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	side.BackgroundTransparency = 0.15
	side.BorderSizePixel = 0
	side.Parent = root
	Instance.new("UICorner", side).CornerRadius = UDim.new(0, 8)
	local sideList = Instance.new("UIListLayout", side)
	sideList.Padding = UDim.new(0, 6)
	sideList.SortOrder = Enum.SortOrder.LayoutOrder
	local sidePad = Instance.new("UIPadding", side)
	sidePad.PaddingTop = UDim.new(0, 8)
	sidePad.PaddingLeft = UDim.new(0, 8)
	sidePad.PaddingRight = UDim.new(0, 8)

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -156, 1, -60)
	content.Position = UDim2.fromOffset(148, 50)
	content.BackgroundTransparency = 1
	content.Parent = root

	local pages, tabBtns, current = {}, {}, nil
	local hidden = false

	local function showPage(name)
		current = name
		for n, p in pairs(pages) do
			p.Visible = (n == name)
			if n == name then
				p.CanvasPosition = Vector2.zero
			end
		end
		for n, b in pairs(tabBtns) do
			if n == name then
				tween(b, 0.2, { BackgroundColor3 = accent, BackgroundTransparency = 0 })
				b.TextColor3 = Color3.fromRGB(10, 16, 28)
			else
				tween(b, 0.2, { BackgroundColor3 = Color3.fromRGB(28, 34, 46), BackgroundTransparency = 0 })
				b.TextColor3 = Color3.fromRGB(200, 210, 230)
			end
		end
	end

	local win = { Gui = gui, Root = root, Accent = accent, _flags = {} }

	function win:SetVisible(v)
		hidden = not v
		if v then
			root.Visible = true
			root.Size = UDim2.fromOffset(0, 0)
			root.BackgroundTransparency = 1
			stroke.Transparency = 1
			tween(root, 0.35, { Size = UDim2.fromOffset(640, 440), BackgroundTransparency = 0.06 })
			tween(stroke, 0.35, { Transparency = 0.4 })
		else
			tween(root, 0.25, { Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 })
			tween(stroke, 0.25, { Transparency = 1 })
			task.delay(0.28, function()
				if hidden then root.Visible = false end
			end)
		end
	end

	function win:Destroy()
		tween(root, 0.25, { Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 })
		task.delay(0.28, function() pcall(function() gui:Destroy() end) end)
	end

	minBtn.MouseButton1Click:Connect(function()
		win:SetVisible(false)
	end)
	closeBtn.MouseButton1Click:Connect(function()
		win:Destroy()
	end)

	function win:AddTab(name)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 34)
		btn.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
		btn.Text = name
		btn.Font = Enum.Font.GothamMedium
		btn.TextSize = 13
		btn.TextColor3 = Color3.fromRGB(200, 210, 230)
		btn.Parent = side
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
		tabBtns[name] = btn

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = content
		local layout = Instance.new("UIListLayout", page)
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		local pad = Instance.new("UIPadding", page)
		pad.PaddingRight = UDim.new(0, 6)
		pages[name] = page

		btn.MouseButton1Click:Connect(function() showPage(name) end)
		if not current then showPage(name) end

		local tab = { Page = page }

		function tab:AddSection(text)
			local lab = Instance.new("TextLabel")
			lab.Size = UDim2.new(1, 0, 0, 22)
			lab.BackgroundTransparency = 1
			lab.Font = Enum.Font.GothamBold
			lab.TextSize = 13
			lab.TextColor3 = accent
			lab.TextXAlignment = Enum.TextXAlignment.Left
			lab.Text = text
			lab.Parent = page
		end

		function tab:AddToggle(o)
			o = o or {}
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 38)
			row.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
			row.BackgroundTransparency = 0.1
			row.BorderSizePixel = 0
			row.Parent = page
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
			local lab = Instance.new("TextLabel")
			lab.BackgroundTransparency = 1
			lab.Position = UDim2.fromOffset(12, 0)
			lab.Size = UDim2.new(1, -70, 1, 0)
			lab.Font = Enum.Font.Gotham
			lab.TextSize = 13
			lab.TextColor3 = Color3.fromRGB(230, 235, 245)
			lab.TextXAlignment = Enum.TextXAlignment.Left
			lab.Text = o.Title or "Toggle"
			lab.Parent = row
			local state = o.Default == true
			local sw = Instance.new("TextButton")
			sw.Size = UDim2.fromOffset(46, 24)
			sw.Position = UDim2.new(1, -56, 0.5, -12)
			sw.BackgroundColor3 = state and accent or Color3.fromRGB(50, 56, 70)
			sw.Text = ""
			sw.Parent = row
			Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)
			local knob = Instance.new("Frame")
			knob.Size = UDim2.fromOffset(18, 18)
			knob.Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
			knob.BackgroundColor3 = Color3.fromRGB(245, 248, 255)
			knob.BorderSizePixel = 0
			knob.Parent = sw
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
			sw.MouseButton1Click:Connect(function()
				state = not state
				tween(sw, 0.18, { BackgroundColor3 = state and accent or Color3.fromRGB(50, 56, 70) })
				tween(knob, 0.18, { Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9) })
				if o.Callback then pcall(o.Callback, state) end
			end)
		end

		function tab:AddSlider(o)
			o = o or {}
			local min, max = o.Min or 0, o.Max or 100
			local val = o.Default or min
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 54)
			row.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
			row.BackgroundTransparency = 0.1
			row.BorderSizePixel = 0
			row.Parent = page
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
			local lab = Instance.new("TextLabel")
			lab.BackgroundTransparency = 1
			lab.Position = UDim2.fromOffset(12, 6)
			lab.Size = UDim2.new(1, -24, 0, 18)
			lab.Font = Enum.Font.Gotham
			lab.TextSize = 13
			lab.TextColor3 = Color3.fromRGB(230, 235, 245)
			lab.TextXAlignment = Enum.TextXAlignment.Left
			lab.Text = (o.Title or "Slider") .. ": " .. tostring(val)
			lab.Parent = row
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1, -24, 0, 8)
			bar.Position = UDim2.fromOffset(12, 34)
			bar.BackgroundColor3 = Color3.fromRGB(40, 46, 60)
			bar.BorderSizePixel = 0
			bar.Parent = row
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
			local fill = Instance.new("Frame")
			fill.Size = UDim2.new((val - min) / math.max(max - min, 1), 0, 1, 0)
			fill.BackgroundColor3 = accent
			fill.BorderSizePixel = 0
			fill.Parent = bar
			Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
			local dragging = false
			local function setFromX(x)
				local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
				val = math.floor(min + (max - min) * rel + 0.5)
				fill.Size = UDim2.new(rel, 0, 1, 0)
				lab.Text = (o.Title or "Slider") .. ": " .. tostring(val)
				if o.Callback then pcall(o.Callback, val) end
			end
			bar.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					setFromX(i.Position.X)
				end
			end)
			UIS.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
			UIS.InputChanged:Connect(function(i)
				if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
					setFromX(i.Position.X)
				end
			end)
		end

		function tab:AddButton(o)
			o = o or {}
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 36)
			b.BackgroundColor3 = accent
			b.Text = o.Title or "Button"
			b.Font = Enum.Font.GothamBold
			b.TextSize = 13
			b.TextColor3 = Color3.fromRGB(10, 16, 28)
			b.Parent = page
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
			b.MouseButton1Click:Connect(function()
				if o.Callback then pcall(o.Callback) end
			end)
		end

		function tab:AddParagraph(o)
			o = o or {}
			local lab = Instance.new("TextLabel")
			lab.Size = UDim2.new(1, 0, 0, 44)
			lab.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
			lab.BackgroundTransparency = 0.1
			lab.BorderSizePixel = 0
			lab.Font = Enum.Font.Gotham
			lab.TextSize = 12
			lab.TextColor3 = Color3.fromRGB(180, 190, 210)
			lab.TextXAlignment = Enum.TextXAlignment.Left
			lab.TextYAlignment = Enum.TextYAlignment.Top
			lab.TextWrapped = true
			lab.Text = (o.Title and (o.Title .. "\n") or "") .. (o.Content or "")
			lab.Parent = page
			Instance.new("UICorner", lab).CornerRadius = UDim.new(0, 8)
			local pad2 = Instance.new("UIPadding", lab)
			pad2.PaddingLeft = UDim.new(0, 10)
			pad2.PaddingTop = UDim.new(0, 6)
		end

		return tab
	end

	-- drag
	local dragging, dragStart, startPos
	top.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = i.Position
			startPos = root.Position
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)

	UIS.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.Minus or input.KeyCode == Enum.KeyCode.KeypadMinus then
			win:SetVisible(hidden)
		elseif input.KeyCode == Enum.KeyCode.Equals or input.KeyCode == Enum.KeyCode.KeypadPlus then
			win:SetVisible(true)
		elseif input.KeyCode == Enum.KeyCode.Delete then
			win:Destroy()
		end
	end)

	table.insert(M._wins, win)
	return win
end


local UI = M

local S = { AutoBlock=false, BlockRange=14, Esp=false, AutoFarm=false, FarmRange=60, ComboRunning=false }

local function keyTap(k, hold)
	pcall(function()
		VIM:SendKeyEvent(true, k, false, game)
		task.wait(hold or 0.05)
		VIM:SendKeyEvent(false, k, false, game)
	end)
end
local function m1(hold)
	pcall(function()
		VIM:SendMouseButtonEvent(0,0,0,true,game,1)
		task.wait(hold or 0.045)
		VIM:SendMouseButtonEvent(0,0,0,false,game,1)
	end)
end
local function m1x(n, gap)
	for _=1,(n or 1) do m1(0.045) task.wait(gap or 0.27) end
end
local function dash() keyTap(Enum.KeyCode.Q, 0.07) end
local function hrp() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end

local function nearest(maxd)
	local me=hrp(); if not me then return end
	local best,bd=nil,maxd or 1e9
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local r=p.Character:FindFirstChild("HumanoidRootPart")
			local h=p.Character:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health>0 then
				local d=(r.Position-me.Position).Magnitude
				if d<bd then bd,best=d,p end
			end
		end
	end
	return best,bd
end

local function runBasicCombo()
	if S.ComboRunning then return end
	S.ComboRunning = true
	pcall(function() m1x(4,0.26) dash() task.wait(0.15) m1x(3,0.26) end)
	S.ComboRunning = false
end

UIS.InputBegan:Connect(function(i,gp)
	if gp then return end
	if i.KeyCode==Enum.KeyCode.C then runBasicCombo() end
end)

local folder=Instance.new("Folder")
folder.Name="EgenTSBESP"
pcall(function() if gethui then folder.Parent=gethui() end end)
if not folder.Parent then pcall(function() folder.Parent=game:GetService("CoreGui") end) end
if not folder.Parent then folder.Parent=LP:WaitForChild("PlayerGui") end
local HL={}
local function clearEsp()
	for p,h in pairs(HL) do pcall(function() h:Destroy() end) HL[p]=nil end
end
RunService.RenderStepped:Connect(function()
	if not S.Esp then clearEsp() return end
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local h=HL[p]
			if not h or not h.Parent then
				h=Instance.new("Highlight")
				h.FillColor=Color3.fromRGB(220,70,80)
				h.OutlineColor=Color3.fromRGB(255,255,255)
				h.FillTransparency=0.55
				h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
				h.Parent=folder
				HL[p]=h
			end
			h.Adornee=p.Character
		end
	end
	for p,h in pairs(HL) do
		if not p.Parent or not p.Character or not S.Esp then pcall(function() h:Destroy() end) HL[p]=nil end
	end
end)

local blockConns={}
local lastBlock=0
local function pressF()
	if tick()-lastBlock<0.12 then return end
	lastBlock=tick()
	keyTap(Enum.KeyCode.F,0.32)
end
local function hookPlr(plr, character)
	if plr==LP then return end
	local humanoid=character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	local c=humanoid.AnimationPlayed:Connect(function(track)
		if not S.AutoBlock then return end
		local n=string.lower(tostring(track.Name))
		if n:find("idle") or n:find("walk") or n:find("run") then return end
		local me, root = hrp(), character:FindFirstChild("HumanoidRootPart")
		if not me or not root then return end
		if (root.Position-me.Position).Magnitude > S.BlockRange then return end
		pressF()
	end)
	table.insert(blockConns,c)
end
local function rehookBlock()
	for _,c in ipairs(blockConns) do pcall(function() c:Disconnect() end) end
	table.clear(blockConns)
	if not S.AutoBlock then return end
	for _,p in ipairs(Players:GetPlayers()) do
		if p.Character then hookPlr(p,p.Character) end
	end
end

local farmConn
local lastM1=0
local function setFarm(on)
	S.AutoFarm = on==true
	if farmConn then farmConn:Disconnect() farmConn=nil end
	if not S.AutoFarm then return end
	farmConn = RunService.RenderStepped:Connect(function()
		if not S.AutoFarm or S.ComboRunning then return end
		local me=hrp(); if not me then return end
		local tgt=select(1,nearest(S.FarmRange))
		if not tgt or not tgt.Character then return end
		local tr=tgt.Character:FindFirstChild("HumanoidRootPart")
		if not tr then return end
		pcall(function() me.CFrame = tr.CFrame * CFrame.new(0,0,3.2) end)
		if tick()-lastM1>0.18 then lastM1=tick() m1(0.04) end
	end)
end

local Window = UI.CreateWindow({ Title = "egen hub · TSB", Accent = Color3.fromRGB(230, 180, 80) })
local Combat = Window:AddTab("Combat")
Combat:AddToggle({ Title = "Auto Block", Default = false, Callback = function(v)
	S.AutoBlock = v
	rehookBlock()
end })
Combat:AddSlider({ Title = "Block Range", Min = 6, Max = 25, Default = 14, Callback = function(v) S.BlockRange=v end })
Combat:AddToggle({ Title = "ESP", Default = false, Callback = function(v) S.Esp=v if not v then clearEsp() end end })
Combat:AddToggle({ Title = "Auto Farm", Default = false, Callback = function(v) setFarm(v) end })
Combat:AddSlider({ Title = "Farm Range", Min = 20, Max = 150, Default = 60, Callback = function(v) S.FarmRange=v end })
Combat:AddButton({ Title = "Run Combo (C)", Callback = runBasicCombo })
local Misc = Window:AddTab("Misc")
Misc:AddParagraph({ Title = "Keys", Content = "C = combo · - hide · + show · Delete close" })
print("[egen] tsb ready")
