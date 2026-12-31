--!nonstrict
print("[egen] boxing liquid-glass")
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local Glass = loadstring(game:HttpGet("https://ekoobf.xyz/LiquidGlassUI"))()
local Window = Glass.new({
	Title = "egen hub · Boxing",
	KeyCode = Enum.KeyCode.LeftAlt,
	Width = 640,
	Height = 420,
})

local enabled = false
local lastPerfect
local con

local function getState()
	local states = workspace:FindFirstChild("States")
	return states and states:FindFirstChild(LP.Name)
end

local function dodge()
	if not enabled then return end
	local character = LP.Character
	if not character then return end
	local perfect = character:GetAttribute("Perfect")
	if perfect == nil or perfect == lastPerfect then return end
	local direction = character:GetAttribute("NeededDirection")
	if direction ~= "Left" and direction ~= "Right" and direction ~= "Backward" and direction ~= "Forward" then return end
	local state = getState()
	if not state then return end
	local occupied = state:FindFirstChild("Occupied")
	if not occupied then return end
	local locked = occupied:FindFirstChild("LockedOn")
	local dashing = occupied:FindFirstChild("Dashing")
	if not locked or not locked.Value then return end
	if dashing and dashing.Value then return end
	local enemy = locked.Value
	if not enemy then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	local eroot = enemy:FindFirstChild("HumanoidRootPart")
	if root and eroot and (root.Position - eroot.Position).Magnitude > 14 then return end
	local events = game:GetService("ReplicatedStorage"):FindFirstChild("Events")
	local dash = events and events:FindFirstChild("ForceDash")
	if not dash then return end
	lastPerfect = perfect
	pcall(function() dash:Fire({ Direction = direction }) end)
end

local function setDodge(on)
	enabled = on == true
	if con then con:Disconnect() con = nil end
	if not enabled then return end
	con = RS.Heartbeat:Connect(function()
		if LP.Character then dodge() end
	end)
end

LP.CharacterAdded:Connect(function() lastPerfect = nil end)

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Minus or input.KeyCode == Enum.KeyCode.KeypadMinus then
		pcall(function() if Window.Toggle then Window:Toggle() end end)
	end
end)

local Tab = Window:Tab("메인", "Home", "메뉴")
Tab:Section("Combat")
Tab:Toggle({
	Title = "Auto Dodge",
	Default = false,
	Callback = function(v) setDodge(v) end,
})

print("[egen] boxing ready")
