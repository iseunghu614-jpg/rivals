--!nonstrict
--[[
    egen hub · loader v1.2
    키: egen goat
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/main.lua"))()
]]

math.randomseed(tick() % 1e9)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local CFG = {
    HubName = "egen hub",
    Version = "1.2.0",
    -- 현재 허용 키 (하나만)
    Keys = {
        "egen goat",
    },
    -- 원격 키 목록 (선택). 있으면 여기 줄도 추가됨
    KeysUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/keys.txt",
    -- 키 받는 링크 (Get Key 버튼). 디스코드/링크버트 등으로 바꾸면 됨
    KeyLink = "https://discord.gg/your-server",
    BaseUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/",
    Games = {
        [10449761463] = "games/tsb.lua",
    },
    GameNameMatch = {
        { keywords = { "rivals" }, path = "games/rivals.lua" },
        { keywords = { "strongest battlegrounds", "the strongest", "battlegrounds", "tsb" }, path = "games/tsb.lua" },
    },
    UniversalPath = "games/universal.lua",
    ForceRivals = true,
    RememberFile = "egen_hub_key_v2.txt", -- v2: 예전 키 자동로그인 안 되게
    Accent = Color3.fromRGB(240, 184, 200),
    Accent2 = Color3.fromRGB(232, 201, 160),
    Bg = Color3.fromRGB(12, 10, 14),
    Panel = Color3.fromRGB(22, 18, 24),
    Text = Color3.fromRGB(255, 255, 255),
    Dim = Color3.fromRGB(180, 170, 175),
    Risk = Color3.fromRGB(255, 90, 110),
    Ok = Color3.fromRGB(120, 220, 160),
}

local function log(...) print("[egen hub]", ...) end

local function httpGet(url)
    local tries = {
        function() return game:HttpGet(url, true) end,
        function()
            local req = (syn and syn.request) or (http and http.request) or request
            if type(req) ~= "function" then return nil end
            local res = req({ Url = url, Method = "GET", Headers = { ["User-Agent"] = "egen-hub" } })
            if type(res) == "table" then return res.Body or res.body end
            return nil
        end,
        function()
            if httpget then return httpget(url) end
            return nil
        end,
    }
    for _, fn in ipairs(tries) do
        local ok, body = pcall(fn)
        if ok and type(body) == "string" and #body > 20 and not body:find("^404") and not body:find("Not Found") then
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
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = p
end

