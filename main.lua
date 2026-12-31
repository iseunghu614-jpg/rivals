--!nonstrict
print("[egen hub] boot start")
--[[
    egen hub v1.4 — key → game select → load
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/main.lua"))()
]]

math.randomseed(tick() % 1e9)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local CFG = {
    HubName = "egen hub",
    Version = "1.4.0",
    Keys = { "egen goat" },
    KeysUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/keys.txt",
    KeyLink = "https://discord.gg/your-server",
    BaseUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/",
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

-- 게임 목록 (선택 창)
-- placeId: 썸네일용 (대략값, 틀려도 선택 가능)
local GAME_LIST = {
    {
        id = "rivals",
        name = "Rivals",
        desc = "ESP · Aim · Silent",
        path = "games/rivals.lua",
        placeIds = { 17625359962 },
        gameIds = { 6035872082 }, -- universe id
        keywords = { "rivals" },
        thumb = "rbxthumb://type=GameIcon&id=6035872082&w=150&h=150",
        icon = "assets/rivals.png",
        color = Color3.fromRGB(80, 120, 200),
    },
    {
        id = "boxing",
        name = "Untitled Boxing",
        desc = "Auto Dodge",
        path = "games/untitled_boxing.lua",
        placeIds = { 13621938427 },
        gameIds = {},
        keywords = { "untitled boxing", "boxing game", "untitled boxing game" },
        thumb = "rbxthumb://type=GameIcon&id=4730278139&w=150&h=150",
        icon = "assets/boxing.png",
        color = Color3.fromRGB(200, 90, 80),
    },
    {
        id = "tsb",
        name = "TSB",
        desc = "The Strongest Battlegrounds",
        path = "games/tsb.lua",
        placeIds = { 10449761463 },
        gameIds = {},
        keywords = { "strongest battlegrounds", "the strongest", "battlegrounds", "tsb" },
        thumb = "rbxthumb://type=GameIcon&id=3808081382&w=150&h=150",
        icon = "assets/tsb.png",
        color = Color3.fromRGB(180, 140, 60),
    },
    {
        id = "universal",
        name = "Universal",
        desc = "All games · Move · ESP · Aim",
        path = "games/universal.lua",
        placeIds = {},
        keywords = {},
        thumb = "rbxasset://textures/ui/common/roblox_logo@3x.png",
        icon = "assets/universal.png",
        color = Color3.fromRGB(30, 100, 220),
    },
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


local function loadHubImage(rel)
    local url = CFG.BaseUrl .. rel
    log("icon get", url)
    local body = httpGet(url)
    if not body or #body < 100 then
        log("icon download fail", rel)
        return nil
    end
    local fname = "egen_" .. tostring(rel):gsub("[^%w%.]", "_")
    pcall(function()
        if makefolder and not (isfolder and isfolder("egen_assets")) then
            makefolder("egen_assets")
        end
    end)
    local path1 = fname
    local path2 = "egen_assets/" .. fname
    pcall(function()
        if writefile then
            writefile(path1, body)
            writefile(path2, body)
        end
    end)
    local assetFn = (typeof(getcustomasset) == "function" and getcustomasset)
        or (typeof(getsynasset) == "function" and getsynasset)
    if assetFn then
        for _, path in ipairs({ path2, path1, fname }) do
            local ok, asset = pcall(assetFn, path)
            if ok and type(asset) == "string" and #asset > 0 then
                log("icon asset ok", path)
                return asset
            end
        end
    end
    log("icon fallback url")
    return url
end

local function parentGui(gui)
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 99999
    local ok = false
    pcall(function()
        if gethui then gui.Parent = gethui() ok = gui.Parent ~= nil end
    end)
    if not ok then pcall(function() gui.Parent = CoreGui ok = gui.Parent ~= nil end) end
    if not ok then pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end
    if not gui.Parent then
        warn("[egen hub] GUI parent failed")
    end
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = p
end

local function stroke(p, col, th, tr)
    local s = Instance.new("UIStroke")
    s.Color = col or CFG.Accent2
    s.Thickness = th or 0.8
    s.Transparency = tr or 0.45
    s.Parent = p
end

local function tween(obj, t, props)
    local tw = TweenService:Create(obj, TweenInfo.new(t or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function destroyOld()
    for _, name in ipairs({ "EgenHubSplash", "EgenHubAuth", "EgenHubStatus", "EgenHubSelect" }) do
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

-- 썸네일: place icon URL (ImageLabel용)
local function thumbUrl(placeId)
    if not placeId or placeId == 0 then return nil end
    return string.format(
        "https://thumbnails.roblox.com/v1/places/gameicons?placeIds=%d&returnPolicy=PlaceHolder&size=512x512&format=Png&isCircular=false",
        placeId
    )
end

local function resolveThumbImage(placeId)
    local api = thumbUrl(placeId)
    if not api then return nil end
    local body = httpGet(api)
    if not body then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if ok and data and data.data and data.data[1] and data.data[1].imageUrl then
        return data.data[1].imageUrl
    end
    return nil
end

-- ========== Splash ==========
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

-- ========== Key ==========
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
            onSuccess()
        else
            status.TextColor3 = CFG.Risk
            status.Text = "invalid key"
            busy = false
        end
    end
    btn.MouseButton1Click:Connect(tryAuth)
    box.FocusLost:Connect(function(e) if e then tryAuth() end end)
end

-- ========== Load script ==========
local function loadPath(rel)
    local url = CFG.BaseUrl .. rel
    setStatus("download · " .. rel, CFG.Accent2)
    local body = httpGet(url)
    if not body then
        setStatus("down로드 실패 · " .. rel, CFG.Risk)
        hideStatusLater(8)
        return false
    end
    setStatus(string.format("%d b · run", #body), CFG.Ok)
    local fn, err = loadstring(body)
    if not fn then
        setStatus("compile: " .. tostring(err):sub(1, 50), CFG.Risk)
        hideStatusLater(10)
        return false
    end
    local ok, runErr = pcall(fn)
    if not ok then
        setStatus("runtime: " .. tostring(runErr):sub(1, 60), CFG.Risk)
        hideStatusLater(12)
        return false
    end
    setStatus("로드 완료 · " .. rel, CFG.Ok)
    hideStatusLater(3)
    return true
end

-- ========== Game select ==========


-- ========== Auto detect current game (hub-style) ==========
local function getGameNameLower()
    local name = ""
    pcall(function()
        name = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name or ""
    end)
    if name == "" then
        pcall(function() name = tostring(game.Name or "") end)
    end
    return string.lower(name), name
end

local function detectGame()
    local placeId = game.PlaceId
    local gameId = 0
    pcall(function() gameId = game.GameId end)
    local nameLower, nameRaw = getGameNameLower()
    log("detect placeId=", placeId, "gameId=", gameId, "name=", nameRaw)
    setStatus(string.format("id %s · %s", tostring(placeId), tostring(nameRaw):sub(1, 40)), CFG.Dim)

    -- 1) exact PlaceId
    for _, g in ipairs(GAME_LIST) do
        if g.id ~= "universal" and g.placeIds then
            for _, pid in ipairs(g.placeIds) do
                if tonumber(pid) == tonumber(placeId) then
                    return g, "placeId"
                end
            end
        end
    end
    -- 2) universe / gameId if listed
    for _, g in ipairs(GAME_LIST) do
        if g.id ~= "universal" and g.gameIds then
            for _, gid in ipairs(g.gameIds) do
                if tonumber(gid) == tonumber(gameId) then
                    return g, "gameId"
                end
            end
        end
    end
    -- 3) name keywords
    for _, g in ipairs(GAME_LIST) do
        if g.id ~= "universal" and g.keywords then
            for _, kw in ipairs(g.keywords) do
                if nameLower:find(string.lower(kw), 1, true) then
                    return g, "name"
                end
            end
        end
    end
    -- 4) universal
    for _, g in ipairs(GAME_LIST) do
        if g.id == "universal" then return g, "fallback" end
    end
    return nil, "none"
end

local showGameSelect
showGameSelect = function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "EgenHubSelect"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9997
    parentGui(gui)

    local dim = Instance.new("Frame")
    dim.Size = UDim2.fromScale(1, 1)
    dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    dim.BackgroundTransparency = 0.4
    dim.BorderSizePixel = 0
    dim.Parent = gui

    local panel = Instance.new("Frame")
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.fromOffset(520, 420)
    panel.BackgroundColor3 = CFG.Panel
    panel.BorderSizePixel = 0
    panel.Parent = gui
    corner(panel, 10)
    stroke(panel, Color3.fromRGB(55, 55, 62), 0.9, 0.3)

    local title = Instance.new("TextLabel")
    title.Position = UDim2.fromOffset(20, 14)
    title.Size = UDim2.fromOffset(300, 24)
    title.BackgroundTransparency = 1
    title.Text = "Select Game"
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = CFG.Text
    title.Parent = panel

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.fromOffset(20, 38)
    sub.Size = UDim2.fromOffset(400, 16)
    sub.BackgroundTransparency = 1
    sub.Text = "egen hub · pick a script"
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 11
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.TextColor3 = CFG.Dim
    sub.Parent = panel

    local close = Instance.new("TextButton")
    close.Position = UDim2.new(1, -40, 0, 12)
    close.Size = UDim2.fromOffset(28, 28)
    close.BackgroundColor3 = CFG.Panel2
    close.Text = "X"
    close.Font = Enum.Font.GothamBold
    close.TextSize = 12
    close.TextColor3 = CFG.Dim
    close.BorderSizePixel = 0
    close.Parent = panel
    corner(close, 6)
    close.MouseButton1Click:Connect(function()
        pcall(function() gui:Destroy() end)
    end)

    local hideBtn = Instance.new("TextButton")
    hideBtn.Position = UDim2.new(1, -74, 0, 12)
    hideBtn.Size = UDim2.fromOffset(28, 28)
    hideBtn.BackgroundColor3 = CFG.Panel2
    hideBtn.Text = "-"
    hideBtn.Font = Enum.Font.GothamBold
    hideBtn.TextSize = 16
    hideBtn.TextColor3 = CFG.Dim
    hideBtn.BorderSizePixel = 0
    hideBtn.Parent = panel
    corner(hideBtn, 6)
    hideBtn.MouseButton1Click:Connect(function()
        gui.Enabled = false
    end)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Position = UDim2.fromOffset(16, 64)
    scroll.Size = UDim2.new(1, -32, 1, -80)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = CFG.Accent2
    scroll.CanvasSize = UDim2.fromOffset(0, 0)
    scroll.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
    end)

    local function addCard(info, order)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 88)
        row.BackgroundColor3 = CFG.Panel2
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Parent = scroll
        corner(row, 8)
        stroke(row, Color3.fromRGB(48, 48, 54), 0.7, 0.35)

        local iconBg = Instance.new("Frame")
        iconBg.Position = UDim2.fromOffset(10, 10)
        iconBg.Size = UDim2.fromOffset(68, 68)
        iconBg.BackgroundColor3 = info.color or Color3.fromRGB(40, 40, 48)
        iconBg.BorderSizePixel = 0
        iconBg.Parent = row
        corner(iconBg, 8)

        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.fromScale(1, 1)
        icon.BackgroundTransparency = 1
        icon.ScaleType = Enum.ScaleType.Crop
        icon.Parent = iconBg
        corner(icon, 8)

        local letter = Instance.new("TextLabel")
        letter.Size = UDim2.fromScale(1, 1)
        letter.BackgroundTransparency = 1
        letter.Text = string.sub(info.name, 1, 1)
        letter.Font = Enum.Font.GothamBold
        letter.TextSize = 28
        letter.TextColor3 = Color3.fromRGB(255, 255, 255)
        letter.ZIndex = 1
        letter.Parent = iconBg
        icon.ZIndex = 2

        -- 1) rbxthumb / rbxasset 먼저 (실행기 상관없이 표시)
        if info.thumb then
            icon.Image = info.thumb
            letter.Visible = false
        end

        -- 2) 커스텀 PNG (getcustomasset 되는 실행기만)
        if info.icon then
            task.spawn(function()
                local img = loadHubImage(info.icon)
                if img and icon.Parent and not tostring(img):find("^https?://raw%.githubusercontent") then
                    icon.Image = img
                    letter.Visible = false
                    log("custom icon", info.id)
                end
            end)
        end

        local name = Instance.new("TextLabel")
        name.Position = UDim2.fromOffset(92, 16)
        name.Size = UDim2.fromOffset(240, 22)
        name.BackgroundTransparency = 1
        name.Text = info.name
        name.Font = Enum.Font.GothamBold
        name.TextSize = 15
        name.TextXAlignment = Enum.TextXAlignment.Left
        name.TextColor3 = CFG.Text
        name.Parent = row

        local desc = Instance.new("TextLabel")
        desc.Position = UDim2.fromOffset(92, 40)
        desc.Size = UDim2.fromOffset(240, 18)
        desc.BackgroundTransparency = 1
        desc.Text = info.desc or ""
        desc.Font = Enum.Font.Gotham
        desc.TextSize = 12
        desc.TextXAlignment = Enum.TextXAlignment.Left
        desc.TextColor3 = CFG.Dim
        desc.Parent = row

        local loadBtn = Instance.new("TextButton")
        loadBtn.AnchorPoint = Vector2.new(1, 0.5)
        loadBtn.Position = UDim2.new(1, -14, 0.5, 0)
        loadBtn.Size = UDim2.fromOffset(88, 34)
        loadBtn.BackgroundColor3 = Color3.fromRGB(45, 42, 40)
        loadBtn.BorderSizePixel = 0
        loadBtn.Text = "Load"
        loadBtn.Font = Enum.Font.GothamBold
        loadBtn.TextSize = 13
        loadBtn.TextColor3 = CFG.Text
        loadBtn.AutoButtonColor = false
        loadBtn.Parent = row
        corner(loadBtn, 6)
        stroke(loadBtn, CFG.Accent, 0.85, 0.4)

        loadBtn.MouseButton1Click:Connect(function()
            loadBtn.Text = "..."
            pcall(function() gui:Destroy() end)
            task.spawn(function()
                loadPath(info.path)
            end)
        end)
    end

    for i, g in ipairs(GAME_LIST) do
        addCard(g, i)
    end
