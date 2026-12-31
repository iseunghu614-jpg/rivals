--!nonstrict
-- egen hub · 가강전
-- 자동가드: 공개 Auto-Block-TSB 애니 ID 기반
-- 캠락: decryp1 스타일 카메라 보간
print("[egen] tsb working-features")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local Glass = loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()
local Window = Glass.new({
	Title = "egen hub · 가강전",
	KeyCode = Enum.KeyCode.LeftAlt,
	Width = 760,
	Height = 600,
})

local S = {
	Camlock = false,
	CamSpeed = 0.35,
	CamRange = 80,
	BodyLock = false,
	AutoBlock = false,
	BlockRange = 25,
	Esp = false,
	Speed = false,
	SpeedVal = 28,
	AutoFarm = false,
	FarmRange = 70,
	ComboRunning = false,
	CharIndex = 1,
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
    abilities = {
    }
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
    ["rbxassetid://10468665991"] = { [1] = 0.15, [2] = 0.60 },
    ["rbxassetid://13376869471"] = { [1] = 0.05, [2] = 1 },
    ["rbxassetid://13376962659"] = { [1] = 0, [2] = 2 },
    ["rbxassetid://12296882427"] = { [1] = 0.05, [2] = 1 },--sonic
    ["rbxassetid://13309500827"] = { [1] = 0.05, [2] = 1 },--sonic
    ["rbxassetid://13365849295"] = { [1] = 0, [2] = 1 },--sonic
    ["rbxassetid://13377153603"] = { [1] = 0, [2] = 1 },--soni
    ["rbxassetid://12509505723"] = { [1] = 0.09, [2] = 2 }, -- dash for cyborg lmao

}



local function keyTap(k, hold)
	pcall(function()
		VIM:SendKeyEvent(true, k, false, game)
		task.wait(hold or 0.05)
		VIM:SendKeyEvent(false, k, false, game)
	end)
end
local function m1()
	pcall(function()
		VIM:SendMouseButtonEvent(0, 0, 0, true, game, 1)
		task.wait(0.04)
		VIM:SendMouseButtonEvent(0, 0, 0, false, game, 1)
	end)
end
local function m1n(n, gap)
	for i = 1, n do
		if not S.ComboRunning and i > 1 then return end
		m1()
		task.wait(gap or 0.27)
	end
end
local function frontDash()
	pcall(function()
		VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
		task.wait(0.03)
		VIM:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
		task.wait(0.08)
		VIM:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
		VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game)
	end)
	task.wait(0.14)
end
local function skill(n)
	local map = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
	keyTap(map[n] or Enum.KeyCode.One, 0.07)
	task.wait(0.3)
end

local function hrp()
	local c = LP.Character
	return c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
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

-- CAMLOCK (decryp1 방식)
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
		if not aim then return end
		Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, aim.Position), S.CamSpeed)
	end)
end

-- BODY LOCK
local bodyConn
local function setBodyLock(on)
	S.BodyLock = on == true
	if bodyConn then bodyConn:Disconnect() bodyConn = nil end
	if not S.BodyLock then return end
	bodyConn = RunService.RenderStepped:Connect(function()
		local me = hrp()
		if not me then return end
		local tgt = select(1, nearest(S.CamRange))
		if not tgt or not tgt.Character then return end
		local tr = tgt.Character:FindFirstChild("HumanoidRootPart")
		if not tr then return end
		local pos = me.Position
		local look = Vector3.new(tr.Position.X, pos.Y, tr.Position.Z)
		me.CFrame = me.CFrame:Lerp(CFrame.new(pos, look), 0.4)
	end)
end

-- AUTO BLOCK (애니 ID)
local function pressBlock()
	keyTap(Enum.KeyCode.F, 0.28)
end

local blockHooks = {}
local function clearBlockHooks()
	for _, c in ipairs(blockHooks) do pcall(function() c:Disconnect() end) end
	table.clear(blockHooks)
end

local function animIdOf(track)
	local ok, id = pcall(function()
		local a = track.Animation
		return a and tostring(a.AnimationId)
	end)
	return ok and id or nil
end

local function isAttackAnim(id)
	if not id then return false end
	if anims[id] then return true end
	if abilities and abilities[id] then return true end
	if barrages and barrages[id] then return true end
	return false
end

local function hookChar(plr, character)
	if plr == LP then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	local c = humanoid.AnimationPlayed:Connect(function(track)
		if not S.AutoBlock then return end
		local id = animIdOf(track)
		if not isAttackAnim(id) then return end
		local me = hrp()
		local root = character:FindFirstChild("HumanoidRootPart")
		if not me or not root then return end
		if (root.Position - me.Position).Magnitude > S.BlockRange then return end
		pressBlock()
	end)
	table.insert(blockHooks, c)
