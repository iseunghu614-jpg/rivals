--!nonstrict
--[[ egen hub · Untitled Boxing · Auto Dodge (toggle) ]]
print("[egen hub] Untitled Boxing Auto Dodge")

local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local player = Players.LocalPlayer

-- 이전 실행분 정리
pcall(function()
    if getgenv().egenDodge then getgenv().egenDodge:Disconnect() end
    if getgenv().egenDodgeChar then getgenv().egenDodgeChar:Disconnect() end
    if getgenv().dodge then getgenv().dodge:Disconnect() end
    if getgenv().dodgeChar then getgenv().dodgeChar:Disconnect() end
end)

local enabled = false
local lastPerfect = nil
local dodgeConn, charConn

local function getState()
    local states = workspace:FindFirstChild("States")
    return states and states:FindFirstChild(player.Name)
end

local function doDodge()
    if not enabled then return end
    local character = player.Character
    if not character then return end

    local perfect = character:GetAttribute("Perfect")
    if perfect == nil or perfect == lastPerfect then return end

    local direction = character:GetAttribute("NeededDirection")
    if direction ~= "Left" and direction ~= "Right" and direction ~= "Backward" and direction ~= "Forward" then
        return
    end

    local state = getState()
    if not state then return end
    local occupied = state:FindFirstChild("Occupied")
    if not occupied then return end
    local locked = occupied:FindFirstChild("LockedOn")
    local dashing = occupied:FindFirstChild("Dashing")
    if not locked or not locked.Value then return end
    if dashing and dashing.Value then return end

    local enemy = locked.Value
    if typeof(enemy) ~= "Instance" then return end
    if enemy:GetAttribute("IsFeinting") == true or enemy:GetAttribute("LocalIsFeinting") == true then
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    local eroot = enemy:FindFirstChild("HumanoidRootPart")
    if root and eroot and (root.Position - eroot.Position).Magnitude > 14 then
        return
    end

    local events = game:GetService("ReplicatedStorage"):FindFirstChild("Events")
    local dash = events and events:FindFirstChild("ForceDash")
    if not dash then return end

    lastPerfect = perfect
    pcall(function() dash:Fire({ Direction = direction }) end)

    local function retry()
        if not enabled then return end
        if player.Character ~= character then return end
        if character:GetAttribute("Perfect") ~= perfect then return end
        local st = getState()
        local occ = st and st:FindFirstChild("Occupied")
        local dashFlag = occ and occ:FindFirstChild("Dashing")
        if not dashFlag or dashFlag.Value == false then
            pcall(function() dash:Fire({ Direction = direction }) end)
        end
    end
    RS.Heartbeat:Once(retry)
    RS.Heartbeat:Once(retry)
end

local function setAutoDodge(on)
    on = on == true
    enabled = on

    if dodgeConn then
        dodgeConn:Disconnect()
        dodgeConn = nil
    end
    if charConn then
        charConn:Disconnect()
        charConn = nil
    end
    pcall(function()
        getgenv().egenDodge = nil
        getgenv().egenDodgeChar = nil
    end)

    if not on then
        lastPerfect = nil
        print("[egen] Auto Dodge OFF")
        return
    end

    lastPerfect = nil
    dodgeConn = RS.Heartbeat:Connect(function()
        if enabled then doDodge() end
    end)
    charConn = player.CharacterAdded:Connect(function()
        lastPerfect = nil
    end)
    pcall(function()
        getgenv().egenDodge = dodgeConn
        getgenv().egenDodgeChar = charConn
    end)
    print("[egen] Auto Dodge ON")
end

-- 기본 OFF (연결 안 함)
setAutoDodge(false)

-- UI
local Rayfield
local ok = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)
if not ok or not Rayfield then
    pcall(function()
        Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"))()
    end)
end

if Rayfield then
    local Window = Rayfield:CreateWindow({
        Name = "egen hub",
        LoadingTitle = "egen hub",
        LoadingSubtitle = "Untitled Boxing",
        Theme = "Default",
        ToggleUIKeybind = "RightControl",
        DisableRayfieldPrompts = true,
        ConfigurationSaving = { Enabled = false },
    })
    local Tab = Window:CreateTab("Combat", 4483362458)
    Tab:CreateSection("Dodge")
    Tab:CreateToggle({
        Name = "Auto Dodge",
        CurrentValue = false,
        Flag = "egen_autododge",
        Callback = function(v)
            setAutoDodge(v)
        end,
    })
    Tab:CreateParagraph({
        Title = "Info",
        Content = "OFF = 완전 정지 / ON = Perfect 시 자동 대시. Right Ctrl = UI",
    })
    pcall(function()
        Rayfield:Notify({ Title = "egen hub", Content = "Auto Dodge default OFF", Duration = 3 })
    end)
else
    warn("[egen] UI load failed — use setAutoDodge(true) in console")
end
