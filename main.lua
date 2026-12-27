--!nonstrict
--[[
    egen hub · loader v1.1
    loadstring(game:HttpGet("https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/main.lua"))()
]]

math.randomseed(tick() % 1e9)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local CFG = {
    HubName = "egen hub",
    Version = "1.1.0",
    Keys = {
        "egen-dev-2026",
        "EGEN-KEY-001",
        "egen-premium",
    },
    -- keys.txt 없으면 로컬 Keys만 사용
    KeysUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/keys.txt",
    BaseUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/",
    -- PlaceId 직접 등록 (콘솔에 print(game.PlaceId) 로 확인)
    Games = {
        -- 예: [123456789] = "games/rivals.lua",
        [10449761463] = "games/tsb.lua",
    },
    GameNameMatch = {
        { keywords = { "rivals" }, path = "games/rivals.lua" },
        { keywords = { "strongest battlegrounds", "the strongest", "battlegrounds", "tsb" }, path = "games/tsb.lua" },
    },
    UniversalPath = "games/universal.lua",
    -- true 면 무조건 라이벌 스크립트 (감지 무시) — 테스트용
    ForceRivals = true,
    RememberFile = "egen_hub_key.txt",
    Accent = Color3.fromRGB(240, 184, 200),
    Accent2 = Color3.fromRGB(232, 201, 160),
    Bg = Color3.fromRGB(12, 10, 14),
    Panel = Color3.fromRGB(22, 18, 24),
    Text = Color3.fromRGB(255, 255, 255),
    Dim = Color3.fromRGB(180, 170, 175),
    Risk = Color3.fromRGB(255, 90, 110),
    Ok = Color3.fromRGB(120, 220, 160),
}

local function safe(fn, ...)
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
    return nil
end

local function httpGet(url)
    local tries = {}
    -- 1) game:HttpGet
    table.insert(tries, function()
        return game:HttpGet(url, true)
    end)
    -- 2) request / syn.request / http.request (대용량에 더 잘 되는 경우 많음)
    table.insert(tries, function()
        local req = (syn and syn.request) or (http and http.request) or request
        if type(req) ~= "function" then return nil end
        local res = req({ Url = url, Method = "GET", Headers = { ["User-Agent"] = "egen-hub" } })
        if type(res) == "table" then
            return res.Body or res.body
        end
        return nil
    end)
    -- 3) fluxus / httpget
    table.insert(tries, function()
        if httpget then return httpget(url) end
        return nil
    end)

    for i, fn in ipairs(tries) do
        local ok, body = pcall(fn)
        if ok and type(body) == "string" and #body > 50 and not body:find("^404") and not body:find("Not Found") then
            return body
        end
    end
    return nil
end

local function log(...)
    print("[egen hub]", ...)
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

-- 화면에 상태 표시 (에러도 보임)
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

-- ==================== 스플래시 ====================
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

-- ==================== 키 ====================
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

local function validateKey(input, keySet)
    if type(input) ~= "string" then return false end
    local k = input:match("^%s*(.-)%s*$") or ""
    if k == "" then return false end
    return keySet[k] == true or keySet[string.lower(k)] == true
end

local function showAuth(onSuccess)
    local keySet = loadRemoteKeys()
    local saved = readSavedKey()
    if saved ~= "" and validateKey(saved, keySet) then
        setStatus("저장된 키로 로그인", CFG.Ok)
        onSuccess(saved)
        return
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "EgenHubAuth"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9998
    parentGui(gui)

    local dim = Instance.new("Frame")
    dim.Size = UDim2.fromScale(1, 1)
    dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    dim.BackgroundTransparency = 0.35
    dim.BorderSizePixel = 0
    dim.Parent = gui

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(380, 260)
    card.BackgroundColor3 = CFG.Panel
    card.BorderSizePixel = 0
    card.Parent = gui
    corner(card, 14)
    stroke(card, CFG.Accent2, 1.2)

    local brand = Instance.new("TextLabel")
    brand.Position = UDim2.fromOffset(24, 22)
    brand.Size = UDim2.fromOffset(330, 28)
    brand.BackgroundTransparency = 1
    brand.Text = CFG.HubName
    brand.Font = Enum.Font.GothamBold
    brand.TextSize = 22
    brand.TextXAlignment = Enum.TextXAlignment.Left
    brand.TextColor3 = CFG.Text
    brand.Parent = card

    local desc = Instance.new("TextLabel")
    desc.Position = UDim2.fromOffset(24, 52)
    desc.Size = UDim2.fromOffset(330, 20)
    desc.BackgroundTransparency = 1
    desc.Text = "라이선스 키를 입력하세요"
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 13
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextColor3 = CFG.Dim
    desc.Parent = card

    local box = Instance.new("TextBox")
    box.Position = UDim2.fromOffset(24, 100)
    box.Size = UDim2.fromOffset(332, 42)
    box.BackgroundColor3 = Color3.fromRGB(16, 14, 18)
    box.BorderSizePixel = 0
    box.PlaceholderText = "egen-dev-2026"
    box.Text = ""
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 15
    box.TextColor3 = CFG.Text
    box.PlaceholderColor3 = Color3.fromRGB(120, 110, 115)
    box.Parent = card
    corner(box, 9)
    stroke(box, CFG.Accent2, 1)

    local status = Instance.new("TextLabel")
    status.Position = UDim2.fromOffset(24, 150)
    status.Size = UDim2.fromOffset(332, 18)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextColor3 = CFG.Risk
    status.Parent = card

    local btn = Instance.new("TextButton")
    btn.Position = UDim2.fromOffset(24, 185)
    btn.Size = UDim2.fromOffset(332, 44)
    btn.BackgroundColor3 = CFG.Accent
    btn.BorderSizePixel = 0
    btn.Text = "인증하기"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.TextColor3 = Color3.fromRGB(40, 20, 30)
    btn.Parent = card
    corner(btn, 10)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(247, 198, 150)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 170, 190)),
    })
    g.Parent = btn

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
            status.Text = "키가 올바르지 않습니다 (egen-dev-2026)"
            busy = false
        end
    end
    btn.MouseButton1Click:Connect(tryAuth)
    box.FocusLost:Connect(function(e) if e then tryAuth() end end)
