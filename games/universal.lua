--!nonstrict
--[[ egen hub · universal v3 ]]
print("[egen hub] universal v3 ·", game.PlaceId)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local InsertService = game:GetService("InsertService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local S = {
    SpeedOn=false, Speed=50, BaseSpeed=16,
    JumpOn=false, Jump=50, BaseJump=50,
    FlyOn=false, FlySpeed=60,
    NoclipOn=false,
    EspOn=false, AimOn=false, AimFov=180, AimSmooth=0.35, TeamCheck=true,
    HitboxOn=false, HitboxSize=10,
}

local function hum() local c=LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function hrp() local c=LP.Character return c and c:FindFirstChild("HumanoidRootPart") end

local function grabBase()
    local h=hum()
    if not h then return end
    if not S.SpeedOn then S.BaseSpeed=h.WalkSpeed end
    pcall(function() if not S.JumpOn then S.BaseJump=h.JumpPower end end)
end
LP.CharacterAdded:Connect(function() task.wait(0.4) grabBase() end)
task.defer(grabBase)

local function sameTeam(p)
    if not S.TeamCheck then return false end
    if LP.Team and p.Team and LP.Team==p.Team then return true end
    return false
end

-- ===== Movement =====
local noclipConn
local function setNoclip(on)
    S.NoclipOn = on==true
    if noclipConn then noclipConn:Disconnect() noclipConn=nil end
    if not S.NoclipOn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if not S.NoclipOn then return end
        local c=LP.Character if not c then return end
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end)
end

local flyBV,flyBG,flyConn
local function cleanupFly()
    if flyConn then flyConn:Disconnect() flyConn=nil end
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV=nil end
    if flyBG then pcall(function() flyBG:Destroy() end) flyBG=nil end
    local h=hum() if h then pcall(function() h.PlatformStand=false end) end
end
local function setFly(on)
    cleanupFly()
    S.FlyOn=on==true
    if not S.FlyOn then return end
    local root,h=hrp(),hum()
    if not root or not h then S.FlyOn=false return end
    flyBV=Instance.new("BodyVelocity")
    flyBV.MaxForce=Vector3.new(1e5,1e5,1e5)
    flyBV.Velocity=Vector3.zero
    flyBV.Parent=root
    flyBG=Instance.new("BodyGyro")
    flyBG.MaxTorque=Vector3.new(1e5,1e5,1e5)
    flyBG.P=3e4
    flyBG.Parent=root
    h.PlatformStand=true
    flyConn=RunService.RenderStepped:Connect(function()
        if not S.FlyOn or not root.Parent then cleanupFly() S.FlyOn=false return end
        local cam=workspace.CurrentCamera
        local d=Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then d+=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then d-=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then d-=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then d+=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.yAxis end
        flyBV.Velocity=(d.Magnitude>0) and d.Unit*S.FlySpeed or Vector3.zero
        flyBG.CFrame=cam.CFrame
    end)
end

local function setSpeed(on)
    grabBase()
    S.SpeedOn=on==true
    local h=hum()
    if h then h.WalkSpeed = S.SpeedOn and S.Speed or S.BaseSpeed end
end
local function setJump(on)
    grabBase()
    S.JumpOn=on==true
    local h=hum()
    if h then pcall(function() h.UseJumpPower=true h.JumpPower=S.JumpOn and S.Jump or S.BaseJump end) end
end

RunService.Heartbeat:Connect(function()
    local h=hum()
    if not h then return end
    if S.SpeedOn then h.WalkSpeed=S.Speed
    elseif math.abs(h.WalkSpeed-S.Speed)<0.5 then h.WalkSpeed=S.BaseSpeed end
    if S.JumpOn then pcall(function() h.JumpPower=S.Jump end) end
end)

-- ===== ESP (Highlight) =====
local espFolder = Instance.new("Folder")
espFolder.Name = "EgenESP"
pcall(function() espFolder.Parent = game:GetService("CoreGui") end)
if not espFolder.Parent then espFolder.Parent = LP:WaitForChild("PlayerGui") end

local highlights = {}
local function clearEsp()
    for p,h in pairs(highlights) do
        pcall(function() h:Destroy() end)
        highlights[p]=nil
    end
