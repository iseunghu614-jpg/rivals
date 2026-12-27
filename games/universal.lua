--!nonstrict
--[[ egen hub · universal ]]
print("[egen hub] universal loaded · place", game.PlaceId)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local S = {
    SpeedOn = false, Speed = 50,
    JumpOn = false, Jump = 80,
    FlyOn = false, FlySpeed = 60,
    NoclipOn = false,
}

local function char() return LP.Character end
local function hum()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function hrp()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- noclip
local noclipConn
local function setNoclip(on)
    S.NoclipOn = on
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    if not on then return end
    noclipConn = RunService.Stepped:Connect(function()
        local c = char()
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end)
end

-- fly
local flyBV, flyBG, flyConn
local function setFly(on)
    S.FlyOn = on
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    local root = hrp()
    local h = hum()
    if not on or not root or not h then return end
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    flyBG.P = 9e4
    flyBG.Parent = root
    h.PlatformStand = true
    flyConn = RunService.RenderStepped:Connect(function()
        if not S.FlyOn or not root.Parent then
            setFly(false)
            if h then h.PlatformStand = false end
            return
        end
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        if dir.Magnitude > 0 then dir = dir.Unit * S.FlySpeed end
        flyBV.Velocity = dir
        flyBG.CFrame = cam.CFrame
    end)
end

-- speed / jump loop
RunService.Heartbeat:Connect(function()
    local h = hum()
    if not h then return end
    if S.SpeedOn then
        h.WalkSpeed = S.Speed
    end
    if S.JumpOn then
        pcall(function() h.JumpPower = S.Jump end)
        pcall(function() h.UseJumpPower = true end)
    end
end)

-- minimal clean UI
local gui = Instance.new("ScreenGui")
gui.Name = "EgenUniversal"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local frame = Instance.new("Frame")
frame.AnchorPoint = Vector2.new(0, 0.5)
frame.Position = UDim2.new(0, 16, 0.5, 0)
frame.Size = UDim2.fromOffset(220, 280)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
frame.BorderSizePixel = 0
frame.Parent = gui
local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = frame
local st = Instance.new("UIStroke"); st.Thickness = 0.8; st.Transparency = 0.35; st.Color = Color3.fromRGB(55, 55, 62); st.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 28)
title.Position = UDim2.fromOffset(12, 8)
title.BackgroundTransparency = 1
title.Text = "egen · universal"
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(230, 230, 235)
title.Parent = frame

local y = 42
local function addToggle(label, get, set)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -24, 0, 28)
    b.Position = UDim2.fromOffset(12, y)
    b.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
    b.BorderSizePixel = 0
    b.Text = label .. "  " .. (get() and "ON" or "OFF")
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(210, 210, 215)
    b.Parent = frame
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 5); cc.Parent = b
    b.MouseButton1Click:Connect(function()
        set(not get())
        b.Text = label .. "  " .. (get() and "ON" or "OFF")
        b.BackgroundColor3 = get() and Color3.fromRGB(40, 48, 40) or Color3.fromRGB(28, 28, 32)
    end)
    y = y + 34
end

local function addSlider(label, min, max, get, set)
    local lab = Instance.new("TextLabel")
    lab.Size = UDim2.new(1, -24, 0, 16)
    lab.Position = UDim2.fromOffset(12, y)
    lab.BackgroundTransparency = 1
    lab.Text = label .. ": " .. tostring(get())
    lab.Font = Enum.Font.Gotham
    lab.TextSize = 11
    lab.TextXAlignment = Enum.TextXAlignment.Left
    lab.TextColor3 = Color3.fromRGB(160, 160, 170)
    lab.Parent = frame
    y = y + 18
    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -24, 0, 12)
    bar.Position = UDim2.fromOffset(12, y)
    bar.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    bar.BorderSizePixel = 0
    bar.Text = ""
    bar.Parent = frame
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 3); cc.Parent = bar
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((get() - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(180, 150, 120)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 3); fc.Parent = fill
    local function upd(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + rel * (max - min) + 0.5)
        set(v)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lab.Text = label .. ": " .. tostring(v)
    end
    bar.MouseButton1Down:Connect(function()
        local move, up
        move = UIS.InputChanged:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseMovement then
                upd(i.Position.X)
            end
        end)
        up = UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                move:Disconnect(); up:Disconnect()
            end
        end)
        upd(UIS:GetMouseLocation().X)
    end)
    y = y + 22
end

addToggle("Speed", function() return S.SpeedOn end, function(v) S.SpeedOn = v end)
addSlider("WalkSpeed", 16, 200, function() return S.Speed end, function(v) S.Speed = v end)
addToggle("Jump", function() return S.JumpOn end, function(v) S.JumpOn = v end)
addSlider("JumpPower", 50, 200, function() return S.Jump end, function(v) S.Jump = v end)
addToggle("Fly", function() return S.FlyOn end, function(v) setFly(v) end)
addSlider("FlySpeed", 20, 150, function() return S.FlySpeed end, function(v) S.FlySpeed = v end)
addToggle("Noclip", function() return S.NoclipOn end, function(v) setNoclip(v) end)

-- hide key RightControl
UIS.InputBegan:Connect(function(i, g)
    if g then return end
    if i.KeyCode == Enum.KeyCode.RightControl then
        frame.Visible = not frame.Visible
    end
end)

print("[egen hub] universal UI ready · RightCtrl toggle")