end


-- ========== Global UI keys: + toggle, - hide, X close select ==========
local UIS = game:GetService("UserInputService")
local uiHidden = false

local function findHubGuis()
    local list = {}
    local function scan(parent)
        if not parent then return end
        for _, c in ipairs(parent:GetChildren()) do
            if c:IsA("ScreenGui") and (c.Name:find("Egen") or c.Name:find("Rayfield") or c.Name:find("egen")) then
                table.insert(list, c)
            end
        end
    end
    pcall(function() scan(game:GetService("CoreGui")) end)
    pcall(function() scan(LocalPlayer:FindFirstChild("PlayerGui")) end)
    return list
end

local function afterAuth()
    local matched, how = detectGame()
    if not matched then
        for _, g in ipairs(GAME_LIST) do
            if g.id == "universal" then matched, how = g, "fallback" break end
        end
    end
    if not matched then
        setStatus("매핑된 스크립트 없음", CFG.Risk)
        return
    end
    setStatus("감지됨 · " .. matched.name .. " (" .. tostring(how) .. ")", CFG.Ok)
    print("[egen hub] auto load", matched.id, matched.path, how)
    task.wait(0.45)
    local ok = loadPath(matched.path)
    if not ok then
        setStatus("로드 실패 · " .. tostring(matched.path), CFG.Risk)
        warn("[egen hub] loadPath failed", matched.path)
        -- last resort: try universal once
        if matched.id ~= "universal" then
            for _, g in ipairs(GAME_LIST) do
                if g.id == "universal" then
                    setStatus("유니버셜로 대체", CFG.Accent2)
                    task.wait(0.3)
                    loadPath(g.path)
                    break
                end
            end
        end
    else
        setStatus("로드 완료 · " .. matched.name, CFG.Ok)
    end
end



UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Equals or input.KeyCode == Enum.KeyCode.KeypadPlus then
        -- + toggle all hub-related guis
        uiHidden = not uiHidden
        for _, g in ipairs(findHubGuis()) do
            g.Enabled = not uiHidden
        end
        -- also rayfield windows via SetAttribute if any
        pcall(function()
            for _, g in ipairs(findHubGuis()) do
                if g.Name:find("Rayfield") then
                    g.Enabled = not uiHidden
                end
            end
        end)
    elseif input.KeyCode == Enum.KeyCode.Minus or input.KeyCode == Enum.KeyCode.KeypadMinus then
        -- - hide
        uiHidden = true
        for _, g in ipairs(findHubGuis()) do
            g.Enabled = false
        end
    end
end)

-- ========== Entry ==========
print("[egen hub] entry")
task.spawn(function()
    print("[egen hub] spawn")
    local ok, err = pcall(function()
        playSplash(function()
            print("[egen hub] splash done")
            showAuth(function()
                print("[egen hub] auth done")
                afterAuth()
            end)
        end)
    end)
    if not ok then
        warn("[egen hub] crash:", err)
        pcall(function()
            showAuth(function() showGameSelect() end)
        end)
    end
end)
