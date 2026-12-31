--!nonstrict
print("[egen] tsb liquid-glass")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

local Glass = loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()
local Window = Glass.new({
	Title = "egen hub · TSB",
	KeyCode = Enum.KeyCode.LeftAlt,
	Width = 740,
	Height = 520,
})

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
	if i.KeyCode==Enum.KeyCode.Minus or i.KeyCode==Enum.KeyCode.KeypadMinus then
		pcall(function() if Window.Toggle then Window:Toggle() end end)
	end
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
local function rehookBlock()
	for _,c in ipairs(blockConns) do pcall(function() c:Disconnect() end) end
	table.clear(blockConns)
	if not S.AutoBlock then return end
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			local humanoid=p.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				local c=humanoid.AnimationPlayed:Connect(function(track)
					if not S.AutoBlock then return end
					local me, root = hrp(), p.Character:FindFirstChild("HumanoidRootPart")
					if not me or not root then return end
					if (root.Position-me.Position).Magnitude > S.BlockRange then return end
					pressF()
				end)
				table.insert(blockConns,c)
			end
		end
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

local Tab = Window:Tab("전투", "Combat", "메뉴")
Tab:Section("Combat")
Tab:Toggle({ Title = "Auto Block", Default = false, Callback = function(v) S.AutoBlock=v rehookBlock() end })
Tab:Slider({ Title = "Block Range", Min = 6, Max = 25, Default = 14, Step = 1, Callback = function(v) S.BlockRange=v end })
Tab:Toggle({ Title = "ESP", Default = false, Callback = function(v) S.Esp=v if not v then clearEsp() end end })
Tab:Toggle({ Title = "Auto Farm", Default = false, Callback = function(v) setFarm(v) end })
Tab:Slider({ Title = "Farm Range", Min = 20, Max = 150, Default = 60, Step = 5, Callback = function(v) S.FarmRange=v end })
Tab:Button({ Title = "Run Combo (C)", Callback = runBasicCombo })

print("[egen] tsb liquid-glass ready")
