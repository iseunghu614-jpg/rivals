--!nonstrict
--[[
    egen hub  ·  loader
    사용법:
      loadstring(game:HttpGet("https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/main.lua"))()

    GitHub에 올릴 파일 구조 예시:
      main.lua          ← 이 파일
      keys.txt          ← 한 줄에 키 하나 (선택)
      games/
        rivals.lua
        tsb.lua
        universal.lua
]]

math.randomseed(tick() % 1e9)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- 설정 (여기만 고치면 됨)
-- ============================================================
local CFG = {
    HubName = "egen hub",
    Version = "1.0.0",
    -- 키: 로컬 목록 + (선택) 원격 목록
    Keys = {
        "egen-dev-2026",
        "EGEN-KEY-001",
        "egen-premium",
    },
    -- 원격 키 목록 (한 줄에 키 하나). 비우면 로컬 Keys만 사용
    KeysUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/keys.txt",
    -- 스크립트 베이스 URL
    BaseUrl = "https://raw.githubusercontent.com/iseunghu614-jpg/rivals/main/",
    -- PlaceId → 상대 경로
    Games = {
        -- Rivals (PlaceId는 로비/모드마다 다를 수 있음 → 이름 매칭도 사용)
        -- 아래 PlaceId는 직접 확인 후 추가 권장: print(game.PlaceId)
        -- [0000000000] = "games/rivals.lua",
        -- TSB
        [10449761463] = "games/tsb.lua",
    },
    -- 게임 이름 키워드 매칭 (PlaceId 없을 때)
    GameNameMatch = {
        { keywords = { "rivals" }, path = "games/rivals.lua" },
        { keywords = { "strongest battlegrounds", "strongest", "battlegrounds", "tsb" }, path = "games/tsb.lua" },
    },
    UniversalPath = "games/universal.lua",
    -- 키 기억 (executor filesystem)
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

-- ============================================================
-- 유틸
-- ============================================================
local function safe(fn, ...)
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
    return nil
end

local function httpGet(url)
    local ok, body = pcall(function()
        return game:HttpGet(url, true)
    end)
    if ok and type(body) == "string" and #body > 0 then
        return body
    end
    return nil
end

local function notify(title, content, kind)
    kind = kind or "Info"
    -- 간단 콘솔 + 가능하면 스턱 알림
    print(string.format("[egen hub] %s · %s", tostring(title), tostring(content)))
    pcall(function()
        if syn and syn.toast then
            syn.toast({ title = title, content = content })
        end
    end)
end

local function destroyOld()
    for _, name in ipairs({ "EgenHubSplash", "EgenHubAuth", "EgenHubMain" }) do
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
    return c
end

local function stroke(p, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col or CFG.Accent2
    s.Thickness = th or 1
    s.Transparency = 0.25
    s.Parent = p
    return s
end

local function tween(obj, t, props, style, dir)
    local ti = TweenInfo.new(t or 0.35, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
    local tw = TweenService:Create(obj, ti, props)
    tw:Play()
    return tw
end

-- ============================================================
-- 스플래시 애니메이션
-- ============================================================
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

    local veil = Instance.new("Frame")
    veil.Size = UDim2.fromScale(1, 1)
    veil.BackgroundColor3 = CFG.Bg
    veil.BackgroundTransparency = 1
    veil.BorderSizePixel = 0
    veil.Parent = bg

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
    barBg.BackgroundTransparency = 1
    barBg.BorderSizePixel = 0
    barBg.Parent = bg
    corner(barBg, 2)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(0, 3)
    bar.BackgroundColor3 = CFG.Accent
    bar.BorderSizePixel = 0
    bar.Parent = barBg
    corner(bar, 2)

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Position = UDim2.fromScale(0.5, 0.46)
    line.Size = UDim2.fromOffset(0, 2)
    line.BackgroundColor3 = CFG.Accent2
    line.BackgroundTransparency = 0.2
    line.BorderSizePixel = 0
    line.Parent = bg

    -- 인트로
    tween(veil, 0.45, { BackgroundTransparency = 0.15 })
    tween(bg, 0.45, { BackgroundTransparency = 0.2 })
    task.wait(0.15)
    tween(title, 0.55, { TextTransparency = 0 })
    tween(sub, 0.55, { TextTransparency = 0.15 })
    tween(barBg, 0.4, { BackgroundTransparency = 0.3 })
    tween(line, 0.5, { Size = UDim2.fromOffset(220, 2) })
    task.wait(0.2)
    tween(bar, 1.1, { Size = UDim2.fromOffset(180, 3) }, Enum.EasingStyle.Quad)

    task.wait(1.25)
    tween(title, 0.4, { TextTransparency = 1 })
    tween(sub, 0.4, { TextTransparency = 1 })
    tween(barBg, 0.4, { BackgroundTransparency = 1 })
    tween(bar, 0.4, { BackgroundTransparency = 1 })
    tween(line, 0.35, { BackgroundTransparency = 1, Size = UDim2.fromOffset(40, 2) })
    tween(veil, 0.4, { BackgroundTransparency = 1 })
    tween(bg, 0.4, { BackgroundTransparency = 1 })
    task.wait(0.45)
    pcall(function() gui:Destroy() end)
    if onDone then onDone() end
end

-- ============================================================
-- 키 검증
-- ============================================================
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
        if isfile and isfile(CFG.RememberFile) then
            return readfile(CFG.RememberFile)
        end
        return nil
    end)
    if ok and type(data) == "string" then
        return (data:match("^%s*(.-)%s*$") or "")
    end
    return ""
end

local function saveKey(key)
    pcall(function()
        if writefile then
            writefile(CFG.RememberFile, key)
        end
    end)
end

local function validateKey(input, keySet)
    if type(input) ~= "string" then return false end
    local k = input:match("^%s*(.-)%s*$") or ""
    if k == "" then return false end
    return keySet[k] == true or keySet[string.lower(k)] == true
end

-- ============================================================
-- 키 입력 UI
-- ============================================================
local function showAuth(onSuccess)
    local keySet = loadRemoteKeys()
    local saved = readSavedKey()
    if saved ~= "" and validateKey(saved, keySet) then
        notify("egen hub", "저장된 키로 로그인", "Success")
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
    card.BackgroundTransparency = 0.08
    card.BorderSizePixel = 0
    card.Parent = gui
    corner(card, 14)
    stroke(card, CFG.Accent2, 1.2)

    -- 살짝 등장
    card.Size = UDim2.fromOffset(340, 230)
    tween(card, 0.45, { Size = UDim2.fromOffset(380, 260) })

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
    box.PlaceholderText = "XXXX-XXXX-XXXX"
    box.Text = ""
    box.ClearTextOnFocus = false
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
    btn.AutoButtonColor = false
    btn.Parent = card
    corner(btn, 10)

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(247, 198, 150)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(240, 184, 200)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(232, 170, 190)),
    })
    gradient.Rotation = 25
    gradient.Parent = btn

    local busy = false
    local function tryAuth()
        if busy then return end
        busy = true
        local input = box.Text
        status.TextColor3 = CFG.Dim
        status.Text = "확인 중..."
        task.wait(0.25)
        -- 키 목록 새로고침 (원격 변경 반영)
        keySet = loadRemoteKeys()
        if validateKey(input, keySet) then
            status.TextColor3 = CFG.Ok
            status.Text = "인증 성공"
            saveKey(input:match("^%s*(.-)%s*$"))
            tween(btn, 0.25, { BackgroundTransparency = 0.2 })
            task.wait(0.45)
            pcall(function() gui:Destroy() end)
            onSuccess(input)
        else
            status.TextColor3 = CFG.Risk
            status.Text = "키가 올바르지 않습니다"
            tween(card, 0.05, { Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(6, 0) })
            task.wait(0.05)
            tween(card, 0.05, { Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(-6, 0) })
            task.wait(0.05)
            tween(card, 0.08, { Position = UDim2.fromScale(0.5, 0.5) })
            busy = false
        end
    end

    btn.MouseButton1Click:Connect(tryAuth)
    box.FocusLost:Connect(function(enter)
        if enter then tryAuth() end
    end)