end
local function applyEsp()
    if not S.EspOn then clearEsp() return end
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LP and not sameTeam(plr) and plr.Character then
            local h = highlights[plr]
            if not h or not h.Parent then
                h = Instance.new("Highlight")
                h.FillColor = Color3.fromRGB(220, 80, 90)
                h.OutlineColor = Color3.fromRGB(255, 255, 255)
                h.FillTransparency = 0.55
                h.OutlineTransparency = 0.2
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = espFolder
                highlights[plr] = h
            end
            h.Adornee = plr.Character
        end
    end
    for plr,h in pairs(highlights) do
        if not plr.Parent or not S.EspOn or sameTeam(plr) then
            pcall(function() h:Destroy() end)
            highlights[plr]=nil
        end
    end
end
RunService.RenderStepped:Connect(function()
    if S.EspOn then applyEsp() end
end)
Players.PlayerRemoving:Connect(function(p)
    if highlights[p] then pcall(function() highlights[p]:Destroy() end) highlights[p]=nil end
end)

-- ===== Aimbot (camera, hold RMB) =====
local function closestInFov()
    local best, bestD = nil, S.AimFov
    local center = Cam.ViewportSize/2
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr==LP or sameTeam(plr) then continue end
        local ch=plr.Character
        local part = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
        local hum2 = ch and ch:FindFirstChildOfClass("Humanoid")
        if not part or not hum2 or hum2.Health<=0 then continue end
        local pos, on = Cam:WorldToViewportPoint(part.Position)
        if not on or pos.Z<0 then continue end
        local d = (Vector2.new(pos.X,pos.Y)-center).Magnitude
        if d < bestD then bestD, best = d, part end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    if not S.AimOn then return end
    if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
    local tgt = closestInFov()
    if not tgt then return end
    local goal = CFrame.new(Cam.CFrame.Position, tgt.Position)
    Cam.CFrame = Cam.CFrame:Lerp(goal, math.clamp(S.AimSmooth, 0.05, 1))
end)

-- ===== Hitbox expand (local) =====
local hitboxOrig = {}
local function setHitbox(on)
    S.HitboxOn = on==true
    if not S.HitboxOn then
        for part,sz in pairs(hitboxOrig) do
            pcall(function() if part.Parent then part.Size=sz end end)
        end
        table.clear(hitboxOrig)
        return
    end
end
RunService.Heartbeat:Connect(function()
    if not S.HitboxOn then return end
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr==LP or sameTeam(plr) then continue end
        local ch=plr.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        if root then
            if not hitboxOrig[root] then hitboxOrig[root]=root.Size end
            root.Size = Vector3.new(S.HitboxSize, S.HitboxSize, S.HitboxSize)
            root.Transparency = 0.7
            root.CanCollide = false
        end
    end
end)

-- ===== Sword =====
local function giveSword()
    local ok = pcall(function()
        local tool = Instance.new("Tool")
        tool.Name = "EgenSword"
        tool.RequiresHandle = true
        local handle = Instance.new("Part")
        handle.Name = "Handle"
        handle.Size = Vector3.new(1,1,4)
        handle.Color = Color3.fromRGB(200,200,210)
        handle.Parent = tool
        tool.Parent = LP:FindFirstChild("Backpack") or LP
        -- try classic sword asset
        local model = InsertService:LoadAsset(125013769) -- may fail
        if model then
            local t = model:FindFirstChildOfClass("Tool") or model:FindFirstChildWhichIsA("Tool", true)
            if t then t:Clone().Parent = LP:FindFirstChild("Backpack") or LP end
            model:Destroy()
        end
    end)
    if not ok then
        warn("[egen] sword: game may block InsertService — gave local Tool instead")
    end
end

-- ===== TP helpers (client: only self can move) =====
local function tpToPlayer(name)
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LP and plr.Name:lower():find(name:lower(),1,true) then
            local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local me = hrp()
            if r and me then me.CFrame = r.CFrame * CFrame.new(0,0,3) return true end
        end
    end
    return false
end
local function tpToNearest()
    local me=hrp() if not me then return end
    local best,bd=nil,1e9
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr==LP then continue end
        local r=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if r then
            local d=(r.Position-me.Position).Magnitude
            if d<bd then bd,best=d,r end
        end
    end
    if best then me.CFrame = best.CFrame * CFrame.new(0,0,3) end
end

-- FE: cannot force others to you / kick others from client
local function notifyFE(msg)
    print("[egen hub]", msg)
