--!nonstrict
--[[
    egen hub v1.3
    - 항상 키 인증 (저장 안 함)
    - 키: egen goat
    - Clean ImGui 스타일 키 UI (얇은 윤곽)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/main.lua"))()
]]

math.randomseed(tick() % 1e9)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local CFG = {
    HubName = "egen hub",
    Version = "1.3.0",
    Keys = { "egen goat" },
    KeysUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/keys.txt",
    KeyLink = "https://discord.gg/your-server",
    BaseUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/",
    Games = {
        [10449761463] = "games/tsb.lua",
    },
    GameNameMatch = {
        { keywords = { "rivals" }, path = "games/rivals.lua" },
        { keywords = { "untitled boxing", "boxing game", "boxing" }, path = "games/untitled_boxing.lua" },
        { keywords = { "strongest battlegrounds", "the strongest", "battlegrounds", "tsb" }, path = "games/tsb.lua" },
    },
    UniversalPath = "games/universal.lua",
    ForceRivals = false, -- true면 모든 게임에서 라이벌만 로드됨
    -- 항상 키 입력 (자동 로그인 없음)
    AlwaysAskKey = true,
    Accent = Color3.fromRGB(200, 170, 140),
    Accent2 = Color3.fromRGB(160, 150, 145),
    Panel = Color3.fromRGB(18, 18, 20),
    Panel2 = Color3.fromRGB(28, 28, 32),
    Text = Color3.fromRGB(235, 235, 240),
    Dim = Color3.fromRGB(140, 140, 150),
    Risk = Color3.fromRGB(220, 90, 100),
    Ok = Color3.fromRGB(110, 200, 140),
}

local function log(...) print("[egen hub]", ...) end

local function httpGet(url)
    local tries = {
        function() return game:HttpGet(url, true) end,
        function()
            local req = (syn and syn.request) or (http and http.request) or request
            if type(req) ~= "function" then return nil end
            local res = req({ Url = url, Method = "GET" })
            if type(res) == "table" then return res.Body or res.body end
        end,
    }
    for _, fn in ipairs(tries) do
        local ok, body = pcall(fn)
        if ok and type(body) == "string" and #body > 20 and not body:find("^404") then
            return body
        end
    end
    return nil
end

local function parentGui(gui)
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then
        pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)
    end
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = p
    return c
end

-- 얇은 윤곽선 (0.6~1)
local function stroke(p, col, th, tr)
    local s = Instance.new("UIStroke")
    s.Color = col or CFG.Accent2
    s.Thickness = th or 0.8
    s.Transparency = tr or 0.45
    s.Parent = p
    return s
end