end

-- ==================== 게임 감지 ====================
local function getGameNameLower()
    local names = {}
    pcall(function() table.insert(names, string.lower(tostring(game.Name or ""))) end)
    pcall(function()
        local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        if info and info.Name then table.insert(names, string.lower(tostring(info.Name))) end
    end)
    pcall(function()
        -- 일부 실행기/게임에서 PlaceId 정보
        local ok, info = pcall(function()
            return game:GetService("MarketplaceService"):GetProductInfo(game.GameId, Enum.InfoType.Asset)
        end)
    end)
    return table.concat(names, " ")
end

local function resolveScriptPath()
    if CFG.ForceRivals then
        return "games/rivals.lua", "ForceRivals=true"
    end
    local placeId = game.PlaceId
    local gameId = game.GameId

    if CFG.Games[placeId] then
        return CFG.Games[placeId], "placeId=" .. tostring(placeId)
    end
    if CFG.Games[gameId] then
        return CFG.Games[gameId], "gameId=" .. tostring(gameId)
    end

    local name = getGameNameLower()
    log("detect name:", name, "placeId:", placeId)

    for _, rule in ipairs(CFG.GameNameMatch) do
        for _, kw in ipairs(rule.keywords) do
            if name:find(string.lower(kw), 1, true) then
                return rule.path, "name contains '" .. kw .. "'"
            end
        end
    end

    -- 이름 감지 실패해도 라이벌 계열 PlaceId 대역은 없음 → universal
    -- 사용자가 라이벌인데 이름이 안 잡히면 rivals 강제 시도 옵션:
    -- 환경변수 없이, 기본은 universal. 디버그용으로 placeId 출력.
    return CFG.UniversalPath, "universal (name='" .. name .. "' place=" .. tostring(placeId) .. ")"
end

local function loadGameScript()
    local rel, reason = resolveScriptPath()
    -- 라이벌인데 이름만 애매하면 강제 rivals (PlaceId는 콘솔에 찍어둠)
    log("PlaceId=", game.PlaceId, "GameId=", game.GameId)
    print("[egen hub] PlaceId =", game.PlaceId)

    local url = CFG.BaseUrl .. rel
    setStatus("감지: " .. reason, CFG.Dim)
    task.wait(0.25)
    setStatus("다운로드 중 · " .. rel, CFG.Accent2)
    log("GET", url)

    local body = httpGet(url)
    if not body then
        setStatus("다운로드 실패 · " .. rel .. " (용량/실행기 제한 가능)", CFG.Risk)
        warn("[egen hub] download failed:", url)
        -- rivals 실패 시 유니버설로 조용히 넘기지 않음 — 원인 보이게
        if rel == "games/rivals.lua" then
            setStatus("rivals.lua 다운로드 실패 · 실행기 콘솔 확인", CFG.Risk)
            hideStatusLater(12)
            return false
        end
        if rel ~= CFG.UniversalPath then
            task.wait(0.5)
            setStatus("유니버설로 재시도...", CFG.Dim)
            url = CFG.BaseUrl .. CFG.UniversalPath
            body = httpGet(url)
            rel = CFG.UniversalPath
        end
    end

    if not body then
        setStatus("스크립트를 받지 못함 (네트워크/URL)", CFG.Risk)
        hideStatusLater(8)
        return false
    end

    setStatus(string.format("받음 %d bytes · 컴파일 중", #body), CFG.Accent2)
    -- rivals는 최소 크기 체크 (잘못 universal이 온 경우)
    if rel == "games/rivals.lua" and #body < 50000 then
        setStatus("rivals.lua 가 너무 작음 · 깃허브 파일 확인", CFG.Risk)
        hideStatusLater(10)
        return false
    end

    local fn, err = loadstring(body)
    if not fn then
        setStatus("컴파일 실패: " .. tostring(err):sub(1, 60), CFG.Risk)
        warn("[egen hub] compile", err)
        hideStatusLater(10)
        return false
    end

    setStatus("실행 중 · " .. rel, CFG.Ok)
    local ok, runErr = pcall(fn)
    if not ok then
        setStatus("실행 오류: " .. tostring(runErr):sub(1, 70), CFG.Risk)
        warn("[egen hub] runtime", runErr)
        hideStatusLater(15)
        return false
    end

    setStatus("로드 완료 · " .. rel .. " (" .. tostring(#body) .. "b)", CFG.Ok)
    hideStatusLater(4)
    return true
end

-- ==================== 엔트리 ====================
task.spawn(function()
    local ok, err = pcall(function()
        playSplash(function()
            showAuth(function()
                task.spawn(function()
                    loadGameScript()
                end)
            end)
        end)
    end)
    if not ok then
        warn("[egen hub] fatal", err)
        setStatus("치명적 오류: " .. tostring(err), CFG.Risk)
        pcall(function()
            showAuth(function()
                loadGameScript()
            end)
        end)
    end
end)
