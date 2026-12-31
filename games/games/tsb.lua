--!nonstrict
--[[ egen hub · TSB full combat · character combos · C to execute ]]
print("[egen hub] TSB full v2")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local S = {
    AutoBlock=false, BlockRange=14,
    Esp=false, AutoFarm=false, FarmRange=60,
    Character="Saitama", Combo="Basic",
    ComboRunning=false, Enabled=true,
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
    for _=1,(n or 1) do m1(0.045); task.wait(gap or 0.27) end
end
local function skill(n)
    local map = {
        [1]=Enum.KeyCode.One, [2]=Enum.KeyCode.Two,
        [3]=Enum.KeyCode.Three, [4]=Enum.KeyCode.Four,
    }
    if map[n] then keyTap(map[n], 0.08) end
end
local function dash() keyTap(Enum.KeyCode.Q, 0.07) end
local function jump() keyTap(Enum.KeyCode.Space, 0.07) end
local function lookPitch(deg)
    pcall(function() Cam.CFrame = Cam.CFrame * CFrame.Angles(math.rad(deg), 0, 0) end)
end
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

-- ===== Combo library (input macros from public guides) =====
local CHAR_COMBOS = {
    Saitama = {
        Basic = function()
            m1x(4, 0.26); skill(1); task.wait(0.5); skill(2)
        end,
        HoneyBadger = function()
            m1x(3, 0.26); skill(1); task.wait(0.4)
            lookPitch(25); m1(); task.wait(0.15); lookPitch(-25)
            lookPitch(-15); m1(); task.wait(0.12); lookPitch(15)
            dash(); task.wait(0.2); m1x(3, 0.26)
            skill(3); task.wait(0.25); dash(); task.wait(0.15)
            m1x(3, 0.26); lookPitch(-12); m1(); task.wait(0.1); lookPitch(12)
            skill(2)
        end,
        ShoveExtend = function()
            m1x(3, 0.26); skill(3); task.wait(0.2); dash(); task.wait(0.15); m1x(3, 0.26)
        end,
        UppercutCatch = function()
            m1x(3, 0.26); lookPitch(-15); m1(); task.wait(0.1); lookPitch(15)
            dash(); task.wait(0.18); m1x(3, 0.26)
        end,
        Wallish = function()
            m1x(4, 0.26); task.wait(0.15); dash(); task.wait(0.2); m1x(3, 0.26)
        end,
    },
    Garou = {
        Basic = function()
            m1x(3, 0.26); skill(1); task.wait(0.4); m1x(2, 0.26)
        end,
        FlowGrasp = function()
            skill(1); task.wait(0.45); dash(); task.wait(0.12); skill(3); task.wait(0.4); m1x(4, 0.26)
        end,
        Whirlwind = function()
            m1x(3, 0.26); skill(2); task.wait(0.55); skill(1); task.wait(0.35)
            dash(); task.wait(0.12); skill(3); task.wait(0.35); dash(); task.wait(0.15); m1x(3, 0.26)
        end,
        TrueDownslam = function()
            m1(); task.wait(0.28); m1(); task.wait(0.18)
            jump(); task.wait(0.1); m1(); task.wait(0.12)
            lookPitch(28); m1(); task.wait(0.15); lookPitch(-28)
        end,
        UppercutDash = function()
            m1x(3, 0.26); lookPitch(-16); m1(); task.wait(0.1); lookPitch(16)
            dash(); task.wait(0.2); m1x(3, 0.26)
        end,
        GuideLong = function()
            dash(); task.wait(0.15); m1x(3, 0.26); lookPitch(-14); m1(); task.wait(0.1); lookPitch(14)
            skill(2); task.wait(0.5); jump(); task.wait(0.05); skill(1); task.wait(0.4)
            m1x(3, 0.26); lookPitch(22); m1(); task.wait(0.12); lookPitch(-22)
            skill(3); task.wait(0.35); dash(); task.wait(0.15); m1x(4, 0.26)
        end,
    },
    Genos = {
        Basic = function()
            skill(1); task.wait(0.35); m1x(3, 0.26); skill(2)
        end,
        IgnitionExtend = function()
            m1x(4, 0.26); skill(1); task.wait(0.35); dash(); task.wait(0.15); m1x(3, 0.26)
        end,
        Farm = function()
            m1x(3, 0.26); skill(2); task.wait(0.4); skill(3); task.wait(0.3); m1x(2, 0.26)
        end,
    },
    Sonic = {
        Basic = function()
            m1x(4, 0.26); jump(); task.wait(0.08); skill(1); task.wait(0.35); m1x(3, 0.26)
        end,
        Blitz = function()
            skill(2); task.wait(0.25); m1x(4, 0.24); skill(3); task.wait(0.3); dash()
        end,
        Guide = function()
            m1x(4, 0.26); jump(); task.wait(0.08); skill(1); task.wait(0.3)
            m1x(3, 0.26); skill(2); task.wait(0.3); m1x(3, 0.26)
            lookPitch(22); m1(); task.wait(0.1); lookPitch(-22)
            skill(3); task.wait(0.25); skill(4)
        end,
    },
    MetalBat = {
        Basic = function()
            dash(); task.wait(0.12); m1x(3, 0.26); lookPitch(-14); m1(); task.wait(0.1); lookPitch(14)
            skill(1); task.wait(0.4); m1x(3, 0.26)
        end,
        Homerun = function()
            dash(); task.wait(0.12); m1x(3, 0.26); lookPitch(-14); m1(); task.wait(0.1); lookPitch(14)
            skill(4); task.wait(0.35); skill(2); task.wait(0.35); skill(3)
            task.wait(0.25); dash(); task.wait(0.12); m1x(3, 0.26)
        end,
    },
    Atomic = {
        Basic = function()
            m1x(4, 0.26); dash(); task.wait(0.15); m1x(4, 0.26); skill(3)
        end,
        Cleave = function()
            m1x(3, 0.26); skill(1); task.wait(0.35); skill(2); task.wait(0.3); dash(); m1x(3, 0.26)
        end,
    },
    Tatsumaki = {
        Basic = function()
            m1x(3, 0.26); skill(1); task.wait(0.4); m1x(2, 0.26); skill(2)
        end,
        Lift = function()
            skill(1); task.wait(0.35); m1x(4, 0.26); skill(3); task.wait(0.3); dash()
        end,
    },
    MartialArtist = {
        Basic = function()
            m1x(4, 0.26); skill(1); task.wait(0.35); m1x(3, 0.26)
        end,
        Pressure = function()
            m1x(3, 0.26); skill(2); task.wait(0.35); dash(); task.wait(0.12); m1x(3, 0.26); skill(3)
        end,
    },
    Universal = {
        M1String = function() m1x(4, 0.27) end,
        M1Dash = function() m1x(4, 0.26); dash(); task.wait(0.18); m1x(3, 0.26) end,
        Downslam = function()
            m1x(3, 0.26); lookPitch(25); m1(); task.wait(0.12); lookPitch(-25)
        end,
        Uppercut = function()
            m1x(3, 0.26); lookPitch(-16); m1(); task.wait(0.12); lookPitch(16)
        end,
        WallCombo = function()
            m1x(4, 0.26); task.wait(0.18); dash(); task.wait(0.2); m1x(3, 0.26)
        end,
        TrueDownslam = function()
            m1(); task.wait(0.28); m1(); task.wait(0.18)
            jump(); task.wait(0.1); m1(); task.wait(0.12)
            lookPitch(28); m1(); task.wait(0.15); lookPitch(-28)
        end,
    },
}

local CHAR_NAMES = {"Saitama","Garou","Genos","Sonic","MetalBat","Atomic","Tatsumaki","MartialArtist","Universal"}

local function comboList(charName)
    local t = CHAR_COMBOS[charName]
    if not t then return {"Basic"} end
    local names = {}
    for k in pairs(t) do table.insert(names, k) end
    table.sort(names)
    return names
end

local function runSelectedCombo()
    if S.ComboRunning or not S.Enabled then return end
    local bag = CHAR_COMBOS[S.Character]
    if not bag then return end
    local fn = bag[S.Combo]
    if not fn then
        warn("[egen] combo missing", S.Character, S.Combo)
        return
    end
    S.ComboRunning = true
    print("[egen] RUN", S.Character, S.Combo)
    local ok, err = pcall(fn)
    if not ok then warn("[egen] combo err", err) end
    S.ComboRunning = false
end

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.C then
        runSelectedCombo()
    end
end)