local function stroke(p, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col or CFG.Accent2
    s.Thickness = th or 1
    s.Transparency = 0.25
    s.Parent = p
end

local function tween(obj, t, props)
    local tw = TweenService:Create(obj, TweenInfo.new(t or 0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function destroyOld()
    for _, name in ipairs({ "EgenHubSplash", "EgenHubAuth", "EgenHubMain", "EgenHubStatus" }) do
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
    statusLabel.Position = UDim2.new(0.5, 0, 1, -36)
    statusLabel.Size = UDim2.fromOffset(520, 36)
    statusLabel.BackgroundColor3 = Color3.fromRGB(20, 16, 22)
    statusLabel.BackgroundTransparency = 0.25
    statusLabel.BorderSizePixel = 0
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextSize = 13
    statusLabel.TextColor3 = CFG.Accent2
    statusLabel.Text = "egen hub"
    statusLabel.Parent = statusGui
    corner(statusLabel, 8)
    stroke(statusLabel, CFG.Accent2, 1)
    return statusLabel
end

local function setStatus(msg, color)
    local lab = ensureStatus()
    lab.Text = "egen hub · " .. tostring(msg)
    if color then lab.TextColor3 = color end
    log(msg)
end

local function hideStatusLater(sec)
    task.delay(sec or 4, function()
        pcall(function()
            if statusLabel then tween(statusLabel, 0.4, { TextTransparency = 1, BackgroundTransparency = 1 }) end
        end)
        task.delay(0.5, function()
            pcall(function() if statusGui then statusGui:Destroy() end end)
        end)
    end)
end

local function playSplash(onDone)
    destroyOld()
    local gui = Instance.new("ScreenGui")
    gui.Name = "EgenHubSplash"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9999
    parentGui(gui)

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.Parent = gui

    local title = Instance.new("TextLabel")
    title.AnchorPoint = Vector2.new(0.5, 0.5)
    title.Position = UDim2.fromScale(0.5, 0.46)
    title.Size = UDim2.fromOffset(420, 64)
    title.BackgroundTransparency = 1
    title.Text = CFG.HubName
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 42
    title.TextColor3 = CFG.Text
    title.TextTransparency = 1
    title.Parent = bg

    local sub = Instance.new("TextLabel")
    sub.AnchorPoint = Vector2.new(0.5, 0)
    sub.Position = UDim2.new(0.5, 0, 0.46, 36)
    sub.Size = UDim2.fromOffset(420, 28)
    sub.BackgroundTransparency = 1
    sub.Text = "v" .. CFG.Version
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 16
    sub.TextColor3 = CFG.Accent2
    sub.TextTransparency = 1
    sub.Parent = bg

    local barBg = Instance.new("Frame")
    barBg.AnchorPoint = Vector2.new(0.5, 0)
    barBg.Position = UDim2.new(0.5, 0, 0.46, 78)
    barBg.Size = UDim2.fromOffset(180, 3)
    barBg.BackgroundColor3 = Color3.fromRGB(40, 35, 42)
    barBg.BorderSizePixel = 0
    barBg.Parent = bg
    corner(barBg, 2)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(0, 3)
    bar.BackgroundColor3 = CFG.Accent
    bar.BorderSizePixel = 0
    bar.Parent = barBg
    corner(bar, 2)

    tween(bg, 0.4, { BackgroundTransparency = 0.25 })
    task.wait(0.12)
    tween(title, 0.5, { TextTransparency = 0 })
    tween(sub, 0.5, { TextTransparency = 0.15 })
    tween(bar, 1.0, { Size = UDim2.fromOffset(180, 3) })
    task.wait(1.15)
    tween(title, 0.35, { TextTransparency = 1 })
    tween(sub, 0.35, { TextTransparency = 1 })
    tween(barBg, 0.35, { BackgroundTransparency = 1 })
    tween(bar, 0.35, { BackgroundTransparency = 1 })
    tween(bg, 0.35, { BackgroundTransparency = 1 })
    task.wait(0.4)
    pcall(function() gui:Destroy() end)
    if onDone then onDone() end
end

local function loadRemoteKeys()
    local set = {}
    for _, k in ipairs(CFG.Keys) do
        if type(k) == "string" and #k > 0 then
            set[k] = true
            set[string.lower(k)] = true
        end
    end
    if CFG.KeysUrl and #CFG.KeysUrl > 0 then
        local body = httpGet(CFG.KeysUrl)
        if body then
            for line in string.gmatch(body, "[^\r\n]+") do
                local key = (line:match("^%s*(.-)%s*$") or "")
                if key ~= "" and not key:match("^#") then
                    set[key] = true
                    set[string.lower(key)] = true
                end
            end
        end
    end
    return set
end

local function readSavedKey()
    local ok, data = pcall(function()
        if isfile and isfile(CFG.RememberFile) then return readfile(CFG.RememberFile) end
        return nil
    end)
    if ok and type(data) == "string" then return (data:match("^%s*(.-)%s*$") or "") end
    return ""
end

local function saveKey(key)
    pcall(function() if writefile then writefile(CFG.RememberFile, key) end end)
end

local function clearSavedKey()
    pcall(function()
        if isfile and isfile(CFG.RememberFile) and delfile then delfile(CFG.RememberFile) end
    end)
end

local function validateKey(input, keySet)
    if type(input) ~= "string" then return false end
    local k = input:match("^%s*(.-)%s*$") or ""
    if k == "" then return false end
    return keySet[k] == true or keySet[string.lower(k)] == true
end

local function copyText(text)
    local ok = pcall(function()
        if setclipboard then setclipboard(text) return end
        if toclipboard then toclipboard(text) return end
    end)
    return ok
end

local function showAuth(onSuccess)
    local keySet = loadRemoteKeys()
    local saved = readSavedKey()
    if saved ~= "" and validateKey(saved, keySet) then
        setStatus("저장된 키로 로그인", CFG.Ok)
        onSuccess(saved)
        return
    elseif saved ~= "" then
        clearSavedKey() -- 예전 키 무효
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "EgenHubAuth"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9998
    parentGui(gui)

    local dim = Instance.new("Frame")
    dim.Size = UDim2.fromScale(1, 1)
    dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    dim.BackgroundTransparency = 0.4
    dim.BorderSizePixel = 0
    dim.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(400, 300)
    card.BackgroundColor3 = CFG.Panel
    card.BorderSizePixel = 0
    card.Parent = gui
    corner(card, 16)
    stroke(card, CFG.Accent2, 1.2)

    local brand = Instance.new("TextLabel")
    brand.Position = UDim2.fromOffset(26, 22)
    brand.Size = UDim2.fromOffset(350, 28)
    brand.BackgroundTransparency = 1
    brand.Text = CFG.HubName
    brand.Font = Enum.Font.GothamBold
    brand.TextSize = 22
    brand.TextXAlignment = Enum.TextXAlignment.Left
    brand.TextColor3 = CFG.Text
    brand.Parent = card

    local desc = Instance.new("TextLabel")
    desc.Position = UDim2.fromOffset(26, 52)
    desc.Size = UDim2.fromOffset(350, 36)
    desc.BackgroundTransparency = 1
    desc.Text = "키를 입력하세요 · Get Key로 발급 링크 복사"
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 13
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextYAlignment = Enum.TextYAlignment.Top
    desc.TextColor3 = CFG.Dim
    desc.TextWrapped = true
    desc.Parent = card

    local box = Instance.new("TextBox")
    box.Position = UDim2.fromOffset(26, 100)
    box.Size = UDim2.fromOffset(348, 44)
    box.BackgroundColor3 = Color3.fromRGB(16, 14, 18)
    box.BorderSizePixel = 0
    box.PlaceholderText = "egen goat"
    box.Text = ""
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 15
    box.TextColor3 = CFG.Text
    box.PlaceholderColor3 = Color3.fromRGB(120, 110, 115)
    box.ClearTextOnFocus = false
    box.Parent = card
    corner(box, 10)
    stroke(box, CFG.Accent2, 1)

    local status = Instance.new("TextLabel")
    status.Position = UDim2.fromOffset(26, 152)
    status.Size = UDim2.fromOffset(348, 18)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextColor3 = CFG.Risk
    status.Parent = card

    local btn = Instance.new("TextButton")
    btn.Position = UDim2.fromOffset(26, 184)
    btn.Size = UDim2.fromOffset(348, 44)
    btn.BackgroundColor3 = CFG.Accent
    btn.BorderSizePixel = 0
    btn.Text = "인증하기"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.TextColor3 = Color3.fromRGB(40, 20, 30)
    btn.AutoButtonColor = false
    btn.Parent = card
    corner(btn, 10)
    local gr = Instance.new("UIGradient")
    gr.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(247, 198, 150)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 170, 190)),
    })
    gr.Parent = btn

    local getKey = Instance.new("TextButton")
    getKey.Position = UDim2.fromOffset(26, 238)
    getKey.Size = UDim2.fromOffset(168, 36)
    getKey.BackgroundColor3 = Color3.fromRGB(32, 28, 36)
    getKey.BorderSizePixel = 0
    getKey.Text = "Get Key (복사)"
    getKey.Font = Enum.Font.GothamMedium
    getKey.TextSize = 13
    getKey.TextColor3 = CFG.Text
    getKey.Parent = card
    corner(getKey, 9)
    stroke(getKey, CFG.Accent2, 1)

    local clearBtn = Instance.new("TextButton")
    clearBtn.Position = UDim2.fromOffset(206, 238)
    clearBtn.Size = UDim2.fromOffset(168, 36)
    clearBtn.BackgroundColor3 = Color3.fromRGB(32, 28, 36)
    clearBtn.BorderSizePixel = 0
    clearBtn.Text = "저장 키 삭제"
    clearBtn.Font = Enum.Font.GothamMedium
    clearBtn.TextSize = 13
    clearBtn.TextColor3 = CFG.Dim
    clearBtn.Parent = card
    corner(clearBtn, 9)

    getKey.MouseButton1Click:Connect(function()
        local ok = copyText(CFG.KeyLink)
        status.TextColor3 = CFG.Ok
        status.Text = ok and "키 발급 링크 복사됨" or ("링크: " .. CFG.KeyLink)
    end)
    clearBtn.MouseButton1Click:Connect(function()
        clearSavedKey()
        status.TextColor3 = CFG.Dim
        status.Text = "저장된 키 삭제됨"
    end)

    local busy = false
    local function tryAuth()
        if busy then return end
        busy = true
        status.TextColor3 = CFG.Dim
        status.Text = "확인 중..."
        task.wait(0.2)
        keySet = loadRemoteKeys()
        if validateKey(box.Text, keySet) then
            status.TextColor3 = CFG.Ok
            status.Text = "인증 성공"
            saveKey(box.Text:match("^%s*(.-)%s*$"))
            task.wait(0.35)
            pcall(function() gui:Destroy() end)
            onSuccess(box.Text)
        else
            status.TextColor3 = CFG.Risk
            status.Text = "키가 올바르지 않습니다"
            busy = false
        end
    end
    btn.MouseButton1Click:Connect(tryAuth)
    box.FocusLost:Connect(function(e) if e then tryAuth() end end)
