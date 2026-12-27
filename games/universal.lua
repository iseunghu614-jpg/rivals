--!nonstrict
--[[ egen hub · universal v2.1 ]]
print("[egen hub] universal ·", game.PlaceId)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local S = {
    SpeedOn = false, Speed = 50, BaseSpeed = 16,
    JumpOn = false, Jump = 50, BaseJump = 50,
    FlyOn = false, FlySpeed = 60,
    NoclipOn = false,
}

local function hum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function grabBase()
    local h = hum()
    if not h then return end
    if not S.SpeedOn then S.BaseSpeed = h.WalkSpeed end
    pcall(function()
        if not S.JumpOn then S.BaseJump = h.JumpPower end
    end)
end
LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    grabBase()
    if S.FlyOn then
        S.FlyOn = false
        -- cleanup happens in setFly
    end
end)
task.defer(grabBase)

-- ----- noclip -----
local noclipConn
local function setNoclip(on)
    S.NoclipOn = on == true
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    if not S.NoclipOn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if not S.NoclipOn then return end
        local c = LP.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end)
end

-- ----- fly -----
local flyBV, flyBG, flyConn
local function cleanupFly()
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG = nil end
    local h = hum()
    if h then pcall(function() h.PlatformStand = false end) end
end

local function setFly(on)
    cleanupFly()
    S.FlyOn = on == true
    if not S.FlyOn then return end
    local root, h = hrp(), hum()
    if not root or not h then S.FlyOn = false return end
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 3e4
    flyBG.Parent = root
    h.PlatformStand = true
    flyConn = RunService.RenderStepped:Connect(function()
        if not S.FlyOn or not root.Parent then
            cleanupFly()
            S.FlyOn = false
            return
        end
        local cam = workspace.CurrentCamera
        local d = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then d += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then d -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then d -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then d += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then d += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then d -= Vector3.yAxis end
        flyBV.Velocity = (d.Magnitude > 0) and (d.Unit * S.FlySpeed) or Vector3.zero
        flyBG.CFrame = cam.CFrame
    end)
end

local function setSpeed(on)
    grabBase()
    S.SpeedOn = on == true
    local h = hum()
    if h then
        h.WalkSpeed = S.SpeedOn and S.Speed or S.BaseSpeed
    end
end

local function setJump(on)
    grabBase()
    S.JumpOn = on == true
    local h = hum()
    if h then
        pcall(function()
            h.UseJumpPower = true
            h.JumpPower = S.JumpOn and S.Jump or S.BaseJump
        end)
    end
end

-- 매 프레임: ON일 때만 강제, OFF면 Base 유지
RunService.Heartbeat:Connect(function()
    local h = hum()
    if not h then return end
    if S.SpeedOn then
        h.WalkSpeed = S.Speed
    else
        -- 다른 시스템이 안 건드리면 Base 유지
        if math.abs(h.WalkSpeed - S.Speed) < 0.5 then
            h.WalkSpeed = S.BaseSpeed
        end
    end
    if S.JumpOn then
        pcall(function() h.JumpPower = S.Jump end)
    end
end)

-- ----- Rayfield (오픈소스 허브 UI) -----
local Rayfield
local ok, err = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)
if not ok or not Rayfield then
    ok, err = pcall(function()
        Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"))()
    end)
end

if ok and Rayfield then
    local Window = Rayfield:CreateWindow({
        Name = "egen hub · universal",
        LoadingTitle = "egen hub",
        LoadingSubtitle = "universal",
        Theme = "Default",
        ToggleUIKeybind = "RightControl",
        DisableRayfieldPrompts = true,
        ConfigurationSaving = { Enabled = false },
    })

    local Tab = Window:CreateTab("Movement", 4483362458)
    Tab:CreateSection("Player")

    Tab:CreateToggle({
        Name = "Walk Speed",
        CurrentValue = false,
        Flag = "spd",
        Callback = function(v) setSpeed(v) end,
    })

    Tab:CreateSlider({
        Name = "Speed",
        Range = {16, 200},
        Increment = 1,
        Suffix = " studs",
        CurrentValue = 50,
        Flag = "spdv",
        Callback = function(v)
            S.Speed = v
            if S.SpeedOn then local h = hum() if h then h.WalkSpeed = v end end
        end,
    })

    Tab:CreateToggle({
        Name = "Jump Power",
        CurrentValue = false,
        Flag = "jmp",
        Callback = function(v) setJump(v) end,
    })

    Tab:CreateSlider({
        Name = "Jump",
        Range = {50, 200},
        Increment = 1,
        CurrentValue = 50,
        Flag = "jmpv",
        Callback = function(v)
            S.Jump = v
            if S.JumpOn then local h = hum() if h then pcall(function() h.JumpPower = v end) end end
        end,
    })

    Tab:CreateToggle({
        Name = "Fly (WASD + Space/Ctrl)",
        CurrentValue = false,
        Flag = "fly",
        Callback = function(v) setFly(v) end,
    })

    Tab:CreateSlider({
        Name = "Fly Speed",
        Range = {20, 150},
        Increment = 1,
        CurrentValue = 60,
        Flag = "flyv",
        Callback = function(v) S.FlySpeed = v end,
    })

    Tab:CreateToggle({
        Name = "Noclip",
        CurrentValue = false,
        Flag = "nc",
        Callback = function(v) setNoclip(v) end,
    })

    pcall(function()
        Rayfield:Notify({ Title = "egen hub", Content = "Universal ready · Right Ctrl", Duration = 4 })
    end)
    print("[egen hub] Rayfield UI loaded")
else
    warn("[egen hub] Rayfield fail:", err)
    -- LiquidGlass fallback
    local LG
    local ok2 = pcall(function()
        LG = loadstring(game:HttpGet("https://raw.githubusercontent.com/fischgesichtert/LiquidGlass/main/dist/LiquidGlass.lua"))()
    end)
    if ok2 and LG then
        local Window = LG:CreateWindow({ Title = "egen hub", Subtitle = "universal", Icon = "zap" })
        local Tab = Window:AddTab({ Title = "Movement", Icon = "gauge" })
        local Sec = Tab:AddSection("Player")
        Sec:AddToggle({ Title = "Walk Speed", Default = false, Callback = function(v) setSpeed(v) end })
        Sec:AddSlider({ Title = "Speed", Min = 16, Max = 200, Default = 50, Callback = function(v)
            S.Speed = v
            if S.SpeedOn then local h = hum() if h then h.WalkSpeed = v end end
        end })
        Sec:AddToggle({ Title = "Jump Power", Default = false, Callback = function(v) setJump(v) end })
        Sec:AddSlider({ Title = "Jump", Min = 50, Max = 200, Default = 50, Callback = function(v)
            S.Jump = v
            if S.JumpOn then local h = hum() if h then pcall(function() h.JumpPower = v end) end end
        end })
        Sec:AddToggle({ Title = "Fly", Default = false, Callback = function(v) setFly(v) end })
        Sec:AddSlider({ Title = "Fly Speed", Min = 20, Max = 150, Default = 60, Callback = function(v) S.FlySpeed = v end })
        Sec:AddToggle({ Title = "Noclip", Default = false, Callback = function(v) setNoclip(v) end })
        pcall(function() LG:Notify({ Title = "egen hub", Content = "Universal ready", Type = "Success" }) end)
        print("[egen hub] LiquidGlass fallback")
    end
end