local function tween(obj, t, props)
    local tw = TweenService:Create(obj, TweenInfo.new(t or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function destroyOld()
    for _, name in ipairs({ "EgenHubSplash", "EgenHubAuth", "EgenHubStatus" }) do
        pcall(function()
            local g = CoreGui:FindFirstChild(name)
            if g then g:Destroy() end
        end)
        pcall(function()
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg then
                local g = pg:FindFirstChild(name)
                if g then g:Destroy() end
            end
        end)
    end
end

local statusGui, statusLabel
local function ensureStatus()
    if statusGui and statusGui.Parent and statusLabel then return statusLabel end
    statusGui = Instance.new("ScreenGui")
    statusGui.Name = "EgenHubStatus"
    statusGui.IgnoreGuiInset = true
    statusGui.DisplayOrder = 10000
    parentGui(statusGui)
    statusLabel = Instance.new("TextLabel")
    statusLabel.AnchorPoint = Vector2.new(0.5, 1)
    statusLabel.Position = UDim2.new(0.5, 0, 1, -28)
    statusLabel.Size = UDim2.fromOffset(480, 28)
    statusLabel.BackgroundColor3 = CFG.Panel
    statusLabel.BackgroundTransparency = 0.2
    statusLabel.BorderSizePixel = 0
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextSize = 12
    statusLabel.TextColor3 = CFG.Accent2
    statusLabel.Text = "egen hub"
    statusLabel.Parent = statusGui
    corner(statusLabel, 5)
    stroke(statusLabel, CFG.Accent2, 0.7, 0.5)
    return statusLabel
end

local function setStatus(msg, color)
    local lab = ensureStatus()
    lab.Text = "egen hub · " .. tostring(msg)
    if color then lab.TextColor3 = color end
    log(msg)
end

local function hideStatusLater(sec)
    task.delay(sec or 3.5, function()
        pcall(function()
            if statusLabel then tween(statusLabel, 0.35, { TextTransparency = 1, BackgroundTransparency = 1 }) end
        end)
        task.delay(0.4, function()
            pcall(function() if statusGui then statusGui:Destroy() end end)
        end)
    end)
end

-- Clean ImGui 느낌 스플래시 (얇고 미니멀)
local function playSplash(onDone)
    destroyOld()
    local gui = Instance.new("ScreenGui")
    gui.Name = "EgenHubSplash"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9999
    parentGui(gui)

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(280, 120)
    card.BackgroundColor3 = CFG.Panel
    card.BackgroundTransparency = 1
    card.BorderSizePixel = 0
    card.Parent = bg
    corner(card, 8)
    stroke(card, CFG.Accent2, 0.7, 1)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 36)
    title.Position = UDim2.fromOffset(0, 28)
    title.BackgroundTransparency = 1
    title.Text = CFG.HubName
    title.Font = Enum.Font.GothamBold
    title.TextSize = 22
    title.TextColor3 = CFG.Text
    title.TextTransparency = 1
    title.Parent = card

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, 0, 0, 18)
    sub.Position = UDim2.fromOffset(0, 64)
    sub.BackgroundTransparency = 1
    sub.Text = "v" .. CFG.Version
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 12
    sub.TextColor3 = CFG.Dim
    sub.TextTransparency = 1
    sub.Parent = card

    local barBg = Instance.new("Frame")
    barBg.AnchorPoint = Vector2.new(0.5, 0)
    barBg.Position = UDim2.new(0.5, 0, 0, 92)
    barBg.Size = UDim2.fromOffset(120, 2)
    barBg.BackgroundColor3 = CFG.Panel2
    barBg.BorderSizePixel = 0
    barBg.BackgroundTransparency = 1
    barBg.Parent = card
    corner(barBg, 1)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(0, 2)
    bar.BackgroundColor3 = CFG.Accent
    bar.BorderSizePixel = 0
    bar.Parent = barBg
    corner(bar, 1)

    tween(bg, 0.35, { BackgroundTransparency = 0.15 })
    tween(card, 0.4, { BackgroundTransparency = 0.05 })
    task.wait(0.1)
    local st = card:FindFirstChildOfClass("UIStroke")
    if st then tween(st, 0.4, { Transparency = 0.4 }) end
    tween(title, 0.4, { TextTransparency = 0 })
    tween(sub, 0.4, { TextTransparency = 0.2 })
    tween(barBg, 0.3, { BackgroundTransparency = 0 })
    tween(bar, 0.9, { Size = UDim2.fromOffset(120, 2) })
    task.wait(1.05)
    tween(title, 0.25, { TextTransparency = 1 })
    tween(sub, 0.25, { TextTransparency = 1 })
    tween(barBg, 0.25, { BackgroundTransparency = 1 })
    tween(bar, 0.25, { BackgroundTransparency = 1 })
    tween(card, 0.3, { BackgroundTransparency = 1 })
    if st then tween(st, 0.25, { Transparency = 1 }) end
    tween(bg, 0.3, { BackgroundTransparency = 1 })
    task.wait(0.35)
    pcall(function() gui:Destroy() end)
    if onDone then onDone() end
end

local function loadRemoteKeys()
    local set = {}
    for _, k in ipairs(CFG.Keys) do
        set[k] = true
        set[string.lower(k)] = true
    end
    local body = httpGet(CFG.KeysUrl)
    if body then
        for line in string.gmatch(body, "[^\r\n]+") do
            local key = line:match("^%s*(.-)%s*$") or ""
            if key ~= "" and not key:match("^#") then
                set[key] = true
                set[string.lower(key)] = true
            end
        end
    end
    return set
end

local function validateKey(input, keySet)
    local k = (type(input) == "string" and input:match("^%s*(.-)%s*$")) or ""
    if k == "" then return false end
    return keySet[k] == true or keySet[string.lower(k)] == true
end

local function copyText(text)
    return pcall(function()
        if setclipboard then setclipboard(text)
        elseif toclipboard then toclipboard(text) end
    end)
end

