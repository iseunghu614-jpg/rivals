--!nonstrict
print("[egen] tsb")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera
local plr = LP

local Glass = loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()
local Window = Glass.new({
	Title = "egen hub · 가강전",
	KeyCode = Enum.KeyCode.LeftAlt,
	Width = 740,
	Height = 580,
})

local S = {
	Camlock = false, CamSpeed = 0.32, CamRange = 80,
	BodyLock = false,
	AutoBlock = false, BlockRange = 25,
	Esp = false, Speed = false, SpeedVal = 28,
	AutoFarm = false, FarmRange = 70,
	ComboRunning = false,
}

local anims = {
    --saitama
    ["rbxassetid://10469493270"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://10469630950"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://10469639222"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://10469643643"] = { [1] = 0, [2] = 0.30 },
    --hunter
    ["rbxassetid://13532562418"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13532600125"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13532604085"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13294471966"] = { [1] = 0, [2] = 0.30 },
    --cyborg
    ["rbxassetid://13491635433"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13296577783"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13295919399"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13295936866"] = { [1] = 0, [2] = 0.30 },
    --ninja
    ["rbxassetid://13370310513"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13390230973"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13378751717"] = { [1] = 0, [2] = 0.30 },
    ["rbxassetid://13378708199"] = { [1] = 0, [2] = 0.30 },
}
local dodges = {
    ["rbxassetid://10479335397"] = { [1] = 0, [2] = 0.50 }, 
    ["rbxassetid://13380255751"] = { [1] = 0, [2] = 0.50 }
}
local barrages = {
    ["rbxassetid://10466974800"] = { [1] = 0.20, [2] = 1.80 },
    ["rbxassetid://12534735382"] = { [1] = 0.20, [2] = 1.80 }
}
local abilities = {
    ["rbxassetid://10468665991"] = { [1] = 0, [2] = 0.80 },
    ["rbxassetid://13376869471"] = { [1] = 0, [2] = 1.2 },
    ["rbxassetid://13376962659"] = { [1] = 0, [2] = 2 },
    ["rbxassetid://12296882427"] = { [1] = 0, [2] = 1.2 },
    ["rbxassetid://13309500827"] = { [1] = 0, [2] = 1.2 },
    ["rbxassetid://13365849295"] = { [1] = 0, [2] = 1.2 },
    ["rbxassetid://13377153603"] = { [1] = 0, [2] = 1.2 },
    ["rbxassetid://12509505723"] = { [1] = 0, [2] = 2 },
}


-- 대시 ID 보강
dodges["rbxassetid://18715858574"] = { [1] = 0, [2] = 0.55 }
dodges["rbxassetid://18715851298"] = { [1] = 0, [2] = 0.55 }
dodges["rbxassetid://18715862570"] = { [1] = 0, [2] = 0.55 }
dodges["rbxassetid://18715864221"] = { [1] = 0, [2] = 0.55 }

local cd = false
local durations = {
	["anim"] = 0.3,
	["dodge"] = 0.9,
	["barrage"] = 0.9,
	["ability"] = 0.65,
}

local function def(action)
	if cd or not S.AutoBlock then return end
	cd = true
	local char = plr.Character
	local com = char and char:FindFirstChild("Communicate")
	if com then
		pcall(function()
			com:FireServer({ Goal = "KeyPress", Key = Enum.KeyCode.F })
		end)
		task.wait(durations[action] or 0.35)
		pcall(function()
			com:FireServer({ Goal = "KeyRelease", Key = Enum.KeyCode.F })
		end)
	else
		pcall(function()
			VIM:SendKeyEvent(true, Enum.KeyCode.F, false, game)
			task.wait(durations[action] or 0.35)
			VIM:SendKeyEvent(false, Enum.KeyCode.F, false, game)
		end)
	end
	cd = false
end

local function hrpOf(c)
	return c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
end
local function hrp()
	return hrpOf(LP.Character)
end
local function hum()
	local c = LP.Character
	return c and c:FindFirstChildOfClass("Humanoid")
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
				if d < bd then bd, best = d, p end
			end
		end
	end
	return best, bd
end

local function faceNearest()
	local me = hrp()
	local tgt = select(1, nearest(S.CamRange))
	if not me or not tgt or not tgt.Character then return end
	local tr = tgt.Character:FindFirstChild("HumanoidRootPart")
	if not tr then return end
	pcall(function()
		me.CFrame = CFrame.new(me.Position, Vector3.new(tr.Position.X, me.Position.Y, tr.Position.Z))
	end)
end

-- 공개 소스와 동일: 재생 트랙 스캔
local blockConn
local function setAutoBlock(on)
	S.AutoBlock = on == true
	if blockConn then blockConn:Disconnect() blockConn = nil end
	if not S.AutoBlock then return end
	blockConn = RunService.RenderStepped:Connect(function()
		if not S.AutoBlock or cd then return end
		local me = hrp()
		if not me then return end
		for _, v in ipairs(Players:GetPlayers()) do
			if v ~= LP and v.Character and v.Character:FindFirstChildOfClass("Humanoid") then
				local enemy = v.Character
				local er = enemy:FindFirstChild("HumanoidRootPart")
				if er and (er.Position - me.Position).Magnitude <= S.BlockRange then
					local humanoid = enemy:FindFirstChildOfClass("Humanoid")
					local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
					if animator then
						for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
							local id = track.Animation and track.Animation.AnimationId
							if id then
								local anim = anims[id]
								local dodge = dodges[id]
								local ability = abilities[id]
								local barrage = barrages[id]
								local tp = track.TimePosition
								if anim and tp >= anim[1] and tp <= anim[2] then
									task.spawn(def, "anim")
									return
								elseif dodge and tp >= dodge[1] and tp <= dodge[2] then
									task.spawn(def, "dodge")
									return
								elseif barrage and tp >= barrage[1] and tp <= barrage[2] then
									task.spawn(def, "barrage")
									return
								elseif ability and tp >= ability[1] and tp <= ability[2] then
									task.spawn(def, "ability")
									return
								end
							end
						end
					end
				end
			end
		end
	end)
end

-- 입력
local function communicate()
	local c = LP.Character
	return c and c:FindFirstChild("Communicate")
end
local function keyHold(key, hold)
	hold = hold or 0.08
	local com = communicate()
	if com then
		pcall(function() com:FireServer({ Goal = "KeyPress", Key = key }) end)
		task.wait(hold)
		pcall(function() com:FireServer({ Goal = "KeyRelease", Key = key }) end)
	else
		pcall(function()
			VIM:SendKeyEvent(true, key, false, game)
			task.wait(hold)
			VIM:SendKeyEvent(false, key, false, game)
		end)
	end
end
local function m1()
	pcall(function()
		VIM:SendMouseButtonEvent(0, 0, 0, true, game, 1)
		task.wait(0.05)
		VIM:SendMouseButtonEvent(0, 0, 0, false, game, 1)
	end)
end
local function m1n(n, gap)
	for i = 1, n do
		if not S.ComboRunning and i > 1 then return end
		faceNearest()
		m1()
		task.wait(gap or 0.3)
	end
end
local function skill(n, recover)
	local map = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
	faceNearest()
	keyHold(map[n] or Enum.KeyCode.One, 0.1)
	task.wait(recover or 0.45)
end
local function frontDash()
	faceNearest()
	keyHold(Enum.KeyCode.W, 0.02)
	local com = communicate()
	if com then
		pcall(function()
			com:FireServer({ Goal = "KeyPress", Key = Enum.KeyCode.W })
			com:FireServer({ Goal = "KeyPress", Key = Enum.KeyCode.Q })
		end)
		task.wait(0.12)
		pcall(function()
			com:FireServer({ Goal = "KeyRelease", Key = Enum.KeyCode.Q })
			com:FireServer({ Goal = "KeyRelease", Key = Enum.KeyCode.W })
		end)
	else
		pcall(function()
			VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
			VIM:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
			task.wait(0.12)
			VIM:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
			VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game)
		end)
	end
	task.wait(0.12)
end

-- 캠락
local camConn
local function setCamlock(on)
	S.Camlock = on == true
	if camConn then camConn:Disconnect() camConn = nil end
	if not S.Camlock then return end
	camConn = RunService.RenderStepped:Connect(function()
		local me = hrp()
		if not me then return end
		local tgt = select(1, nearest(S.CamRange))
		if not tgt or not tgt.Character then return end
		local aim = tgt.Character:FindFirstChild("Head") or tgt.Character:FindFirstChild("HumanoidRootPart")
		if aim then
			Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, aim.Position), S.CamSpeed)
		end
	end)