end

local function rehookBlock()
	clearBlockHooks()
	if not S.AutoBlock then return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then hookChar(p, p.Character) end
		table.insert(blockHooks, p.CharacterAdded:Connect(function(ch)
			task.wait(0.3)
			if S.AutoBlock then hookChar(p, ch) end
		end))
	end
end

-- ESP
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

-- SPEED
RunService.RenderStepped:Connect(function()
	if S.Speed then
		local h = hum()
		if h then h.WalkSpeed = S.SpeedVal end
	end
end)

-- FARM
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
		pcall(function() me.CFrame = tr.CFrame * CFrame.new(0, 0, 3.0) end)
		if tick() - lastM1 > 0.2 then lastM1 = tick() m1() end
	end)
end

-- 원콤: 전부 M1 시작, 짧은 실전용
local CHARS = {
	{ name = "사이타마", run = function()
		m1n(3, 0.27); skill(1); skill(3); frontDash(); m1n(3, 0.27); skill(2)
	end },
	{ name = "가로우", run = function()
		m1n(3, 0.27); skill(1); skill(2); frontDash(); m1n(4, 0.27)
	end },
	{ name = "제노스", run = function()
		m1n(3, 0.26); skill(1); skill(2); frontDash(); m1n(3, 0.26); skill(3)
	end },
	{ name = "소닉", run = function()
		m1n(3, 0.26); skill(1); frontDash(); m1n(3, 0.26); skill(2)
	end },
	{ name = "메탈 뱃", run = function()
		m1n(3, 0.3); skill(1); frontDash(); m1n(3, 0.28); skill(2)
	end },
	{ name = "아토믹 사무라이", run = function()
		m1n(4, 0.28); skill(1); frontDash(); m1n(3, 0.28); skill(2)
	end },
	{ name = "타츠마키", run = function()
		m1n(3, 0.28); skill(1); frontDash(); m1n(3, 0.28); skill(2)
	end },
	{ name = "스이류", run = function()
		m1n(3, 0.28); skill(1); skill(2); frontDash(); m1n(4, 0.28)
	end },
}

local function runOneShot()
	if S.ComboRunning then return end
	local ch = CHARS[S.CharIndex]
	if not ch then return end
	S.ComboRunning = true
	-- face target first
	local tgt = select(1, nearest(S.CamRange))
	if tgt then
		local me, tr = hrp(), tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
		if me and tr then
			pcall(function()
				me.CFrame = CFrame.new(me.Position, Vector3.new(tr.Position.X, me.Position.Y, tr.Position.Z))
			end)
		end
	end
	task.wait(0.05)
	local ok, err = pcall(ch.run)
	if not ok then warn("[egen] combo", err) end
	S.ComboRunning = false
end

UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.C then runOneShot() end
end)

local function egenAttachClose(Window, onKill)
	task.spawn(function()
		local UIS = game:GetService("UserInputService")
		local TS = game:GetService("TweenService")

		-- + shows, Delete asks close
		pcall(function()
			UIS.InputBegan:Connect(function(input, gp)
				if gp then return end
				if input.KeyCode == Enum.KeyCode.Equals or input.KeyCode == Enum.KeyCode.KeypadPlus then
					pcall(function()
						if Window.SetOpen then Window:SetOpen(true) end
					end)
				elseif input.KeyCode == Enum.KeyCode.Delete then
					-- fire same as X
					local host = (Window.Gui and Window.Gui.Parent) or (gethui and gethui()) or game:GetService("CoreGui")
					if host and host:FindFirstChild("EgenCloseAsk") then return end
					-- reuse by simulating click if button exists
					local btn = Window.Gui and Window.Gui:FindFirstChild("EgenCloseX", true)
					if btn then
						pcall(function() btn:Activate() end)
					end
				end
			end)
		end)

		local minBtn, rootFrm, gui
		for _ = 1, 40 do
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
		if not minBtn or not rootFrm then
			warn("[egen] minimize not found · fallback X top-right")
			gui = gui or Window.Gui
			if not gui then return end
			rootFrm = Window.Root or gui
			minBtn = nil
		end
		if rootFrm:FindFirstChild("EgenCloseX") then return end

		local accent = Color3.fromRGB(120, 190, 255)
		pcall(function()
			if Window._color then accent = Window._color end
		end)

		local x = Instance.new("TextButton")
		x.Name = "EgenCloseX"
		x.Size = UDim2.fromOffset(34, 34)
		x.AnchorPoint = Vector2.new(0.5, 0.5)
		if minBtn then
			x.Position = UDim2.new(minBtn.Position.X.Scale, minBtn.Position.X.Offset - 42, minBtn.Position.Y.Scale, minBtn.Position.Y.Offset)
			x.ZIndex = (minBtn.ZIndex or 10) + 5
			minBtn:GetPropertyChangedSignal("Position"):Connect(function()
				x.Position = UDim2.new(minBtn.Position.X.Scale, minBtn.Position.X.Offset - 42, minBtn.Position.Y.Scale, minBtn.Position.Y.Offset)
			end)
		else
			x.Position = UDim2.new(1, -80, 0, 38)
			x.ZIndex = 50
		end
		x.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		x.BackgroundTransparency = 0.86
		x.Text = ""
		x.AutoButtonColor = false
		x.Parent = rootFrm
		Instance.new("UICorner", x).CornerRadius = UDim.new(1, 0)

		local function arm(rot)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromOffset(14, 2)
			f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			f.BorderSizePixel = 0
			f.Rotation = rot
			f.Parent = x
			Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
		end
		arm(45)
		arm(-45)

		local function ask()
			local host = (gui and gui.Parent) or (gethui and gethui()) or game:GetService("CoreGui")
			if host:FindFirstChild("EgenCloseAsk") then return end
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
			no.Parent = card
			Instance.new("UICorner", no).CornerRadius = UDim.new(0, 12)

			TS:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(320, 170),
				BackgroundTransparency = 0.04,
			}):Play()

			yes.MouseButton1Click:Connect(function()
				pcall(onKill)
				pcall(function()
					if Window.Destroy then Window:Destroy() end
				end)
				sg:Destroy()
			end)
			no.MouseButton1Click:Connect(function()
				TS:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Size = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
				}):Play()
				task.delay(0.22, function()
					sg:Destroy()
				end)
			end)
		end

		x.MouseButton1Click:Connect(ask)
		print("[egen] X button attached")
	end)