-- 항상 키 창 (저장/자동로그인 없음)
local function showAuth(onSuccess)
    local keySet = loadRemoteKeys()
    local gui = Instance.new("ScreenGui")
    gui.Name = "EgenHubAuth"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9998
    parentGui(gui)

    local dim = Instance.new("Frame")
    dim.Size = UDim2.fromScale(1, 1)
    dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    dim.BackgroundTransparency = 0.45
    dim.BorderSizePixel = 0
    dim.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(360, 250)
    card.BackgroundColor3 = CFG.Panel
    card.BorderSizePixel = 0
    card.Parent = gui
    corner(card, 8)
    stroke(card, Color3.fromRGB(55, 55, 62), 0.9, 0.25)

    local brand = Instance.new("TextLabel")
    brand.Position = UDim2.fromOffset(22, 18)
    brand.Size = UDim2.fromOffset(316, 24)
    brand.BackgroundTransparency = 1
    brand.Text = CFG.HubName
    brand.Font = Enum.Font.GothamBold
    brand.TextSize = 18
    brand.TextXAlignment = Enum.TextXAlignment.Left
    brand.TextColor3 = CFG.Text
    brand.Parent = card

    local desc = Instance.new("TextLabel")
    desc.Position = UDim2.fromOffset(22, 44)
    desc.Size = UDim2.fromOffset(316, 18)
    desc.BackgroundTransparency = 1
    desc.Text = "Enter key to continue"
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 12
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextColor3 = CFG.Dim
    desc.Parent = card

    local box = Instance.new("TextBox")
    box.Position = UDim2.fromOffset(22, 80)
    box.Size = UDim2.fromOffset(316, 38)
    box.BackgroundColor3 = CFG.Panel2
    box.BorderSizePixel = 0
    box.PlaceholderText = "key..."
    box.Text = ""
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 13
    box.TextColor3 = CFG.Text
    box.PlaceholderColor3 = Color3.fromRGB(100, 100, 110)
    box.ClearTextOnFocus = false
    box.Parent = card
    corner(box, 6)
    stroke(box, Color3.fromRGB(50, 50, 56), 0.8, 0.3)

    local status = Instance.new("TextLabel")
    status.Position = UDim2.fromOffset(22, 126)
    status.Size = UDim2.fromOffset(316, 16)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextColor3 = CFG.Risk
    status.Parent = card

    local btn = Instance.new("TextButton")
    btn.Position = UDim2.fromOffset(22, 152)
    btn.Size = UDim2.fromOffset(316, 38)
    btn.BackgroundColor3 = Color3.fromRGB(45, 42, 40)
    btn.BorderSizePixel = 0
    btn.Text = "Verify"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = CFG.Text
    btn.AutoButtonColor = false
    btn.Parent = card
    corner(btn, 6)
    stroke(btn, CFG.Accent, 0.9, 0.35)

    local getKey = Instance.new("TextButton")
    getKey.Position = UDim2.fromOffset(22, 200)
    getKey.Size = UDim2.fromOffset(316, 30)
    getKey.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
    getKey.BorderSizePixel = 0
    getKey.Text = "Get Key"
    getKey.Font = Enum.Font.GothamMedium
    getKey.TextSize = 12
    getKey.TextColor3 = CFG.Dim
    getKey.Parent = card
    corner(getKey, 5)
    stroke(getKey, Color3.fromRGB(48, 48, 54), 0.7, 0.4)

    getKey.MouseButton1Click:Connect(function()
        local ok = copyText(CFG.KeyLink)
        status.TextColor3 = CFG.Ok
        status.Text = ok and "link copied" or CFG.KeyLink
    end)

    local busy = false
    local function tryAuth()
        if busy then return end
        busy = true
        status.TextColor3 = CFG.Dim
        status.Text = "checking..."
        task.wait(0.15)
        keySet = loadRemoteKeys()
        if validateKey(box.Text, keySet) then
            status.TextColor3 = CFG.Ok
            status.Text = "ok"
            task.wait(0.25)
            pcall(function() gui:Destroy() end)
            onSuccess(box.Text)
        else
            status.TextColor3 = CFG.Risk
            status.Text = "invalid key"
            busy = false
        end
    end
    btn.MouseButton1Click:Connect(tryAuth)
    box.FocusLost:Connect(function(e) if e then tryAuth() end end)
end

local function resolveScriptPath()
    if CFG.ForceRivals then
        return "games/rivals.lua", "ForceRivals"
    end
    local placeId = game.PlaceId
    if CFG.Games[placeId] then
        return CFG.Games[placeId], "place " .. placeId
    end
    local name = ""
    pcall(function()
        name = string.lower(game:GetService("MarketplaceService"):GetProductInfo(placeId).Name or "")
    end)
    for _, rule in ipairs(CFG.GameNameMatch) do
        for _, kw in ipairs(rule.keywords) do
            if name:find(kw, 1, true) then
                return rule.path, kw
            end
        end
    end
    return CFG.UniversalPath, "universal"
end

local function loadGameScript()
    local rel, reason = resolveScriptPath()
    local url = CFG.BaseUrl .. rel
    setStatus("detect · " .. reason, CFG.Dim)
    task.wait(0.15)
    setStatus("download · " .. rel, CFG.Accent2)
    local body = httpGet(url)
    if not body then
        setStatus("download fail · " .. rel, CFG.Risk)
        if rel ~= CFG.UniversalPath then
            body = httpGet(CFG.BaseUrl .. CFG.UniversalPath)
            rel = CFG.UniversalPath
        end
    end
    if not body then
        setStatus("no script", CFG.Risk)
        hideStatusLater(8)
        return
    end
    setStatus(string.format("%d b · compile", #body), CFG.Accent2)
    local fn, err = loadstring(body)
    if not fn then
        setStatus("compile: " .. tostring(err):sub(1, 50), CFG.Risk)
        hideStatusLater(10)
        return
    end
    setStatus("run · " .. rel, CFG.Ok)
    local ok, runErr = pcall(fn)
    if not ok then
        setStatus("runtime: " .. tostring(runErr):sub(1, 60), CFG.Risk)
        hideStatusLater(12)
        return
    end
    setStatus("loaded · " .. rel, CFG.Ok)
    hideStatusLater(3)
end

task.spawn(function()
    local ok, err = pcall(function()
        playSplash(function()
            showAuth(function()
                task.spawn(loadGameScript)
            end)
        end)
    end)
    if not ok then
        warn("[egen hub]", err)
        showAuth(function() loadGameScript() end)
    end
end)