end
local bodyConn
local function setBodyLock(on)
	S.BodyLock = on == true
	if bodyConn then bodyConn:Disconnect() bodyConn = nil end
	if not S.BodyLock then return end
	bodyConn = RunService.RenderStepped:Connect(faceNearest)
end

-- ESP / speed / farm
local folder = Instance.new("Folder")
folder.Name = "EgenTSBESP"
pcall(function() if gethui then folder.Parent = gethui() end end)
if not folder.Parent then pcall(function() folder.Parent = game:GetService("CoreGui") end) end
if not folder.Parent then folder.Parent = LP:WaitForChild("PlayerGui") end
local HL = {}
local function clearEsp()
	for p, h in pairs(HL) do pcall(function() h:Destroy() end) HL[p] = nil end
end
RunService.RenderStepped:Connect(function()
	if not S.Esp then clearEsp() return end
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
			pcall(function() h:Destroy() end) HL[p] = nil
		end
	end
end)
RunService.RenderStepped:Connect(function()
	if S.Speed then
		local h = hum()
		if h then h.WalkSpeed = S.SpeedVal end
	end
end)
local farmConn
local lastM1 = 0
local function setFarm(on)
	S.AutoFarm = on == true
	if farmConn then farmConn:Disconnect() farmConn = nil end
	if not S.AutoFarm then return end
	farmConn = RunService.RenderStepped:Connect(function()
		if not S.AutoFarm or S.ComboRunning then return end
		local me = hrp()
		if not me then return end
		local tgt = select(1, nearest(S.FarmRange))
		if not tgt or not tgt.Character then return end
		local tr = tgt.Character:FindFirstChild("HumanoidRootPart")
		if not tr then return end
		pcall(function() me.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end)
		if tick() - lastM1 > 0.2 then lastM1 = tick() m1() end
	end)
