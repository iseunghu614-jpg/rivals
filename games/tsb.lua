--!nonstrict
print("[egen] tsb KR expand list")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

local Glass = loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()


local function egenAttachClose(Window, onKill)
	task.defer(function()
		task.wait(0.4)
		local gui = Window and Window.Gui
		if not gui then
			pcall(function()
				local host = (gethui and gethui()) or game:GetService("CoreGui")
				for _, g in ipairs(host:GetChildren()) do
					if g:IsA("ScreenGui") and g:FindFirstChild("Minimize", true) then
						gui = g
						break
					end
				end
			end)
		end
		if not gui then return end
		local minBtn = gui:FindFirstChild("Minimize", true)
		local rootFrm = gui:FindFirstChild("Root", true) or (minBtn and minBtn.Parent)
		if not rootFrm or not minBtn then return end
		if rootFrm:FindFirstChild("EgenCloseX") then return end

		local accent = Color3.fromRGB(120, 190, 255)
		pcall(function()
			if Window.Accent then accent = Window.Accent end
			if Window._color then accent = Window._color end
		end)

		local x = Instance.new("TextButton")
		x.Name = "EgenCloseX"
		x.Size = UDim2.fromOffset(34, 34)
		x.AnchorPoint = Vector2.new(0.5, 0.5)
		x.Position = UDim2.new(minBtn.Position.X.Scale, minBtn.Position.X.Offset - 40, minBtn.Position.Y.Scale, minBtn.Position.Y.Offset)
		x.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		x.BackgroundTransparency = 0.86
		x.Text = ""
		x.AutoButtonColor = false
		x.ZIndex = (minBtn.ZIndex or 1) + 2
		x.Parent = rootFrm
		Instance.new("UICorner", x).CornerRadius = UDim.new(1, 0)

		-- X drawn as two lines (cleaner than text)
		local function arm(rot)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromOffset(14, 2)
			f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			f.BackgroundTransparency = 0.1
			f.BorderSizePixel = 0
			f.Rotation = rot
			f.Parent = x
			Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
		end
		arm(45)
		arm(-45)

		minBtn:GetPropertyChangedSignal("Position"):Connect(function()
			x.Position = UDim2.new(minBtn.Position.X.Scale, minBtn.Position.X.Offset - 40, minBtn.Position.Y.Scale, minBtn.Position.Y.Offset)
		end)

		local function ask()
			local host = gui.Parent or (gethui and gethui()) or game:GetService("CoreGui")
			if host:FindFirstChild("EgenCloseAsk") then
				host.EgenCloseAsk:Destroy()
			end
			local sg = Instance.new("ScreenGui")
			sg.Name = "EgenCloseAsk"
			sg.DisplayOrder = 100000
			sg.ResetOnSpawn = false
			sg.Parent = host

			local dim = Instance.new("Frame")
			dim.Size = UDim2.fromScale(1, 1)
			dim.BackgroundColor3 = Color3.fromRGB(0, 2, 25)
			dim.BackgroundTransparency = 0.35
			dim.BorderSizePixel = 0
			dim.Parent = sg

			local card = Instance.new("Frame")
			card.AnchorPoint = Vector2.new(0.5, 0.5)
			card.Position = UDim2.fromScale(0.5, 0.5)
			card.Size = UDim2.fromOffset(0, 0)
			card.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
			card.BackgroundTransparency = 0.06
			card.BorderSizePixel = 0
			card.Parent = dim
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)

			local stroke = Instance.new("UIStroke", card)
			stroke.Color = accent
			stroke.Thickness = 1.2
			stroke.Transparency = 0.55

			local title = Instance.new("TextLabel")
			title.BackgroundTransparency = 1
			title.Position = UDim2.fromOffset(22, 22)
			title.Size = UDim2.new(1, -44, 0, 28)
			title.Font = Enum.Font.GothamBold
			title.TextSize = 18
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.TextColor3 = Color3.fromRGB(245, 248, 255)
			title.Text = "종료할까요?"
			title.TextTransparency = 1
			title.Parent = card

			local desc = Instance.new("TextLabel")
			desc.BackgroundTransparency = 1
			desc.Position = UDim2.fromOffset(22, 54)
			desc.Size = UDim2.new(1, -44, 0, 40)
			desc.Font = Enum.Font.Gotham
			desc.TextSize = 13
			desc.TextXAlignment = Enum.TextXAlignment.Left
			desc.TextYAlignment = Enum.TextYAlignment.Top
			desc.TextWrapped = true
			desc.TextColor3 = Color3.fromRGB(180, 195, 220)
			desc.Text = "egen hub를 완전히 종료합니다. 숨기려면 − 버튼을 사용하세요."
			desc.TextTransparency = 1
			desc.Parent = card

			local yes = Instance.new("TextButton")
			yes.Size = UDim2.fromOffset(130, 40)
			yes.Position = UDim2.fromOffset(22, 112)
			yes.BackgroundColor3 = accent
			yes.BackgroundTransparency = 0.15
			yes.Text = "종료"
			yes.Font = Enum.Font.GothamBold
			yes.TextSize = 14
			yes.TextColor3 = Color3.fromRGB(10, 16, 28)
			yes.AutoButtonColor = true
			yes.Parent = card
			Instance.new("UICorner", yes).CornerRadius = UDim.new(0, 12)

			local no = Instance.new("TextButton")
			no.Size = UDim2.fromOffset(130, 40)
			no.Position = UDim2.fromOffset(168, 112)
			no.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			no.BackgroundTransparency = 0.88
			no.Text = "취소"
			no.Font = Enum.Font.GothamBold
			no.TextSize = 14
			no.TextColor3 = Color3.fromRGB(230, 238, 255)
			no.AutoButtonColor = true
			no.Parent = card
			Instance.new("UICorner", no).CornerRadius = UDim.new(0, 12)

			-- open anim
			local TS = game:GetService("TweenService")
			local function tw(o, ti, props)
				TS:Create(o, TweenInfo.new(ti, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
			end
			tw(card, 0.35, { Size = UDim2.fromOffset(320, 170), BackgroundTransparency = 0.04 })
			task.delay(0.05, function()
				tw(title, 0.25, { TextTransparency = 0 })
				tw(desc, 0.3, { TextTransparency = 0.1 })
			end)

			yes.MouseButton1Click:Connect(function()
				pcall(onKill)
				pcall(function()
					if Window.Destroy then Window:Destroy() end
				end)
				sg:Destroy()
			end)
			no.MouseButton1Click:Connect(function()
				tw(card, 0.2, { Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 })
				task.delay(0.22, function()
					sg:Destroy()
				end)
			end)
		end

		x.MouseButton1Click:Connect(ask)
	end)
end


local Window = Glass.new({
	Title = "egen hub · 가강전",
	KeyCode = Enum.KeyCode.LeftAlt,
	Width = 760,
	Height = 580,
})

local S = {
	AutoBlock = false, BlockRange = 14, Esp = false,
	AutoFarm = false, FarmRange = 60, ComboRunning = false,
	CharIndex = 1, ComboIndex = 1,
	CharOpen = false, ComboOpen = false,
}

local CHARS = {
	{ name = "사이타마", combos = {
		{ name = "기본 콤보", steps = { "m1x4", "dash", "m1x3" } },
		{ name = "연속 타격", steps = { "m1x5", "dash", "m1x2" } },
	}},
	{ name = "가로우", combos = {
		{ name = "한방 흐름", steps = { "m1x3", "dash", "m1x4", "skill1" } },
		{ name = "압박", steps = { "dash", "m1x4", "m1x2" } },
	}},
	{ name = "제노스", combos = {
		{ name = "화력", steps = { "m1x4", "skill1", "dash", "m1x3" } },
		{ name = "기본", steps = { "m1x3", "dash", "m1x3" } },
	}},
	{ name = "소닉", combos = {
		{ name = "기습", steps = { "dash", "m1x4", "dash", "m1x2" } },
		{ name = "기본", steps = { "m1x4", "dash", "m1x3" } },
	}},
	{ name = "태진", combos = {
		{ name = "기본", steps = { "m1x4", "dash", "m1x3" } },
	}},
	{ name = "메탈 뱃", combos = {
		{ name = "강타", steps = { "m1x3", "skill1", "m1x3" } },
	}},
}

local function keyTap(k, hold)
	pcall(function()
		VIM:SendKeyEvent(true, k, false, game)
		task.wait(hold or 0.05)
		VIM:SendKeyEvent(false, k, false, game)
	end)
end
local function m1(hold)
	pcall(function()
		VIM:SendMouseButtonEvent(0, 0, 0, true, game, 1)
		task.wait(hold or 0.045)
		VIM:SendMouseButtonEvent(0, 0, 0, false, game, 1)
	end)
end
local function m1x(n, gap)
	for _ = 1, (n or 1) do
		m1(0.045)
		task.wait(gap or 0.27)
	end
end
local function dash() keyTap(Enum.KeyCode.Q, 0.07) end
local function skill(n)
	local map = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
	keyTap(map[n] or Enum.KeyCode.One, 0.08)
end
local function runStep(s)
	if s:match("^m1x(%d+)$") then
		m1x(tonumber(s:match("%d+")))
	elseif s == "dash" then
		dash()
	elseif s == "skill1" then
		skill(1)
	elseif s == "skill2" then
		skill(2)
	elseif s == "skill3" then
		skill(3)
	elseif s == "skill4" then
		skill(4)
	end
	task.wait(0.12)
end

local function runSelectedCombo()
	if S.ComboRunning then return end
	local ch = CHARS[S.CharIndex]
	if not ch then return end
	local cb = ch.combos[S.ComboIndex]
	if not cb then return end
	S.ComboRunning = true
	print("[egen] combo", ch.name, cb.name)
	pcall(function()
		for _, st in ipairs(cb.steps) do
			runStep(st)
		end
	end)
	S.ComboRunning = false
end

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.C then
		runSelectedCombo()
	end
end)