end

-- ============================================================
-- 게임 감지 + 스크립트 로드
-- ============================================================
local function resolveScriptPath()
    local placeId = game.PlaceId
    local gameId = game.GameId
    local name = (safe(function() return game:GetService("MarketplaceService"):GetProductInfo(placeId).Name end) or ""):lower()

    if CFG.Games[placeId] then
        return CFG.Games[placeId], "place:" .. tostring(placeId)
    end
    if CFG.Games[gameId] then
        return CFG.Games[gameId], "game:" .. tostring(gameId)
    end

    for _, rule in ipairs(CFG.GameNameMatch) do
        for _, kw in ipairs(rule.keywords) do
            if name:find(string.lower(kw), 1, true) then
                return rule.path, "name:" .. kw
            end
        end
    end

    return CFG.UniversalPath, "universal"
end

local function loadGameScript()
    local rel, reason = resolveScriptPath()
    local url = CFG.BaseUrl .. rel
    notify("egen hub", "스크립트 로드 중 · " .. reason, "Info")
    print("[egen hub] GET", url)

    local body = httpGet(url)
    if not body then
        -- 전용 실패 시 유니버설 재시도
        if rel ~= CFG.UniversalPath then
            notify("egen hub", "전용 스크립트 실패 → 유니버설 시도", "Warn")
            url = CFG.BaseUrl .. CFG.UniversalPath
            body = httpGet(url)
        end
    end

    if not body then
        notify("egen hub", "스크립트를 불러오지 못했습니다", "Error")
        warn("[egen hub] load failed:", url)
        return false
    end

    local fn, err = loadstring(body)
    if not fn then
        notify("egen hub", "컴파일 실패", "Error")
        warn("[egen hub] compile:", err)
        return false
    end

    local ok, runErr = pcall(fn)
    if not ok then
        notify("egen hub", "실행 오류", "Error")
        warn("[egen hub] runtime:", runErr)
        return false
    end

    notify("egen hub", "로드 완료 · " .. rel, "Success")
    return true