-- ===== ESP =====
local espFolder = Instance.new("Folder")
espFolder.Name = "EgenTSBESP"
pcall(function() espFolder.Parent = game:GetService("CoreGui") end)
if not espFolder.Parent then espFolder.Parent = LP:WaitForChild("PlayerGui") end
local HL = {}
local function clearEsp()
    for p,h in pairs(HL) do pcall(function() h:Destroy() end) HL[p]=nil end
end
local function tickEsp()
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
                h.Parent=espFolder
                HL[p]=h
            end
            h.Adornee=p.Character
        end
    end
    for p,h in pairs(HL) do
        if not p.Parent or not S.Esp or not p.Character then
            pcall(function() h:Destroy() end) HL[p]=nil
        end
    end
end
RunService.RenderStepped:Connect(function() if S.Esp then tickEsp() end end)

-- ===== Auto Block =====
local blockConns = {}
local lastBlock = 0
local function pressF()
    if tick()-lastBlock < 0.12 then return end
    lastBlock = tick()
    keyTap(Enum.KeyCode.F, 0.32)
end
local function attackish(track)
    if not track or not track.Animation then return false end
    local n = string.lower(tostring(track.Name).." "..tostring(track.Animation.AnimationId))
    if n:find("idle") or n:find("walk") or n:find("run") or n:find("jump") or n:find("fall") or n:find("block") then
        return false
    end
    return true