local function hrp()
	local c = LP.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function nearest(maxd)
	local me = hrp()
	if not me then return end
	local best, bd = nil, maxd or 1e9
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local r = p.Character:FindFirstChild("HumanoidRootPart")
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health > 0 then
				local d = (r.Position - me.Position).Magnitude
				if d < bd then
					bd, best = d, p
				end
			end
		end
	end
	return best, bd
end

local folder = Instance.new("Folder")
folder.Name = "EgenTSBESP"
pcall(function()
	if gethui then
		folder.Parent = gethui()
	end
end)
if not folder.Parent then
	pcall(function()
		folder.Parent = game:GetService("CoreGui")
	end)
end
if not folder.Parent then
	folder.Parent = LP:WaitForChild("PlayerGui")
end
local HL = {}
local function clearEsp()
	for p, h in pairs(HL) do
		pcall(function()
			h:Destroy()
		end)
		HL[p] = nil
	end
end
RunService.RenderStepped:Connect(function()
	if not S.Esp then
		clearEsp()
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local h = HL[p]
			if not h or not h.Parent then
				h = Instance.new("Highlight")
				h.FillColor = Color3.fromRGB(220, 70, 80)
				h.OutlineColor = Color3.fromRGB(255, 255, 255)
				h.FillTransparency = 0.55
				h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				h.Parent = folder
				HL[p] = h
			end
			h.Adornee = p.Character
		end
	end
	for p, h in pairs(HL) do
		if not p.Parent or not p.Character or not S.Esp then
			pcall(function()
				h:Destroy()
			end)
			HL[p] = nil
		end
	end
end)