end


local Tab = Window:Tab("전투", "Combat", "메뉴")
Tab:Section("락")
Tab:Toggle({ Title = "캠락", Default = false, Callback = function(v) setCamlock(v) end })
Tab:Toggle({ Title = "바디락", Default = false, Callback = function(v) setBodyLock(v) end })
Tab:Slider({ Title = "캠락 범위", Min = 20, Max = 150, Default = 80, Step = 5, Callback = function(v) S.CamRange = v end })
Tab:Slider({ Title = "캠락 속도", Min = 1, Max = 10, Default = 4, Step = 1, Callback = function(v) S.CamSpeed = v / 10 end })
Tab:Section("방어 / 표시")
Tab:Toggle({ Title = "자동 가드 (애니인식)", Default = false, Callback = function(v)
	S.AutoBlock = v
	rehookBlock()
end })
Tab:Slider({ Title = "가드 거리", Min = 8, Max = 40, Default = 25, Step = 1, Callback = function(v) S.BlockRange = v end })
Tab:Toggle({ Title = "ESP", Default = false, Callback = function(v) S.Esp = v if not v then clearEsp() end end })
Tab:Toggle({ Title = "자동 팜", Default = false, Callback = function(v) setFarm(v) end })
Tab:Slider({ Title = "팜 거리", Min = 20, Max = 150, Default = 70, Step = 5, Callback = function(v) S.FarmRange = v end })

local Move = Window:Tab("이동", "Move", "메뉴")
Move:Toggle({ Title = "속도", Default = false, Callback = function(v)
	S.Speed = v
	if not v then local h = hum() if h then h.WalkSpeed = 16 end end
end })
Move:Slider({ Title = "걷기 속도", Min = 16, Max = 80, Default = 28, Step = 1, Callback = function(v) S.SpeedVal = v end })
Move:Button({ Title = "앞대시 1회", Callback = frontDash })

local CharTab = Window:Tab("원콤", "User", "메뉴")
CharTab:Section("M1 시작 · C 실행")
for i, ch in ipairs(CHARS) do
	local idx = i
	CharTab:Button({
		Title = ch.name .. " 원콤",
		Callback = function()
			S.CharIndex = idx
			runOneShot()
		end,
	})
end
CharTab:Button({ Title = "▶ 원콤 실행 (C)", Callback = runOneShot })
CharTab:Button({ Title = "원콤 중지", Callback = function() S.ComboRunning = false end })

local Misc = Window:Tab("기타", "Misc", "메뉴")
Misc:Button({
	Title = "허브 종료 (확인)",
	Callback = function()
		local btn = Window.Gui and Window.Gui:FindFirstChild("EgenCloseX", true)
		if btn then pcall(function() btn:Activate() end) end
	end,
})

egenAttachClose(Window, function()
	setCamlock(false)
	setBodyLock(false)
	S.Esp = false
	S.Speed = false
	setFarm(false)
	S.AutoBlock = false
	S.ComboRunning = false
	clearEsp()
	clearBlockHooks()
end)

print("[egen] tsb ready · autoblock anims loaded")
