--!nonstrict
-- egen hub · universal · solix-style ui
print("[egen] universal solix-ui")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

-- ===== load solix-style ui =====
local UI
do
	local src
	local paths = {
		"lib/solix_ui.lua",
		"egen_hub/lib/solix_ui.lua",
	}
	for _, p in ipairs(paths) do
		local ok, body = pcall(function()
			if isfile and isfile(p) then return readfile(p) end
		end)
		if ok and type(body) == "string" and #body > 100 then src = body break end
	end
	if not src then
		-- inline fallback minimal (same API)
		src = game:HttpGet("https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/lib/solix_ui.lua")
	end
	local fn, err = loadstring(src)
	if not fn then
		warn("[egen] ui load fail", err)
		return
	end
	UI = fn()
end

local S = {
	Esp = false,
	Aimbot = false,
	AimFov = 120,
	Speed = false,
	SpeedVal = 24,
	Jump = false,
	JumpVal = 50,
	Fly = false,
	Noclip = false,
}

local function hrp()
	local c = LP.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function hum()
	local c = LP.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

-- ESP
local folder = Instance.new("Folder")
folder.Name = "EgenESP"
pcall(function() folder.Parent = game:GetService("CoreGui") end)
if not folder.Parent then folder.Parent = LP:WaitForChild("PlayerGui") end
local HL = {}
local function clearEsp()
	for p, h in pairs(HL) do pcall(function() h:Destroy() end) HL[p] = nil end
end
local function tickEsp()
	if not S.Esp then clearEsp() return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local h = HL[p]
			if not h or not h.Parent then
				h = Instance.new("Highlight")
				h.FillColor = Color3.fromRGB(80, 160, 255)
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
			pcall(function() h:Destroy() end)
			HL[p] = nil
		end
	end
end

-- Aimbot
local function closestInFov()
	local me = hrp()
	if not me then return end
	local center = Cam.ViewportSize / 2
	local best, bestD = nil, S.AimFov
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local head = p.Character:FindFirstChild("Head")
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if head and h and h.Health > 0 then
				local sp, on = Cam:WorldToViewportPoint(head.Position)
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d < bestD then bestD, best = d, head end
				end
			end
		end
	end
	return best
end

RunService.RenderStepped:Connect(function()
	if S.Esp then tickEsp() end
	if S.Aimbot and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local t = closestInFov()
		if t then
			Cam.CFrame = CFrame.new(Cam.CFrame.Position, t.Position)
		end
	end
	local h = hum()
	if h then
		if S.Speed then h.WalkSpeed = S.SpeedVal end
		if S.Jump then h.JumpPower = S.JumpVal pcall(function() h.UseJumpPower = true end) end
	end
end)

-- Fly / noclip simple
local flyBV
local function setFly(on)
	S.Fly = on == true
	local r = hrp()
	if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
	if not S.Fly or not r then return end
	flyBV = Instance.new("BodyVelocity")
	flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	flyBV.Velocity = Vector3.zero
	flyBV.Parent = r
end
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
	if S.Noclip then
		local c = LP.Character
		if c then
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end
	end
end)

local Window = UI.CreateWindow({ Title = "egen hub · Universal", Accent = Color3.fromRGB(74, 158, 255) })
local Combat = Window:AddTab("Combat")
Combat:AddSection("Aim")
Combat:AddToggle({ Title = "Aimbot (RMB)", Default = false, Callback = function(v) S.Aimbot = v end })
Combat:AddSlider({ Title = "Aim FOV", Min = 20, Max = 400, Default = 120, Callback = function(v) S.AimFov = v end })
Combat:AddSection("ESP")
Combat:AddToggle({ Title = "ESP", Default = false, Callback = function(v) S.Esp = v if not v then clearEsp() end end })

local Move = Window:AddTab("Movement")
Move:AddToggle({ Title = "Speed", Default = false, Callback = function(v) S.Speed = v end })
Move:AddSlider({ Title = "WalkSpeed", Min = 16, Max = 200, Default = 24, Callback = function(v) S.SpeedVal = v end })
Move:AddToggle({ Title = "JumpPower", Default = false, Callback = function(v) S.Jump = v end })
Move:AddSlider({ Title = "Jump", Min = 50, Max = 200, Default = 50, Callback = function(v) S.JumpVal = v end })
Move:AddToggle({ Title = "Fly", Default = false, Callback = function(v) setFly(v) end })
Move:AddToggle({ Title = "Noclip", Default = false, Callback = function(v) S.Noclip = v end })

local Misc = Window:AddTab("Misc")
Misc:AddParagraph({ Title = "Controls", Content = "RightShift = hide UI · Delete = close" })
Misc:AddButton({ Title = "Destroy UI", Callback = function()
	S.Esp = false; S.Aimbot = false; setFly(false); S.Noclip = false; clearEsp()
	Window:Destroy()
end })

print("[egen] universal ready")