end

-- 캐릭터별 원콤 버튼 (M1 + 스킬 위주, 짧은 흐름)
local CHARS = {
	{ name = "사이타마", run = function()
		m1n(3, 0.3)
		skill(1, 0.55)
		m1n(2, 0.3)
		skill(2, 0.45)
		m1n(3, 0.3)
		skill(3, 0.5)
		m1n(2, 0.3)
	end },
	{ name = "가로우", run = function()
		m1n(3, 0.28)
		skill(1, 0.5)
		m1n(2, 0.28)
		skill(2, 0.45)
		m1n(3, 0.28)
		skill(3, 0.45)
	end },
	{ name = "제노스", run = function()
		m1n(3, 0.28)
		skill(1, 0.5)
		m1n(3, 0.28)
		skill(2, 0.5)
		m1n(2, 0.28)
	end },
	{ name = "소닉", run = function()
		m1n(3, 0.26)
		skill(1, 0.4)
		m1n(2, 0.26)
		skill(2, 0.4)
		m1n(3, 0.26)
	end },
	{ name = "메탈 뱃", run = function()
		m1n(3, 0.32)
		skill(1, 0.55)
		m1n(3, 0.3)
		skill(2, 0.5)
		m1n(2, 0.3)
	end },
	{ name = "아토믹 사무라이", run = function()
		m1n(4, 0.28)
		skill(1, 0.5)
		m1n(3, 0.28)
		skill(2, 0.45)
		m1n(2, 0.28)
	end },
	{ name = "타츠마키", run = function()
		m1n(3, 0.3)
		skill(1, 0.55)
		m1n(2, 0.3)
		skill(2, 0.5)
		m1n(3, 0.3)
	end },
	{ name = "스이류", run = function()
		m1n(3, 0.28)
		skill(1, 0.5)
		m1n(2, 0.28)
		skill(2, 0.45)
		m1n(3, 0.28)
		skill(3, 0.45)
	end },
	{ name = "킹", run = function()
		m1n(3, 0.3)
		skill(1, 0.5)
		m1n(3, 0.3)
		skill(2, 0.5)
	end },
	{ name = "차일드 엠퍼러", run = function()
		m1n(3, 0.3)
		skill(1, 0.5)
		m1n(2, 0.3)
		skill(2, 0.45)
		m1n(3, 0.3)
	end },
}

