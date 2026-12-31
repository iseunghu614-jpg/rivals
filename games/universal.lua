--!nonstrict
print("[egen] universal v3")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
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

local S = {
	Esp = false, Aimbot = false, AimFov = 120,
	Speed = false, SpeedVal = 16, BaseSpeed = 16,
	Jump = false, JumpVal = 50, BaseJump = 50,
	Fly = false, Noclip = false,
}

local function char() return LP.Character end
local function hrp() local c=char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=char() return c and c:FindFirstChildOfClass("Humanoid") end

local function captureBase()
	local h = hum()
	if h then
		if not S.Speed then S.BaseSpeed = h.WalkSpeed end
		if not S.Jump then S.BaseJump = h.JumpPower end
	end
end
pcall(captureBase)
LP.CharacterAdded:Connect(function()
	task.wait(0.3)
	pcall(captureBase)
	-- reapply if still on
end)

local folder = Instance.new("Folder")
folder.Name = "EgenESP"
pcall(function() if gethui then folder.Parent = gethui() end end)
if not folder.Parent then pcall(function() folder.Parent = game:GetService("CoreGui") end) end
if not folder.Parent then folder.Parent = LP:WaitForChild("PlayerGui") end

local HL = {}
local function clearEsp()
	for p,h in pairs(HL) do pcall(function() h:Destroy() end) HL[p]=nil end
end

local function tickEsp()
	if not S.Esp then clearEsp() return end
	for _,p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local h = HL[p]
			if not h or not h.Parent then
				h = Instance.new("Highlight")
				h.FillColor = Color3.fromRGB(80,160,255)
				h.OutlineColor = Color3.fromRGB(255,255,255)
				h.FillTransparency = 0.55
				h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				h.Parent = folder
				HL[p] = h
			end
			h.Adornee = p.Character
		end
	end
	for p,h in pairs(HL) do
		if not p.Parent or not p.Character or not S.Esp then
			pcall(function() h:Destroy() end) HL[p]=nil
		end
	end
end

local function closestInFov()
	local center = Cam.ViewportSize/2
	local best, bestD = nil, S.AimFov
	for _,p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local head = p.Character:FindFirstChild("Head")
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if head and h and h.Health > 0 then
				local sp, on = Cam:WorldToViewportPoint(head.Position)
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X,sp.Y)-center).Magnitude
					if d < bestD then bestD, best = d, head end
				end
			end
		end
	end
	return best
end

local flyBV
local function stopFly()
	if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
	local h = hum()
	if h then h.PlatformStand = false end
end
local function setFly(on)
	S.Fly = on == true
	stopFly()
	if not S.Fly then return end
	local r = hrp()
	local h = hum()
	if not r then return end
	if h then h.PlatformStand = true end
	flyBV = Instance.new("BodyVelocity")
	flyBV.MaxForce = Vector3.new(1e5,1e5,1e5)
	flyBV.Velocity = Vector3.zero
	flyBV.Parent = r
end

local noclipConn
local function setNoclip(on)
	S.Noclip = on == true
	if noclipConn then noclipConn:Disconnect() noclipConn = nil end
	-- restore collide when off
	local c = char()
	if c and not S.Noclip then
		for _,part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.CanCollide = true
			end
		end
	end
	if not S.Noclip then return end
	noclipConn = RunService.Stepped:Connect(function()
		if not S.Noclip then return end
		local ch = char()
		if not ch then return end
		for _,part in ipairs(ch:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end)
end

local function setSpeed(on)
	S.Speed = on == true
	local h = hum()
	if not h then return end
	if S.Speed then
		h.WalkSpeed = S.SpeedVal
	else
		h.WalkSpeed = S.BaseSpeed or 16
	end
end

local function setJump(on)
	S.Jump = on == true
	local h = hum()
	if not h then return end
	pcall(function() h.UseJumpPower = true end)
	if S.Jump then
		h.JumpPower = S.JumpVal
	else
		h.JumpPower = S.BaseJump or 50
	end
end

RunService.RenderStepped:Connect(function()
	if S.Esp then tickEsp() end
	if S.Aimbot and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local t = closestInFov()
		if t then Cam.CFrame = CFrame.new(Cam.CFrame.Position, t.Position) end
	end
	local h = hum()
	if h and S.Speed then h.WalkSpeed = S.SpeedVal end
	if h and S.Jump then h.JumpPower = S.JumpVal end
end)

RunService.Heartbeat:Connect(function()
	if S.Fly and flyBV and flyBV.Parent then
		local dir = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
		flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.zero
	end
end)

pcall(function()
	for _,g in ipairs(LP.PlayerGui:GetChildren()) do
		if g.Name:lower():find("rayfield") then g:Destroy() end
	end
end)

local Window = UI.CreateWindow({ Title = "egen hub · Universal", Accent = Color3.fromRGB(74,158,255) })
local Combat = Window:AddTab("Combat")
Combat:AddSection("Aim")
Combat:AddToggle({ Title = "Aimbot (RMB)", Default = false, Callback = function(v) S.Aimbot = v end })
Combat:AddSlider({ Title = "Aim FOV", Min = 20, Max = 400, Default = 120, Callback = function(v) S.AimFov = v end })
Combat:AddSection("ESP")
Combat:AddToggle({ Title = "ESP", Default = false, Callback = function(v)
	S.Esp = v
	if not v then clearEsp() end
end })

local Move = Window:AddTab("Movement")
Move:AddToggle({ Title = "Speed", Default = false, Callback = function(v) setSpeed(v) end })
Move:AddSlider({ Title = "WalkSpeed", Min = 16, Max = 200, Default = 24, Callback = function(v)
	S.SpeedVal = v
	if S.Speed then local h=hum() if h then h.WalkSpeed=v end end
end })
Move:AddToggle({ Title = "JumpPower", Default = false, Callback = function(v) setJump(v) end })
Move:AddSlider({ Title = "Jump", Min = 50, Max = 200, Default = 50, Callback = function(v)
	S.JumpVal = v
	if S.Jump then local h=hum() if h then h.JumpPower=v end end
end })
Move:AddToggle({ Title = "Fly", Default = false, Callback = function(v) setFly(v) end })
Move:AddToggle({ Title = "Noclip", Default = false, Callback = function(v) setNoclip(v) end })

local Misc = Window:AddTab("Misc")
Misc:AddParagraph({ Title = "Keys", Content = "- or RightShift = hide · + = show · Delete / X = close" })
Misc:AddButton({ Title = "Destroy UI", Callback = function()
	S.Esp=false; S.Aimbot=false; setFly(false); setNoclip(false); setSpeed(false); setJump(false); clearEsp()
	Window:Destroy()
end })

print("[egen] universal ready")