end
local function hookPlr(plr, character)
    if plr==LP then return end
    local humanoid=character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local c=humanoid.AnimationPlayed:Connect(function(track)
        if not S.AutoBlock then return end
        if not attackish(track) then return end
        local me, root = hrp(), character:FindFirstChild("HumanoidRootPart")
        if not me or not root then return end
        if (root.Position-me.Position).Magnitude > S.BlockRange then return end
        local toMe = me.Position-root.Position
        if toMe.Magnitude<1 or root.CFrame.LookVector:Dot(toMe.Unit)>0.12 then
            pressF()
        end
    end)
    table.insert(blockConns, c)
end
local function rehookBlock()
    for _,c in ipairs(blockConns) do pcall(function() c:Disconnect() end) end
    table.clear(blockConns)
    for _,p in ipairs(Players:GetPlayers()) do
        if p.Character then hookPlr(p, p.Character) end
        p.CharacterAdded:Connect(function(ch)
            task.wait(0.25)
            if S.AutoBlock then hookPlr(p, ch) end
        end)
    end
end
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(ch)
        task.wait(0.25)
        if S.AutoBlock then hookPlr(p, ch) end
    end)
end)

-- ===== Auto Farm (open-source style: stick behind + attack spam) =====
local farmConn
local lastFarmM1 = 0
local function resolveAttackRemote()
    local rs = game:GetService("ReplicatedStorage")
    local names = {"Attack", "Punch", "M1", "Combat", "Hit", "Damage"}
    local found
    pcall(function()
        for _, d in ipairs(rs:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                local n = string.lower(d.Name)
                for _, k in ipairs(names) do
                    if n:find(string.lower(k)) then found = d break end
                end
            end
            if found then break end
        end
    end)
    return found
end
local AttackRemote = nil
task.defer(function() AttackRemote = resolveAttackRemote() end)

local function setFarm(on)
    S.AutoFarm = on == true
    if farmConn then farmConn:Disconnect() farmConn = nil end
    if not S.AutoFarm then return end
    if not AttackRemote then AttackRemote = resolveAttackRemote() end
    farmConn = RunService.RenderStepped:Connect(function()
        if not S.AutoFarm or S.ComboRunning then return end
        local me = hrp()
        if not me then return end
        local tgt = select(1, nearest(S.FarmRange))
        if not tgt or not tgt.Character then return end
        local enemyRoot = tgt.Character:FindFirstChild("HumanoidRootPart")
        local enemyHum = tgt.Character:FindFirstChildOfClass("Humanoid")
        if not enemyRoot or not enemyHum or enemyHum.Health <= 0 then return end
        -- stick behind target (common OS farm pattern)
        pcall(function()
            me.CFrame = enemyRoot.CFrame * CFrame.new(0, 0, 3.2)
        end)
        if tick() - lastFarmM1 > 0.18 then
            lastFarmM1 = tick()
            m1(0.04)
            if AttackRemote then
                pcall(function()
                    if AttackRemote:IsA("RemoteEvent") then
                        AttackRemote:FireServer()
                    end
                end)
            end
        end
    end)
end

-- optional: load external keyless farm pack (if URL alive)
local function loadOpenSourceFarm()
    local urls = {
        "https://raw.githubusercontent.com/Lemonchity/LemonNewEra-Beta-/refs/heads/main/cesyncV2tsb",
        "https://raw.githubusercontent.com/Mautiku/ehh/main/strong%20guest.lua.txt",
    }
    for _, url in ipairs(urls) do
        local ok, body = pcall(function() return game:HttpGet(url, true) end)
        if ok and type(body) == "string" and #body > 200 and not body:find("^404") then
            local fn, err = loadstring(body)
            if fn then
                local ok2, e2 = pcall(fn)
                if ok2 then
                    print("[egen] OS farm loaded", url)
                    return true
                else
                    warn("[egen] OS farm runtime", e2)
                end
            else
                warn("[egen] OS farm compile", err)
            end
        end
    end
    warn("[egen] OS farm sources failed")
    return false
end

-- ===== Rayfield UI =====
local Rayfield
pcall(function() Rayfield=loadstring(game:HttpGet("https://sirius.menu/rayfield"))() end)
if not Rayfield then
    pcall(function() Rayfield=loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"))() end)
end
if not Rayfield then warn("[egen] Rayfield fail") return end

local Window = Rayfield:CreateWindow({
    Name = "egen hub · TSB",
    LoadingTitle = "egen hub",
    LoadingSubtitle = "TSB Combat",
    Theme = "Default",
    ToggleUIKeybind = "RightShift",
    DisableRayfieldPrompts = true,
    ConfigurationSaving = { Enabled = false },
})

local TabC = Window:CreateTab("Combat", 4483362458)
TabC:CreateToggle({ Name="Auto Block", CurrentValue=false, Flag="ab", Callback=function(v)
    S.AutoBlock=v==true
    if S.AutoBlock then rehookBlock() else
        for _,c in ipairs(blockConns) do pcall(function() c:Disconnect() end) end
        table.clear(blockConns)
    end
end})
TabC:CreateSlider({ Name="Block Range", Range={6,25}, Increment=1, CurrentValue=14, Flag="abr", Callback=function(v) S.BlockRange=v end})
TabC:CreateToggle({ Name="ESP", CurrentValue=false, Flag="esp", Callback=function(v)
    S.Esp=v==true; if not S.Esp then clearEsp() end
end})
TabC:CreateToggle({ Name="Auto Farm", CurrentValue=false, Flag="af", Callback=function(v) setFarm(v) end})
TabC:CreateSlider({ Name="Farm Range", Range={20,150}, Increment=5, CurrentValue=60, Flag="fr", Callback=function(v) S.FarmRange=v end})
TabC:CreateButton({ Name="Load Open Source Farm (external)", Callback=function()
    task.spawn(loadOpenSourceFarm)
end})

local TabCombo = Window:CreateTab("Combo", 4483362458)
TabCombo:CreateSection("캐릭터 선택 → 콤보 → C키")

local comboDropdown
local function refreshCombos(charName)
    S.Character = charName
    local opts = comboList(charName)
    S.Combo = opts[1] or "Basic"
    -- Rayfield may not support live option replace; notify user to reselect
    pcall(function()
        Rayfield:Notify({ Title="Character", Content=charName.." · combos: "..table.concat(opts, ", "), Duration=4 })
    end)
end

TabCombo:CreateDropdown({
    Name = "Character",
    Options = CHAR_NAMES,
    CurrentOption = { "Saitama" },
    Flag = "char",
    Callback = function(opt)
        local name = type(opt)=="table" and opt[1] or opt
        refreshCombos(name)
    end,
})

local allComboNames = {}
do
    local set = {}
    for _,ch in ipairs(CHAR_NAMES) do
        for _,n in ipairs(comboList(ch)) do set[n]=true end
    end
    for n in pairs(set) do table.insert(allComboNames, n) end
    table.sort(allComboNames)
end

TabCombo:CreateDropdown({
    Name = "Combo",
    Options = allComboNames,
    CurrentOption = { "Basic" },
    Flag = "cmb",
    Callback = function(opt)
        local name = type(opt)=="table" and opt[1] or opt
        S.Combo = name
    end,
})

TabCombo:CreateButton({ Name="Run Combo (or press C)", Callback=function() runSelectedCombo() end})
TabCombo:CreateParagraph({
    Title="Note",
    Content="스킬 슬롯 1~4 가 캐릭터 스킬에 연결돼 있어야 함. 핑에 따라 타이밍 오차 가능. RightShift=UI, Delete=종료, C=콤보",
})

local TabUI = Window:CreateTab("UI", 4483362458)
TabUI:CreateButton({ Name="Destroy UI", Callback=function()
    S.Enabled=false; S.AutoBlock=false; setFarm(false); clearEsp()
    pcall(function() Rayfield:Destroy() end)
end})

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode==Enum.KeyCode.Delete then
        S.Enabled=false; S.AutoBlock=false; setFarm(false); clearEsp()
        pcall(function() Rayfield:Destroy() end)
    end
end)

pcall(function()
    Rayfield:Notify({ Title="egen hub", Content="TSB ready · pick character · C=combo", Duration=5 })
end)
print("[egen hub] TSB full ready")