local function runCombo(fn)
	if S.ComboRunning then return end
	S.ComboRunning = true
	faceNearest()
	task.wait(0.05)
	local ok, err = pcall(fn)
	if not ok then warn("[egen] combo", err) end
	S.ComboRunning = false
end

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	-- C = 사이타마 기본
	if i.KeyCode == Enum.KeyCode.C then
		runCombo(CHARS[1].run)
	end
end)


local function egenAttachClose(Window, onKill)
	task.spawn(function()
		local UIS = game:GetService("UserInputService")
		local TS = game:GetService("TweenService")
		pcall(function()
			UIS.InputBegan:Connect(function(input, gp)
				if gp then return end
				if input.KeyCode == Enum.KeyCode.Equals or input.KeyCode == Enum.KeyCode.KeypadPlus then
					pcall(function() if Window.SetOpen then Window:SetOpen(true) end end)
				end
			end)
		end)
		local minBtn, rootFrm, gui
		for _ = 1, 50 do
			gui = Window and Window.Gui
			if not gui then
				pcall(function()
					local host = (gethui and gethui()) or game:GetService("CoreGui")
					for _, g in ipairs(host:GetChildren()) do
						if g:IsA("ScreenGui") then
							local m = g:FindFirstChild("Minimize", true)
							if m then gui = g break end
						end
					end
				end)
			end
			if gui then
				minBtn = gui:FindFirstChild("Minimize", true)
				rootFrm = Window.Root or gui:FindFirstChild("Root", true) or (minBtn and minBtn.Parent)
				if minBtn and rootFrm then break end
			end
			task.wait(0.1)
		end
		if not rootFrm or rootFrm:FindFirstChild("EgenCloseX") then return end
		local accent = Color3.fromRGB(120, 190, 255)
		local x = Instance.new("TextButton")
		x.Name = "EgenCloseX"
		x.Size = UDim2.fromOffset(34, 34)
		x.AnchorPoint = Vector2.new(0.5, 0.5)
		local function placeX()
			if minBtn then
				local w = (minBtn.AbsoluteSize and minBtn.AbsoluteSize.X) or 34
				x.Position = UDim2.new(minBtn.Position.X.Scale, minBtn.Position.X.Offset + w + 8, minBtn.Position.Y.Scale, minBtn.Position.Y.Offset)
				x.ZIndex = (minBtn.ZIndex or 10) + 5
			else
				x.Position = UDim2.new(1, -22, 0, 38)
			end
		end
		placeX()
		if minBtn then
			minBtn:GetPropertyChangedSignal("Position"):Connect(placeX)
		end
		x.BackgroundColor3 = Color3.fromRGB(255,255,255)
		x.BackgroundTransparency = 0.86
		x.Text = ""
		x.AutoButtonColor = false
		x.Parent = rootFrm
		Instance.new("UICorner", x).CornerRadius = UDim.new(1, 0)
		for _, rot in ipairs({45, -45}) do
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromOffset(14, 2)
			f.BackgroundColor3 = Color3.fromRGB(255,255,255)
			f.BorderSizePixel = 0
			f.Rotation = rot
			f.Parent = x
			Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
		end
		x.MouseButton1Click:Connect(function()
			local host = (gui and gui.Parent) or (gethui and gethui()) or game:GetService("CoreGui")
			if host:FindFirstChild("EgenCloseAsk") then return end
			local sg = Instance.new("ScreenGui")
			sg.Name = "EgenCloseAsk"
			sg.DisplayOrder = 100000
			sg.ResetOnSpawn = false
			sg.Parent = host
			local dim = Instance.new("Frame")
			dim.Size = UDim2.fromScale(1,1)
			dim.BackgroundColor3 = Color3.fromRGB(0,2,25)
			dim.BackgroundTransparency = 0.35
			dim.BorderSizePixel = 0
			dim.Parent = sg
			local card = Instance.new("Frame")
			card.AnchorPoint = Vector2.new(0.5,0.5)
			card.Position = UDim2.fromScale(0.5,0.5)
			card.Size = UDim2.fromOffset(320, 170)
			card.BackgroundColor3 = Color3.fromRGB(18,22,30)
			card.BorderSizePixel = 0
			card.Parent = dim
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)
			local title = Instance.new("TextLabel")
			title.BackgroundTransparency = 1
			title.Position = UDim2.fromOffset(22,22)
			title.Size = UDim2.new(1,-44,0,28)
			title.Font = Enum.Font.GothamBold
			title.TextSize = 18
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.TextColor3 = Color3.fromRGB(245,248,255)
			title.Text = "종료할까요?"
			title.Parent = card
			local yes = Instance.new("TextButton")
			yes.Size = UDim2.fromOffset(130,40)
			yes.Position = UDim2.fromOffset(22,112)
			yes.BackgroundColor3 = accent
			yes.Text = "종료"
			yes.Font = Enum.Font.GothamBold
			yes.TextSize = 14
			yes.TextColor3 = Color3.fromRGB(10,16,28)
			yes.Parent = card
			Instance.new("UICorner", yes).CornerRadius = UDim.new(0,12)
			local no = Instance.new("TextButton")
			no.Size = UDim2.fromOffset(130,40)
			no.Position = UDim2.fromOffset(168,112)
			no.BackgroundColor3 = Color3.fromRGB(255,255,255)
			no.BackgroundTransparency = 0.88
			no.Text = "취소"
			no.Font = Enum.Font.GothamBold
			no.TextSize = 14
			no.TextColor3 = Color3.fromRGB(230,238,255)
			no.Parent = card
			Instance.new("UICorner", no).CornerRadius = UDim.new(0,12)
			yes.MouseButton1Click:Connect(function()
				pcall(onKill)
				pcall(function() if Window.Destroy then Window:Destroy() end end)
				sg:Destroy()
			end)
			no.MouseButton1Click:Connect(function() sg:Destroy() end)
		end)
		print("[egen] X ok")
	end)