end

-- ===== Rayfield UI (egen branded) =====
local Rayfield
local ok,err = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)
if not ok or not Rayfield then
    ok,err = pcall(function()
        Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua"))()
    end)
end

if ok and Rayfield then
    print("[egen hub] UI loading...")
    local Window = Rayfield:CreateWindow({
        Name = "egen hub",
        LoadingTitle = "egen hub",
        LoadingSubtitle = "egen · universal",
        Theme = "Default",
        ToggleUIKeybind = "Equals",
        DisableRayfieldPrompts = true,
        ConfigurationSaving = { Enabled = false },
    })

    local Move = Window:CreateTab("Movement", 4483362458)
    Move:CreateSection("Player")
    Move:CreateToggle({ Name="Walk Speed", CurrentValue=false, Flag="spd", Callback=function(v) setSpeed(v) end })
    Move:CreateSlider({ Name="Speed", Range={16,200}, Increment=1, CurrentValue=50, Flag="spdv", Callback=function(v)
        S.Speed=v if S.SpeedOn then local h=hum() if h then h.WalkSpeed=v end end
    end })
    Move:CreateToggle({ Name="Jump Power", CurrentValue=false, Flag="jmp", Callback=function(v) setJump(v) end })
    Move:CreateSlider({ Name="Jump", Range={50,200}, Increment=1, CurrentValue=50, Flag="jmpv", Callback=function(v)
        S.Jump=v if S.JumpOn then local h=hum() if h then pcall(function() h.JumpPower=v end) end end
    end })
    Move:CreateToggle({ Name="Fly (WASD Space/Ctrl)", CurrentValue=false, Flag="fly", Callback=function(v) setFly(v) end })
    Move:CreateSlider({ Name="Fly Speed", Range={20,150}, Increment=1, CurrentValue=60, Flag="flyv", Callback=function(v) S.FlySpeed=v end })
    Move:CreateToggle({ Name="Noclip", CurrentValue=false, Flag="nc", Callback=function(v) setNoclip(v) end })

    local Combat = Window:CreateTab("Combat", 4483362458)
    Combat:CreateSection("Visual / Aim")
    Combat:CreateToggle({ Name="ESP", CurrentValue=false, Flag="esp", Callback=function(v)
        S.EspOn=v==true
        if not S.EspOn then clearEsp() end
    end })
    Combat:CreateToggle({ Name="Aimbot (hold RMB)", CurrentValue=false, Flag="aim", Callback=function(v) S.AimOn=v==true end })
    Combat:CreateSlider({ Name="Aim FOV", Range={50,400}, Increment=5, CurrentValue=180, Flag="aimfov", Callback=function(v) S.AimFov=v end })
    Combat:CreateSlider({ Name="Aim Smooth", Range={1,100}, Increment=1, CurrentValue=35, Flag="aimsm", Callback=function(v) S.AimSmooth=v/100 end })
    Combat:CreateToggle({ Name="Team Check", CurrentValue=true, Flag="team", Callback=function(v) S.TeamCheck=v==true end })
    Combat:CreateToggle({ Name="Hitbox Expand (local)", CurrentValue=false, Flag="hb", Callback=function(v) setHitbox(v) end })
    Combat:CreateSlider({ Name="Hitbox Size", Range={2,25}, Increment=1, CurrentValue=10, Flag="hbs", Callback=function(v) S.HitboxSize=v end })
    Combat:CreateButton({ Name="Give Sword (local)", Callback=function() giveSword() end })

    local Misc = Window:CreateTab("Misc", 4483362458)
    Misc:CreateSection("Teleport")
    Misc:CreateButton({ Name="TP to nearest player", Callback=function() tpToNearest() end })
    Misc:CreateInput({ Name="TP to player name", PlaceholderText="name", Callback=function(txt)
        if txt and #txt>0 then
            if not tpToPlayer(txt) then notifyFE("player not found") end
        end
    end })
    Misc:CreateParagraph({ Title="FE note", Content="다른 사람을 내게 강제 TP하거나 추방하는 건 클라이언트만으로는 대부분의 게임에서 불가합니다." })

    pcall(function()
        Rayfield:Notify({ Title="egen hub", Content="universal ready · + key", Duration=4 })
    end)
    print("[egen hub] ready")
else
    warn("[egen hub] Rayfield fail", err)
end