local blockConns = {}
local lastBlock = 0
local function pressF()
	if tick() - lastBlock < 0.12 then return end
	lastBlock = tick()
	keyTap(Enum.KeyCode.F, 0.32)
end
local function rehookBlock()
	for _, c in ipairs(blockConns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(blockConns)
	if not S.AutoBlock then return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local humanoid = p.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				local c = humanoid.AnimationPlayed:Connect(function()
					if not S.AutoBlock then return end
					local me, root = hrp(), p.Character:FindFirstChild("HumanoidRootPart")
					if not me or not root then return end
					if (root.Position - me.Position).Magnitude > S.BlockRange then return end
					pressF()
				end)
				table.insert(blockConns, c)
			end
		end
	end
end

local farmConn
local lastM1 = 0
local function setFarm(on)
	S.AutoFarm = on == true
	if farmConn then
		farmConn:Disconnect()
		farmConn = nil
	end
	if not S.AutoFarm then return end
	farmConn = RunService.RenderStepped:Connect(function()
		if not S.AutoFarm or S.ComboRunning then return end
		local me = hrp()
		if not me then return end
		local tgt = select(1, nearest(S.FarmRange))
		if not tgt or not tgt.Character then return end
		local tr = tgt.Character:FindFirstChild("HumanoidRootPart")
		if not tr then return end
		pcall(function()
			me.CFrame = tr.CFrame * CFrame.new(0, 0, 3.2)
		end)
		if tick() - lastM1 > 0.18 then
			lastM1 = tick()
			m1(0.04)
		end
	end)
end

local function confirmClose()
	local sg = Instance.new("ScreenGui")
	sg.Name = "EgenCloseAsk"
	sg.DisplayOrder = 100000
	pcall(function()
		if gethui then
			sg.Parent = gethui()
		else
			sg.Parent = game:GetService("CoreGui")
		end
	end)
	if not sg.Parent then
		sg.Parent = LP.PlayerGui
	end
	local dim = Instance.new("Frame")
	dim.Size = UDim2.fromScale(1, 1)
	dim.BackgroundColor3 = Color3.new(0, 0, 0)
	dim.BackgroundTransparency = 0.45
	dim.Parent = sg
	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(320, 140)
	box.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
	box.Parent = dim
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -20, 0, 50)
	t.Position = UDim2.fromOffset(10, 16)
	t.BackgroundTransparency = 1
	t.Text = "egen hub를 끌까요?"
	t.Font = Enum.Font.GothamBold
	t.TextSize = 16
	t.TextColor3 = Color3.fromRGB(240, 240, 250)
	t.Parent = box
	local yes = Instance.new("TextButton")
	yes.Size = UDim2.fromOffset(120, 36)
	yes.Position = UDim2.fromOffset(24, 86)
	yes.BackgroundColor3 = Color3.fromRGB(200, 70, 70)
	yes.Text = "끄기"
	yes.Font = Enum.Font.GothamBold
	yes.TextColor3 = Color3.new(1, 1, 1)
	yes.Parent = box
	Instance.new("UICorner", yes).CornerRadius = UDim.new(0, 8)
	local no = Instance.new("TextButton")
	no.Size = UDim2.fromOffset(120, 36)
	no.Position = UDim2.fromOffset(176, 86)
	no.BackgroundColor3 = Color3.fromRGB(50, 56, 70)
	no.Text = "취소"
	no.Font = Enum.Font.GothamBold
	no.TextColor3 = Color3.new(1, 1, 1)
	no.Parent = box
	Instance.new("UICorner", no).CornerRadius = UDim.new(0, 8)
	yes.MouseButton1Click:Connect(function()
		S.Esp = false
		setFarm(false)
		S.AutoBlock = false
		clearEsp()
		pcall(function()
			if Window.Destroy then
				Window:Destroy()
			end
		end)
		sg:Destroy()
	end)
	no.MouseButton1Click:Connect(function()
		sg:Destroy()
	end)