end


local Tab = Window:Tab("전투", "Combat", "메뉴")
Tab:Section("락")
Tab:Toggle({ Title = "캠락", Default = false, Callback = function(v) setCamlock(v) end })
Tab:Toggle({ Title = "바디락", Default = false, Callback = function(v) setBodyLock(v) end })
Tab:Slider({ Title = "캠락 범위", Min = 20, Max = 150, Default = 80, Step = 5, Callback = function(v) S.CamRange = v end })
Tab:Section("방어")
Tab:Toggle({ Title = "자동 가드", Default = false, Callback = function(v) setAutoBlock(v) end })
Tab:Slider({ Title = "가드 거리", Min = 8, Max = 40, Default = 25, Step = 1, Callback = function(v) S.BlockRange = v end })
Tab:Toggle({ Title = "ESP", Default = false, Callback = function(v) S.Esp = v if not v then clearEsp() end end })
Tab:Toggle({ Title = "자동 팜", Default = false, Callback = function(v) setFarm(v) end })

local Move = Window:Tab("이동", "Move", "메뉴")
Move:Toggle({ Title = "속도", Default = false, Callback = function(v)
	S.Speed = v
	if not v then local h = hum() if h then h.WalkSpeed = 16 end end
end })
Move:Slider({ Title = "걷기 속도", Min = 16, Max = 80, Default = 28, Step = 1, Callback = function(v) S.SpeedVal = v end })
Move:Button({ Title = "앞대시 1회", Callback = frontDash })

local CharTab = Window:Tab("원콤", "User", "메뉴")
CharTab:Section("캐릭터별 · C=사이타마")
for _, ch in ipairs(CHARS) do
	local fn = ch.run
	local name = ch.name
	CharTab:Button({
		Title = name,
		Callback = function()
			runCombo(fn)
		end,
	})
end
CharTab:Button({ Title = "콤보 중지", Callback = function() S.ComboRunning = false end })

egenAttachClose(Window, function()
	setCamlock(false)
	setBodyLock(false)
	S.Esp = false
	S.Speed = false
	setFarm(false)
	setAutoBlock(false)
	S.ComboRunning = false
	clearEsp()
end)

print("[egen] tsb ready · open-source autoblock")
