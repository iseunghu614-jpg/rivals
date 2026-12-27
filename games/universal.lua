-- egen hub · universal
-- 지원 게임이 아닐 때 실행되는 기본 스크립트
print("[egen hub] universal script loaded · place", game.PlaceId)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- 최소 ESP 예시 (Drawing 가능 시)
local okDraw = pcall(function() return Drawing end) and Drawing

local function notify(msg)
    print("[egen universal]", msg)
end

notify("유니버설 모드 · 기본 유틸만 활성")

-- Anti-AFK 간단
task.spawn(function()
    local VU = game:GetService("VirtualUser")
    while task.wait(60) do
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end)

notify("로드 완료")