end

-- Floating character dropdown (v / ^ expand) on top of glass
local function buildCharDropdown()
	local host
	pcall(function()
		if gethui then
			host = gethui()
		end
	end)
	if not host then
		pcall(function()
			host = game:GetService("CoreGui")
		end)
	end
	if not host then
		host = LP:WaitForChild("PlayerGui")
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "EgenTSBCharDrop"
	gui.DisplayOrder = 99995
	gui.ResetOnSpawn = false
	gui.Parent = host

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Size = UDim2.fromOffset(260, 44)
	panel.Position = UDim2.new(0.5, -340, 0.5, -250)
	panel.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	panel.BackgroundTransparency = 0.08
	panel.BorderSizePixel = 0
	panel.Parent = gui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", panel)
	stroke.Color = Color3.fromRGB(230, 180, 80)
	stroke.Transparency = 0.35

	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundTransparency = 1
	header.Text = ""
	header.Parent = panel

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(12, 0)
	title.Size = UDim2.new(1, -48, 1, 0)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(245, 240, 230)
	title.Text = "캐릭터 · 사이타마"
	title.Parent = panel

	local caret = Instance.new("TextLabel")
	caret.BackgroundTransparency = 1
	caret.Position = UDim2.new(1, -36, 0, 0)
	caret.Size = UDim2.fromOffset(28, 44)
	caret.Font = Enum.Font.GothamBold
	caret.TextSize = 16
	caret.TextColor3 = Color3.fromRGB(230, 180, 80)
	caret.Text = "^" -- closed; open = v
	caret.Parent = panel

	local list = Instance.new("Frame")
	list.Name = "List"
	list.Visible = false
	list.Position = UDim2.fromOffset(0, 44)
	list.Size = UDim2.new(1, 0, 0, #CHARS * 34)
	list.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	list.BackgroundTransparency = 0.05
	list.BorderSizePixel = 0
	list.ClipsDescendants = true
	list.Parent = panel
	Instance.new("UICorner", list).CornerRadius = UDim.new(0, 8)
	local layout = Instance.new("UIListLayout", list)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	local comboPanel = Instance.new("Frame")
	comboPanel.Name = "ComboPanel"
	comboPanel.Position = UDim2.fromOffset(0, 48)
	comboPanel.Size = UDim2.fromOffset(260, 44)
	comboPanel.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	comboPanel.BackgroundTransparency = 0.08
	comboPanel.BorderSizePixel = 0
	comboPanel.Parent = gui
	-- position relative will update
	Instance.new("UICorner", comboPanel).CornerRadius = UDim.new(0, 10)
	local cstroke = Instance.new("UIStroke", comboPanel)
	cstroke.Color = Color3.fromRGB(120, 160, 255)
	cstroke.Transparency = 0.4

	local comboTitle = Instance.new("TextLabel")
	comboTitle.BackgroundTransparency = 1
	comboTitle.Position = UDim2.fromOffset(12, 0)
	comboTitle.Size = UDim2.new(1, -48, 1, 0)
	comboTitle.Font = Enum.Font.GothamBold
	comboTitle.TextSize = 13
	comboTitle.TextXAlignment = Enum.TextXAlignment.Left
	comboTitle.TextColor3 = Color3.fromRGB(230, 235, 245)
	comboTitle.Text = "콤보 · 기본 콤보"
	comboTitle.Parent = comboPanel

	local comboCaret = Instance.new("TextLabel")
	comboCaret.BackgroundTransparency = 1
	comboCaret.Position = UDim2.new(1, -36, 0, 0)
	comboCaret.Size = UDim2.fromOffset(28, 44)
	comboCaret.Font = Enum.Font.GothamBold
	comboCaret.TextSize = 16
	comboCaret.TextColor3 = Color3.fromRGB(120, 160, 255)
	comboCaret.Text = "^"
	comboCaret.Parent = comboPanel

	local comboHeader = Instance.new("TextButton")
	comboHeader.Size = UDim2.fromScale(1, 1)
	comboHeader.BackgroundTransparency = 1
	comboHeader.Text = ""
	comboHeader.Parent = comboPanel

	local comboList = Instance.new("Frame")
	comboList.Visible = false
	comboList.Position = UDim2.fromOffset(0, 44)
	comboList.Size = UDim2.new(1, 0, 0, 34)
	comboList.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	comboList.BorderSizePixel = 0
	comboList.Parent = comboPanel
	Instance.new("UICorner", comboList).CornerRadius = UDim.new(0, 8)
	local comboLayout = Instance.new("UIListLayout", comboList)
	comboLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local function syncComboPos()
		local y = panel.Position.Y.Offset + panel.Size.Y.Offset + 8
		if S.CharOpen then
			y = panel.Position.Y.Offset + 44 + list.Size.Y.Offset + 8
		end
		comboPanel.Position = UDim2.new(panel.Position.X.Scale, panel.Position.X.Offset, panel.Position.Y.Scale, y)
	end

	local function rebuildComboList()
		for _, c in ipairs(comboList:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		local ch = CHARS[S.CharIndex]
		comboList.Size = UDim2.new(1, 0, 0, #ch.combos * 34)
		for i, cb in ipairs(ch.combos) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 34)
			b.BackgroundColor3 = (i == S.ComboIndex) and Color3.fromRGB(40, 55, 90) or Color3.fromRGB(18, 22, 30)
			b.Text = "  " .. cb.name
			b.Font = Enum.Font.Gotham
			b.TextSize = 13
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.TextColor3 = Color3.fromRGB(230, 235, 245)
			b.BorderSizePixel = 0
			b.Parent = comboList
			b.MouseButton1Click:Connect(function()
				S.ComboIndex = i
				comboTitle.Text = "콤보 · " .. cb.name
				S.ComboOpen = false
				comboList.Visible = false
				comboCaret.Text = "^"
				rebuildComboList()
			end)
		end
		local ch2 = CHARS[S.CharIndex]
		comboTitle.Text = "콤보 · " .. ch2.combos[S.ComboIndex].name
	end

	for i, ch in ipairs(CHARS) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 34)
		b.BackgroundColor3 = (i == 1) and Color3.fromRGB(60, 50, 30) or Color3.fromRGB(18, 22, 30)
		b.Text = "  " .. ch.name
		b.Font = Enum.Font.Gotham
		b.TextSize = 13
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextColor3 = Color3.fromRGB(245, 240, 230)
		b.BorderSizePixel = 0
		b.Parent = list
		b.MouseButton1Click:Connect(function()
			S.CharIndex = i
			S.ComboIndex = 1
			title.Text = "캐릭터 · " .. ch.name
			S.CharOpen = false
			list.Visible = false
			caret.Text = "^"
			panel.Size = UDim2.fromOffset(260, 44)
			rebuildComboList()
			syncComboPos()
			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("TextButton") then
					child.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
				end
			end
			b.BackgroundColor3 = Color3.fromRGB(60, 50, 30)
		end)
	end

	header.MouseButton1Click:Connect(function()
		S.CharOpen = not S.CharOpen
		list.Visible = S.CharOpen
		caret.Text = S.CharOpen and "v" or "^"
		panel.Size = S.CharOpen and UDim2.fromOffset(260, 44 + #CHARS * 34) or UDim2.fromOffset(260, 44)
		if S.CharOpen then
			S.ComboOpen = false
			comboList.Visible = false
			comboCaret.Text = "^"
		end
		syncComboPos()
	end)

	comboHeader.MouseButton1Click:Connect(function()
		S.ComboOpen = not S.ComboOpen
		comboList.Visible = S.ComboOpen
		comboCaret.Text = S.ComboOpen and "v" or "^"
		local ch = CHARS[S.CharIndex]
		local h = S.ComboOpen and (44 + #ch.combos * 34) or 44
		comboPanel.Size = UDim2.fromOffset(260, h)
	end)

	rebuildComboList()
	syncComboPos()

	-- drag character panel
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = i.Position
			startPos = panel.Position
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - dragStart
			panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			syncComboPos()
		end
	end)
end

task.defer(buildCharDropdown)

local Tab = Window:Tab("전투", "Combat", "메뉴")
Tab:Section("기본")
Tab:Toggle({ Title = "자동 가드", Default = false, Callback = function(v)
	S.AutoBlock = v
	rehookBlock()
end })
Tab:Slider({ Title = "가드 거리", Min = 6, Max = 25, Default = 14, Step = 1, Callback = function(v)
	S.BlockRange = v
end })
Tab:Toggle({ Title = "ESP", Default = false, Callback = function(v)
	S.Esp = v
	if not v then clearEsp() end
end })
Tab:Toggle({ Title = "자동 팜", Default = false, Callback = function(v)
	setFarm(v)
end })
Tab:Slider({ Title = "팜 거리", Min = 20, Max = 150, Default = 60, Step = 5, Callback = function(v)
	S.FarmRange = v
end })
Tab:Button({ Title = "선택 콤보 실행 (C)", Callback = runSelectedCombo })
Tab:Section("캐릭터는 왼쪽 패널 v / ^ 로 펼치기")

local Misc = Window:Tab("기타", "Misc", "메뉴")
Misc:Button({ Title = "허브 종료 (확인)", Callback = confirmClose })

print("[egen] tsb expand ready")
