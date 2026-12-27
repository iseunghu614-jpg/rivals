--!nonstrict
--[[ egen hub · TSB loader · open source fallbacks ]]
print("[egen hub] TSB loader")

local urls = {
    "https://raw.githubusercontent.com/Nicuse/RobloxScripts/main/SaitamaBattlegrounds.lua",
    "https://raw.githubusercontent.com/LOLking123456/Strongest/main/Battlegrounds77",
    "https://raw.githubusercontent.com/tamarixr/tamhub/main/bettertamhub.lua",
    "https://raw.githubusercontent.com/OhhMyGehlee/TSBG/main/Solara",
    "https://raw.githubusercontent.com/ATrainz/Phantasm/refs/heads/main/Games/TSB.lua",
}

local function tryLoad(url)
    local ok, body = pcall(function()
        return game:HttpGet(url, true)
    end)
    if not ok or type(body) ~= "string" or #body < 50 then
        return false, "http"
    end
    if body:find("404") and #body < 200 then
        return false, "404"
    end
    local fn, err = loadstring(body)
    if not fn then
        return false, err
    end
    local ok2, err2 = pcall(fn)
    if not ok2 then
        return false, err2
    end
    return true
end

local loaded = false
for i, url in ipairs(urls) do
    print("[egen hub] TSB try", i, url)
    local ok, err = tryLoad(url)
    if ok then
        print("[egen hub] TSB loaded", i)
        loaded = true
        break
    else
        warn("[egen hub] TSB fail", i, err)
    end
end

if not loaded then
    warn("[egen hub] All TSB sources failed — game may have updated")
end