end

local function getGameNameLower()
    local names = {}
    pcall(function() table.insert(names, string.lower(tostring(game.Name or ""))) end)
    pcall(function()
        local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        if info and info.Name then table.insert(names, string.lower(tostring(info.Name))) end
    end)
    return table.concat(names, " ")
end

local function resolveScriptPath()
    if CFG.ForceRivals then
        return "games/rivals.lua", "ForceRivals=true"
    end
    local placeId = game.PlaceId
    if CFG.Games[placeId] then
        return CFG.Games[placeId], "placeId=" .. tostring(placeId)
    end
    local name = getGameNameLower()
    for _, rule in ipairs(CFG.GameNameMatch) do
        for _, kw in ipairs(rule.keywords) do
            if name:find(string.lower(kw), 1, true) then
                return rule.path, "name contains '" .. kw .. "'"
            end
        end
    end
    return CFG.UniversalPath, "universal place=" .. tostring(placeId)
end

local function loadGameScript()
    local rel, reason = resolveScriptPath()
    print("[egen hub] PlaceId =", game.PlaceId)
    local url = CFG.BaseUrl .. rel
    setStatus("감지: " .. reason, CFG.Dim)
    task.wait(0.2)
    setStatus("다운로드 중 · " .. rel, CFG.Accent2)
    log("GET", url)

    local body = httpGet(url)
    if not body then
        setStatus("다운로드 실패 · " .. rel, CFG.Risk)
        if rel == "games/rivals.lua" then
            hideStatusLater(12)
            return false
        end
        if rel ~= CFG.UniversalPath then
            url = CFG.BaseUrl .. CFG.UniversalPath
            body = httpGet(url)
            rel = CFG.UniversalPath
        end
    end
    if not body then
        setStatus("스크립트를 받지 못함", CFG.Risk)
        hideStatusLater(8)
        return false
    end

    setStatus(string.format("받음 %d bytes · 컴파일", #body), CFG.Accent2)
    if rel == "games/rivals.lua" and #body < 50000 then
        setStatus("rivals.lua 너무 작음 · 깃허브 확인", CFG.Risk)
        hideStatusLater(10)
        return false
    end

    local fn, err = loadstring(body)
    if not fn then
        setStatus("컴파일 실패: " .. tostring(err):sub(1, 60), CFG.Risk)
        hideStatusLater(10)
        return false
    end

    setStatus("실행 중 · " .. rel, CFG.Ok)
    local ok, runErr = pcall(fn)
    if not ok then
        setStatus("실행 오류: " .. tostring(runErr):sub(1, 70), CFG.Risk)
        hideStatusLater(15)
        return false
    end

    setStatus("로드 완료 · " .. rel, CFG.Ok)
    hideStatusLater(3)
    return true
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
        warn("[egen hub] fatal", err)
        pcall(function()
            showAuth(function()
                loadGameScript()
            end)
        end)
    end
end)