end

-- 간단한 로드 상태 오버레이
local function showLoadingThen(run)
    local gui = Instance.new("ScreenGui")
    gui.Name = "EgenHubMain"
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9997
    parentGui(gui)

    local label = Instance.new("TextLabel")
    label.AnchorPoint = Vector2.new(0.5, 1)
    label.Position = UDim2.new(0.5, 0, 1, -40)
    label.Size = UDim2.fromOffset(360, 28)
    label.BackgroundTransparency = 1
    label.Text = "egen hub · 게임 분석 중..."
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 14
    label.TextColor3 = CFG.Accent2
    label.Parent = gui

    task.spawn(function()
        task.wait(0.35)
        label.Text = "egen hub · 스크립트 불러오는 중..."
        task.wait(0.2)
        run()
        task.wait(0.6)
        tween(label, 0.35, { TextTransparency = 1 })
        task.wait(0.4)
        pcall(function() gui:Destroy() end)
    end)
end

-- ============================================================
-- 엔트리
-- ============================================================
task.spawn(function()
    local ok, err = pcall(function()
        playSplash(function()
            showAuth(function(_key)
                showLoadingThen(function()
                    loadGameScript()
                end)
            end)
        end)
    end)
    if not ok then
        warn("[egen hub] fatal:", err)
        -- 스플래시 실패해도 인증 시도
        pcall(function()
            showAuth(function()
                loadGameScript()
            end)
        end)
    end
end)
